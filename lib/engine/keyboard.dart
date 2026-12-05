// On-screen letter keys, ported 1:1 from app/keyboard.js, so any course can
// be typed without installing a keyboard. Key sets come from the course's own
// sentences.

import 'package:unorm_dart/unorm_dart.dart' as unorm;

const _latin = {'es', 'fr', 'de', 'it', 'pt', 'ms', 'tl', 'en'};

List<String> _chars(String s) => [for (final r in s.runes) String.fromCharCode(r)];

// Korean jamo in keyboard order; syllable blocks are composed as you type.
final _lead = _chars('ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ');
final _vowel = _chars('ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ');
final _tail = ['', ..._chars('ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ')];
const _vowelPair = {'ㅗㅏ': 'ㅘ', 'ㅗㅐ': 'ㅙ', 'ㅗㅣ': 'ㅚ', 'ㅜㅓ': 'ㅝ', 'ㅜㅔ': 'ㅞ', 'ㅜㅣ': 'ㅟ', 'ㅡㅣ': 'ㅢ'};
const _tailPair = {
  'ㄱㅅ': 'ㄳ', 'ㄴㅈ': 'ㄵ', 'ㄴㅎ': 'ㄶ', 'ㄹㄱ': 'ㄺ', 'ㄹㅁ': 'ㄻ', 'ㄹㅂ': 'ㄼ', //
  'ㄹㅅ': 'ㄽ', 'ㄹㅌ': 'ㄾ', 'ㄹㅍ': 'ㄿ', 'ㄹㅎ': 'ㅀ', 'ㅂㅅ': 'ㅄ',
};
Map<String, List<String>> _split(Map<String, String> map) => {for (final e in map.entries) e.value: _chars(e.key)};
final _vowelSplit = _split(_vowelPair);
final _tailSplit = _split(_tailPair);

String _block(String l, String v, [String t = '']) =>
    String.fromCharCode(0xAC00 + (_lead.indexOf(l) * 21 + _vowel.indexOf(v)) * 28 + _tail.indexOf(t));

({String l, String v, String t})? _unblock(String ch) {
  // Like charCodeAt(0): the first UTF-16 unit only.
  final c = ch.codeUnitAt(0) - 0xAC00;
  if (c < 0 || c > 11171) return null;
  return (l: _lead[c ~/ 588], v: _vowel[(c % 588) ~/ 28], t: _tail[c % 28]);
}

/// Text after typing one jamo at its end, composing syllable blocks.
String addJamo(String text, String jamo) {
  final chars = _chars(text);
  final last = chars.isEmpty ? '' : chars.removeLast();
  final head = chars.join();
  final isVowel = _vowel.contains(jamo);
  if (_lead.contains(last) && isVowel) return head + _block(last, jamo);
  final s = last.isEmpty ? null : _unblock(last);
  if (s == null) return text + jamo;
  if (isVowel) {
    if (s.t.isEmpty) {
      final pair = _vowelPair[s.v + jamo];
      return pair != null ? head + _block(s.l, pair) : text + jamo;
    }
    // A vowel takes the final consonant with it into a new block.
    final parts = _tailSplit[s.t];
    final keep = parts != null ? parts[0] : '';
    final move = parts != null ? parts[1] : s.t;
    return head + _block(s.l, s.v, keep) + _block(move, jamo);
  }
  if (s.t.isEmpty) return _tail.contains(jamo) ? head + _block(s.l, s.v, jamo) : text + jamo;
  final pair = _tailPair[s.t + jamo];
  return pair != null ? head + _block(s.l, s.v, pair) : text + jamo;
}

/// Text after backspace: Korean loses one jamo, other scripts one code point.
String backspace(String text) {
  final chars = _chars(text);
  if (chars.isEmpty) return '';
  final last = chars.removeLast();
  final s = _unblock(last);
  final head = chars.join();
  if (s == null) return head;
  if (s.t.isNotEmpty) return head + _block(s.l, s.v, _tailSplit[s.t]?[0] ?? '');
  if (_vowelSplit[s.v] != null) return head + _block(s.l, _vowelSplit[s.v]![0]);
  return head + s.l;
}

final _scripts = {
  'ar': RegExp(r'\p{Script=Arabic}', unicode: true),
  'ru': RegExp(r'\p{Script=Cyrillic}', unicode: true),
  'hi': RegExp(r'\p{Script=Devanagari}', unicode: true),
  'th': RegExp(r'\p{Script=Thai}', unicode: true),
};
final _notALetter = RegExp(r'\p{P}|\p{S}|\p{N}', unicode: true);
final _arabicMark = RegExp(r'\p{M}|ـ', unicode: true);
final _mark = RegExp(r'\p{M}', unicode: true);

/// Letter keys for a course, or null when the device keyboard is enough.
List<String>? keysFor(String code, Iterable<String> sentences) {
  if (_latin.contains(code) || code == 'ja' || code == 'zh') return null;
  if (code == 'ko') return _chars('ㄱㄴㄷㄹㅁㅂㅅㅇㅈㅊㅋㅌㅍㅎㄲㄸㅃㅆㅉㅏㅑㅓㅕㅗㅛㅜㅠㅡㅣㅐㅒㅔㅖ');
  final script = _scripts[code];
  if (script == null) return null;
  final seen = <String>{};
  for (final s in sentences) {
    // toLocaleLowerCase(code) equals toLowerCase for ar, ru, hi and th.
    for (final ch in _chars(unorm.nfc(s).toLowerCase())) {
      if (!script.hasMatch(ch) || _notALetter.hasMatch(ch)) continue;
      if (code == 'ar' && _arabicMark.hasMatch(ch)) continue; // vowel marks are not graded
      seen.add(ch);
    }
  }
  return seen.toList()..sort((a, b) => a.runes.first.compareTo(b.runes.first));
}

/// Combining marks need a carrier to be readable on a key.
String keyLabel(String ch) => _mark.hasMatch(ch) ? '◌$ch' : ch;

String press(String text, String key, String code) => code == 'ko' ? addJamo(text, key) : text + key;
