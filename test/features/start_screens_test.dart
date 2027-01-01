// The first run (spec 3, 8): Welcome, the course picker, then the weekly
// rhythm after the first lesson. Through the app's own routes.
import 'dart:async';
import 'dart:ui' show CheckedState;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/locales.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/data/services/content_database.dart';
import 'package:spark_lingo/data/services/learner_database.dart' show UnreadableProgress;
import 'package:spark_lingo/design/seed_packet.dart';
import 'package:spark_lingo/features/lesson/lesson_end_view.dart';
import 'package:spark_lingo/features/start/course_picker_screen.dart';
import 'package:spark_lingo/l10n/app_localizations.dart';
import 'package:spark_lingo/main.dart';

import '../support/course_fake.dart';
import '../support/today_fake.dart';
import '../support/you_fake.dart';

Finder _id(String id) => find.bySemanticsIdentifier(id);

class _SlowCourse extends FakeCourse {
  final ready = Completer<String?>();
  @override
  Future<String?> build() => ready.future;
}

class _BrokenCourse extends FakeCourse {
  _BrokenCourse([this.broken = _always]);
  final bool Function() broken;
  static bool _always() => true;

  @override
  Future<String?> build() async => broken() ? throw const UnreadableProgress('broken') : null;
}

Future<void> _open(
  WidgetTester tester, {
  FakeCourse? course,
  FakeYou? you,
  Size size = const Size(412, 915),
  double text = 1,
  String lang = 'en',
  bool dark = false,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        uiLanguageProvider.overrideWithValue(lang),
        chosenCourseProvider.overrideWith(() => course ?? FakeCourse(null)),
        youProvider.overrideWith(() => you ?? FakeYou()),
        todayProvider.overrideWith((ref) async => fakeToday()),
        // The lesson itself has its own tests; here it only has to open.
        lessonFlowProvider.overrideWith((ref) async => throw const UnreadableContent('not in this test')),
      ],
      child: const SparkLingoApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

String _path(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).last)).routerDelegate.currentConfiguration.last.matchedLocation;

Future<void> _go(WidgetTester tester, String path) async {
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
  testWidgets('a new learner: Welcome, the course, then the first lesson', (tester) async {
    final course = FakeCourse(null);
    await _open(tester, course: course);
    expect(find.text('Spark Lingo'), findsOneWidget);
    expect(find.text('Learn a language from real sentences, a few minutes a day.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await _press(tester, 'welcome-start');
    expect(find.text('I speak'), findsOneWidget);
    expect(find.text('I want to learn'), findsOneWidget);
    expect(find.text('Türkçe'), findsOneWidget);
    expect(course.chosen, isEmpty, reason: 'looking is not choosing');
    await _press(tester, 'course-continue');
    expect(course.chosen, ['tr-en']);
    expect(_path(tester), '/lesson');
    // Leaving the lesson leads to Today, never back to Welcome.
    await _press(tester, 'lesson-close');
    expect(find.text('This week'), findsOneWidget);
  });

  testWidgets('back from the course picker is Welcome; back from the first lesson is Today', (tester) async {
    await _open(tester);
    await _press(tester, 'welcome-start');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(_id('welcome-start'), findsOneWidget);
    await _press(tester, 'welcome-start');
    await _press(tester, 'course-continue');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_path(tester), '/');
  });

  testWidgets('a course that cannot be saved says so and stays', (tester) async {
    final course = FakeCourse(null)..onChoose = () async => false;
    await _open(tester, course: course, size: const Size(320, 568), text: 2);
    await _press(tester, 'welcome-start');
    await _press(tester, 'course-continue');
    expect(find.text('Your choice could not be saved. Please try again.').hitTestable(), findsOneWidget);
    course.onChoose = () async => true;
    await _press(tester, 'course-continue');
    expect(_path(tester), '/lesson');
  });

  testWidgets('a double tap on Continue chooses once', (tester) async {
    final saving = Completer<bool>();
    final course = FakeCourse(null)..onChoose = () => saving.future;
    await _open(tester, course: course);
    await _press(tester, 'welcome-start');
    await tester.tap(_id('course-continue'));
    await tester.pump();
    await tester.tap(_id('course-continue'));
    saving.complete(true);
    await tester.pumpAndSettle();
    expect(course.chosen, hasLength(1));
  });

  testWidgets('a new learner cannot open another page by its address', (tester) async {
    await _open(tester);
    for (final path in ['/', '/you', '/lesson', '/rhythm']) {
      await _go(tester, path);
      expect(_path(tester), '/welcome', reason: path);
    }
  });

  testWidgets('a learner with a course never sees the first run again', (tester) async {
    await _open(tester, course: FakeCourse());
    expect(find.text('This week'), findsOneWidget);
    for (final path in ['/welcome', '/welcome/course']) {
      await _go(tester, path);
      expect(_path(tester), '/', reason: path);
    }
  });

  testWidgets('until saved progress is read, neither Welcome nor Today shows', (tester) async {
    final semantics = tester.ensureSemantics();
    final course = _SlowCourse();
    await _open(tester, course: course, settle: false);
    await tester.pump(const Duration(seconds: 1));
    expect(_id('welcome-start'), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    course.ready.complete(null);
    await tester.pumpAndSettle();
    expect(_id('welcome-start'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('progress that cannot be read never looks like a new start', (tester) async {
    await _open(tester, course: _BrokenCourse());
    expect(_id('welcome-start'), findsNothing);
    expect(_path(tester), '/');
  });

  testWidgets('"Try again" that finds a new learner opens Welcome', (tester) async {
    var broken = true;
    await _open(tester, course: _BrokenCourse(() => broken));
    expect(_path(tester), '/');
    broken = false;
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).last)).invalidate(chosenCourseProvider);
    await tester.pumpAndSettle();
    expect(_id('welcome-start'), findsOneWidget);
  });

  testWidgets('the weekly rhythm saves the choice and opens Today', (tester) async {
    final you = FakeYou(targetChosen: false);
    await _open(tester, course: FakeCourse(), you: you);
    await _go(tester, '/rhythm');
    expect(find.text('How many days a week do you want to practise?'), findsOneWidget);
    expect(find.text('You can change this later on “You”.'), findsOneWidget);
    await _press(tester, 'rhythm-target-6');
    expect(you.state.requireValue.targetChosen, isFalse, reason: 'saved by Continue, not before');
    await _press(tester, 'rhythm-continue');
    expect((you.state.requireValue.weeklyTarget, you.state.requireValue.targetChosen), (6, true));
    expect(_path(tester), '/');
  });

  testWidgets('a rhythm that cannot be saved says so; back still leads to Today', (tester) async {
    await _open(tester, course: FakeCourse(), you: FakeYou(saves: false, targetChosen: false));
    await _go(tester, '/rhythm');
    await _press(tester, 'rhythm-continue');
    expect(_path(tester), '/rhythm');
    expect(find.byTooltip('Back'), findsOneWidget, reason: 'an iPhone has no Back of its own');
    expect(find.text('Your choice could not be saved. Please try again.'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_path(tester), '/');
  });

  testWidgets('the weekly rhythm follows the first lesson, and is not asked twice or after reviews', (tester) async {
    for (final (review, chosen, opens) in [(false, false, '/rhythm'), (false, true, '/'), (true, false, '/')]) {
      final router = GoRouter(
        initialLocation: '/end',
        routes: [
          GoRoute(path: '/', builder: (_, _) => const SizedBox()),
          GoRoute(path: '/rhythm', builder: (_, _) => const SizedBox()),
          GoRoute(path: '/end', builder: (_, _) => Scaffold(body: LessonEndView(review: review, answered: 5))),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [youProvider.overrideWith(() => FakeYou(targetChosen: chosen))],
          child: Consumer(
            builder: (_, ref, _) {
              ref.watch(youProvider); // as the app root does
              return MaterialApp.router(
                routerConfig: router,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _press(tester, 'lesson-end-done');
      expect(router.routerDelegate.currentConfiguration.uri.path, opens, reason: 'review $review, chosen $chosen');
    }
  });

  testWidgets('with more courses, the learning list follows "I speak"', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [uiLanguageProvider.overrideWithValue('tr'), chosenCourseProvider.overrideWith(() => FakeCourse(null))],
        child: MaterialApp(
          theme: seedPacketTheme(dark: false),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CoursePickerScreen(courses: ['tr-en', 'es-en', 'en-tr']),
        ),
      ),
    );
    await tester.pumpAndSettle();
    bool on(String id) => tester.getSemantics(_id(id)).getSemanticsData().flagsCollection.isChecked == CheckedState.isTrue;
    expect(on('speak-tr'), isTrue, reason: 'the phone is in Turkish');
    expect(on('learn-en'), isTrue, reason: 'the only course for Turkish');
    expect(_id('learn-es'), findsNothing);
    await _press(tester, 'speak-en');
    expect(_id('learn-en'), findsNothing);
    expect(on('learn-tr') || on('learn-es'), isFalse, reason: 'with two courses the learner chooses');
    FilledButton go() => tester.widget(find.descendant(of: _id('course-continue'), matching: find.byType(FilledButton)));
    expect(go().onPressed, isNull);
    await _press(tester, 'learn-es');
    expect(go().onPressed, isNotNull);
    semantics.dispose();
  });

  testWidgets('every language fits a small phone, large text and landscape, in light and dark', (tester) async {
    for (final (size, text) in [(const Size(320, 568), 2.0), (const Size(640, 360), 2.0), (const Size(1000, 700), 1.0)]) {
      for (final lang in interfaceLanguages) {
        await _open(tester, size: size, text: text, lang: lang, dark: lang == 'ru');
        expect(tester.takeException(), isNull, reason: 'welcome $lang $size');
        await _press(tester, 'welcome-start');
        expect(tester.takeException(), isNull, reason: 'course $lang $size');
        await _press(tester, 'course-continue');
        await _go(tester, '/rhythm');
        await _press(tester, 'rhythm-target-7');
        expect(_id('rhythm-continue').hitTestable(), findsOneWidget, reason: '$lang $size');
        expect(tester.takeException(), isNull, reason: 'rhythm $lang $size');
      }
    }
  });

  testWidgets('Start and Continue are on screen without scrolling, also after a failed save in very large text', (tester) async {
    for (final (size, text) in [(const Size(640, 360), 1.0), (const Size(320, 568), 2.0), (const Size(667, 375), 3.1)]) {
      for (final lang in ['de', 'ru']) {
        await _open(tester, course: FakeCourse(null)..onChoose = () async => false, size: size, text: text, lang: lang);
        expect(_id('welcome-start').hitTestable(), findsOneWidget, reason: 'welcome $lang $size');
        await tester.tap(_id('welcome-start'));
        await tester.pumpAndSettle();
        await tester.tap(_id('course-continue'));
        await tester.pumpAndSettle();
        expect(_id('course-continue').hitTestable(), findsOneWidget, reason: 'course $lang $size');
        expect(tester.takeException(), isNull, reason: 'course $lang $size');
      }
    }
  });

  testWidgets('a screen reader hears each page and which list a language belongs to', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    expect(tester.getSemantics(find.text('Spark Lingo')), isSemantics(namesRoute: true, isHeader: true));
    await _press(tester, 'welcome-start');
    expect(tester.getSemantics(_id('speak-en')), isSemantics(label: 'English', hint: 'I speak', isChecked: true));
    expect(tester.getSemantics(_id('learn-tr')), isSemantics(label: 'Turkish\nTürkçe', hint: 'I want to learn', isChecked: true));
    semantics.dispose();
  });

  testWidgets('targets are large enough and labelled; the seedling is silent', (tester) async {
    final semantics = tester.ensureSemantics();
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await _open(tester);
    await check();
    await _press(tester, 'welcome-start');
    await check();
    await _press(tester, 'course-continue');
    await _go(tester, '/rhythm');
    await check();
    semantics.dispose();
  });
}
