// Vocabulary, ported 1:1 from app/words.js. Pure logic: no widgets, no storage.
//
// Each word has two memories in progress.words: "id" (you understand it) and
// "id>" (you can produce it). Neither counts as a sentence learned.
//
// Lower case: the web app uses toLocaleLowerCase(code). Dart has no locale
// casing; for the 15 current courses both give the same text (the fixtures
// cover every word). A Turkish or Azerbaijani course would need its dotted
// and dotless i handled here and in letters.dart.

import 'fsrs.dart';
import 'random.dart';
import 'session.dart' show Caps, Session, SessionItem, SessionRunner, Tally;
import 'store.dart' show Json;
import 'text.dart';
import 'tokens.dart';

const newWords = 5;
const maxWordReviews = 12;

Map<String, Object?> _map(Object? v) => v is Map ? v.cast<String, Object?>() : const {};
List<Map<String, Object?>> _maps(Object? v) => [for (final x in (v as List? ?? const [])) _map(x)];

/// One word of a list. [json] keeps every field as the content file has it.
class WordItem {
  WordItem(this.json);
  final Json json;
  String get id => json['id']! as String;
  String get t => json['t']! as String;

  /// Another accepted spelling (a reading, for Japanese).
  String? get r => json['r'] as String?;

  /// The meaning in the learner's own language.
  String? get g => json['g'] as String?;

  /// Up to three example sentences: {t, g}.
  List<Json>? get ex => json['ex'] == null ? null : _maps(json['ex']);

  /// `item[field]` for 't' or 'g'.
  String? field(String name) => json[name] as String?;
  Json toJson() => json;
}

class WordGroup {
  WordGroup(this.fields, this.items);
  factory WordGroup.fromJson(Json j) => WordGroup(
    {
      for (final e in j.entries)
        if (e.key != 'items') e.key: e.value,
    },
    [for (final i in _maps(j['items'])) WordItem(i)],
  );

  /// id, title and any other field of the group.
  final Json fields;
  final List<WordItem> items;
  Json toJson() => {
    ...fields,
    'items': [for (final i in items) i.toJson()],
  };
}

class WordList {
  WordList(this.code, this.groups);
  factory WordList.fromJson(Json j) => WordList(j['code']! as String, [for (final g in _maps(j['groups'])) WordGroup.fromJson(g)]);
  final String code;
  final List<WordGroup> groups;
  Json toJson() => {
    'code': code,
    'groups': [for (final g in groups) g.toJson()],
  };
}

final _article = {
  'es': RegExp(r'^(el|la|los|las) ', caseSensitive: false),
  'fr': RegExp("^(le |la |les |l['’])", caseSensitive: false),
  'de': RegExp(r'^(der|die|das) ', caseSensitive: false),
  'it': RegExp("^(il |lo |la |i |gli |le |l['’])", caseSensitive: false),
  'pt': RegExp(r'^(o|a|os|as) ', caseSensitive: false),
};

/// The word without its article, lower case.
String bareWord(String t, String code) {
  final s = t.toLowerCase();
  final a = _article[code];
  return a == null ? s : s.replaceFirst(a, '');
}

/// Typed words are right with or without the article.
String gradeWord(String answer, WordItem item, String code) {
  final full = gradeTyped(answer, item.t, code);
  if (full == 'exact') return full;
  final bare = gradeTyped(bareWord(answer.trim(), code), bareWord(item.t, code), code);
  if (bare == 'exact') {
    // A wrong article is worth pointing out; a missing one is fine.
    final a = _article[code];
    return a != null && a.hasMatch(answer.trim()) && a.hasMatch(item.t) ? 'article' : 'exact';
  }
  if (item.r != null && item.r!.isNotEmpty && gradeTyped(answer, item.r!, code) == 'exact') return 'exact';
  return full == 'wrong' ? bare : full;
}

final _inside = RegExp(r'[\p{L}\p{M}-]', unicode: true);

/// Where a word stands on its own in a sentence, or -1. "mer" is not found
/// inside "aimerais", nor "mata" inside "semata-mata". Scripts without spaces
/// have no such borders. Positions count UTF-16 units, as in JavaScript.
int wordAt(String text, String word, String code) {
  final s = text.toLowerCase();
  if (s.length != text.length) return -1;
  bool letter(int at) => at >= 0 && at < s.length && _inside.hasMatch(s[at]);
  for (var i = s.indexOf(word); i >= 0; i = i + 1 > s.length ? -1 : s.indexOf(word, i + 1)) {
    if (unspaced.contains(code) || (!letter(i - 1) && !letter(i + word.length))) return i;
  }
  return -1;
}

/// The word list of a pair: target words, their meaning in the learner's own
/// language, and up to three examples from the pair's own sentences.
/// [words] cuts text into words as the web app's Intl.Segmenter does.
WordList composeWords(Json target, Json native, Json course, WordCutter words) {
  final meaning = <String, Object?>{
    for (final g in _maps(native['groups']))
      for (final i in _maps(g['items'])) i['id']! as String: i['t'],
  };
  final code = target['code']! as String;
  final cards = [
    for (final u in _maps(course['units']))
      for (final l in _maps(u['lessons']))
        for (final c in _maps(l['cards'])) (t: c['t']! as String, g: c['g'], low: (c['t']! as String).toLowerCase()),
  ];
  final toks = <String, List<String>>{};
  List<String> toksOf(String low) => toks[low] ??= words.of(low);
  List<Json> examples(String t) {
    final key = bareWord(t, code);
    final parts = words.of(key);
    if (parts.isEmpty) return const [];
    bool whole(List<String> tk) {
      for (var k = 0; k < tk.length; k++) {
        var all = true;
        for (var n = 0; n < parts.length; n++) {
          if (k + n >= tk.length || tk[k + n] != parts[n]) {
            all = false;
            break;
          }
        }
        if (all) return true;
      }
      return false;
    }

    // The word must appear whole, so "sea" is never found inside "season".
    final found = cards.where((c) => parts.every(c.low.contains) && whole(toksOf(c.low)));
    return [
      for (final c in stableSorted(found, (a, b) => toksOf(a.low).length - toksOf(b.low).length).take(3)) {'t': c.t, if (c.g != null) 'g': c.g},
    ];
  }

  return WordList(code, [
    for (final g in _maps(target['groups']))
      WordGroup(
        {
          for (final e in g.entries)
            if (e.key != 'items') e.key: e.value,
        },
        [
          for (final i in _maps(g['items']))
            () {
              final ex = examples(i['t']! as String);
              final r = i['r'];
              final m = meaning[i['id']];
              return WordItem({'id': i['id'], 't': i['t'], if (r != null && r != '') 'r': r, 'g': ?m, if (ex.isNotEmpty) 'ex': ex});
            }(),
        ],
      ),
  ]);
}

List<WordItem> allWords(WordList words) => [for (final g in words.groups) ...g.items];

Json _cardsOf(Json progress) => _map(progress['words']);
bool _met(Json progress, String id) {
  final c = _cardsOf(progress)[id];
  return c is Map && c['state'] != 'new';
}

bool understood(Json progress, WordItem item) => _met(progress, item.id);
bool canProduce(Json progress, WordItem item) => _met(progress, '${item.id}>');

/// How far a word has come, as an interface string key (translated by the screen).
String wordState(Json progress, WordItem item) {
  if (!_met(progress, item.id)) return 'New';
  return canProduce(progress, item) ? 'Can write it' : 'Understand it';
}

({int met, int total, bool done}) groupDone(WordGroup group, Json progress) {
  final n = group.items.where((i) => _met(progress, i.id)).length;
  return (met: n, total: group.items.length, done: n == group.items.length);
}

WordGroup? nextWordGroup(WordList words, Json progress) {
  for (final g in words.groups) {
    if (!groupDone(g, progress).done) return g;
  }
  return null;
}

/// A saved value as JavaScript's arithmetic reads it (`Number(v)`).
double _jsNum(Object? v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  if (v is bool) return v ? 1 : 0;
  if (v is String) return v.trim().isEmpty ? 0 : double.tryParse(v.trim()) ?? double.nan;
  return double.nan;
}

/// A saved card's due time as JavaScript reads `card.due`: a missing field is NaN.
double _dueOf(Object? card) => card is Map && card.containsKey('due') ? _jsNum(card['due']) : double.nan;

/// `a.due - b.due` as JavaScript sorts it: fractions kept, NaN compares as equal.
int _byDue(double a, double b) {
  final d = a - b;
  return d.isNaN || d == 0 ? 0 : (d < 0 ? -1 : 1);
}

/// fsrs.js isDue on a saved card as it is: `state !== 'new' && due <= now`.
bool _dueNow(Object? card, int now) => card is Map && card['state'] != 'new' && _dueOf(card) <= now;

/// Word memories that are due, soonest first.
List<({WordItem item, bool produce, String id})> dueWords(WordList words, Json progress, int now) {
  final all = [
    for (final item in allWords(words)) ...[(item: item, produce: false, id: item.id), (item: item, produce: true, id: '${item.id}>')],
  ].where((x) => _met(progress, x.id) && _dueNow(_cardsOf(progress)[x.id], now));
  final saved = _cardsOf(progress);
  return stableSorted(all, (a, b) => _byDue(_dueOf(saved[a.id]), _dueOf(saved[b.id])));
}

/// The word and three others to choose from, words of the same group first.
List<WordItem> wordOptions(WordItem item, WordList words, String field, double Function() rand) {
  final group = words.groups.firstWhere((g) => g.items.contains(item));
  final same = shuffle(group.items.where((i) => !identical(i, item)), rand);
  final rest = shuffle(allWords(words).where((i) => !group.items.contains(i)), rand);
  final out = <WordItem>[];
  for (final o in [...same, ...rest]) {
    if (o.field(field) == item.field(field) || o.g == item.g || out.any((x) => x.field(field) == o.field(field))) continue;
    out.add(o);
    if (out.length == 3) break;
  }
  return shuffle([item, ...out], rand);
}

/// New words from a group, or the words that are due.
Session? buildWordSession({required WordList words, required Json progress, WordGroup? group, required Caps caps, required int now, int? seed}) {
  final s = seed ?? now;
  final rand = rng(s);
  final items = <(String, String, bool)>[]; // type, id, review
  if (group != null) {
    final fresh = group.items.where((i) => !_met(progress, i.id)).toList();
    final list = (fresh.isNotEmpty ? fresh : shuffle(group.items, rand)).take(newWords).toList();
    for (var k = 0; k < list.length; k += 2) {
      final pair = list.sublist(k, k + 2 > list.length ? list.length : k + 2);
      for (final i in pair) {
        items.add(('wordIntro', i.id, false));
      }
      for (final i in pair) {
        items.add((caps.tts && rand() < 0.5 ? 'wordHear' : 'wordMeaning', i.id, false));
      }
    }
    for (final i in shuffle(list, rand)) {
      items.add((i.ex != null ? 'wordGap' : 'wordMeaning', i.id, false));
    }
    // Producing the word is its own memory and is never earned by recognising it.
    for (final i in shuffle(list, rand)) {
      items.add(('wordType', '${i.id}>', false));
    }
    final ids = [
      for (final i in list) ...[i.id, '${i.id}>'],
    ];
    return _finish(
      words,
      items,
      [
        for (final id in ids)
          if (!_met(progress, id)) id,
      ],
      const [],
      caps,
      s,
    );
  }
  final due = dueWords(words, progress, now).take(maxWordReviews).toList();
  if (due.isEmpty) return null;
  for (final x in shuffle(due, rand)) {
    final type = x.produce
        ? 'wordType'
        : x.item.ex != null && rand() < 0.4
        ? 'wordGap'
        : caps.tts && rand() < 0.5
        ? 'wordHear'
        : 'wordMeaning';
    items.add((type, x.id, true));
  }
  return _finish(words, items, const [], [for (final x in due) x.id], caps, s);
}

Session _finish(WordList words, List<(String, String, bool)> items, List<String> newIds, List<String> reviewIds, Caps caps, int seed) => Session(
  mode: 'words',
  code: words.code,
  caps: caps,
  seed: seed,
  newIds: newIds,
  reviewIds: reviewIds,
  items: [for (final (type, id, review) in items) SessionItem(type: type, id: id, review: review, retryType: id.endsWith('>') ? 'wordType' : 'wordMeaning')],
);

/// A word or its written form, as a card of a word session.
class WordCard {
  const WordCard({required this.id, required this.t, required this.g, required this.say, required this.word});
  final String id;
  final String t;
  final String? g;
  final String say;
  final WordItem word;
}

Map<String, WordCard> wordIndex(WordList words) => {
  for (final w in allWords(words))
    for (final id in [w.id, '${w.id}>']) id: WordCard(id: id, t: w.t, g: w.g, say: w.t, word: w),
};

/// Results go to progress.words. Like the web app, a word session is never
/// resumed: [SessionRunner.restore] would lose [earned] and this [commit].
class WordRunner extends SessionRunner {
  WordRunner(super.session);

  /// Memories answered with the right kind of step.
  final Set<String> earned = {};

  // Only an answer of the right kind counts: a skipped word, or a written word
  // shown as multiple choice, leaves that memory untouched.
  @override
  void answer(String result, {Tally? tally}) {
    final it = current;
    if (it != null && it.type != 'wordIntro' && (!it.id.endsWith('>') || it.type == 'wordType')) earned.add(it.id);
    super.answer(result, tally: tally);
  }

  @override
  Json commit(Json progress, int now) {
    final words = {..._map(progress['words'])};
    for (final MapEntry(key: id, value: rating) in ratings().entries) {
      if (earned.contains(id)) words[id] = schedule(Card.fromJson(_map(words[id])), rating, now).toJson();
    }
    if (answered > 0) xp += 10;
    return {...progress, 'words': words};
  }
}
