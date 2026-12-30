// The real wiring behind the lesson screens (spec 5.8, owner 2026-12-22):
// the session is built from the learner's saved answers and the course, a
// lesson's choices come from its own unit, and answers change the summary.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/data/repositories/content_repository.dart';
import 'package:spark_lingo/data/repositories/learner_repository.dart';
import 'package:spark_lingo/data/services/content_database.dart';
import 'package:spark_lingo/data/services/gloss_database.dart';
import 'package:spark_lingo/data/services/learner_database.dart';
import 'package:spark_lingo/engine/review/review.dart';
import 'package:spark_lingo/engine/rhythm/rhythm.dart';

NativeDatabase _copy(String path) {
  final dir = Directory.systemTemp.createTempSync('spark_wiring');
  addTearDown(() => dir.deleteSync(recursive: true));
  return NativeDatabase(File(path).copySync('${dir.path}/copy.db'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProviderContainer container;
  late ContentRepository content;

  setUp(() async {
    final course = CourseDatabase(_copy('test/data/fixtures/tr-en.db'));
    final glosses = GlossDatabase(_copy('test/data/fixtures/tr-en-glosses.db'));
    addTearDown(course.close);
    addTearDown(glosses.close);
    content = await ContentRepository.open(course, glosses);
    final learner = LearnerDatabase(NativeDatabase.memory());
    addTearDown(learner.close);
    container = ProviderContainer(
      overrides: [
        learnerRepositoryProvider.overrideWithValue(LearnerRepository(learner)),
        contentRepositoryProvider.overrideWith((ref) async => content),
      ],
    );
    addTearDown(container.dispose);
  });

  test('a first lesson: five sentences in course order, choices from their own unit', () async {
    final sub = container.listen(lessonFlowProvider, (_, _) {});
    addTearDown(sub.close);
    final flow = await container.read(lessonFlowProvider.future);
    final order = await content.teachingOrder();
    expect([for (final c in flow.cards) c.item.id], order.take(5));
    final units = await content.units();
    for (final card in flow.cards) {
      final unit = units.firstWhere((u) => u.taught.contains(card.item.id));
      final unitTranslations = {
        for (final id in unit.taught) (await content.item(id))!.translation.text,
      };
      expect(card.options, contains(card.item.translation.text));
      expect(card.options.length, inInclusiveRange(2, 4));
      expect(unitTranslations.containsAll(card.options), isTrue, reason: card.item.id);
    }
  });

  test('answers saved by a lesson change Today: the day, the unit and what is due', () async {
    final today = todayProvider;
    final before = await container.read(today.future);
    expect(before.dueNow, 0);
    expect(before.lessonReady, isTrue);
    expect(before.daysThisWeek, 0);
    final units = await content.units();
    expect(before.unit, (goal: units.first.goal, started: 0, size: units.first.taught.length));

    final sub = container.listen(lessonFlowProvider, (_, _) {});
    final flow = await container.read(lessonFlowProvider.future);
    for (final card in flow.cards) {
      await flow.choose(card.item.translation.text);
      flow.next();
    }
    // One recall wrong twice (Again, due within minutes), the rest right.
    await flow.submit(['yanlış']);
    await flow.submit(['yanlış']);
    flow.next();
    while (flow.stage == LessonStage.recall) {
      await flow.submit(flow.card!.words);
      flow.next();
    }
    expect(flow.stage, LessonStage.done);
    sub.close();

    container.invalidate(today);
    final after = await container.read(today.future);
    expect(after.newLeftToday, before.newLeftToday - 5);
    // Today is filled, the five sentences have cards in their unit,
    // and the recall answered wrong twice is due again within 3 days.
    expect(after.daysThisWeek, 1);
    expect(after.week.where((d) => d.mark == DayMark.practised), hasLength(1));
    expect(after.unit!.started, 5);
    expect(after.dueNow + after.dueNextThreeDays, greaterThanOrEqualTo(1));
    final logs = (await container.read(learnerRepositoryProvider).loadAll()).reviewLogs;
    expect(logs, hasLength(10));
  });

  test('a sentence that left the course is never counted as due', () async {
    ReviewLog log(String item) => ReviewLog.answered(
      id: 'log-$item', courseId: 'tr-en', itemId: item, at: DateTime.utc(2026, 12, 1, 9), utcOffsetMinutes: 0,
      format: AnswerFormat.tiles, firstTryCorrect: true, retried: false, hintUsed: false, revealed: false, responseTimeMs: 1,
    );
    final kept = (await content.teachingOrder()).first;
    final repository = container.read(learnerRepositoryProvider);
    await repository.addReviewLog(log('999999999'));
    await repository.addReviewLog(log(kept));
    final sub = container.listen(reviewFlowProvider, (_, _) {});
    addTearDown(sub.close);
    final view = await container.read(todayProvider.future);
    final reviews = await container.read(reviewFlowProvider.future);
    expect(reviews.cards.map((c) => c.item.id), [kept]);
    expect(view.dueNow, reviews.total);
    // The answer itself is kept: it was earned.
    expect((await repository.snapshot()).reviewLogs, hasLength(2));
  });

  test('saved data is loaded once, and again after a change', () async {
    final repository = container.read(learnerRepositoryProvider);
    final first = await repository.snapshot();
    await container.read(todayProvider.future);
    expect(await repository.snapshot(), same(first));

    TargetChange change(String id) => TargetChange(id: id, weeklyTarget: 5, at: DateTime.utc(2026, 12, 1), utcOffsetMinutes: 0);
    await repository.addTargetChange(change('t1'));
    expect((await repository.snapshot()).targetChanges, hasLength(1));

    // Asked while a save is still running: it waits for the save.
    final saving = repository.addTargetChange(change('t2'));
    final during = repository.snapshot();
    await saving;
    expect((await during).targetChanges, hasLength(2));

    // A save that starts while a load is running never strands that load.
    await repository.addTargetChange(change('t3'));
    final loading = repository.snapshot();
    final later = repository.addTargetChange(change('t4'));
    await loading;
    await later;
    expect((await repository.snapshot()).targetChanges, hasLength(4));
  });
}
