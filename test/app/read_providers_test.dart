// The real wiring behind Read (spec 5.6): coverage comes from the learner's
// own answers, endings included, and a closed shelf cannot be read by a link.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/data/repositories/content_repository.dart';
import 'package:spark_lingo/data/repositories/learner_repository.dart';
import 'package:spark_lingo/data/services/content_database.dart';
import 'package:spark_lingo/data/services/gloss_database.dart';
import 'package:spark_lingo/data/services/learner_database.dart';
import 'package:spark_lingo/engine/fsrs/rating.dart';
import 'package:spark_lingo/engine/review/review.dart';

import '../support/course_fake.dart';
import '../support/shelf_sql.dart';
import '../support/shipped_course.dart';
import '../support/temp_dir.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final start = DateTime.utc(2027, 1, 4, 9);
  late DateTime now;
  late ProviderContainer container;
  late LearnerRepository learner;
  late ContentRepository content;
  late List<String> order;

  Future<ContentRepository> course(String? sql) async {
    NativeDatabase copy(String name, [String? change]) => NativeDatabase(
      File('test/data/fixtures/$name.db').copySync('${tempDir()}/copy.db'),
      setup: (db) => change == null ? null : db.execute(change),
    );
    final c = CourseDatabase(copy('tr-en', sql));
    final g = GlossDatabase(copy('tr-en-glosses'));
    addTearDown(c.close);
    addTearDown(g.close);
    return ContentRepository.open(c, g);
  }

  setUp(() async {
    now = start;
    // Every sentence of the file: 101 words.
    order = [for (final u in await (await course(null)).units()) ...[...u.taught, ...u.tasks]];
    content = await course('${shelfSql(order, id: 'long')}; ${shelfSql([], id: 'short', n: 2)}');
    final db = LearnerDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    learner = LearnerRepository(db);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        clockProvider.overrideWithValue(() => now),
        learnerRepositoryProvider.overrideWithValue(learner),
        contentRepositoryProvider.overrideWith((ref) async => content),
        chosenCourseProvider.overrideWith(FakeCourse.new),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<void> answer(Iterable<String> ids, DateTime at) async {
    for (final (i, id) in ids.indexed) {
      await learner.saveAnswer(
        ReviewLog(
          id: '${at.millisecondsSinceEpoch}-$i',
          courseId: 'tr-en',
          itemId: id,
          at: at.add(Duration(seconds: i)),
          utcOffsetMinutes: 0,
          format: AnswerFormat.tiles,
          firstTryCorrect: true,
          retried: false,
          hintUsed: false,
          revealed: false,
          responseTimeMs: 1000,
          grade: Rating.good,
        ),
      );
    }
  }

  test('a new learner knows nothing; a shelf under 100 words is never shown', () async {
    final shelves = await container.read(readProvider.future);
    expect(shelves.map((s) => s.id), ['long']);
    expect(shelves.single.words, greaterThanOrEqualTo(100));
    expect((shelves.single.knownWords, shelves.single.isOpen), (0, false));
    expect(await container.read(readerProvider('long').future), isNull);
    expect(await container.read(readerProvider('nothing').future), isNull);
  });

  test('words remembered more than a day later open the shelf', () async {
    final ids = order;
    await answer(ids, start);
    now = start.add(const Duration(hours: 1));
    expect((await container.read(readProvider.future)).single.knownWords, 0, reason: 'a day has not passed');
    await answer(ids, start.add(const Duration(days: 2)));
    now = start.add(const Duration(days: 2, hours: 1));
    container.invalidate(readProvider);
    final shelf = (await container.read(readProvider.future)).single;
    expect((shelf.percent, shelf.isOpen, shelf.isEasy), (100, true, true));
    final reader = (await container.read(readerProvider('long').future))!;
    expect([for (final i in reader.items) i.id], ids);
    expect(reader.language, 'tr');
  });

  test('some sentences remembered is a share, never an open shelf', () async {
    final ids = order.take(10).toList();
    await answer(ids, start);
    await answer(ids, start.add(const Duration(days: 2)));
    now = start.add(const Duration(days: 2, hours: 1));
    final shelf = (await container.read(readProvider.future)).single;
    expect(shelf.knownWords, inExclusiveRange(0, shelf.words));
    expect(shelf.isOpen, isFalse);
  });

  test('a learned one-word sentence that moved to a shelf still gets wrong tiles in review', () async {
    final id = order.last;
    // The fixture has no one-word sentence, so this one keeps its first word only.
    content = await course('DELETE FROM token WHERE item_id = $id AND n > 0; DELETE FROM unit_item WHERE item_id = $id; ${shelfSql([id])}');
    expect(needsWrongTiles((await content.item(id))!), isTrue);
    await answer([id], start);
    now = start.add(const Duration(days: 30));
    final sub = container.listen(reviewFlowProvider, (_, _) {});
    addTearDown(sub.close);
    final flow = await container.read(reviewFlowProvider.future);
    expect(flow.cards.single.item.id, id);
    expect(flow.cards.single.tiles.length, greaterThan(1));
  });

  testWidgets('Try again on Read opens a course file that could not be opened before', (tester) async {
    var broken = true;
    final app = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        learnerRepositoryProvider.overrideWithValue(learner),
        contentRepositoryProvider.overrideWith((ref) async => broken ? throw const UnreadableContent('gone') : content),
        chosenCourseProvider.overrideWith(FakeCourse.new),
      ],
    );
    addTearDown(app.dispose);
    late WidgetRef widget;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: app,
      child: Consumer(builder: (_, ref, _) {
        widget = ref;
        ref.watch(readProvider);
        return const SizedBox();
      }),
    ));
    await tester.runAsync(() => expectLater(app.read(readProvider.future), throwsA(isA<UnreadableContent>())));
    broken = false;
    openAgain(widget);
    await tester.pump();
    final shelves = await tester.runAsync(() => app.read(readProvider.future));
    expect(shelves!.single.id, 'long');
  });

  test('Read lists every shelf of the course the app ships, closed to a new learner', () async {
    content = await openShippedCourse(tempDir(), addTearDown);
    final onRead = await container.read(readProvider.future);
    expect([for (final s in onRead) s.id], [for (final s in await content.shelves()) s.id]);
    expect(onRead.where((s) => s.isOpen), isEmpty);
  });

  test('a word comes with its dictionary', () async {
    final item = (await content.item(order.first))!;
    final id = item.tokens.firstWhere((t) => t.wordId != null).wordId!;
    final found = (await container.read(wordProvider(id).future))!;
    expect(found.word.lemma, isNotEmpty);
    expect(found.source, (await content.glossCredits())['source']);
    expect(await container.read(wordProvider('none').future), isNull);
  });
}
