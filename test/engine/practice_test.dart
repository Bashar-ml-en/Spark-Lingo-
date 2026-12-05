import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/practice.dart';
import 'package:spark_lingo/engine/session.dart';

import 'fixtures.dart';
import 'lessons_test.dart' show codeOf, cutterOf, expectJson, indexOf, m;

void main() {
  final f = fixture('practice.json');

  test('every practice session is planned, run and saved as on the web', () {
    var built = 0, run = 0;
    final progressAt = <String, Map<String, Object?>>{};
    for (final rec in (f['practices']! as List).cast<Map<String, Object?>>()) {
      if (rec['progressOnly'] == true) continue;
      final course = rec['course']! as String;
      final code = codeOf(course);
      final caps = m(rec['caps']);
      final why = '$course state ${rec['state']} ${rec['skill']}/${rec['activity']} ${rec['length']} $caps';
      final progress = progressAt['$course ${rec['state']}'] ??= _progress(f, course, rec['state']! as int);
      final s = buildPractice(
        code: code,
        index: indexOf(course),
        progress: progress,
        skill: rec['skill']! as String,
        words: cutterOf(code),
        activity: rec['activity']! as String,
        length: rec['length']! as String,
        caps: Caps(tts: caps['tts'] == true, typing: caps['typing'] == true, recorder: caps['recorder'] as bool?),
        seed: rec['seed']! as int,
      );
      expectJson(s?.toJson(), rec['session'], why);
      if (s == null) continue;
      built++;
      if (rec['answers'] == null) continue;
      final runner = SessionRunner(s);
      for (final a in (rec['answers']! as List).cast<List>()) {
        final t = a[1] as Map?;
        runner.answer(a[0] as String, tally: t == null ? null : Tally((t['n'] as num).toInt(), (t['ok'] as num).toInt()));
      }
      expectJson(runner.snapshot(), rec['end'], '$why end');
      expectJson(runner.commit(progress, rec['now']! as int), rec['committed'], '$why saved');
      run++;
    }
    expect(built, greaterThan(200));
    expect(run, greaterThan(50));
  });
}

/// The progress the practice was built on (recorded once per course and state).
Map<String, Object?> _progress(Map<String, Object?> f, String course, int state) => m((f['practices']! as List)
    .cast<Map<String, Object?>>()
    .firstWhere((r) => r['progressOnly'] == true && r['course'] == course && r['state'] == state)['progress']);
