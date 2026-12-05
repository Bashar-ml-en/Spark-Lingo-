// The 32-bit arithmetic must give the same numbers in the web build, where
// Dart ints are JavaScript numbers. This test reads no files, so it also runs
// there: flutter test --platform chrome test/engine/web_numbers_test.dart
// The expected values are copied from test/fixtures/engine/lessons.json.

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/fun.dart';
import 'package:spark_lingo/engine/random.dart';
import 'package:spark_lingo/engine/session.dart';

void main() {
  test('the seeded generator matches the web app', () {
    for (final (seed, values) in const [
      (0, [0.26642920868471265, 0.0003297457005828619, 0.2232720274478197, 0.1462021479383111, 0.46732782293111086, 0.5450490827206522]),
      (1, [0.6270739405881613, 0.002735721180215478, 0.5274470399599522, 0.9810509674716741, 0.9683778982143849, 0.281103502959013]),
      (42, [0.6011037519201636, 0.44829055899754167, 0.8524657934904099, 0.6697340414393693, 0.17481389874592423, 0.5265925421845168]),
      (1768469400000, [0.7211848106235266, 0.21422361209988594, 0.10068923211656511, 0.13163997302763164, 0.5561912832781672, 0.2828990600537509]),
      (4294967301, [0.6897749109193683, 0.7727432732935995, 0.21976301027461886, 0.6231788222212344, 0.08513720124028623, 0.5921649402007461]),
      (1099511627779, [0.7202267837710679, 0.03866216051392257, 0.4561921926215291, 0.07492800964973867, 0.7630053898319602, 0.481180417817086]),
      (-1, [0.8964226141106337, 0.189478256739676, 0.7156526781618595, 0.9440599093213677, 0.8452364315744489, 0.5391399988438934]),
    ]) {
      final rand = rng(seed);
      expect([for (var i = 0; i < values.length; i++) rand()], values, reason: 'seed $seed');
    }
  });

  test('shuffles match the web app', () {
    for (final (seed, out) in const [
      (0, [12, 10, 1, 11, 3, 17, 9, 15, 18, 16, 6, 19, 13, 14, 8, 7, 2, 4, 0, 5]),
      (3, [10, 17, 15, 9, 19, 4, 11, 5, 18, 16, 13, 3, 2, 6, 7, 12, 1, 8, 0, 14]),
      (99, [17, 16, 10, 6, 8, 14, 19, 2, 13, 3, 7, 4, 1, 18, 12, 0, 11, 9, 15, 5]),
    ]) {
      expect(shuffle(List.generate(20, (i) => i), rng(seed)), out);
    }
  });

  test('saved sentence ids match the web app', () {
    for (final (code, text, id) in const [
      ("es", "Hola", "sp_es_n0kwob"),
      ("ja", "日本語を話します。", "sp_ja_qd1di4"),
      ("th", "สวัสดี", "sp_th_437aza"),
      ("en", "😀 emoji 𝄞", "sp_en_1wsnh6k"),
      ("ar", "مرحبا", "sp_ar_i06amo"),
      ("es", "", "sp_es_1cg1t49"),
    ]) {
      expect(customCardId(code, text), id);
    }
  });

  test('outfits and the daily phrase use the web app\'s 32-bit hash', () {
    for (final (key, owned, out) in const [
      ('u1#0', 0, 'bow'),
      ('u2#3', 0, 'party'),
      ('unit-ö#1', 0, 'party'),
      ('😀#2', 0, 'scarf'),
      ('', 0, 'crown'),
      ('u1#0', 3, 'flower'),
      ('u2#3', 3, 'bow'),
      ('unit-ö#1', 3, 'wizard'),
      ('😀#2', 3, 'glasses'),
      ('', 3, 'flower'),
      ('u1#0', 7, 'wizard'),
      ('u2#3', 7, 'star'),
      ('unit-ö#1', 7, 'scarf'),
      ('😀#2', 7, 'scarf'),
      ('', 7, 'scarf'),
    ]) {
      expect(outfitFor(outfits.sublist(0, owned), key), out, reason: '$key $owned');
    }
    // 82 phrases, as in content/daily.json; only the picked position matters.
    final phrases = [
      for (var i = 0; i < 82; i++) <String, Object?>{'i': i},
    ];
    for (final (now, out) in const [
      (1768469400000, 31),
      (1768570200000, 25),
      (1768671000000, 6),
      (1768771800000, 80),
      (1768872600000, 32),
      (1768901400000, 32),
      (1769002200000, 24),
      (1769103000000, 5),
      (1769203800000, 33),
      (1769304600000, 4),
      (1769333400000, 4),
      (1769434200000, 22),
      (1769535000000, 18),
      (1769635800000, 3),
    ]) {
      expect(dailyPhrase(phrases, DateTime.fromMillisecondsSinceEpoch(now, isUtc: true))!['i'], out, reason: '$now');
    }
  });
}
