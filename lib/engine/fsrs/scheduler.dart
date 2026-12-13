import 'dart:math' as math;

import 'card_memory.dart';
import 'parameters.dart';
import 'rating.dart';

// FSRS-6, written from py-fsrs v6.3.4 (fsrs/scheduler.py, commit cb8b14e,
// MIT, see LICENSE-py-fsrs.txt in this folder). Two Python details are kept on
// purpose: round() rounds halves to even, and elapsed time counts whole days.
// `math.e ** x` stays pow(e, x), as in the reference. pow may differ in the
// last bit between the Dart VM and browsers; a due date could only differ if a
// raw interval fell within that bit of a half day, which the tests accept.

/// The FSRS scheduler (spec 5.3). Pure: it never reads a clock and never
/// draws a random number; the caller passes the review time and, when fuzz
/// is on, the seeded draw from [fuzzDraw].
class Scheduler {
  Scheduler({
    List<double> parameters = defaultParameters,
    this.desiredRetention = 0.9,
    List<Duration> learningSteps = const [Duration(minutes: 1), Duration(minutes: 10)],
    List<Duration> relearningSteps = const [Duration(minutes: 10)],
    this.maximumInterval = 36500,
    this.enableFuzzing = true,
  }) : parameters = List.unmodifiable(_validated(parameters)),
       learningSteps = List.unmodifiable(learningSteps),
       relearningSteps = List.unmodifiable(relearningSteps) {
    _decay = -this.parameters[20];
    _factor = math.pow(0.9, 1 / _decay) - 1;
  }

  final List<double> parameters;
  final double desiredRetention;
  final List<Duration> learningSteps;
  final List<Duration> relearningSteps;

  /// The longest Review interval, in days.
  final int maximumInterval;
  final bool enableFuzzing;

  late final double _decay;
  late final double _factor;

  List<double> get _w => parameters;

  static List<double> _validated(List<double> parameters) {
    if (parameters.length != lowerBoundsParameters.length) {
      throw ArgumentError('Expected ${lowerBoundsParameters.length} parameters, got ${parameters.length}.');
    }
    final errors = [
      for (var i = 0; i < parameters.length; i++)
        if (!(lowerBoundsParameters[i] <= parameters[i] && parameters[i] <= upperBoundsParameters[i]))
          'parameters[$i] = ${parameters[i]} is out of bounds: '
              '(${lowerBoundsParameters[i]}, ${upperBoundsParameters[i]})',
    ];
    if (errors.isNotEmpty) throw ArgumentError('One or more parameters are out of bounds:\n${errors.join('\n')}');
    return parameters;
  }

  /// The predicted chance of recalling [card] at [now] (UTC); 0 before the
  /// first review.
  double retrievability(CardMemory card, DateTime now) {
    final last = card.lastReview;
    final stability = card.stability;
    if (last == null || stability == null) return 0;
    final elapsed = math.max(0, _wholeDays(last, now));
    return math.pow(1 + _factor * elapsed / stability, _decay).toDouble();
  }

  /// Reviews [card] with [rating] at [at], which must be UTC. When fuzz is on
  /// and the card lands in the Review state, [fuzzDraw] (in [0, 1)) must be
  /// given; learning steps are never fuzzed.
  CardMemory review(CardMemory card, Rating rating, DateTime at, {double? fuzzDraw}) {
    if (!at.isUtc) throw ArgumentError.value(at, 'at', 'must be UTC');
    // Browsers hold DateTime to the millisecond; a microsecond part would make
    // a phone and the web replay the same log to different due dates.
    if (at.microsecond != 0) throw ArgumentError.value(at, 'at', 'must be whole milliseconds');
    final daysSinceLast = card.lastReview == null ? null : _wholeDays(card.lastReview!, at);
    final sameDay = daysSinceLast != null && daysSinceLast < 1;

    var state = card.state;
    var step = card.step;
    var stability = card.stability;
    var difficulty = card.difficulty;
    late Duration interval;

    Duration reviewInterval() {
      state = CardState.review;
      step = null;
      return Duration(days: _nextInterval(stability!));
    }

    // Learning and relearning share the step logic; only the steps differ.
    void stepThrough(List<Duration> steps) {
      if (steps.isEmpty || (step! >= steps.length && rating != Rating.again)) {
        interval = reviewInterval();
        return;
      }
      switch (rating) {
        case Rating.again:
          step = 0;
          interval = steps[0];
        case Rating.hard:
          if (step == 0 && steps.length == 1) {
            interval = _scaled(steps[0], 1.5);
          } else if (step == 0 && steps.length >= 2) {
            interval = _scaled(steps[0] + steps[1], 0.5);
          } else {
            interval = steps[step!];
          }
        case Rating.good:
          if (step! + 1 == steps.length) {
            interval = reviewInterval();
          } else {
            step = step! + 1;
            interval = steps[step!];
          }
        case Rating.easy:
          interval = reviewInterval();
      }
    }

    switch (card.state) {
      case CardState.learning:
        if (stability == null || difficulty == null) {
          stability = _initialStability(rating);
          difficulty = _clampDifficulty(_initialDifficulty(rating));
        } else if (sameDay) {
          stability = _shortTermStability(stability, rating);
          difficulty = _nextDifficulty(difficulty, rating);
        } else {
          stability = _nextStability(difficulty, stability, retrievability(card, at), rating);
          difficulty = _nextDifficulty(difficulty, rating);
        }
        stepThrough(learningSteps);

      case CardState.review:
        stability = sameDay
            ? _shortTermStability(stability!, rating)
            : _nextStability(difficulty!, stability!, retrievability(card, at), rating);
        difficulty = _nextDifficulty(difficulty!, rating);
        if (rating == Rating.again && relearningSteps.isNotEmpty) {
          state = CardState.relearning;
          step = 0;
          interval = relearningSteps[0];
        } else {
          interval = Duration(days: _nextInterval(stability));
        }

      case CardState.relearning:
        if (sameDay) {
          stability = _shortTermStability(stability!, rating);
        } else {
          stability = _nextStability(difficulty!, stability!, retrievability(card, at), rating);
        }
        difficulty = _nextDifficulty(difficulty!, rating);
        stepThrough(relearningSteps);
    }

    if (enableFuzzing && state == CardState.review) {
      if (fuzzDraw == null) throw ArgumentError.notNull('fuzzDraw');
      interval = Duration(days: fuzzedIntervalDays(_wholeDaysOf(interval), fuzzDraw));
    }

    return CardMemory(
      state: state,
      step: step,
      stability: stability,
      difficulty: difficulty,
      due: at.add(interval),
      lastReview: at,
    );
  }

  /// The fuzzed Review interval for [days], given a [draw] in [0, 1).
  /// Intervals under 2.5 days are left as they are.
  int fuzzedIntervalDays(int days, double draw) {
    if (days < 2.5) return days;
    var delta = 1.0;
    for (final range in fuzzRanges) {
      delta += range.factor * math.max(math.min(days.toDouble(), range.end) - range.start, 0.0);
    }
    var minIvl = _roundHalfEven(days - delta);
    var maxIvl = _roundHalfEven(days + delta);
    minIvl = math.max(2, minIvl);
    maxIvl = math.min(maxIvl, maximumInterval);
    minIvl = math.min(minIvl, maxIvl);
    final fuzzed = (draw * (maxIvl - minIvl + 1)) + minIvl;
    return math.min(fuzzed.floor(), maximumInterval);
  }

  double _clampDifficulty(double d) => math.min(math.max(d, minDifficulty), maxDifficulty);

  double _clampStability(double s) => math.max(s, stabilityMin);

  double _initialStability(Rating rating) => _clampStability(_w[rating.value - 1]);

  double _initialDifficulty(Rating rating) => _w[4] - math.pow(math.e, _w[5] * (rating.value - 1)) + 1;

  int _nextInterval(double stability) {
    final raw = (stability / _factor) * (math.pow(desiredRetention, 1 / _decay) - 1);
    return math.min(math.max(_roundHalfEven(raw), 1), maximumInterval);
  }

  double _shortTermStability(double stability, Rating rating) {
    var increase = math.pow(math.e, _w[17] * (rating.value - 3 + _w[18])) * math.pow(stability, -_w[19]);
    if (rating != Rating.again) increase = math.max(increase, 1.0);
    return _clampStability(stability * increase);
  }

  double _nextDifficulty(double difficulty, Rating rating) {
    final arg1 = _initialDifficulty(Rating.easy);
    final deltaDifficulty = -(_w[6] * (rating.value - 3));
    final arg2 = difficulty + (10.0 - difficulty) * deltaDifficulty / 9.0;
    return _clampDifficulty(_w[7] * arg1 + (1 - _w[7]) * arg2);
  }

  double _nextStability(double difficulty, double stability, double retrievability, Rating rating) {
    final next = rating == Rating.again
        ? _nextForgetStability(difficulty, stability, retrievability)
        : _nextRecallStability(difficulty, stability, retrievability, rating);
    return _clampStability(next);
  }

  double _nextForgetStability(double difficulty, double stability, double retrievability) {
    final longTerm =
        _w[11] *
        math.pow(difficulty, -_w[12]) *
        (math.pow(stability + 1, _w[13]) - 1) *
        math.pow(math.e, (1 - retrievability) * _w[14]);
    final shortTerm = stability / math.pow(math.e, _w[17] * _w[18]);
    return math.min(longTerm, shortTerm);
  }

  double _nextRecallStability(double difficulty, double stability, double retrievability, Rating rating) {
    final hardPenalty = rating == Rating.hard ? _w[15] : 1.0;
    final easyBonus = rating == Rating.easy ? _w[16] : 1.0;
    return stability *
        (1 +
            math.pow(math.e, _w[8]) *
                (11 - difficulty) *
                math.pow(stability, -_w[9]) *
                (math.pow(math.e, (1 - retrievability) * _w[10]) - 1) *
                hardPenalty *
                easyBonus);
  }
}

/// Whole days from [from] to [to], rounded down (Python's timedelta.days).
int _wholeDays(DateTime from, DateTime to) => _wholeDaysOf(to.difference(from));

int _wholeDaysOf(Duration d) => (d.inMicroseconds / Duration.microsecondsPerDay).floor();

/// [d] times [factor], to the millisecond (web DateTime holds milliseconds).
Duration _scaled(Duration d, double factor) => Duration(milliseconds: (d.inMilliseconds * factor).round());

/// Python's round(): halves go to the even neighbour.
int _roundHalfEven(double x) {
  final floor = x.floor();
  final rest = x - floor;
  if (rest > 0.5) return floor + 1;
  if (rest < 0.5) return floor;
  return floor.isEven ? floor : floor + 1;
}
