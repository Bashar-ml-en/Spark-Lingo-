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
