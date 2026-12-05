// Language-aware text helpers, ported 1:1 from app/text.js: normalising and
// grading typed answers, and matching what the learner said.
//
// Word tokens differ from the web app on purpose in one place: Dart has no
// Intl.Segmenter. Spaced languages use the word rule below (checked against
// Intl.Segmenter on every course sentence by test/engine/text_test.dart).
// Japanese, Chinese and Thai sentences carry their tokens in the content
// files, cut by Intl.Segmenter when the content is built; text that is not
// in the content (what the learner said) is cut with those words as the
// dictionary, see [tokensUsing].

import 'package:unorm_dart/unorm_dart.dart' as unorm;

/// Languages written without spaces between words.
const unspaced = {'ja', 'zh', 'th'};

final _punct = RegExp(r'[\p{P}\p{S}]', unicode: true);
final _space = RegExp(r'\s+', unicode: true);
final _marks = RegExp(r'\p{M}', unicode: true);
final _arabicMarks = RegExp('[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'); // harakat, tatweel
final _quotes = RegExp('[\u2019\u2018`\u00B4]');

// A word as Intl.Segmenter finds it in spaced scripts (UAX #29): letters,
// marks, digits and connectors. Inside a word, a MidLetter sign (colon,
// middle dot) joins two letters, a MidNum sign (comma, semicolon) joins two
// digits, and a MidNumLet sign (full stop, apostrophe) joins either.
// Digits are decimal digits only: "H₂O" is "H" and "O", as in ICU. Invisible
// format marks (such as the right-to-left mark) stay inside the word.
const _w = r'[\p{L}\p{M}\p{Nd}\p{Nl}\p{Pc}][\p{L}\p{M}\p{Nd}\p{Nl}\p{Pc}\p{Cf}]*';
const _midLetter = '[:\u00B7\u0387\u055F\u05F4\u2027\uFE13\uFE55\uFF1A]';
const _midNumLet = "['.\u2018\u2019\u2024\uFE52\uFF07\uFF0E]";
const _midNum = '[,;\u037E\u0589\u060C\u060D\u066C\u07F8\u2044\uFE10\uFE14\uFE50\uFE54\uFF0C\uFF1B]';
final _word = RegExp(
  '$_w(?:(?:(?<=\\p{L}\\p{M}*)(?:$_midLetter|$_midNumLet)(?=\\p{L})|(?<=\\p{Nd})(?:$_midNum|$_midNumLet)(?=\\p{Nd}))$_w)*',
  unicode: true,
);

/// Word tokens of a sentence in a spaced language, punctuation removed.
/// Japanese, Chinese and Thai need a dictionary to cut words: use the tokens
/// stored with the sentence, or [tokensUsing]. Asking here for them is a
/// mistake, so it fails instead of returning single characters.
List<String> tokenize(String text, String code) {
  if (unspaced.contains(code)) {
    throw ArgumentError.value(code, 'code', 'ja, zh and th sentences carry their own tokens');
  }
  return [for (final m in _word.allMatches(text)) ..._byScript(m[0]!)];
}

final _hangul = RegExp(r'\p{Script=Hangul}', unicode: true);
final _han = RegExp(r'\p{Script=Han}', unicode: true);
final _katakana = RegExp(r'\p{Script=Katakana}', unicode: true);
final _hiragana = RegExp(r'\p{Script=Hiragana}', unicode: true);

// Intl.Segmenter never joins Korean, Chinese or Japanese letters to other
// letters or digits ("7의" is "7" and "의"), and takes each hiragana alone.
int _scriptOf(String ch) => _hangul.hasMatch(ch)
    ? 1
    : _han.hasMatch(ch)
        ? 2
        : _katakana.hasMatch(ch)
            ? 3
            : _hiragana.hasMatch(ch)
                ? 4
                : 0;

List<String> _byScript(String word) {
  final out = <String>[];
  var run = StringBuffer();
  int? last;
  for (final r in word.runes) {
    final ch = String.fromCharCode(r);
    // Marks stay with the letter before them, hiragana voicing marks too.
    if (_marks.hasMatch(ch) && run.isNotEmpty) {
      run.write(ch);
      continue;
    }
    final kind = _scriptOf(ch);
    if (run.isNotEmpty && (kind != last || kind == 4)) {
      out.add(run.toString());
      run = StringBuffer();
    }
    run.write(ch);
    last = kind;
  }
  if (run.isNotEmpty) out.add(run.toString());
  // A joiner left between two scripts ("'" in '전화기'는) is not a word.
  return [for (final w in out) if (_letterOrDigit.hasMatch(w)) w];
}

final _letterOrDigit = RegExp(r'[\p{L}\p{Nd}\p{Nl}]', unicode: true);

/// Cuts unspaced text into known words, choosing the cut that leaves the
/// fewest characters outside a known word (then the fewest pieces). Other
/// characters are taken one at a time, except runs of other scripts and
/// digits ("anne", "1000"), which stay whole; spaces and punctuation are
/// dropped. Used for what the learner said in ja, zh and th, with the
/// expected sentence's tokens as [known]. Case is ignored.
List<String> tokensUsing(String text, Iterable<String> known) {
  final words = {for (final w in known) if (w.isNotEmpty) w.toLowerCase()};
  final longest = words.fold<int>(0, (n, w) => w.length > n ? w.length : n);
  final chars = text.toLowerCase();
  final n = chars.length;
  // best[i]: (characters outside known words, pieces, previous cut, kept) for chars[0, i).
  final unknown = List<int>.filled(n + 1, 1 << 30)..[0] = 0;
  final pieces = List<int>.filled(n + 1, 0);
  final from = List<int>.filled(n + 1, -1);
  final keep = List<bool>.filled(n + 1, false);
  void offer(int i, int j, int cost, bool kept) {
    final u = unknown[i] + cost;
    final p = pieces[i] + (kept ? 1 : 0);
    if (u < unknown[j] || (u == unknown[j] && p < pieces[j])) {
      unknown[j] = u;
      pieces[j] = p;
      from[j] = i;
      keep[j] = kept;
    }
  }

  for (var i = 0; i < n; i++) {
    if (unknown[i] == 1 << 30) continue;
    for (var len = 1; len <= longest && i + len <= n; len++) {
      if (words.contains(chars.substring(i, i + len))) offer(i, i + len, 0, true);
    }
    final run = _otherRun.matchAsPrefix(chars, i);
    if (run != null) offer(i, run.end, run.end - i, true);
    // One whole code point, never half a surrogate pair.
    final step = chars.codeUnitAt(i) >= 0xD800 && chars.codeUnitAt(i) <= 0xDBFF && i + 1 < n ? 2 : 1;
    final skip = _skip.hasMatch(chars.substring(i, i + step));
    offer(i, i + step, skip ? 0 : step, !skip);
  }
  final out = <String>[];
  for (var j = n; j > 0; j = from[j]) {
    if (keep[j]) out.add(chars.substring(from[j], j));
  }
  return out.reversed.toList();
}

final _skip = RegExp(r'^[\p{P}\p{S}\s]$', unicode: true);
final _otherRun = RegExp(
  r'(?:(?![\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Thai}])[\p{L}\p{Nd}][\p{M}]*)+',
  unicode: true,
);

/// Join tokens back into a sentence the way the language writes it.
String joinTokens(List<String> tokens, String code) => tokens.join(unspaced.contains(code) ? '' : ' ');

/// Strict-ish normal form: case, punctuation, spacing and Arabic vowel marks ignored.
String normalize(String? text, [String code = 'en']) {
  var s = unorm.nfc(text ?? '').toLowerCase();
  if (code == 'ar') s = s.replaceAll(_arabicMarks, '');
  s = s.replaceAll(_quotes, "'").replaceAllMapped(_punct, (m) => m[0] == "'" ? "'" : ' ');
  if (unspaced.contains(code)) s = s.replaceAll(_space, '');
  return s.replaceAll(_space, ' ').trim();
}

// In these scripts a mark is part of the letter (Hindi vowel signs, Thai vowels
// and tones, Japanese voicing), so removing it would change the word.
const _marksAreLetters = {'hi', 'th', 'ja', 'ko', 'zh'};

/// Same as [normalize] but also removes accents (é→e, ß→ss, ñ→n, ё→е).
String fold(String? text, [String code = 'en']) {
  final s = normalize(text, code);
  if (_marksAreLetters.contains(code)) return s;
  if (code == 'ru') return s.replaceAll('\u0451', '\u0435'); // й stays й
  return unorm.nfd(s).replaceAll(_marks, '').replaceAll('\u00DF', 'ss');
}

/// Edit distance over code points, where swapping two neighbouring letters counts as one slip.
int levenshtein(String a, String b) {
  final x = a.runes.toList();
  final y = b.runes.toList();
  List<int>? prev2;
  var prev = List<int>.generate(y.length + 1, (i) => i);
  for (var i = 1; i <= x.length; i++) {
    final cur = List<int>.filled(y.length + 1, 0)..[0] = i;
    for (var j = 1; j <= y.length; j++) {
      var v = prev[j] + 1;
      if (cur[j - 1] + 1 < v) v = cur[j - 1] + 1;
      final sub = prev[j - 1] + (x[i - 1] == y[j - 1] ? 0 : 1);
      if (sub < v) v = sub;
      if (prev2 != null && i > 1 && j > 1 && x[i - 1] == y[j - 2] && x[i - 2] == y[j - 1] && prev2[j - 2] + 1 < v) v = prev2[j - 2] + 1;
      cur[j] = v;
    }
    prev2 = prev;
    prev = cur;
  }
  return prev[y.length];
}

/// How a typed answer compares with the expected one.
///   exact   matches (ignoring case and punctuation)
///   accent  right apart from accents
///   typo    one small slip (at most 1 edit per 10 characters, at least 1)
///   wrong
String gradeTyped(String answer, String expected, [String code = 'en']) {
  final a = normalize(answer, code);
  final e = normalize(expected, code);
  if (a.isEmpty) return 'wrong';
  if (a == e) return 'exact';
  if (fold(answer, code) == fold(expected, code)) return 'accent';
  final length = e.runes.length;
  final allowed = length ~/ 10 < 1 ? 1 : length ~/ 10;
  if (length >= 4 && levenshtein(a, e) <= allowed) return 'typo';
  return 'wrong';
}

/// How much of a spoken sentence was heard.
typedef SpokenMatch = ({int hit, int total, double ratio});

/// Words of the expected sentence heard in the right order (longest common
/// subsequence), so shuffled or repeated words are not over-credited.
/// [expectedTokens] are the sentence's own tokens; for unspaced languages the
/// transcript is cut with them as the dictionary.
SpokenMatch spokenMatch(String transcript, List<String> expectedTokens, String code) {
  final exp = [for (final t in expectedTokens) fold(t, code)];
  final heard = unspaced.contains(code) ? tokensUsing(transcript, expectedTokens) : tokenize(transcript, code);
  final got = [for (final t in heard) fold(t, code)];
  if (exp.isEmpty) return (hit: 0, total: 0, ratio: 0);
  var row = List<int>.filled(got.length + 1, 0);
  for (final word in exp) {
    final next = List<int>.filled(got.length + 1, 0);
    for (var j = 1; j <= got.length; j++) {
      next[j] = word == got[j - 1] ? row[j - 1] + 1 : (row[j] > next[j - 1] ? row[j] : next[j - 1]);
    }
    row = next;
  }
  final hit = row[got.length];
  return (hit: hit, total: exp.length, ratio: hit / exp.length);
}
