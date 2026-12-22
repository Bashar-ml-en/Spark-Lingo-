// Today's "Next in your course" (spec 8): the unit holding the next new
// sentence in teaching order, with how many of its sentences the learner has
// started ("X of Y", Y = the unit's size in the content).
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/session/session_builder.dart';

const units = [
  ['a1', 'a2', 'a3'],
  ['b1', 'b2'],
];
const order = ['a1', 'a2', 'a3', 'b1', 'b2'];

void main() {
  test('nothing started: the first unit, 0 of its size', () {
    final u = currentUnit(units: units, itemOrder: order, started: {})!;
    expect((u.index, u.started, u.size), (0, 0, 3));
  });

  test('mid-unit: counts only that unit', () {
    final u = currentUnit(
      units: units,
      itemOrder: order,
      started: {'a1', 'a2'},
    )!;
    expect((u.index, u.started, u.size), (0, 2, 3));
  });

  test('a finished unit hands over to the unit of the next new sentence', () {
    final u = currentUnit(
      units: units,
      itemOrder: order,
      started: {'a1', 'a2', 'a3', 'b1'},
    )!;
    expect((u.index, u.started, u.size), (1, 1, 2));
  });

  test('every sentence started: no next unit', () {
    expect(
      currentUnit(units: units, itemOrder: order, started: order.toSet()),
      isNull,
    );
  });

  test('a sentence outside every unit is skipped', () {
    final u = currentUnit(
      units: units,
      itemOrder: ['x', ...order],
      started: {},
    )!;
    expect(u.index, 0);
  });
}
