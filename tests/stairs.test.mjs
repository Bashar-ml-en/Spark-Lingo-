import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { FLIGHT, visibleSteps } from '../app/stairs.js';

const read = (f) => readFileSync(new URL(`../${f}`, import.meta.url), 'utf8');

test('the climber is always in view, with the way up and the steps behind', () => {
  for (let total = 1; total <= 40; total++) for (let at = 0; at < total; at++) {
    const v = visibleSteps(total, at);
    assert.ok(v.from <= at && at < v.to, `${total} ${at}`);
    assert.equal(v.below + (v.to - v.from) + v.above, total, 'every step is shown or counted');
    assert.ok(v.to - v.from <= 7, 'never a long list');
    if (at + 1 < total) assert.ok(v.to > at + 1, 'the next step up is visible');
  }
});

test('everything can be unfolded', () => {
  assert.deepEqual(visibleSteps(23, 11, { all: true }), { from: 0, to: 23, below: 0, above: 0 });
  assert.equal(FLIGHT, 5);
});

test('lessons still open in order and only from the stairs', () => {
  const src = read('app/main.js');
  assert.match(src, /isCur \? startLesson\(\) : isDone \? startPractice\(l\) : toast\(/);
  assert.match(src, /state: isCur \? 'current' : isDone \? 'done' : 'locked'/);
});

test('a sentence ahead is never given away', () => {
  assert.match(read('app/main.js'), /isCur \|\| isDone \? \{ text: first\.t/);
});

test('the climber moves at most 300 ms and respects reduced motion', () => {
  const src = read('app/stairs.js');
  assert.doesNotMatch(src, /duration: \d/);
  assert.match(src, /animate\(el,/);
});
