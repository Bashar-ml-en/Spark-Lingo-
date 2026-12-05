// Scoring rules of the exercise screens, ported 1:1 from app/rules.js (which
// the web app's screens call). Pure logic: the screens themselves are Step 3.

import 'random.dart';
import 'session.dart' show CardRef;
import 'text.dart';

/// How a round of several sentences counts: all right, at least half, or less.
String roundResult(int ok, int n) => ok == n ? 'correct' : (ok * 2 >= n ? 'almost' : 'wrong');

/// A typed answer's grade (from [gradeTyped]) as a session result.
String typedResult(String g) => g == 'exact' ? 'correct' : (g == 'wrong' ? 'wrong' : 'almost');

/// Character tiles put in order: right when they spell the sentence.
bool spellCorrect(String mine, List<String> answer, String code) => normalize(mine, code) == normalize(answer.join(), code);

/// Order by ear: how many were put in the place they were heard.
int orderScore<T>(List<T> picked, List<T> heard) {
  var n = 0;
  for (var i = 0; i < picked.length; i++) {
    if (i < heard.length && picked[i] == heard[i]) n++;
  }
  return n;
}

/// True or false: another sentence whose meaning and text both differ, or null.
CardRef? otherSentence(Iterable<CardRef> pool, CardRef card, String native, String code, double Function() rand) {
  final list = shuffle(
    pool.where((c) => normalize(c.g, native) != normalize(card.g, native) && normalize(c.t, code) != normalize(card.t, code)),
    rand,
  );
  return list.isEmpty ? null : list.first;
}

/// Finish it: accept only the rest, or the whole sentence.
String finishItGrade(String value, String rest, String whole, String code) {
  final g = gradeTyped(value, rest, code);
  return g != 'wrong' ? g : gradeTyped(value, whole, code);
}

/// Fix it: leaving the wrong sentence unchanged can never pass as a typo.
String fixItGrade(String value, String shown, String whole, String code) =>
    normalize(value, code) == normalize(shown, code) ? 'wrong' : gradeTyped(value, whole, code);
