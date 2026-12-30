// Spec 6, 7 and 9: every answer is written on the device first, in SQLite
// through drift. Records merge by union (a repeated id is kept once),
// settings by last write wins. Unsynced records are counted for sign-out,
// a bad backup changes nothing, and sign-out or deletion clears everything.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/data/repositories/learner_repository.dart';
import 'package:spark_lingo/data/services/learner_database.dart';
import 'package:spark_lingo/engine/backup/backup.dart';
import 'package:spark_lingo/engine/fsrs/rating.dart';
import 'package:spark_lingo/engine/measures/measures.dart';
import 'package:spark_lingo/engine/model/model.dart';
import 'package:spark_lingo/engine/review/review.dart';
import 'package:spark_lingo/engine/rhythm/rhythm.dart';

final t0 = DateTime.utc(2026, 12, 1, 9);

ReviewLog log(String id, {Duration after = Duration.zero, bool skipped = false}) => ReviewLog.answered(
  id: id,
  courseId: 'es-en',
  itemId: 's1',
  at: t0.add(after),
  utcOffsetMinutes: 60,
  format: skipped ? AnswerFormat.speaking : AnswerFormat.typing,
  firstTryCorrect: !skipped,
  retried: false,
  hintUsed: false,
  revealed: false,
  responseTimeMs: 1800,
  skipped: skipped,
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late LearnerDatabase db;
  late LearnerRepository repo;

  setUp(() {
    db = LearnerDatabase(NativeDatabase.memory());
    repo = LearnerRepository(db);
  });
  tearDown(() => db.close());

  test('a new learner has nothing saved', () async {
    final all = await repo.loadAll();
    expect(all.settings, isNull);
    expect(all.reviewLogs, isEmpty);
    expect(await repo.unsyncedAnswerCount(), 0);
  });

  test('every record type is saved and read back exactly', () async {
    final settings = Settings.defaults(
      t0,
      interfaceLanguage: 'tr',
    ).copyWith(dailyNewLimit: 12, reminderMinuteOfDay: 1170, updatedAt: t0);
    await repo.saveSettings(settings);
    await repo.addEnrolment(Enrolment(id: 'e1', courseId: 'es-en', startedAt: t0));
    await repo.addReviewLog(log('l1'));
    await repo.addReviewLog(log('l2', after: const Duration(minutes: 1), skipped: true));
    await repo.addCanDoResult(
      CanDoResult(
        id: 'c1',
        courseId: 'es-en',
        unitId: 'u1',
        selfRating: SelfRating.yes,
        taskCorrect: 4,
        taskTotal: 5,
        at: t0,
        utcOffsetMinutes: 60,
      ),
    );
    await repo.addDrillResult(
      DrillResult(
        id: 'd1',
        courseId: 'es-en',
        contrast: 'b/v',
        itemPlayed: 'vaca',
        itemChosen: 'baca',
        at: t0,
        utcOffsetMinutes: -300,
      ),
    );
    await repo.addTargetChange(TargetChange(id: 't1', weeklyTarget: 5, at: t0, utcOffsetMinutes: 60));

    final expected = LearnerData(
      settings: settings,
      enrolments: [Enrolment(id: 'e1', courseId: 'es-en', startedAt: t0)],
      reviewLogs: [
        log('l1'),
        log('l2', after: const Duration(minutes: 1), skipped: true),
      ],
      canDoResults: [
        CanDoResult(
          id: 'c1',
          courseId: 'es-en',
          unitId: 'u1',
          selfRating: SelfRating.yes,
          taskCorrect: 4,
          taskTotal: 5,
          at: t0,
          utcOffsetMinutes: 60,
        ),
      ],
      drillResults: [
        DrillResult(
          id: 'd1',
          courseId: 'es-en',
          contrast: 'b/v',
          itemPlayed: 'vaca',
          itemChosen: 'baca',
          at: t0,
          utcOffsetMinutes: -300,
        ),
      ],
      targetChanges: [TargetChange(id: 't1', weeklyTarget: 5, at: t0, utcOffsetMinutes: 60)],
    );
    expect(exportBackup(await repo.loadAll()), exportBackup(expected));
  });

  test('a repeated id is kept once (union), the first copy stays', () async {
    await repo.addReviewLog(log('l1'));
    await repo.addReviewLog(log('l1'));
    expect((await repo.loadAll()).reviewLogs, hasLength(1));
  });

  test('settings keep the latest write, even if an older one arrives later', () async {
    final newer = Settings.defaults(
      t0,
      interfaceLanguage: 'en',
    ).copyWith(weeklyTarget: 6, updatedAt: t0.add(const Duration(days: 1)));
    final older = Settings.defaults(t0, interfaceLanguage: 'en').copyWith(weeklyTarget: 3, updatedAt: t0);
    await repo.saveSettings(newer);
    await repo.saveSettings(older);
    expect((await repo.loadAll()).settings, newer);
  });

  test('unsynced answers are counted until marked synced (spec 6 sign-out)', () async {
    await repo.addReviewLog(log('l1'));
    await repo.addReviewLog(log('l2', after: const Duration(minutes: 1)));
    await repo.addTargetChange(TargetChange(id: 't1', weeklyTarget: 5, at: t0, utcOffsetMinutes: 60));
    expect(await repo.unsyncedAnswerCount(), 2);
    expect(await repo.hasUnsynced(), isTrue);
    await repo.markSynced(reviewLogIds: ['l1'], targetChangeIds: ['t1']);
    expect(await repo.unsyncedAnswerCount(), 1);
    await repo.markSynced(reviewLogIds: ['l2']);
    expect(await repo.hasUnsynced(), isFalse);
  });

  test('importing a backup merges by union and last write wins', () async {
    await repo.addReviewLog(log('l1'));
    await repo.saveSettings(Settings.defaults(t0, interfaceLanguage: 'en').copyWith(dailyNewLimit: 15, updatedAt: t0));
    final file = exportBackup(
      LearnerData(
        settings: Settings.defaults(
          t0,
          interfaceLanguage: 'en',
        ).copyWith(dailyNewLimit: 8, updatedAt: t0.add(const Duration(hours: 1))),
        enrolments: const [],
        reviewLogs: [
          log('l1'),
          log('l9', after: const Duration(days: 1)),
        ],
        canDoResults: const [],
        drillResults: const [],
        targetChanges: const [],
      ),
    );
    await repo.importBackup(file);
    final all = await repo.loadAll();
    expect(all.reviewLogs.map((l) => l.id), ['l1', 'l9']);
    expect(all.settings!.dailyNewLimit, 8);
    expect(await repo.unsyncedAnswerCount(), 2, reason: 'l9 from the file is not on the server yet');
  });

  test('a bad backup changes nothing', () async {
    await repo.addReviewLog(log('l1'));
    final before = exportBackup(await repo.loadAll());
    final good = exportBackup(
      LearnerData(
        settings: null,
        enrolments: const [],
        reviewLogs: [log('l5')],
        canDoResults: const [],
        drillResults: const [],
        targetChanges: const [],
      ),
    );
    final bad = good.replaceFirst('"responseTimeMs": 1800', '"responseTimeMs": -4');
    await expectLater(repo.importBackup(bad), throwsFormatException);
    expect(exportBackup(await repo.loadAll()), before);
  });

  test('the export is the backup file of everything saved', () async {
    await repo.addReviewLog(log('l1'));
    final exported = await repo.exportBackupFile();
    expect(importBackup(exported.file).reviewLogs.single.id, 'l1');
    expect(exported.skipped, 0);
  });

  test('an import never changes this device\'s consent (owner, 2026-12-23)', () async {
    final theirs = Settings.defaults(t0, interfaceLanguage: 'en').copyWith(
      dailyNewLimit: 9,
      analyticsConsent: true,
      crashReportConsent: true,
      updatedAt: t0.add(const Duration(hours: 1)),
    );
    final file = exportBackup(
      LearnerData(
        settings: theirs,
        enrolments: const [],
        reviewLogs: const [],
        canDoResults: const [],
        drillResults: const [],
        targetChanges: const [],
      ),
    );
    // Nothing saved yet: both stay off.
    await repo.importBackup(file);
    var saved = (await repo.loadAll()).settings!;
    expect(saved.dailyNewLimit, 9);
    expect((saved.analyticsConsent, saved.crashReportConsent), (false, false));
    // Switched on here: a file with them off leaves them on.
    await repo.saveSettings(saved.copyWith(crashReportConsent: true, updatedAt: t0.add(const Duration(hours: 2))));
    await repo.importBackup(
      exportBackup(
        LearnerData(
          settings: theirs.copyWith(analyticsConsent: false, crashReportConsent: false, updatedAt: t0.add(const Duration(hours: 3))),
          enrolments: const [],
          reviewLogs: const [],
          canDoResults: const [],
          drillResults: const [],
          targetChanges: const [],
        ),
      ),
    );
    saved = (await repo.loadAll()).settings!;
    expect((saved.analyticsConsent, saved.crashReportConsent), (false, true));
  });

  test('one damaged row is left out of the export and counted; loading still fails loudly', () async {
    await repo.addReviewLog(log('l1'));
    await repo.addReviewLog(log('l2', after: const Duration(minutes: 1)));
    await db.customStatement("UPDATE review_logs SET format = 'nonsense' WHERE id = 'l2'");
    await expectLater(repo.loadAll(), throwsStateError);
    final exported = await repo.exportBackupFile();
    expect(importBackup(exported.file).reviewLogs.map((l) => l.id), ['l1']);
    expect(exported.skipped, 1);
  });

  test('a value of the wrong kind in one row cannot block the export either', () async {
    await repo.addReviewLog(log('l1'));
    await repo.addReviewLog(log('l2', after: const Duration(minutes: 1)));
    await db.customStatement("UPDATE review_logs SET at_ms = 'soon' WHERE id = 'l2'");
    final exported = await repo.exportBackupFile();
    expect(importBackup(exported.file).reviewLogs.map((l) => l.id), ['l1']);
    expect(exported.skipped, 1);
  });

  test('clearing removes everything (sign-out and account deletion)', () async {
    await repo.addReviewLog(log('l1'));
    await repo.saveSettings(Settings.defaults(t0, interfaceLanguage: 'en'));
    await repo.addEnrolment(Enrolment(id: 'e1', courseId: 'es-en', startedAt: t0));
    await repo.clearAll();
    expect(exportBackup(await repo.loadAll()), exportBackup(LearnerData.empty));
    expect(await repo.hasUnsynced(), isFalse);
  });

  ReviewLog answer({required bool retried, int seconds = 0}) => ReviewLog.answered(
    id: 'x', courseId: 'es-en', itemId: 's1', at: t0.add(Duration(seconds: seconds)), utcOffsetMinutes: 60,
    format: AnswerFormat.tiles, firstTryCorrect: false, retried: retried, hintUsed: false, revealed: false, responseTimeMs: 1800,
  );

  test('a retry completes the saved miss: one record, graded Hard', () async {
    await repo.saveAnswer(answer(retried: false));
    expect((await repo.loadAll()).reviewLogs.single.grade, Rating.again);
    await repo.saveAnswer(answer(retried: true, seconds: 20));
    expect((await repo.loadAll()).reviewLogs.single.grade, Rating.hard);
  });

  test('an older copy of the miss never undoes the completed answer, in any order', () async {
    final miss = answer(retried: false), done = answer(retried: true, seconds: 20);
    await repo.addReviewLog(done);
    await repo.addReviewLog(miss);
    expect((await repo.loadAll()).reviewLogs.single.grade, Rating.hard);
    await repo.clearAll();
    await repo.addReviewLog(miss);
    await repo.addReviewLog(done);
    expect((await repo.loadAll()).reviewLogs.single.grade, Rating.hard);
    for (final both in [[miss, done], [done, miss]]) {
      expect(replay(both).cards.values.single.lastGrade, Rating.hard);
      expect(LearnerData(
        settings: null, enrolments: const [], reviewLogs: both,
        canDoResults: const [], drillResults: const [], targetChanges: const [],
      ).reviewLogs.single.grade, Rating.hard);
    }
  });

  test('a repeated id keeps the lower canonical copy, in any order (same as the backup merge)', () async {
    final a = log('x1');
    final b = log('x1', after: const Duration(minutes: 3));
    final lower = a.canonical.compareTo(b.canonical) < 0 ? a : b;
    final higher = identical(lower, a) ? b : a;
    await repo.addReviewLog(higher);
    await repo.addReviewLog(lower);
    expect((await repo.loadAll()).reviewLogs.single.canonical, lower.canonical);
    await repo.clearAll();
    await repo.addReviewLog(lower);
    await repo.markSynced(reviewLogIds: ['x1']);
    await repo.addReviewLog(higher);
    expect((await repo.loadAll()).reviewLogs.single.canonical, lower.canonical);
    expect(await repo.unsyncedAnswerCount(), 0, reason: 'keeping the saved copy leaves it synced');
  });

  test('saving the same settings again keeps them synced; a newer local change stays pending', () async {
    final s1 = Settings.defaults(t0, interfaceLanguage: 'en');
    await repo.saveSettings(s1);
    await repo.markSynced(settingsUpdatedAt: s1.updatedAt);
    expect(await repo.hasUnsynced(), isFalse);
    await repo.saveSettings(s1);
    expect(await repo.hasUnsynced(), isFalse, reason: 'importing your own backup changes nothing');

    final s2 = s1.copyWith(soundOn: false, updatedAt: t0.add(const Duration(minutes: 1)));
    await repo.saveSettings(s2);
    await repo.markSynced(settingsUpdatedAt: s1.updatedAt); // the server confirms the older copy only
    expect(await repo.hasUnsynced(), isTrue);
    await repo.markSynced(settingsUpdatedAt: s2.updatedAt);
    expect(await repo.hasUnsynced(), isFalse);
  });
}
