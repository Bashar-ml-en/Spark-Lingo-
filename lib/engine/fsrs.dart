// FSRS-4.5 memory model (Free Spaced Repetition Scheduler), ported 1:1 from
// app/fsrs.js. Reference: https://github.com/open-spaced-repetition/fsrs4anki/wiki/The-Algorithm
// Pure functions. Times are epoch milliseconds, as in the web app's saves.

import 'dart:math' as math;

abstract final class Rating {
  static const again = 1;
  static const hard = 2;
  static const good = 3;
  static const easy = 4;
}

const defaultW = <double>[
  0.4872, 1.4003, 3.7145, 13.8206, 5.1618, 1.2298, 0.8975, 0.031, 1.6474, //
  0.1367, 1.0461, 2.1072, 0.0793, 0.3246, 1.587, 0.2272, 2.8755,
];

const _decay = -0.5;
const _factor = 19 / 81; // makes R(S, S) = 0.9
const day = 86400000;
const _minute = 60000;
const _maxIntervalDays = 36500;

// Bounded stability multipliers for a second review on the same day.
const _sameDayGrowth = {1: 0.5, 2: 1.0, 3: 1.1, 4: 1.3};

double _clamp(double x, double lo, double hi) => math.min(hi, math.max(lo, x));

/// Probability of recall after [elapsedDays] for a memory of stability [s] days.
double retrievability(double elapsedDays, double s) =>
    math.pow(1 + (_factor * math.max(0, elapsedDays)) / s, _decay).toDouble();

/// JS Math.round: halves go up, also for negative numbers.
int _jsRound(double x) => (x + 0.5).floor();

/// Interval (days) at which recall probability drops to [desiredRetention]
/// (FSRS's target, not a number shown to the learner).
int intervalFor(double s, [double desiredRetention = 0.9]) {
  final days = (s / _factor) * (math.pow(desiredRetention, 1 / _decay) - 1);
  // Only a damaged card gets here without a finite number; it comes back
  // tomorrow (the web app would set its due date to NaN and lose it).
  if (days.isNaN) return 1;
  if (days.isInfinite) return days > 0 ? _maxIntervalDays : 1;
  return _jsRound(days).clamp(1, _maxIntervalDays);
}

double _initStability(int g, List<double> w) => math.max(0.1, w[g - 1]);
double _initDifficulty(int g, List<double> w) => _clamp(w[4] - (g - 3) * w[5], 1, 10);

double _nextDifficulty(double d, int g, List<double> w) {
  final next = d - w[6] * (g - 3);
  return _clamp(w[7] * _initDifficulty(Rating.easy, w) + (1 - w[7]) * next, 1, 10);
}

double _recallStability(double d, double s, double r, int g, List<double> w) {
  final hard = g == Rating.hard ? w[15] : 1.0;
  final easy = g == Rating.easy ? w[16] : 1.0;
  return s * (1 + math.exp(w[8]) * (11 - d) * math.pow(s, -w[9]) * (math.exp(w[10] * (1 - r)) - 1) * hard * easy);
}

double _forgetStability(double d, double s, double r, List<double> w) {
  final next = w[11] * math.pow(d, -w[12]) * (math.pow(s + 1, w[13]) - 1) * math.exp(w[14] * (1 - r));
  return math.min(next, s);
}

/// One sentence, word or letter in the learner's memory. Stored in saves as
/// `{state, s, d, reps, lapses, due, last}`, exactly as the web app writes it.
class Card {
  const Card({this.state = 'new', this.s = 0, this.d = 0, this.reps = 0, this.lapses = 0, this.due = 0, this.last = 0, this.extra = const {}});

  /// new, learning, review or relearning.
  final String state;
  final double s;
  final double d;
  final int reps;
  final int lapses;
  final int due;
  final int last;

  /// Fields this version does not use, written back unchanged (the web app's
  /// schedule copies the whole card too).
  final Map<String, Object?> extra;

  static const _fields = {'state', 's', 'd', 'reps', 'lapses', 'due', 'last'};

  /// Reads a card from a save.
  factory Card.fromJson(Map<String, Object?> j) => Card(
        state: j['state'] is String ? j['state']! as String : 'new',
        s: _num(j['s']).toDouble(),
        d: _num(j['d']).toDouble(),
        reps: _num(j['reps']).toInt(),
        lapses: _num(j['lapses']).toInt(),
        due: _num(j['due']).toInt(),
        last: _num(j['last']).toInt(),
        extra: {for (final e in j.entries) if (!_fields.contains(e.key)) e.key: e.value},
      );

  static num _num(Object? v) => v is num ? v : 0;

  Map<String, Object?> toJson() => {...extra, 'state': state, 's': s, 'd': d, 'reps': reps, 'lapses': lapses, 'due': due, 'last': last};

  Card copyWith({String? state, double? s, double? d, int? reps, int? lapses, int? due, int? last}) => Card(
        state: state ?? this.state,
        s: s ?? this.s,
        d: d ?? this.d,
        reps: reps ?? this.reps,
        lapses: lapses ?? this.lapses,
        due: due ?? this.due,
        last: last ?? this.last,
        extra: extra,
      );
}

/// A card the learner has never seen.
const newCard = Card();

/// Schedules a review and returns the new card; [card] is not changed.
/// Reviews on the same day as the last one only nudge stability (short-term
/// memory), so cramming a card three times in one sitting cannot earn a
/// 2-week interval.
Card schedule(Card card, int rating, int now, {List<double> w = defaultW, double desiredRetention = 0.9}) {
  if (rating < 1 || rating > 4) throw RangeError('rating must be 1-4, got $rating');
  double s;
  double d;
  // A card whose memory numbers are missing or broken (a damaged backup)
  // starts again as if seen for the first time, instead of failing.
  final damaged = !card.s.isFinite || card.s <= 0 || !card.d.isFinite;
  if (card.state == 'new' || card.last == 0 || damaged) {
    s = _initStability(rating, w);
    d = _initDifficulty(rating, w);
  } else {
    final elapsed = (now - card.last) / day;
    final r = retrievability(elapsed, card.s);
    d = _nextDifficulty(card.d, rating, w);
    if (elapsed < 1) {
      // Same-day review: short-term stability update (FSRS-5 style), never a big jump.
      s = math.max(0.1, card.s * _sameDayGrowth[rating]!);
    } else if (rating == Rating.again) {
      s = math.max(0.1, _forgetStability(d, card.s, r, w));
    } else {
      s = _recallStability(d, card.s, r, rating, w);
    }
  }
  final again = rating == Rating.again;
  return Card(
    state: again ? (card.state == 'new' || card.state == 'learning' ? 'learning' : 'relearning') : 'review',
    s: s,
    d: d,
    reps: card.reps + 1,
    lapses: card.lapses + (again && card.state == 'review' ? 1 : 0),
    due: again ? now + 10 * _minute : now + intervalFor(s, desiredRetention) * day,
    last: now,
    extra: card.extra,
  );
}

/// Bucket for stats: new, learning, young (stable under 21 days) or mature.
String maturity(Card? card) {
  if (card == null || card.state == 'new') return 'new';
  if (card.state != 'review') return 'learning';
  return card.s >= 21 ? 'mature' : 'young';
}

bool isDue(Card? card, int now) => card != null && card.state != 'new' && card.due <= now;
