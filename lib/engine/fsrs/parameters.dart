// FSRS-6 constants, as in py-fsrs v6.3.4 (fsrs/scheduler.py, MIT, see
// LICENSE-py-fsrs.txt in this folder).

/// The decay FSRS-6 starts from (parameter 20).
const double defaultDecay = 0.1542;

/// The 21 FSRS-6 default parameters (spec 5.3).
const List<double> defaultParameters = [
  0.212, 1.2931, 2.3065, 8.2956, 6.4133, 0.8334, 3.0194, 0.001, 1.8722, 0.1666, 0.796, //
  1.4835, 0.0614, 0.2629, 1.6483, 0.6014, 1.8729, 0.5425, 0.0912, 0.0658, defaultDecay,
];

/// Stability never falls below this.
const double stabilityMin = 0.001;

/// The largest first-review stability a parameter may give.
const double initialStabilityMax = 100.0;

const List<double> lowerBoundsParameters = [
  stabilityMin, stabilityMin, stabilityMin, stabilityMin, 1.0, 0.001, 0.001, 0.001, 0.0, 0.0, 0.001, //
  0.001, 0.001, 0.001, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.1,
];

const List<double> upperBoundsParameters = [
  initialStabilityMax, initialStabilityMax, initialStabilityMax, initialStabilityMax, 10.0, 4.0, 4.0, 0.75, //
  4.5, 0.8, 3.5, 5.0, 0.25, 0.9, 4.0, 1.0, 6.0, 2.0, 2.0, 0.8, 0.8,
];

const double minDifficulty = 1.0;
const double maxDifficulty = 10.0;

/// The fuzz added to a Review interval grows by [factor] per day of the
/// interval between [start] and [end] days.
const List<({double start, double end, double factor})> fuzzRanges = [
  (start: 2.5, end: 7.0, factor: 0.15),
  (start: 7.0, end: 20.0, factor: 0.1),
  (start: 20.0, end: double.infinity, factor: 0.05),
];
