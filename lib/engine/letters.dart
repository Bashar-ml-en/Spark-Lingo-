// Letter courses, ported 1:1 from app/letters.js. Pure logic: no widgets, no storage.
//
// Letters keep their own FSRS cards in progress.letters, apart from sentences,
// so learning letters never changes how many sentences you are said to know.
// Lower case: see the note in words.dart.

import 'package:unorm_dart/unorm_dart.dart' as unorm;

import 'fsrs.dart';
import 'random.dart';
import 'session.dart' show Caps, Session, SessionItem, SessionRunner;
import 'store.dart' show Json;

const maxLetterReviews = 12;

Map<String, Object?> _map(Object? v) => v is Map ? v.cast<String, Object?>() : const {};
List<Map<String, Object?>> _maps(Object? v) => [for (final x in (v as List? ?? const [])) _map(x)];
bool _truthy(Object? v) => v != null && v != false && v != 0 && v != '';

List<String> _chars(String s) => [for (final r in s.runes) String.fromCharCode(r)];
final _lead = _chars('ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ');
final _vowel = _chars('ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ');
final _tail = ['', ..._chars('ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ')];

/// One letter. [json] keeps every field as the content file has it (forms, tips…).
class LetterItem {
  LetterItem(this.json);
  final Json json;

  /// The letter as written.
  String get l => json['l']! as String;

  /// Its sound, described.
  String get r => json['r']! as String;

  /// What the device voice reads for it, if anything.
  Object? get say => json['say'];
  String? get show => json['show'] as String?;

  /// An example: {w, t, g}.
  Json? get ex => json['ex'] == null ? null : _map(json['ex']);
  Json toJson() => json;
}

/// A real word made of the course's letters, with a sentence it appears in.
class LetterWord {
  LetterWord(this.json);
  final Json json;
  String get w => json['w']! as String;
  String get t => json['t']! as String;
  Object? get g => json['g'];
  Json toJson() => json;
}

class LetterGroup {
  LetterGroup(this.fields, this.items);
  factory LetterGroup.fromJson(Json j) => LetterGroup(
    {
      for (final e in j.entries)
        if (e.key != 'items') e.key: e.value,
    },
    [for (final i in _maps(j['items'])) LetterItem(i)],
  );
  final Json fields;
  final List<LetterItem> items;
  Json toJson() => {
    ...fields,
    'items': [for (final i in items) i.toJson()],
  };
}

/// A course's letters (content/letters/<code>.json, after pairs.dart's lettersFor).
class LetterSet {
  LetterSet({required this.code, required this.groups, required this.words, this.write = false, this.testing = false, this.fields = const {}});
  factory LetterSet.fromJson(Json j) => LetterSet(
    code: j['code']! as String,
    write: j['write'] == true,
    testing: j['testing'] == true,
    groups: [for (final g in _maps(j['groups'])) LetterGroup.fromJson(g)],
    words: [for (final w in _maps(j['words'])) LetterWord(w)],
    fields: {
      for (final e in j.entries)
        if (!const {'code', 'write', 'testing', 'groups', 'words'}.contains(e.key)) e.key: e.value,
    },
  );
  final String code;

  /// Whether letters are also written by hand.
  final bool write;

  /// Not yet checked by a native speaker.
  final bool testing;
  final List<LetterGroup> groups;
  final List<LetterWord> words;
  final Json fields;
}

final _notPart = RegExp(r'[\p{P}\p{S}\s]', unicode: true);
final _arabicMark = RegExp(r'\p{M}|ـ', unicode: true);

/// The written parts of a word: jamo for Korean, characters otherwise.
List<String> partsOf(String text, String code) {
  final s = unorm.nfc(text).toLowerCase();
  if (code != 'ko') {
    return [
      for (final ch in _chars(s))
        if (!_notPart.hasMatch(ch) && !(code == 'ar' && text.length > 2 && _arabicMark.hasMatch(ch))) ch,
    ];
  }
  return [
    for (final ch in _chars(s))
      ...() {
        final c = ch.runes.first - 0xAC00;
        if (c < 0 || c > 11171) return [ch];
        return [_lead[c ~/ 588], _vowel[(c % 588) ~/ 28], _tail[c % 28]].where((x) => x.isNotEmpty);
      }(),
  ];
}

List<LetterItem> allItems(LetterSet letters) => [for (final g in letters.groups) ...g.items];

bool isMet(Json progress, String id) {
  final c = _map(progress['letters'])[id];
  return c is Map && c['state'] != 'new';
}

({int met, int total, bool done}) groupProgress(LetterGroup group, Json progress) {
  final met = group.items.where((i) => isMet(progress, i.l)).length;
  return (met: met, total: group.items.length, done: met == group.items.length);
}

LetterGroup? nextGroup(LetterSet letters, Json progress) {
  for (final g in letters.groups) {
    if (!groupProgress(g, progress).done) return g;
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

/// Letters that are due, soonest first.
List<LetterItem> dueLetters(LetterSet letters, Json progress, int now) => stableSorted(
  allItems(letters).where((i) => isMet(progress, i.l) && _dueNow(_map(progress['letters'])[i.l], now)),
  (a, b) => _byDue(_dueOf(_map(progress['letters'])[a.l]), _dueOf(_map(progress['letters'])[b.l])),
);

/// Two letters that cannot be told apart by ear.
bool soundsAlike(LetterItem a, LetterItem b, String code) {
  if (_truthy(a.say) && a.say == b.say) return true;
  // Chinese characters: the pinyin before the comma is the sound.
  String sound(LetterItem x) => code == 'zh' ? x.r.split(',')[0] : x.r;
  return sound(a) == sound(b);
}

/// The letter and three wrong answers, look-alikes from the same group first.
/// [by]: 'sound' when the learner hears it, 'shape' when they see it.
List<LetterItem> letterOptions(LetterItem item, LetterSet letters, String code, String by, double Function() rand) {
  final group = letters.groups.firstWhere((g) => g.items.contains(item));
  final same = shuffle(group.items, rand);
  final rest = shuffle(allItems(letters).where((i) => !group.items.contains(i)), rand);
  final out = <LetterItem>[];
  final say = item.say;
  for (final o in [...same, ...rest]) {
    if (identical(o, item) || o.l == item.l || o.r == item.r || soundsAlike(o, item, code)) continue;
    // A choice that also appears in what is spoken would be right too.
    if (by == 'sound' && say is String && say.isNotEmpty && partsOf(say, code).join().contains(partsOf(o.l, code).join())) continue;
    if (out.any((x) => x.r == o.r || x.l == o.l)) continue;
    out.add(o);
    if (out.length == 3) break;
  }
  return shuffle([item, ...out], rand);
}

/// Words the learner can read: every part has been met (or is being taught).
List<LetterWord> readableWords(LetterSet letters, Json progress, String code, [List<String> extra = const []]) {
  final known = {
    for (final l in [
      for (final i in allItems(letters))
        if (isMet(progress, i.l)) i.l,
      ...extra,
    ])
      ...partsOf(l, code),
  };
  return [
    for (final w in letters.words)
      if (partsOf(w.w, code).every(known.contains)) w,
  ];
}

// Pinyin is Latin letters, so there is no new shape to write.
final _latin = RegExp(r'^\p{Script=Latin}', unicode: true);
bool _canWrite(LetterItem i) => !_latin.hasMatch(i.l);

/// Session for a group of new letters, or for letters that are due.
Session? buildLetterSession({required LetterSet letters, required Json progress, LetterGroup? group, required Caps caps, required int now, int? seed}) {
  final s = seed ?? now;
  final rand = rng(s);
  final code = letters.code;
  final items = <SessionItem>[];
  final list = group != null ? group.items : dueLetters(letters, progress, now).take(maxLetterReviews).toList();
  if (list.isEmpty) return null;
  bool hear(LetterItem i) => caps.tts && _truthy(i.say);
  SessionItem item(String type, String id, {bool review = false, String retryType = 'seeSound'}) => SessionItem(type: type, id: id, review: review, retryType: retryType);
  if (group != null) {
    for (var k = 0; k < list.length; k += 2) {
      final pair = list.sublist(k, k + 2 > list.length ? list.length : k + 2);
      for (final i in pair) {
        items.add(item('letterIntro', i.l));
      }
      for (final i in pair) {
        items.add(item(hear(i) ? 'hearTap' : 'seeSound', i.l));
      }
    }
    for (final i in shuffle(list, rand)) {
      items.add(item(hear(i) && rand() < 0.4 ? 'hearTap' : 'seeSound', i.l));
    }
    if (letters.write) {
      for (final i in list.where(_canWrite)) {
        items.add(item('writeLetter', i.l));
      }
    }
  } else {
    for (final i in shuffle(list, rand)) {
      items.add(item(hear(i) && rand() < 0.5 ? 'hearTap' : 'seeSound', i.l, review: true));
    }
    if (letters.write) {
      for (final i in shuffle(list.where(_canWrite), rand).take(3)) {
        items.add(item('writeLetter', i.l));
      }
    }
  }
  // Read and build real words made only of letters already met.
  final words = shuffle(readableWords(letters, progress, code, group != null ? [for (final i in list) i.l] : const []), rand);
  if (caps.tts) {
    for (final (i, w) in words.take(3).indexed) {
      items.add(item(i < 2 && words.length >= 4 ? 'readWord' : 'buildWord', 'w:${w.w}', retryType: 'buildWord'));
    }
  }
  final ids = [for (final i in list) i.l];
  return Session(
    mode: 'letters',
    code: code,
    items: items,
    newIds: group != null
        ? [
            for (final id in ids)
              if (!isMet(progress, id)) id,
          ]
        : const [],
    reviewIds: group != null ? const [] : ids,
    caps: caps,
    seed: s,
  );
}

/// A letter or a word, as a card of a letter session.
class LetterCard {
  const LetterCard({required this.id, required this.t, required this.g, required this.say, this.letter, this.word});
  final String id;
  final String t;
  final String g;
  final Object? say;
  final LetterItem? letter;
  final LetterWord? word;
}

/// Card lookup for a letter session: letters and words as cards.
Map<String, LetterCard> letterIndex(LetterSet letters) => {
  for (final i in allItems(letters)) i.l: LetterCard(id: i.l, t: i.l, g: i.r, say: i.say, letter: i),
  for (final w in letters.words) 'w:${w.w}': LetterCard(id: 'w:${w.w}', t: w.w, g: _truthy(w.g) ? '${w.t} (${w.g})' : w.t, say: w.w, word: w),
};

/// Results go to progress.letters. Like the web app, a letter session is never
/// resumed: [SessionRunner.restore] would lose this [commit].
class LetterRunner extends SessionRunner {
  LetterRunner(super.session);

  @override
  Json commit(Json progress, int now) {
    final letters = {..._map(progress['letters'])};
    for (final MapEntry(key: id, value: rating) in ratings().entries) {
      letters[id] = schedule(Card.fromJson(_map(letters[id])), rating, now).toJson();
    }
    if (answered > 0) xp += 10;
    return {...progress, 'letters': letters};
  }
}
