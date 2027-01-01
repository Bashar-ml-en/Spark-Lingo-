// Backup (spec 6, 7): everything the learner has, saved as one file and put
// back on another phone, through the real database and the real Today.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/data/repositories/content_repository.dart';
import 'package:spark_lingo/data/repositories/learner_repository.dart';
import 'package:spark_lingo/data/services/learner_database.dart';

import '../support/backup_files_fake.dart';
import '../support/shipped_course.dart';
import '../support/temp_dir.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2027, 1, 13, 20);

  ({ProviderContainer app, LearnerDatabase db}) phone(FakeBackupFiles files, {ContentRepository? course}) {
    final db = LearnerDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final app = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        learnerRepositoryProvider.overrideWithValue(LearnerRepository(db)),
        backupFilesProvider.overrideWithValue(files),
        uiLanguageProvider.overrideWithValue('en'),
        clockProvider.overrideWithValue(() => now),
        if (course != null) contentRepositoryProvider.overrideWith((ref) async => course),
      ],
    );
    addTearDown(app.dispose);
    return (app: app, db: db);
  }

  test('a backup from one phone brings everything back on a new one', () async {
    final course = await openShippedCourse(tempDir(), addTearDown);
    final files = FakeBackupFiles();
    final old = phone(files, course: course).app;
    final sub = old.listen(lessonFlowProvider, (_, _) {});
    final flow = await old.read(lessonFlowProvider.future);
    for (final card in flow.cards) {
      await flow.choose(card.item.translation.text);
      flow.next();
    }
    for (final card in flow.cards) {
      await flow.submit(card.words);
      flow.next();
    }
    expect(flow.stage, LessonStage.done);
    sub.close();
    await old.read(youProvider.future);
    final you = old.read(youProvider.notifier);
    await you.setWeeklyTarget(6);
    // Not waited for: the backup must still hold it.
    final last = you.setDailyNewLimit(15);
    expect(await you.saveBackup(), (result: FileSave.saved, skipped: 0));
    expect(await last, isTrue);
    expect(files.name, 'spark-lingo-backup-2027-01-13.json');
    old.invalidate(todayProvider);
    final before = await old.read(todayProvider.future);

    final fresh = phone(files, course: course).app;
    expect((await fresh.read(youProvider.future)).weeklyTarget, 4);
    expect((await fresh.read(todayProvider.future)).unit!.started, 0);
    final picked = (await fresh.read(youProvider.notifier).pickBackup())!;
    expect(picked.answers, 10);
    expect((await fresh.read(todayProvider.future)).unit!.started, 0, reason: 'choosing a file changes nothing');
    await fresh.read(youProvider.notifier).restoreBackup(picked);
    final after = await fresh.read(todayProvider.future);
    expect(
      (after.daysThisWeek, after.weeklyTarget, after.unit, after.newLeftToday, after.dueNow, after.dueNextThreeDays),
      (before.daysThisWeek, before.weeklyTarget, before.unit, before.newLeftToday, before.dueNow, before.dueNextThreeDays),
    );
    expect((after.daysThisWeek, after.weeklyTarget, after.unit!.started), (1, 6, 5));
    expect(await fresh.read(youProvider.future), const YouView(weeklyTarget: 6, dailyNewLimit: 15, reduceMotion: false, targetChosen: true));
  });

  test('cancelling saves and opens nothing', () async {
    final files = FakeBackupFiles(result: FileSave.cancelled);
    final you = phone(files).app.read(youProvider.notifier);
    expect((await you.saveBackup()).result, FileSave.cancelled);
    expect(await you.pickBackup(), isNull);
  });

  test('any other file is refused, and nothing changes', () async {
    for (final bytes in [
      utf8.encode('{"schemaVersion": 99}'),
      utf8.encode('a shopping list'),
      utf8.encode(''),
      utf8.encode('[]').sublist(0, 1),
    ]) {
      final p = phone(FakeBackupFiles(file: bytes));
      await expectLater(p.app.read(youProvider.notifier).pickBackup(), throwsA(isA<NotABackup>()));
      expect((await LearnerRepository(p.db).loadAll()).reviewLogs, isEmpty);
    }
  });

  test('when one saved record is damaged, the rest can still be saved, and it says so', () async {
    final files = FakeBackupFiles();
    final p = phone(files);
    await p.app.read(youProvider.future);
    await p.app.read(youProvider.notifier).setWeeklyTarget(6);
    await p.db.customStatement('UPDATE target_changes SET weekly_target = 99 WHERE weekly_target = 6');
    p.app.invalidate(youProvider);
    await expectLater(p.app.read(youProvider.future), throwsA(isA<UnreadableProgress>()));
    expect(await p.app.read(youProvider.notifier).saveBackup(), (result: FileSave.saved, skipped: 1));
    expect(await p.app.read(youProvider.notifier).pickBackup(), isNotNull);
  });
}
