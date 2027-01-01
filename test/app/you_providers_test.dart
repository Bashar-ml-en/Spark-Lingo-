// The learner's choices on You: saved as they are made, in order, and read
// back the same by Today.
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/app/software_licences.dart';
import 'package:spark_lingo/data/repositories/learner_repository.dart';
import 'package:spark_lingo/data/services/learner_database.dart';
import 'package:spark_lingo/engine/model/settings.dart';
import 'package:spark_lingo/engine/review/review.dart';
import 'package:spark_lingo/engine/rhythm/rhythm.dart';

import '../support/shipped_course.dart';
import '../support/temp_dir.dart';

class _FullDisk extends LearnerRepository {
  _FullDisk(super.db);

  /// How many saves fail before the disk has room again.
  var failures = 1 << 30;

  @override
  Future<void> saveSettings(Settings settings) async {
    if (failures-- > 0) throw StateError('disk full');
    return super.saveSettings(settings);
  }

  @override
  Future<void> addTargetChange(TargetChange change) async {
    if (failures > 0) throw StateError('disk full');
    return super.addTargetChange(change);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LearnerRepository learner;
  late DateTime now;

  ProviderContainer open({LearnerRepository Function(LearnerDatabase)? make}) {
    final db = LearnerDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    learner = (make ?? LearnerRepository.new)(db);
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        learnerRepositoryProvider.overrideWithValue(learner),
        uiLanguageProvider.overrideWithValue('en'),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() => now = DateTime(2027, 1, 13, 20));

  test('before any choice, You shows the defaults of the spec', () async {
    final view = await open().read(youProvider.future);
    expect(view, const YouView(weeklyTarget: 4, dailyNewLimit: 10, reduceMotion: false));
  });

  test('each choice is saved and keeps the others', () async {
    final c = open();
    await c.read(youProvider.future);
    final you = c.read(youProvider.notifier);
    expect(await you.setDailyNewLimit(12), isTrue);
    expect(await you.setReduceMotion(true), isTrue);
    expect(await you.setWeeklyTarget(6), isTrue);
    final saved = await learner.loadAll();
    expect(
      (saved.settings!.dailyNewLimit, saved.settings!.reduceMotion, saved.settings!.weeklyTarget),
      (12, true, 6),
    );
    expect(saved.targetChanges.last.weeklyTarget, 6);
    c.invalidate(youProvider);
    expect(await c.read(youProvider.future), const YouView(weeklyTarget: 6, dailyNewLimit: 12, reduceMotion: true, targetChosen: true));
    expect(c.read(reduceMotionProvider), isTrue);
  });

  test('fast taps, all at the same moment, keep the last one', () async {
    final c = open();
    await c.read(youProvider.future);
    final you = c.read(youProvider.notifier);
    final taps = [for (final n in [11, 12, 13, 14]) you.setDailyNewLimit(n)];
    expect(c.read(youProvider).requireValue.dailyNewLimit, 14);
    expect(await Future.wait(taps), everyElement(isTrue));
    expect((await learner.loadAll()).settings!.dailyNewLimit, 14);
    for (final n in [5, 7, 3]) {
      await you.setWeeklyTarget(n);
    }
    expect((await learner.loadAll()).targetChanges.last.weeklyTarget, 3);
  });

  test('a clock set back does not undo a new choice', () async {
    final c = open();
    await c.read(youProvider.future);
    final you = c.read(youProvider.notifier);
    await you.setDailyNewLimit(15);
    await you.setWeeklyTarget(5);
    now = now.subtract(const Duration(hours: 3));
    await you.setDailyNewLimit(8);
    await you.setWeeklyTarget(7);
    final saved = await learner.loadAll();
    expect((saved.settings!.dailyNewLimit, saved.targetChanges.last.weeklyTarget), (8, 7));
  });

  test('a target chosen after the clock was weeks ahead counts this week', () async {
    final c = open();
    await c.read(youProvider.future);
    final you = c.read(youProvider.notifier);
    now = now.add(const Duration(days: 30));
    await you.setWeeklyTarget(6);
    now = now.subtract(const Duration(days: 30));
    await you.setWeeklyTarget(3);
    final rhythm = weeklyRhythm(
      logs: const [],
      targets: (await learner.loadAll()).targetChanges,
      now: now.toUtc(),
      utcOffsetMinutes: now.timeZoneOffset.inMinutes,
      firstDayOfWeek: DateTime.monday,
    );
    expect(rhythm.target, 3);
  });

  test('another setting changed under a wrong clock does not misdate the target', () async {
    final c = open();
    await c.read(youProvider.future);
    final you = c.read(youProvider.notifier);
    now = now.add(const Duration(days: 30));
    await you.setReduceMotion(true);
    now = now.subtract(const Duration(days: 30));
    await you.setWeeklyTarget(6);
    final saved = await learner.loadAll();
    expect(saved.targetChanges.last.at, now.toUtc());
    expect((saved.settings!.weeklyTarget, saved.settings!.reduceMotion), (6, true));
  });

  test('a choice also brings in what was saved elsewhere, such as another tab', () async {
    final c = open();
    await c.read(youProvider.future);
    await learner.addTargetChange(TargetChange(id: 'other', weeklyTarget: 6, at: now.toUtc(), utcOffsetMinutes: 0));
    await c.read(youProvider.notifier).setReduceMotion(true);
    expect(c.read(youProvider).requireValue, const YouView(weeklyTarget: 6, dailyNewLimit: 10, reduceMotion: true, targetChosen: true));
  });

  test('a choice made just before "Try again" is saved in the reopened database', () async {
    final first = LearnerDatabase(NativeDatabase.memory());
    final second = LearnerDatabase(NativeDatabase.memory());
    var opened = 0;
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        learnerRepositoryProvider.overrideWith((ref) {
          final db = opened++ == 0 ? first : second;
          ref.onDispose(db.close);
          return LearnerRepository(db);
        }),
        uiLanguageProvider.overrideWithValue('en'),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(c.dispose);
    await c.read(youProvider.future);
    final saving = c.read(youProvider.notifier).setDailyNewLimit(12);
    c.invalidate(learnerRepositoryProvider);
    expect(await saving, isTrue);
    expect((await LearnerRepository(second).loadAll()).settings!.dailyNewLimit, 12);
  });

  test('a first new target does not rewrite past weeks', () async {
    final c = open();
    await c.read(youProvider.future);
    // Four days in the week before: on rhythm under the default of 4.
    for (var d = 4; d < 8; d++) {
      await learner.addReviewLog(
        ReviewLog.answered(
          id: 'log$d',
          courseId: 'tr-en',
          itemId: '1',
          at: DateTime.utc(2027, 1, d, 12),
          utcOffsetMinutes: 0,
          format: AnswerFormat.multipleChoice,
          firstTryCorrect: true,
          retried: false,
          hintUsed: false,
          revealed: false,
          responseTimeMs: 2000,
        ),
      );
    }
    await c.read(youProvider.notifier).setWeeklyTarget(7);
    final data = await learner.loadAll();
    final rhythm = weeklyRhythm(
      logs: data.reviewLogs,
      targets: data.targetChanges,
      now: now.toUtc(),
      utcOffsetMinutes: 0,
      firstDayOfWeek: DateTime.monday,
    );
    expect((rhythm.target, rhythm.bestRun, rhythm.currentRun), (7, 1, 1));
  });

  test('a choice that cannot be saved says so and is not shown as saved', () async {
    final c = open(make: _FullDisk.new);
    await c.read(youProvider.future);
    expect(await c.read(youProvider.notifier).setWeeklyTarget(6), isFalse);
    expect((await c.read(youProvider.future)).weeklyTarget, 4);
    expect((await learner.loadAll()).targetChanges, isEmpty);
  });

  test('after one failed and one saved choice, You shows exactly what is saved', () async {
    final c = open(make: _FullDisk.new);
    (learner as _FullDisk).failures = 1;
    await c.read(youProvider.future);
    final you = c.read(youProvider.notifier);
    final results = await Future.wait([you.setDailyNewLimit(12), you.setReduceMotion(true)]);
    expect(results, [false, true]);
    await pumpEventQueue();
    expect(c.read(youProvider).requireValue, const YouView(weeklyTarget: 4, dailyNewLimit: 10, reduceMotion: true));
    final saved = (await learner.loadAll()).settings!;
    expect((saved.dailyNewLimit, saved.reduceMotion), (10, true));
  });

  test('credits name everyone in the shipped course, and its real licences', () async {
    final content = await openShippedCourse(tempDir(), addTearDown);
    final c = ProviderContainer(overrides: [contentRepositoryProvider.overrideWith((ref) async => content)]);
    addTearDown(c.dispose);
    final credits = await c.read(courseCreditsProvider.future);
    for (final id in await content.itemIds()) {
      final item = (await content.item(id))!;
      expect(credits.people, containsAll([item.sentence.author, item.translation.author]));
    }
    expect(credits.people.toSet().length, credits.people.length);
    expect(credits.sentenceLicences, ['CC BY 2.0 FR', 'CC0 1.0']);
    expect(credits.glossLicence, 'CC BY-SA 4.0');
  });

  test('the software licences include py-fsrs and both fonts', () async {
    registerSoftwareLicences();
    final texts = <String, String>{};
    await for (final l in LicenseRegistry.licenses) {
      for (final p in l.packages) {
        if (softwareLicences.containsKey(p)) texts[p] = l.paragraphs.map((x) => x.text).join(' ');
      }
    }
    expect(texts.keys, unorderedEquals(softwareLicences.keys));
    expect(texts['py-fsrs'], contains('Open Spaced Repetition'));
    expect(texts['Bitter'], contains('SIL OPEN FONT LICENSE'));
  });
}
