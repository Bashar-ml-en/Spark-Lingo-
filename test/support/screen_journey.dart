// A learner's first evening, done with taps on the real screens: Welcome,
// the course, a lesson with one mistake, the weekly rhythm, the app closed,
// the app opened later, the reviews.
// Runs on an Android emulator (integration_test/journey_test.dart).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/main.dart';

Finder _id(String id) => find.bySemanticsIdentifier(id);

/// Waits in real time until [finder] is on screen, as a learner would.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  final end = DateTime.now().add(const Duration(seconds: 60));
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) fail('never appeared: $finder');
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, String id) async {
  final target = _id(id);
  await tester.pumpAndSettle();
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(target, 120, scrollable: find.byType(Scrollable).last);
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Lays [words] with the tiles on screen.
Future<void> _lay(WidgetTester tester, LessonCard card, List<String> words) async {
  final used = <int>{};
  for (final w in words) {
    final i = [for (var i = 0; i < card.tiles.length; i++) i].firstWhere((i) => !used.contains(i) && card.tiles[i] == w);
    used.add(i);
    await _tap(tester, 'bank-tile-$i');
  }
}

Future<void> _checkAnswer(WidgetTester tester, LessonFlow flow, LessonStage expected) async {
  await _tap(tester, 'recall-check');
  final end = DateTime.now().add(const Duration(seconds: 20));
  while (flow.busy || flow.stage == LessonStage.recall) {
    if (DateTime.now().isAfter(end)) fail('the answer was never checked');
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(flow.stage, expected);
}

LessonFlow _flow(WidgetTester tester, FutureProvider<LessonFlow> provider) =>
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).last)).read(provider).requireValue;

bool _reviewOn(WidgetTester tester) =>
    tester.widget<FilledButton>(find.descendant(of: _id('today-review'), matching: find.byType(FilledButton))).onPressed != null;

Future<void> screenJourney(WidgetTester tester, {List<Override> overrides = const []}) async {
  Widget app(Duration later) => ProviderScope(
    key: ValueKey(later),
    retry: (_, _) => null,
    overrides: [
      uiLanguageProvider.overrideWithValue('en'),
      clockProvider.overrideWithValue(() => DateTime.now().add(later)),
      ...overrides,
    ],
    child: const SparkLingoApp(),
  );

  await tester.pumpWidget(app(Duration.zero));
  await _waitFor(tester, _id('welcome-start'));
  await _tap(tester, 'welcome-start');
  await _tap(tester, 'course-continue');
  await _waitFor(tester, _id('choice-0'));
  final flow = _flow(tester, lessonFlowProvider);
  while (flow.stage == LessonStage.meet) {
    final card = flow.card!;
    await _tap(tester, 'choice-${card.options.indexOf(card.item.translation.text)}');
    await _waitFor(tester, _id('lesson-continue'));
    await _tap(tester, 'lesson-continue');
  }
  // One mistake, on the first sentence of more than one word: the last word
  // is left out, then put right.
  var mistakes = 0;
  while (flow.stage == LessonStage.recall) {
    final card = flow.card!;
    if (mistakes == 0 && card.words.length > 1) {
      mistakes++;
      await _lay(tester, card, card.words.sublist(0, card.words.length - 1));
      await _checkAnswer(tester, flow, LessonStage.located);
      await _tap(tester, 'recall-start-over');
    }
    await _lay(tester, card, card.words);
    await _checkAnswer(tester, flow, LessonStage.right);
    await _tap(tester, 'lesson-continue');
  }
  expect(mistakes, 1);
  expect(flow.stage, LessonStage.done);
  await _tap(tester, 'lesson-end-done');

  // The weekly rhythm is asked once, after the first lesson.
  await _waitFor(tester, _id('rhythm-target-6'));
  await _tap(tester, 'rhythm-target-6');
  await _tap(tester, 'rhythm-continue');
  await _waitFor(tester, find.text('1 of 6'));
  await _waitFor(tester, find.text('Sentences started: 5 of 20'));
  expect(_reviewOn(tester), isFalse);

  // On You the learner chooses five days a week; Today follows at once.
  await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('You')));
  await _waitFor(tester, _id('you-target-5'));
  await _tap(tester, 'you-target-5');
  await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Today')));
  await _waitFor(tester, find.text('1 of 5'));

  // The app is closed, and opened again eleven minutes later.
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpWidget(app(const Duration(minutes: 11)));
  await _waitFor(tester, _id('today-review'));
  expect(find.text('Sentences started: 5 of 20'), findsOneWidget);
  expect(find.text('1 of 5'), findsOneWidget);
  expect(_reviewOn(tester), isTrue);

  await _tap(tester, 'today-review');
  await _waitFor(tester, _id('recall-check'));
  final reviews = _flow(tester, reviewFlowProvider);
  expect(reviews.total, 5);
  while (reviews.stage == LessonStage.recall) {
    await _lay(tester, reviews.card!, reviews.card!.words);
    await _checkAnswer(tester, reviews, LessonStage.right);
    await _tap(tester, 'lesson-continue');
  }
  await _tap(tester, 'lesson-end-done');
  await _waitFor(tester, _id('today-review'));
  await tester.pumpAndSettle();
  expect(_reviewOn(tester), isFalse);
}
