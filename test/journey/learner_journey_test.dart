// What a learner does on the first evening, through the app's own wiring, the
// shipped course and a database file on disk: a lesson, the app closed, the
// app opened again, the reviews (spec 3, 5.3, 5.8).
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/data/repositories/learner_repository.dart';
import 'package:spark_lingo/data/services/learner_database.dart';

import '../support/shipped_course.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  late DateTime now;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('spark_journey');
    addTearDown(() => dir.deleteSync(recursive: true));
    now = DateTime(2026, 12, 30, 20);
  });

  /// The app opened on this phone: [close] is the app being shut.
  Future<({ProviderContainer app, Future<void> Function() close})> open() async {
    final closers = <Future<void> Function()>[];
    final content = await openShippedCourse(dir.path, closers.add);
    final learner = LearnerDatabase(NativeDatabase(File('${dir.path}/learner.sqlite')));
    closers.add(learner.close);
    final app = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now = now.add(const Duration(seconds: 2))),
        learnerRepositoryProvider.overrideWithValue(LearnerRepository(learner)),
        contentRepositoryProvider.overrideWith((ref) async => content),
      ],
    );
    return (
      app: app,
      close: () async {
        app.dispose();
        for (final c in closers.reversed) {
          await c();
        }
      },
    );
  }

  test('a lesson, the app closed and opened, then the reviews', () async {
    var phone = await open();
    final before = await phone.app.read(todayProvider.future);
    expect((before.dueNow, before.daysThisWeek, before.newLeftToday), (0, 0, 10));

    final lesson = phone.app.listen(lessonFlowProvider, (_, _) {});
    final flow = await phone.app.read(lessonFlowProvider.future);
    expect(flow.total, 5);
    while (flow.stage != LessonStage.done) {
      switch (flow.stage) {
        case LessonStage.meet:
          await flow.choose(flow.card!.item.translation.text);
        case LessonStage.recall:
          await flow.submit(flow.card!.words);
        default:
          flow.next();
      }
    }
    lesson.close();
    await phone.close();

    // Ten minutes on, the first recall of each sentence is due again.
    now = now.add(const Duration(minutes: 11));
    phone = await open();
    addTearDown(() => phone.close());
    final after = await phone.app.read(todayProvider.future);
    expect((after.dueNow, after.daysThisWeek, after.newLeftToday, after.unit!.started), (5, 1, 5, 5));

    final review = phone.app.listen(reviewFlowProvider, (_, _) {});
    final reviews = await phone.app.read(reviewFlowProvider.future);
    expect(reviews.total, 5);
    while (reviews.stage != LessonStage.done) {
      if (reviews.stage == LessonStage.recall) {
        await reviews.submit(reviews.card!.words);
        expect(reviews.stage, LessonStage.right);
      }
      reviews.next();
    }
    expect(reviews.answeredCount, 5);
    review.close();

    phone.app.invalidate(todayProvider);
    final done = await phone.app.read(todayProvider.future);
    expect(done.dueNow, 0);
  });

  test('a one-word sentence has the same four tiles in its lesson and in its review', () async {
    final phone = await open();
    addTearDown(phone.close);
    Map<String, List<String>> oneWord(LessonFlow f) => {
      for (final c in f.cards) if (c.words.length == 1) c.item.sentence.text: c.tiles,
    };
    final lesson = phone.app.listen(lessonFlowProvider, (_, _) {});
    final flow = await phone.app.read(lessonFlowProvider.future);
    final met = oneWord(flow);
    expect(met, isNotEmpty);
    expect(met.values.map((t) => t.length), everyElement(4));
    while (flow.stage != LessonStage.done) {
      switch (flow.stage) {
        case LessonStage.meet:
          await flow.choose(flow.card!.item.translation.text);
        case LessonStage.recall:
          await flow.submit(flow.card!.words);
        default:
          flow.next();
      }
    }
    lesson.close();
    now = now.add(const Duration(minutes: 11));
    final review = phone.app.listen(reviewFlowProvider, (_, _) {});
    expect(oneWord(await phone.app.read(reviewFlowProvider.future)), met);
    review.close();
  });

  test('the phone run in docs/TRIAL.md shows what the script promises', () async {
    var phone = await open();
    addTearDown(() => phone.close());
    Future<void> finish(LessonFlow flow, {String? mistakeOn}) async {
      while (flow.stage != LessonStage.done) {
        switch (flow.stage) {
          case LessonStage.meet:
            await flow.choose(flow.card!.item.translation.text);
          case LessonStage.recall when flow.card!.item.sentence.text == mistakeOn:
            await flow.submit(flow.card!.words.reversed.toList());
            expect(flow.stage, LessonStage.located);
            await flow.submit(flow.card!.words);
          case LessonStage.recall:
            await flow.submit(flow.card!.words);
          default:
            flow.next();
        }
      }
    }

    Future<int> dueNow() async {
      phone.app.invalidate(todayProvider);
      return (await phone.app.read(todayProvider.future)).dueNow;
    }

    final lesson = phone.app.listen(lessonFlowProvider, (_, _) {});
    await finish(await phone.app.read(lessonFlowProvider.future), mistakeOn: 'İyi akşamlar.');
    lesson.close();
    final seen = <String, int>{'lesson end': await dueNow()};
    final end = now;
    for (final m in [2, 5, 11]) {
      now = end.add(Duration(minutes: m));
      seen['$m minutes'] = await dueNow();
    }
    final review = phone.app.listen(reviewFlowProvider, (_, _) {});
    await finish(await phone.app.read(reviewFlowProvider.future));
    review.close();
    seen['review end'] = await dueNow();
    now = now.add(const Duration(minutes: 11));
    seen['11 minutes after the review'] = await dueNow();
    expect(seen, {
      'lesson end': 0,
      '2 minutes': 0,
      '5 minutes': 0,
      '11 minutes': 5,
      'review end': 0,
      // The sentence that was missed has one more short step.
      '11 minutes after the review': 1,
    });
  });

  test('left after the five questions: the day counts, and the same five come back', () async {
    final phone = await open();
    addTearDown(phone.close);
    final lesson = phone.app.listen(lessonFlowProvider, (_, _) {});
    final flow = await phone.app.read(lessonFlowProvider.future);
    final met = [for (final c in flow.cards) c.item.id];
    while (flow.stage != LessonStage.recall) {
      flow.stage == LessonStage.meet ? await flow.choose(flow.card!.options.first) : flow.next();
    }
    lesson.close();
    await phone.app.pump();
    phone.app.invalidate(todayProvider);
    final v = await phone.app.read(todayProvider.future);
    // One answer makes a day (5.4), but a sentence starts at its recall round (5.8).
    expect((v.daysThisWeek, v.dueNow, v.dueNextThreeDays, v.unit!.started, v.newLeftToday), (1, 0, 0, 0, 5));

    final again = phone.app.listen(lessonFlowProvider, (_, _) {});
    expect([for (final c in (await phone.app.read(lessonFlowProvider.future)).cards) c.item.id], met);
    again.close();
  });

  test('a miss is kept even when the app is killed before the retry', () async {
    var phone = await open();
    final sub = phone.app.listen(lessonFlowProvider, (_, _) {});
    final flow = await phone.app.read(lessonFlowProvider.future);
    while (flow.stage != LessonStage.recall) {
      flow.stage == LessonStage.meet ? await flow.choose(flow.card!.options.first) : flow.next();
    }
    final missed = flow.card!.item.id;
    await flow.submit(['yanlış']);
    expect(flow.stage, LessonStage.located);
    // Killed here: nothing is disposed, a second app opens the same file.
    final killed = await LearnerRepository(LearnerDatabase(NativeDatabase(File('${dir.path}/learner.sqlite')))).loadAll();
    final log = killed.reviewLogs.where((l) => l.itemId == missed && l.grade != null).single;
    expect(log.grade!.name, 'again');
    sub.close();
    await phone.close();
  });
}
