// Who is new here (spec 3): a learner with no course and no answers. Found
// from what is saved, through the real database.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/data/repositories/learner_repository.dart';
import 'package:spark_lingo/data/services/learner_database.dart';
import 'package:spark_lingo/engine/backup/backup.dart' show LearnerData;
import 'package:spark_lingo/engine/model/model.dart';
import 'package:spark_lingo/engine/review/review_log.dart';

import '../support/backup_files_fake.dart';

class _Learner extends LearnerRepository {
  _Learner(super.db);

  Object? unreadable;
  var full = false;

  @override
  Future<LearnerData> snapshot() => unreadable == null ? super.snapshot() : Future.error(unreadable!);

  @override
  Future<void> addEnrolment(Enrolment e) => full ? Future.error(StateError('disk full')) : super.addEnrolment(e);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Learner learner;
  var now = DateTime.utc(2027, 1, 13, 20);

  ProviderContainer open({FakeBackupFiles? files}) {
    final db = LearnerDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    learner = _Learner(db);
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        learnerRepositoryProvider.overrideWithValue(learner),
        uiLanguageProvider.overrideWithValue('en'),
        clockProvider.overrideWithValue(() => now),
        if (files != null) backupFilesProvider.overrideWithValue(files),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  ReviewLog answer(String course, DateTime at) => ReviewLog(
    id: 'log-$course',
    courseId: course,
    itemId: '1',
    at: at,
    utcOffsetMinutes: 0,
    format: AnswerFormat.multipleChoice,
    firstTryCorrect: true,
    retried: false,
    hintUsed: false,
    revealed: false,
    skipped: false,
    grade: null,
    responseTimeMs: 1000,
  );

  setUp(() => now = DateTime.utc(2027, 1, 13, 20));

  test('nothing saved: a new learner; while it loads, not known', () async {
    final c = open();
    expect(c.read(firstRunProvider), isNull);
    expect(await c.read(chosenCourseProvider.future), isNull);
    expect(c.read(firstRunProvider), isTrue);
    expect(c.read(currentCourseProvider), 'tr-en');
  });

  test('choosing a course is saved once, however often it is pressed', () async {
    final c = open();
    await c.read(chosenCourseProvider.future);
    final course = c.read(chosenCourseProvider.notifier);
    expect(await Future.wait([course.choose('tr-en'), course.choose('tr-en')]), [true, true]);
    expect(await course.choose('tr-en'), isTrue);
    final saved = (await learner.loadAll()).enrolments.single;
    expect((saved.courseId, saved.startedAt), ('tr-en', now));
    expect(c.read(firstRunProvider), isFalse);
    c.invalidate(chosenCourseProvider);
    expect(await c.read(chosenCourseProvider.future), 'tr-en');
  });

  test('a choice that cannot be saved is not taken, and can be tried again', () async {
    final c = open();
    await c.read(chosenCourseProvider.future);
    learner.full = true;
    expect(await c.read(chosenCourseProvider.notifier).choose('tr-en'), isFalse);
    expect(c.read(firstRunProvider), isTrue);
    learner.full = false;
    expect(await c.read(chosenCourseProvider.notifier).choose('tr-en'), isTrue);
    expect(c.read(firstRunProvider), isFalse);
  });

  test('answers from before there was a course picker count as a chosen course', () async {
    final c = open();
    await learner.addReviewLog(answer('tr-en', now));
    expect(await c.read(chosenCourseProvider.future), 'tr-en');
    expect(c.read(firstRunProvider), isFalse);
  });

  test('a course this app does not hold is never opened', () async {
    final c = open();
    await learner.addReviewLog(answer('es-en', now));
    await learner.addEnrolment(Enrolment(id: 'e', courseId: 'es-en', startedAt: now));
    expect(await c.read(chosenCourseProvider.future), isNull);
    expect(c.read(currentCourseProvider), 'tr-en');
  });

  test('progress that cannot be read is not a new learner', () async {
    final c = open();
    learner.unreadable = StateError('damaged');
    await expectLater(c.read(chosenCourseProvider.future), throwsA(isA<UnreadableProgress>()));
    expect(c.read(firstRunProvider), isFalse);
    // "Try again" looks again, and does not show Welcome while it does.
    learner.unreadable = null;
    c.invalidate(chosenCourseProvider);
    expect(c.read(firstRunProvider), isFalse);
    await c.read(chosenCourseProvider.future);
    expect(c.read(firstRunProvider), isTrue);
  });

  test('a restored backup brings its course', () async {
    final files = FakeBackupFiles();
    final old = open(files: files);
    await learner.addReviewLog(answer('tr-en', now));
    await old.read(youProvider.notifier).saveBackup();
    final fresh = open(files: files);
    expect(await fresh.read(chosenCourseProvider.future), isNull);
    final you = fresh.read(youProvider.notifier);
    await you.restoreBackup((await you.pickBackup())!);
    expect(await fresh.read(chosenCourseProvider.future), 'tr-en');
  });

  test('the weekly target is asked for until one is chosen, 4 included', () async {
    final c = open();
    expect((await c.read(youProvider.future)).targetChosen, isFalse);
    expect(await c.read(youProvider.notifier).setWeeklyTarget(4), isTrue);
    expect(c.read(youProvider).requireValue.targetChosen, isTrue);
    final saved = (await learner.loadAll()).targetChanges;
    expect([for (final t in saved) t.weeklyTarget], [4]);
    c.invalidate(youProvider);
    expect((await c.read(youProvider.future)).targetChosen, isTrue);
  });

  test('a rhythm chosen before restoring does not hide the other choices in the backup', () async {
    final files = FakeBackupFiles();
    final old = open(files: files);
    await old.read(youProvider.future);
    await old.read(youProvider.notifier).setDailyNewLimit(15);
    await old.read(youProvider.notifier).setReduceMotion(true);
    await old.read(youProvider.notifier).saveBackup();
    now = now.add(const Duration(days: 1));
    final fresh = open(files: files);
    await fresh.read(youProvider.future);
    final you = fresh.read(youProvider.notifier);
    await you.setWeeklyTarget(6);
    await you.restoreBackup((await you.pickBackup())!);
    expect(
      await fresh.read(youProvider.future),
      const YouView(weeklyTarget: 6, dailyNewLimit: 15, reduceMotion: true, targetChosen: true),
    );
  });

  test('settings first saved after the rhythm carry the chosen target', () async {
    final c = open();
    await c.read(youProvider.future);
    await c.read(youProvider.notifier).setWeeklyTarget(6);
    await c.read(youProvider.notifier).setDailyNewLimit(12);
    final saved = (await learner.loadAll()).settings!;
    expect((saved.weeklyTarget, saved.dailyNewLimit), (6, 12));
  });

  test('the courses offered are exactly the ones in the app', () {
    final sums = File('assets/content/SHA256SUMS').readAsStringSync();
    final shipped = {
      for (final m in RegExp(r'([a-z]{2}-[a-z]{2})\.db$', multiLine: true).allMatches(sums)) m[1]!,
    };
    expect(shippedCourses.toSet(), shipped);
  });
}
