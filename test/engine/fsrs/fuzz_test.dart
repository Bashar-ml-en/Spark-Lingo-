// The seeded fuzz must give the same draw on phones and in browsers, so the
// same review log gives the same due dates everywhere (spec 5.3). The expected
// values were computed independently with JavaScript's Math.imul in Node, not
// with this Dart code; run this file on the VM and with --platform chrome.
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/fsrs/fsrs.dart';

void main() {
  test('32-bit multiply matches Math.imul, including past 2^53', () {
    expect(imul32(0xdeadbeef, 0xcafebabe), 2295290722);
    expect(imul32(0xffffffff, 0xffffffff), 1);
    expect(imul32(123456789, 987654321), 4227814277);
  });

  test('the draw for a card id and review-log id matches the reference', () {
    const cases = [
      ('card-1', 'log-1', 3196580533, 0.7763562069740146),
      ('es-en:1234', '0190f3a2-7c1e-7d4b-9a10-3c5e8f0b2d41', 2157393866, 0.8502406310290098),
      ('', '', 84696351, 0.1926539500709623),
      ('ж日本', 'ü', 1636232974, 0.06955887377262115),
      ('a', 'bc', 1620527011, 0.5144756978843361),
      ('ab', 'c', 4018473767, 0.8118265732191503),
    ];
    for (final (card, log, hash, draw) in cases) {
      expect(fuzzSeed(card, log), hash, reason: '$card / $log');
      expect(fuzzDraw(card, log), draw, reason: '$card / $log');
    }
  });

  test('the separator keeps "a"+"bc" and "ab"+"c" apart', () {
    expect(fuzzDraw('a', 'bc'), isNot(fuzzDraw('ab', 'c')));
  });

  test('draws stay in [0, 1)', () {
    for (var i = 0; i < 5000; i++) {
      expect(fuzzDraw('card', 'log-$i'), allOf(greaterThanOrEqualTo(0), lessThan(1)));
    }
  });

  test('the same log gives the same fuzzed due date', () {
    final s = Scheduler();
    final start = DateTime.utc(2026, 3, 1, 9);
    CardMemory run() {
      var card = CardMemory.newCard(start);
      var at = start;
      for (var i = 0; i < 8; i++) {
        card = s.review(card, Rating.good, at, fuzzDraw: fuzzDraw('es-en:42', 'log-$i'));
        at = card.due;
      }
      return card;
    }

    expect(run(), run());
    // Pinned from the VM run; the Chrome run must land on the same minute.
    expect(run().due, DateTime.utc(2039, 2, 6, 9, 10));
  });
}
