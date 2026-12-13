/// Where a card is in FSRS: in its first learning steps, in long-term
/// review, or relearning after a lapse.
enum CardState {
  learning(1),
  review(2),
  relearning(3);

  const CardState(this.value);

  /// The state as py-fsrs numbers it.
  final int value;
}

/// What FSRS knows about one card. Immutable; [Scheduler.review] returns a
/// new one. Never stored: it is rebuilt by replaying the review log (spec 7).
class CardMemory {
  const CardMemory({
    required this.state,
    required this.step,
    required this.stability,
    required this.difficulty,
    required this.due,
    required this.lastReview,
  });

  /// A card before its first review, due at [due] (UTC).
  CardMemory.newCard(this.due)
    : state = CardState.learning,
      step = 0,
      stability = null,
      difficulty = null,
      lastReview = null;

  final CardState state;

  /// The learning or relearning step; null in the Review state.
  final int? step;

  /// Days until the chance of recall falls to 0.9; null before the first review.
  final double? stability;

  /// 1 (easiest) to 10; null before the first review.
  final double? difficulty;

  /// When the card is next due (UTC).
  final DateTime due;

  /// The last review (UTC); null before the first.
  final DateTime? lastReview;

  @override
  bool operator ==(Object other) =>
      other is CardMemory &&
      other.state == state &&
      other.step == step &&
      other.stability == stability &&
      other.difficulty == difficulty &&
      other.due == due &&
      other.lastReview == lastReview;

  @override
  int get hashCode => Object.hash(state, step, stability, difficulty, due, lastReview);

  @override
  String toString() =>
      'CardMemory($state, step: $step, S: $stability, D: $difficulty, due: ${due.toIso8601String()}, '
      'last: ${lastReview?.toIso8601String()})';
}
