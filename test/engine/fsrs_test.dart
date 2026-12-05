import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/fsrs.dart';

import 'fixtures.dart';

/// V8 and Dart compute pow and exp to within the last binary digit, so
/// stability and difficulty are compared to 12 significant digits. Due dates,
/// states and counts must be exact.
Matcher near(Object? want) {
  final w = (want! as num).toDouble();
  return closeTo(w, w.abs() * 1e-12);
}

void main() {
  final f = fixture('fsrs.json');

  test('every review sequence schedules exactly as the web app', () {
    final sequences = (f['sequences']! as List).cast<Map<String, Object?>>();
    var checked = 0;
    for (final seq in sequences) {
      var card = newCard;
      var now = seq['start']! as int;
      final steps = (seq['steps']! as List).cast<List>();
      final cards = (seq['cards']! as List).cast<Map<String, Object?>>();
      for (var i = 0; i < steps.length; i++) {
        now += steps[i][1] as int;
        card = schedule(card, steps[i][0] as int, now);
        final want = cards[i];
        final why = 'sequence ${sequences.indexOf(seq)} step $i';
        expect(card.state, want['state'], reason: why);
        expect(card.s, near(want['s']), reason: why);
        expect(card.d, near(want['d']), reason: why);
        expect([card.reps, card.lapses, card.due, card.last], [want['reps'], want['lapses'], want['due'], want['last']], reason: why);
        expect(maturity(card), want['maturity'], reason: why);
        expect(isDue(card, now), want['dueNow'], reason: why);
        expect(isDue(card, now + 400 * day), want['dueLater'], reason: why);
        checked++;
      }
    }
    expect(checked, greaterThan(300));
  });

  test('intervals and recall match', () {
    for (final i in (f['intervals']! as List).cast<Map<String, Object?>>()) {
      expect(intervalFor((i['s']! as num).toDouble(), (i['r']! as num).toDouble()), i['days'], reason: '$i');
    }
    for (final r in (f['recall']! as List).cast<Map<String, Object?>>()) {
      expect(retrievability((r['e']! as num).toDouble(), (r['s']! as num).toDouble()), near(r['r']), reason: '$r');
    }
  });

  test('a card round-trips through a save', () {
    final card = schedule(schedule(newCard, 3, 1000), 1, 1000 + 3 * day);
    final back = Card.fromJson(card.toJson());
    expect(back.toJson(), card.toJson());
    expect(() => schedule(newCard, 5, 0), throwsRangeError);
    expect(maturity(null), 'new');
    expect(isDue(newCard, 1 << 50), isFalse);
  });

  test('a damaged card from a backup starts again instead of crashing', () {
    const t = 1000000;
    for (final broken in [
      Card.fromJson({'state': 'review', 's': 0, 'd': 5, 'last': t, 'due': t}),
      Card.fromJson({'state': 'review', 's': null, 'd': 5, 'last': t}),
      Card.fromJson({'state': 'review', 's': -2, 'd': 5, 'last': t}),
      const Card(state: 'review', s: double.nan, d: 5, last: t),
    ]) {
      for (final rating in [1, 2, 3, 4]) {
        final c = schedule(broken, rating, t + 2 * day);
        expect(c.s.isFinite && c.s > 0, isTrue, reason: '$rating');
        expect(c.due, greaterThan(t + 2 * day));
      }
    }
    expect(intervalFor(double.nan), 1);
    expect(intervalFor(double.infinity), 36500);
  });

  test('fields this version does not know are kept through a review', () {
    final c = Card.fromJson({'state': 'new', 's': 0, 'd': 0, 'reps': 0, 'lapses': 0, 'due': 0, 'last': 0, 'flag': 'x'});
    expect(schedule(c, 3, 5000).toJson()['flag'], 'x');
  });
}
