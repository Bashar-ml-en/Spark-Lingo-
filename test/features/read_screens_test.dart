// Read and the reader (spec 5.6, 8): the shelves with their honest share, what
// opens and what does not, and a word's meaning on request.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/core/content/course.dart' show CourseWord;
import 'package:spark_lingo/data/services/content_database.dart' show UnreadableContent;
import 'package:spark_lingo/main.dart';

import '../support/course_fake.dart';
import '../support/read_fake.dart';
import '../support/today_fake.dart';
import '../support/you_fake.dart';

Finder _id(String id) => find.bySemanticsIdentifier(id);

Future<void> _open(
  WidgetTester tester, {
  String path = '/read',
  String lang = 'en',
  Size size = const Size(412, 1600),
  double text = 1,
  Future<List<ShelfView>> Function()? shelves,
  ReaderView? Function(String id)? reader,
  Future<({CourseWord word, String source})?> Function()? word,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        uiLanguageProvider.overrideWithValue(lang),
        todayProvider.overrideWith((ref) async => fakeToday()),
        youProvider.overrideWith(FakeYou.new),
        chosenCourseProvider.overrideWith(FakeCourse.new),
        readProvider.overrideWith((ref) => shelves == null ? fakeShelves : shelves()),
        readerProvider.overrideWith((ref, id) async => reader == null ? fakeReader : reader(id)),
        wordProvider.overrideWith((ref, id) async => word == null ? fakeWord : await word()),
      ],
      child: const SparkLingoApp(),
    ),
  );
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.byType(Scaffold).last)).go(path);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, String id) async {
  await tester.ensureVisible(_id(id));
  await tester.pumpAndSettle();
  await tester.tap(_id(id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('each shelf shows the share of its words known, rounded down, and what opens it', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    for (final said in ['98% of words known', '95% of words known', '71% of words known', 'Easy read', 'Opens at 95%', '33 sentences']) {
      expect(find.text(said), findsOneWidget, reason: said);
    }
    expect(find.textContaining('not a reading level'), findsOneWidget);
    expect(find.textContaining('You know a word when'), findsOneWidget);
    expect(
      tester.getSemantics(_id('shelf-home')),
      isSemantics(label: 'At home\n32 sentences\n71% of words known\nOpens at 95%', isButton: false, hasTapAction: false),
    );
    expect(tester.getSemantics(_id('shelf-family')), isSemantics(isButton: true, hasTapAction: true));
    semantics.dispose();
  });

  testWidgets('an open shelf opens the reader, Back returns; a closed one stays shut', (tester) async {
    await _open(tester);
    await _press(tester, 'shelf-home');
    expect(find.byTooltip('Back'), findsNothing);
    await _press(tester, 'shelf-food-and-drink');
    expect(find.text('I\'d like a coffee, please.'), findsNothing);
    expect(_id('meaning-6035057'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(_id('shelf-family'), findsOneWidget);
  });

  testWidgets('the numbers are read again when the learner comes back to Read', (tester) async {
    var asked = 0;
    await _open(
      tester,
      shelves: () async {
        asked++;
        return fakeShelves;
      },
    );
    final first = asked;
    final router = GoRouter.of(tester.element(find.byType(Scaffold).last));
    router.go('/');
    await tester.pumpAndSettle();
    router.go('/read');
    await tester.pumpAndSettle();
    expect(asked, first + 1);
    await _press(tester, 'shelf-family');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(asked, first + 2, reason: 'after the reader');
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect(asked, first + 3, reason: 'after another app');
  });

  testWidgets('a course without shelves says so, and an error can be tried again', (tester) async {
    await _open(tester, shelves: () async => const []);
    expect(find.text('This course has no reading shelves yet.'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    await _open(tester, shelves: () async => throw const UnreadableContent('gone'));
    expect(_id('read-retry'), findsOneWidget);
  });

  testWidgets('a link to a closed or unknown shelf shows nothing of it', (tester) async {
    await _open(tester, path: '/read/home', reader: (_) => null);
    expect(find.text('This shelf is not open.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(_id('shelf-home'), findsOneWidget);
  });

  testWidgets('the translation and both authors come on request, one sentence at a time', (tester) async {
    await _open(tester, path: '/read/food-and-drink');
    final semantics = tester.ensureSemantics();
    expect(tester.getSemantics(_id('meaning-6035057')), isSemantics(label: 'Show meaning', isButton: true, hasExpandedState: true, isExpanded: false, hasTapAction: true));
    await _press(tester, 'meaning-6035057');
    expect(tester.getSemantics(_id('meaning-6035057')), isSemantics(label: 'Hide meaning', isButton: true, hasExpandedState: true, isExpanded: true, hasTapAction: true));
    semantics.dispose();
    final said = find.text("I'd like a coffee, please.");
    expect(said, findsOneWidget);
    expect(tester.getTopLeft(said).dy, greaterThan(tester.getTopLeft(_id('meaning-6035057')).dy), reason: 'read after its button');
    expect(find.text('Tom drank some water.'), findsNothing);
    expect(find.text('Sentence by yazar (#6035057), translation by writer (#1), from Tatoeba'), findsOneWidget);
    await _press(tester, 'meaning-6035057');
    expect(find.text("I'd like a coffee, please."), findsNothing);
  });

  testWidgets('a tapped word shows its meaning and where it is from; a name has none', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, path: '/read/food-and-drink');
    expect(_id('word-2048691-0'), findsNothing, reason: 'Tom is a name');
    expect(
      tester.getSemantics(_id('word-6035057-1')),
      isSemantics(label: 'istiyorum,', hint: 'Shows its meaning', isButton: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel('Tom biraz su içti.'), findsOneWidget);
    await _press(tester, 'word-6035057-0');
    expect(find.text('kahve'), findsOneWidget);
    expect(find.text('coffee'), findsOneWidget);
    expect(find.text('Meaning from English Wiktionary'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a word without a meaning says so', (tester) async {
    await _open(
      tester,
      path: '/read/food-and-drink',
      word: () async => (word: const CourseWord(lemma: 'kahve', meanings: []), source: 'English Wiktionary'),
    );
    await _press(tester, 'word-6035057-0');
    expect(find.text('The dictionary has no meaning for this word.'), findsOneWidget);
    expect(find.textContaining('English Wiktionary'), findsNothing);
  });

  testWidgets('everything fits in every language, on a small phone and sideways with large text', (tester) async {
    for (final lang in ['de', 'en', 'es', 'fr', 'id', 'it', 'nl', 'pt', 'ru', 'sv', 'tr']) {
      for (final size in [const Size(320, 568), const Size(640, 360)]) {
        await _open(tester, lang: lang, size: size, text: 2);
        expect(tester.takeException(), isNull, reason: 'read $lang $size');
        await _open(tester, path: '/read/food-and-drink', lang: lang, size: size, text: 2);
        await _press(tester, 'meaning-6035057');
        await _press(tester, 'word-6035057-0');
        expect(tester.takeException(), isNull, reason: 'reader $lang $size');
      }
    }
  });

  testWidgets('targets are large enough and text has contrast, light and dark', (tester) async {
    // The real letters: the test font's are so wide that no word is too small.
    final bitter = await tester.runAsync(() => File('assets/fonts/Bitter-wght.ttf').readAsBytes());
    await (FontLoader('Bitter')..addFont(Future.value(ByteData.sublistView(bitter!)))).load();
    final semantics = tester.ensureSemantics();
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    for (final brightness in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      for (final path in ['/read', '/read/food-and-drink']) {
        await _open(tester, path: path);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: '$path $brightness');
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: '$path $brightness');
        await expectLater(tester, meetsGuideline(textContrastGuideline), reason: '$path $brightness');
      }
    }
    semantics.dispose();
  });
}
