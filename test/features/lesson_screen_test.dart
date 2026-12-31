// The lesson and review screens (spec 3, 5.2, 8, 10): the whole lesson can be
// done by tapping, a mistake is located in umber and retried, the end shows
// only the number answered, and the screens pass the platform's a11y checks
// at the largest text, in dark mode, right to left and wide.
import 'dart:ui' show SemanticsAction;

import 'package:flutter/rendering.dart' show SemanticsData, SemanticsNode;
import 'package:flutter/services.dart' show SystemChrome;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/core/content/course.dart';
import 'package:spark_lingo/design/seed_packet.dart';
import 'package:spark_lingo/engine/review/review.dart';
import 'package:spark_lingo/features/lesson/lesson_screen.dart';
import 'package:spark_lingo/l10n/app_localizations.dart';

CourseItem _item(int id, String text, String translation) => CourseItem(
  id: '$id',
  sentence: CreditedText(sentenceId: id, text: text, author: 'writer', licence: 'CC BY 2.0 FR'),
  translation: CreditedText(sentenceId: id + 1000, text: translation, author: 'translator', licence: 'CC BY 2.0 FR'),
  tokens: [
    for (final m in RegExp(r"[\p{L}\p{N}']+|[^\s\p{L}\p{N}']", unicode: true).allMatches(text))
      SentenceToken(start: m.start, end: m.end, wordId: null, affixes: const []),
  ],
);

final _items = [
  _item(1, 'Herkes memnundu.', 'Everyone was satisfied.'),
  _item(2, 'Nasıl bildin?', 'How did you know?'),
];

late List<ReviewLog> saved;

/// As the app's storage does: a retry completes the saved miss.
Future<void> _keep(ReviewLog log) async => saved
  ..removeWhere((l) => l.id == log.id)
  ..add(log);

LessonFlow _lesson() => LessonFlow(
  courseId: 'tr-en',
  cards: lessonCards(_items, {for (final i in _items) i.id: _items}, 'tr-en'),
  isNewLesson: true,
  save: _keep,
);

LessonFlow _review(AnswerFormat format) => LessonFlow(
  courseId: 'tr-en',
  cards: reviewCards([(_items[1], format)], const {}, 'tr-en'),
  isNewLesson: false,
  save: _keep,
);

Widget _app({required bool review, required LessonFlow flow, bool dark = false, String lang = 'en', Locale? locale, bool rtl = false}) {
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('home'))),
      GoRoute(path: '/start', builder: (context, _) => LessonScreen(review: review)),
    ],
  );
  return ProviderScope(
    overrides: [
      lessonFlowProvider.overrideWith((ref) async => flow),
      reviewFlowProvider.overrideWith((ref) async => flow),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: seedPacketTheme(dark: dark),
      locale: locale ?? Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // No interface language is right to left yet (spec 12 adds them), so
      // the layout is checked by forcing the direction.
      builder: rtl ? (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!) : null,
    ),
  );
}

/// Scrolls the lesson until [finder] is built and on screen, then taps it.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 120, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapId(WidgetTester tester, String id) => _tap(tester, find.bySemanticsIdentifier(id));

Future<void> _build(WidgetTester tester, List<String> words) async {
  for (final w in words) {
    await _tap(tester, find.descendant(of: find.bySemanticsIdentifier(RegExp(r'^bank-tile-')), matching: find.text(w)).first);
  }
  await _tapId(tester, 'recall-check');
}

void main() {
  setUp(() => saved = []);

  testWidgets('a whole lesson by tapping: meet, choose, build, end', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(review: false, flow: _lesson()));
    await tester.pumpAndSettle();

    for (final item in _items) {
      expect(find.text(item.sentence.text), findsOneWidget);
      expect(find.text('Sentence by writer, translation by translator, from Tatoeba'), findsOneWidget);
      await _tap(tester, find.text(item.translation.text));
      await tester.scrollUntilVisible(find.text('Right.'), 120, scrollable: find.byType(Scrollable).first);
      expect(find.text('Right.'), findsOneWidget);
      await _tapId(tester, 'lesson-continue');
    }
    for (final item in _items) {
      expect(find.text(item.translation.text), findsOneWidget);
      await _build(tester, item.tokens.map(item.surface).where((w) => RegExp(r'\p{L}', unicode: true).hasMatch(w)).toList());
      expect(find.text('Right.'), findsOneWidget);
      await _tapId(tester, 'lesson-continue');
    }
    expect(find.text('Lesson done'), findsOneWidget);
    expect(find.text('You answered 2 sentences this session.'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(saved, hasLength(4));
    await _tapId(tester, 'lesson-end-done');
    expect(find.text('home'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the phone\'s clock stays light on the pine band, in light mode too', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 72);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(review: false, flow: _lesson()));
    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('a wrong order is located in umber, retried once, then right', (tester) async {
    await tester.pumpWidget(_app(review: true, flow: _review(AnswerFormat.tiles)));
    await tester.pumpAndSettle();
    await _build(tester, ['bildin', 'Nasıl']);
    expect(find.text('Look again at the marked word. One more try.'), findsOneWidget);
    final marked = tester.widget<OutlinedButton>(
      find.descendant(of: find.bySemanticsIdentifier('answer-tile-0'), matching: find.byType(OutlinedButton)),
    );
    expect(marked.style!.side!.resolve({})!.color, SeedPacket.light.umber);
    // Send both back and lay them right.
    await _tapId(tester, 'recall-start-over');
    await _build(tester, ['Nasıl', 'bildin']);
    expect(find.text('Right.'), findsOneWidget);
    expect(saved.single.retried, isTrue);
  });

  testWidgets('a one-word sentence shows wrong tiles; a wrong one is marked, then the right one is accepted', (tester) async {
    final word = _item(9, 'Merhaba.', 'Hi.');
    final flow = LessonFlow(
      courseId: 'tr-en',
      cards: reviewCards([(word, AnswerFormat.tiles)], {word.id: [word, ..._items]}, 'tr-en'),
      isNewLesson: false,
      save: _keep,
    );
    await tester.pumpWidget(_app(review: true, flow: flow));
    await tester.pumpAndSettle();
    expect(find.bySemanticsIdentifier(RegExp(r'^bank-tile-')), findsNWidgets(3));
    await _build(tester, ['Nasıl']);
    expect(find.text('Look again at the marked word. One more try.'), findsOneWidget);
    await _tapId(tester, 'recall-start-over');
    await _build(tester, ['Merhaba']);
    expect(find.text('Right.'), findsOneWidget);
    expect((saved.single.grade!.name, saved.single.firstTryCorrect), ('hard', false), reason: 'right on the retry (spec 5.2)');
  });

  testWidgets('the mark disappears once the answer changes, and Check stays put', (tester) async {
    await tester.pumpWidget(_app(review: true, flow: _review(AnswerFormat.tiles)));
    await tester.pumpAndSettle();
    Finder umberTiles() => find.byWidgetPredicate(
      (w) => w is OutlinedButton && w.style?.side?.resolve({})?.color == SeedPacket.light.umber,
    );
    await _build(tester, ['bildin', 'Nasıl']);
    expect(umberTiles(), findsOneWidget);
    await _tapId(tester, 'recall-start-over');
    expect(umberTiles(), findsNothing, reason: 'found in the browser: the old mark stayed on new tiles');
    final before = tester.getTopLeft(find.bySemanticsIdentifier('recall-check'));
    await _tap(tester, find.descendant(of: find.bySemanticsIdentifier(RegExp(r'^bank-tile-')), matching: find.text('Nasıl')));
    expect(umberTiles(), findsNothing);
    await _tap(tester, find.descendant(of: find.bySemanticsIdentifier(RegExp(r'^bank-tile-')), matching: find.text('bildin')));
    expect(tester.getTopLeft(find.bySemanticsIdentifier('recall-check')), before, reason: 'found in the browser: Check moved up as the bank emptied');
  });

  testWidgets('a wrong pick is marked in umber beside the right meaning', (tester) async {
    await tester.pumpWidget(_app(review: false, flow: _lesson()));
    await tester.pumpAndSettle();
    await _tap(tester, find.text(_items[1].translation.text));
    Color? border(String text) => tester
        .widget<OutlinedButton>(find.ancestor(of: find.text(text), matching: find.byType(OutlinedButton)))
        .style!
        .side!
        .resolve({})!
        .color;
    expect(border(_items[1].translation.text), SeedPacket.light.umber);
    expect(border(_items[0].translation.text), seedPacketTheme(dark: false).colorScheme.onSurface);
    expect(find.text('Not this one. The right meaning is marked.'), findsOneWidget);
    final handle = tester.ensureSemantics();
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp('Right meaning')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a tile is one screen-reader stop that can be tapped, marked or not', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(review: true, flow: _review(AnswerFormat.tiles)));
    await tester.pumpAndSettle();
    await _build(tester, ['bildin', 'Nasıl']);
    // What a screen reader announces: the node the tile's parts merge into.
    SemanticsData stop(String label) {
      SemanticsNode n = tester.getSemantics(find.bySemanticsLabel(label));
      while (n.isMergedIntoParent) {
        n = n.parent!;
      }
      return n.getSemanticsData();
    }

    for (final label in ['bildin: look again', 'Nasıl']) {
      final data = stop(label);
      expect(data.label, label);
      expect(data.hint, 'Remove from your answer');
      expect(data.hasAction(SemanticsAction.tap), isTrue);
    }
    handle.dispose();
  });

  testWidgets('typing: a missing last word is marked and named', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(review: true, flow: _review(AnswerFormat.typing)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Nasıl');
    await _tapId(tester, 'recall-check');
    expect(find.bySemanticsLabel('A word is missing here'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('typing: a missed retry shows the sentence', (tester) async {
    await tester.pumpWidget(_app(review: true, flow: _review(AnswerFormat.typing)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'nasil bildin');
    await _tapId(tester, 'recall-check');
    expect(find.text('nasil: look again'), findsNothing); // the label is for screen readers
    await tester.enterText(find.byType(TextField), 'nasil bildin');
    await _tapId(tester, 'recall-check');
    expect(find.text('Here is the sentence. It will come back soon.'), findsOneWidget);
    expect(find.text('Nasıl bildin?'), findsOneWidget);
    expect(saved.single.revealed, isTrue);
  });

  testWidgets('nothing due says so and closes', (tester) async {
    await tester.pumpWidget(_app(review: true, flow: LessonFlow(courseId: 'tr-en', cards: const [], isNewLesson: false, save: (_) async {})));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to review right now.'), findsOneWidget);
  });

  for (final (name, dark, scale, size, locale) in [
    ('light, phone', false, 1.0, const Size(390, 844), const Locale('en')),
    ('dark, largest text, small phone', true, 2.0, const Size(320, 700), const Locale('en')),
    ('right to left, wide', false, 1.3, const Size(1000, 800), const Locale('en')),
    ('German, largest text', false, 2.0, const Size(360, 780), const Locale('de')),
  ]) {
    testWidgets('meets the a11y guidelines: $name', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      final rtl = name.startsWith('right');
      await tester.pumpWidget(_app(review: false, flow: _lesson(), dark: dark, locale: locale, rtl: rtl));
      await tester.pumpAndSettle();
      Future<void> check() async {
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      if (rtl) expect(Directionality.of(tester.element(find.byType(ListView))), TextDirection.rtl);
      await check(); // meet
      await _tap(tester, find.text(_items[0].translation.text));
      await check(); // chosen
      await _tapId(tester, 'lesson-continue');
      await _tap(tester, find.text(_items[1].translation.text));
      await _tapId(tester, 'lesson-continue');
      await _build(tester, ['memnundu', 'Herkes']);
      await check(); // located
      if (size.width > 600) {
        expect(tester.getSize(find.byType(ListView)).width, lessThanOrEqualTo(560));
      }
      handle.dispose();
    });
  }
}
