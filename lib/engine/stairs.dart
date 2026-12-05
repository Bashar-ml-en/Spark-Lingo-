// The stairs' page-free rule, ported from app/stairs.js: which steps to show
// around the climber. The drawing itself is a Step 3 screen.

import 'dart:math' as math;

/// Steps per flight; each flight climbs the other way.
const flight = 5;

/// Steps kept in view below and above the climber.
const _behind = 3;
const _ahead = 2;

/// A climb this short is shown whole.
const _few = 5;

/// The steps to show around the climber ([from] to [to], end excluded);
/// [below] and [above] are folded into a count.
({int from, int to, int below, int above}) visibleSteps(int total, int at, {bool all = false}) {
  if (all || total <= _few) return (from: 0, to: total, below: 0, above: 0);
  final from = math.max(0, at - _behind);
  final to = math.min(total, math.max(at + _ahead + 1, _few - 1));
  return (from: from, to: to, below: from, above: total - to);
}
