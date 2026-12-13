// The published py-fsrs v6.3.4 tests (tests/test_basic.py, commit cb8b14e),
// ported to the Dart scheduler. Spec 5.3: every one must pass before any
// screen uses the engine. Not portable: test_fuzz (it pins Python's own
// random.seed draws; tests/engine/fsrs/fuzz_test.dart covers the seeded fuzz),
// the serialisation, repr, equality, card-id and optimizer tests (py-fsrs API
// details with no counterpart here), and test_datetime's naive-datetime case
// (Dart DateTime has no naive form; non-UTC is rejected instead). In
// test_repeated_correct_reviews the reviews are 1 ms apart instead of 1 µs,
// because review times must be whole milliseconds (web DateTime precision).
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/fsrs/fsrs.dart';

const ratings1 = [
  Rating.good, Rating.good, Rating.good, Rating.good, Rating.good, Rating.good, //
  Rating.again, Rating.again, Rating.good, Rating.good, Rating.good, Rating.good, Rating.good,
];

final start = DateTime.utc(2022, 11, 29, 12, 30);
const minute = Duration(minutes: 1);

/// Whole days between two moments, as Python's timedelta.days.
int days(DateTime from, DateTime to) => (to.difference(from).inMilliseconds / Duration.millisecondsPerDay).floor();

/// Reviews [card] and returns the new state; fuzz draws come from [draw].
CardMemory review(Scheduler s, CardMemory card, Rating rating, DateTime at, {double draw = 0.5}) =>
    s.review(card, rating, at, fuzzDraw: draw);

void main() {
  test('test_review_card: the published interval history', () {
    final s = Scheduler(enableFuzzing: false);
    var card = CardMemory.newCard(start);
    var at = start;
    final history = <int>[];
    for (final rating in ratings1) {
      card = review(s, card, rating, at);
      history.add(days(card.lastReview!, card.due));
      at = card.due;
    }
    expect(history, [0, 2, 11, 46, 163, 498, 0, 0, 2, 4, 7, 12, 21]);
  });

  test('test_repeated_correct_reviews: ten Easy reviews bring difficulty to 1.0', () {
    final s = Scheduler(enableFuzzing: false);
    var card = CardMemory.newCard(start);
    for (var i = 0; i < 10; i++) {
      card = review(s, card, Rating.easy, start.add(Duration(milliseconds: i)));
    }
    expect(card.difficulty, 1.0);
  });

  test('test_memo_state: S ≈ 53.62691, D ≈ 6.3574867', () {
    final s = Scheduler();
    const ratings = [Rating.again, Rating.good, Rating.good, Rating.good, Rating.good, Rating.good];
    const gaps = [0, 0, 1, 3, 8, 21];
    var card = CardMemory.newCard(start);
    var at = start;
    for (var i = 0; i < ratings.length; i++) {
      at = at.add(Duration(days: gaps[i]));
      card = review(s, card, ratings[i], at);
    }
    expect(card.stability, closeTo(53.62691, 1e-4));
    expect(card.difficulty, closeTo(6.3574867, 1e-4));
  });

  test('test_datetime: times must be UTC, and due follows the review', () {
    final s = Scheduler();
    final card = CardMemory.newCard(start);
    expect(() => review(s, card, Rating.good, DateTime(2022, 11, 29, 12, 30)), throwsArgumentError);
    expect(() => review(s, card, Rating.good, start.add(const Duration(microseconds: 1))), throwsArgumentError);
    final next = review(s, card, Rating.good, start);
    expect(next.due.isUtc, isTrue);
    expect(next.lastReview!.isUtc, isTrue);
    expect(next.due.isBefore(next.lastReview!), isFalse);
  });

  test('test_custom_scheduler_args: other parameters are kept as given', () {
    const parameters2 = [
      0.1456, 0.4186, 1.1104, 4.1315, 5.2417, 1.3098, 0.8975, 0.0010, 1.5674, 0.0567, 0.9661, //
      2.0275, 0.1592, 0.2446, 1.5071, 0.2272, 2.8755, 1.234, 0.56789, 0.1437, 0.2,
    ];
    final s2 = Scheduler(parameters: parameters2, desiredRetention: 0.85, maximumInterval: 3650);
    expect(s2.parameters, parameters2);
    expect(s2.desiredRetention, 0.85);
    expect(s2.maximumInterval, 3650);
  });

  test('the defaults are the spec\'s: 21 FSRS-6 parameters, retention 0.90, steps 1 and 10 minutes', () {
    final s = Scheduler();
    expect(s.parameters, defaultParameters);
    expect(s.parameters, hasLength(21));
    expect(s.desiredRetention, 0.9);
    expect(s.learningSteps, [minute, const Duration(minutes: 10)]);
    expect(s.relearningSteps, [const Duration(minutes: 10)]);
    expect(s.maximumInterval, 36500);
    expect(s.enableFuzzing, isTrue);
  });

  test('test_retrievability: 0 for a new card, between 0 and 1 after', () {
    final s = Scheduler();
    var card = CardMemory.newCard(start);
    expect(card.state, CardState.learning);
    expect(s.retrievability(card, start), 0);
    card = review(s, card, Rating.good, start);
    expect(card.state, CardState.learning);
    expect(s.retrievability(card, start), inInclusiveRange(0, 1));
    card = review(s, card, Rating.good, start);
    expect(card.state, CardState.review);
    expect(s.retrievability(card, start), inInclusiveRange(0, 1));
    card = review(s, card, Rating.again, start);
    expect(card.state, CardState.relearning);
    expect(s.retrievability(card, start), inInclusiveRange(0, 1));
  });

  test('test_good_learning_steps', () {
    final s = Scheduler();
    var card = CardMemory.newCard(start);
    expect((card.state, card.step), (CardState.learning, 0));
    card = review(s, card, Rating.good, card.due);
    expect((card.state, card.step), (CardState.learning, 1));
    expect(card.due.difference(start), const Duration(minutes: 10));
    card = review(s, card, Rating.good, card.due);
    expect((card.state, card.step), (CardState.review, null));
    expect(card.due.difference(start).inHours, greaterThanOrEqualTo(24));
  });

  test('test_again_learning_steps: due in 1 minute', () {
    final s = Scheduler();
    final card = review(s, CardMemory.newCard(start), Rating.again, start);
    expect((card.state, card.step), (CardState.learning, 0));
    expect(card.due.difference(start), minute);
  });

  test('test_hard_learning_steps: due in 5.5 minutes', () {
    final s = Scheduler();
    final card = review(s, CardMemory.newCard(start), Rating.hard, start);
    expect((card.state, card.step), (CardState.learning, 0));
    expect(card.due.difference(start), const Duration(seconds: 330));
  });

  test('test_easy_learning_steps: due in at least a day', () {
    final s = Scheduler();
    final card = review(s, CardMemory.newCard(start), Rating.easy, start);
    expect((card.state, card.step), (CardState.review, null));
    expect(card.due.difference(start).inDays, greaterThanOrEqualTo(1));
  });

  test('test_review_state', () {
    final s = Scheduler(enableFuzzing: false);
    var card = CardMemory.newCard(start);
    card = review(s, card, Rating.good, card.due);
    card = review(s, card, Rating.good, card.due);
    expect((card.state, card.step), (CardState.review, null));
    var prevDue = card.due;
    card = review(s, card, Rating.good, card.due);
    expect(card.state, CardState.review);
    expect(card.due.difference(prevDue).inHours, greaterThanOrEqualTo(24));
    prevDue = card.due;
    card = review(s, card, Rating.again, card.due);
    expect(card.state, CardState.relearning);
    expect(card.due.difference(prevDue), const Duration(minutes: 10));
  });

  test('test_relearning', () {
    final s = Scheduler(enableFuzzing: false);
    var card = CardMemory.newCard(start);
    card = review(s, card, Rating.good, card.due);
    card = review(s, card, Rating.good, card.due);
    card = review(s, card, Rating.good, card.due);
    var prevDue = card.due;
    card = review(s, card, Rating.again, card.due);
    expect((card.state, card.step), (CardState.relearning, 0));
    expect(card.due.difference(prevDue), const Duration(minutes: 10));
    prevDue = card.due;
    card = review(s, card, Rating.again, card.due);
    expect((card.state, card.step), (CardState.relearning, 0));
    expect(card.due.difference(prevDue), const Duration(minutes: 10));
    prevDue = card.due;
    card = review(s, card, Rating.good, card.due);
    expect((card.state, card.step), (CardState.review, null));
    expect(card.due.difference(prevDue).inHours, greaterThanOrEqualTo(24));
  });

  test('test_fuzzed_interval_edges: a 10-day interval spreads over 8 to 12 days', () {
    final s = Scheduler();
    for (final (draw, expected) in [(0.0, 8), (0.1999, 8), (0.2, 9), (0.7999, 11), (0.8, 12), (0.9999999, 12)]) {
      expect(s.fuzzedIntervalDays(10, draw), expected, reason: 'draw $draw');
    }
  });

  test('test_fuzzed_interval_stays_in_fuzz_range, with 2,000 seeded draws each', () {
    final s = Scheduler();
    for (final (interval, lo, hi) in [(3, 2, 4), (10, 8, 12), (30, 27, 33), (100, 93, 107)]) {
      final seen = {
        for (var i = 0; i < 2000; i++) s.fuzzedIntervalDays(interval, fuzzDraw('card-$interval', 'log-$i')),
      };
      expect(seen, {for (var d = lo; d <= hi; d++) d}, reason: '$interval days');
    }
  });

  test('intervals under 2.5 days are never fuzzed', () {
    final s = Scheduler();
    for (final draw in [0.0, 0.5, 0.99]) {
      expect(s.fuzzedIntervalDays(1, draw), 1);
      expect(s.fuzzedIntervalDays(2, draw), 2);
    }
  });

  test('test_no_learning_steps', () {
    final s = Scheduler(learningSteps: const []);
    expect(s.learningSteps, isEmpty);
    final card = review(s, CardMemory.newCard(start), Rating.again, start);
    expect(card.state, CardState.review);
    expect(days(card.lastReview!, card.due), greaterThanOrEqualTo(1));
  });

  test('test_no_relearning_steps', () {
    final s = Scheduler(relearningSteps: const []);
    expect(s.relearningSteps, isEmpty);
    var card = review(s, CardMemory.newCard(start), Rating.good, start);
    expect(card.state, CardState.learning);
    card = review(s, card, Rating.good, card.due);
    expect(card.state, CardState.review);
    card = review(s, card, Rating.again, card.due);
    expect(card.state, CardState.review);
    expect(days(card.lastReview!, card.due), greaterThanOrEqualTo(1));
  });

  test('test_one_card_multiple_schedulers', () {
    final twoLearning = Scheduler(learningSteps: const [minute, Duration(minutes: 10)]);
    final oneLearning = Scheduler(learningSteps: const [minute]);
    final noLearning = Scheduler(learningSteps: const []);
    final twoRelearning = Scheduler(relearningSteps: const [minute, Duration(minutes: 10)]);
    final oneRelearning = Scheduler(relearningSteps: const [minute]);
    final noRelearning = Scheduler(relearningSteps: const []);
    var card = CardMemory.newCard(start);
    card = review(twoLearning, card, Rating.good, start);
    expect((card.state, card.step), (CardState.learning, 1));
    card = review(oneLearning, card, Rating.again, start);
    expect((card.state, card.step), (CardState.learning, 0));
    card = review(noLearning, card, Rating.hard, start);
    expect((card.state, card.step), (CardState.review, null));
    card = review(twoRelearning, card, Rating.again, start);
    expect((card.state, card.step), (CardState.relearning, 0));
    card = review(twoRelearning, card, Rating.good, start);
    expect((card.state, card.step), (CardState.relearning, 1));
    card = review(oneRelearning, card, Rating.again, start);
    expect((card.state, card.step), (CardState.relearning, 0));
    card = review(noRelearning, card, Rating.hard, start);
    expect((card.state, card.step), (CardState.review, null));
  });

  test('test_maximum_interval', () {
    final s = Scheduler(maximumInterval: 100);
    var card = CardMemory.newCard(start);
    for (final rating in [Rating.easy, Rating.good, Rating.easy, Rating.good]) {
      card = review(s, card, rating, card.due, draw: 0.9999);
      expect(days(card.lastReview!, card.due), lessThanOrEqualTo(100));
    }
  });

  test('the maximum interval of 36,500 days holds at the default', () {
    final s = Scheduler(enableFuzzing: false);
    var card = CardMemory.newCard(start);
    for (var i = 0; i < 40; i++) {
      card = review(s, card, Rating.easy, card.due);
      expect(days(card.lastReview!, card.due), lessThanOrEqualTo(36500));
    }
    expect(days(card.lastReview!, card.due), 36500);
  });

  test('test_stability_lower_bound: 1,000 Again reviews keep S >= 0.001', () {
    final s = Scheduler();
    var card = CardMemory.newCard(start);
    for (var i = 0; i < 1000; i++) {
      card = review(s, card, Rating.again, card.due.add(const Duration(days: 1)));
      expect(card.stability, greaterThanOrEqualTo(stabilityMin));
    }
  });

  test('test_same_day_hard_review_does_not_decrease_stability', () {
    final s = Scheduler(learningSteps: const []);
    final at = DateTime.utc(2026);
    var card = review(s, CardMemory.newCard(at), Rating.good, at);
    final previous = card.stability;
    card = review(s, card, Rating.hard, at.add(minute));
    expect(card.stability, previous);
  });

  test('test_scheduler_parameter_validation', () {
    expect(Scheduler(parameters: defaultParameters), isA<Scheduler>());
    List<double> withValue(int i, double v) => [...defaultParameters]..[i] = v;
    expect(() => Scheduler(parameters: withValue(6, 100)), throwsArgumentError);
    expect(() => Scheduler(parameters: withValue(10, -42)), throwsArgumentError);
    expect(() => Scheduler(parameters: withValue(0, 0)..[3] = 101), throwsArgumentError);
    expect(() => Scheduler(parameters: const []), throwsArgumentError);
    expect(() => Scheduler(parameters: defaultParameters.sublist(0, 20)), throwsArgumentError);
    expect(() => Scheduler(parameters: [...defaultParameters, 1, 2, 3]), throwsArgumentError);
  });

  test('test_learning_card_rate_hard_one_learning_step: 1.5 × the step', () {
    final s = Scheduler(learningSteps: const [Duration(minutes: 10)]);
    final card = review(s, CardMemory.newCard(start), Rating.hard, start);
    expect(card.state, CardState.learning);
    expect(card.due.difference(start), const Duration(minutes: 15));
  });

  test('test_learning_card_rate_hard_second_learning_step: repeats the step', () {
    final s = Scheduler(learningSteps: const [minute, Duration(minutes: 10)]);
    var card = review(s, CardMemory.newCard(start), Rating.good, start);
    expect((card.state, card.step), (CardState.learning, 1));
    final firstDue = card.due;
    card = review(s, card, Rating.hard, firstDue);
    expect((card.state, card.step), (CardState.learning, 1));
    expect(card.due.difference(firstDue), const Duration(minutes: 10));
  });

  test('test_long_term_stability_learning_state', () {
    final s = Scheduler();
    var card = review(s, CardMemory.newCard(start), Rating.easy, start);
    expect(card.state, CardState.review);
    card = review(s, card, Rating.again, card.due);
    expect(card.state, CardState.relearning);
    card = review(s, card, Rating.good, card.due.add(const Duration(days: 1)));
    expect(card.state, CardState.review);
  });

  test('test_relearning_card_rate_hard_one_relearning_step: 1.5 × the step', () {
    final s = Scheduler(relearningSteps: const [Duration(minutes: 10)]);
    var card = review(s, CardMemory.newCard(start), Rating.easy, start);
    card = review(s, card, Rating.again, card.due);
    expect((card.state, card.step), (CardState.relearning, 0));
    final prevDue = card.due;
    card = review(s, card, Rating.hard, prevDue);
    expect((card.state, card.step), (CardState.relearning, 0));
    expect(card.due.difference(prevDue), const Duration(minutes: 15));
  });

  test('test_relearning_card_rate_hard_two_relearning_steps', () {
    final s = Scheduler(relearningSteps: const [minute, Duration(minutes: 10)]);
    var card = review(s, CardMemory.newCard(start), Rating.easy, start);
    card = review(s, card, Rating.again, card.due);
    expect((card.state, card.step), (CardState.relearning, 0));
    var prevDue = card.due;
    card = review(s, card, Rating.hard, prevDue);
    expect((card.state, card.step), (CardState.relearning, 0));
    expect(card.due.difference(prevDue), const Duration(seconds: 330));
    card = review(s, card, Rating.good, card.due);
    expect((card.state, card.step), (CardState.relearning, 1));
    prevDue = card.due;
    card = review(s, card, Rating.hard, prevDue);
    expect((card.state, card.step), (CardState.relearning, 1));
    expect(card.due.difference(prevDue), const Duration(minutes: 10));
    card = review(s, card, Rating.easy, prevDue);
    expect((card.state, card.step), (CardState.review, null));
  });

  test('a review that ends in the Review state with fuzz on needs a draw', () {
    final s = Scheduler();
    var card = review(s, CardMemory.newCard(start), Rating.good, start);
    expect(() => s.review(card, Rating.good, card.due), throwsArgumentError);
    // Learning steps have no fuzz, so they need no draw.
    card = s.review(CardMemory.newCard(start), Rating.good, start);
    expect(card.step, 1);
  });

  test('a review just before the last one counts as the same day, as in py-fsrs', () {
    final s = Scheduler(enableFuzzing: false);
    final card = review(s, CardMemory.newCard(start), Rating.good, start);
    final earlier = review(s, card, Rating.good, start.subtract(const Duration(milliseconds: 1)));
    expect(earlier.stability, card.stability); // short-term Good keeps S at least
    expect(s.retrievability(card, start.subtract(const Duration(days: 2))), 1.0);
  });
}
