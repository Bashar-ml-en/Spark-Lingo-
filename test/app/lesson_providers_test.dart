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

NativeDatabase _copy(String path) {
  final dir = Directory.systemTemp.createTempSync('spark_wiring');
  addTearDown(() => dir.deleteSync(recursive: true));
  return NativeDatabase(File(path).copySync('${dir.path}/copy.db'));
}

void main() {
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

  test('answers saved by a lesson change what the learner can do next', () async {
    final before = await container.read(sessionSummaryProvider.future);
    expect(before.due, 0);
    expect(before.lessonReady, isTrue);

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

    container.invalidate(sessionSummaryProvider);
    final after = await container.read(sessionSummaryProvider.future);
    expect(after.newLeft, before.newLeft - 5);
    final logs = (await container.read(learnerRepositoryProvider).loadAll()).reviewLogs;
    expect(logs, hasLength(10));
  });
}
