// Today (spec 8): this week's rhythm, the reviews due now and in the next 3
// days, and the current unit as "X of Y". Every number comes from the view
// the engine built from saved answers; the screen adds none.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/data/repositories/content_repository.dart';
import 'package:spark_lingo/data/repositories/learner_repository.dart';
import 'package:spark_lingo/data/services/learner_database.dart';
import 'package:spark_lingo/design/seed_packet.dart';
import 'package:spark_lingo/features/today/today_screen.dart';
import 'package:spark_lingo/l10n/app_localizations.dart';

import '../support/today_fake.dart';

List<String> opened = [];

Widget _app(Future<TodayView> Function() view, {bool dark = false, String lang = 'en', bool rtl = false, bool disableAnimations = false, DateTime? now}) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: TodayScreen())),
      GoRoute(path: '/lesson', builder: (_, _) { opened.add('lesson'); return const Text('lesson'); }),
      GoRoute(path: '/review', builder: (_, _) { opened.add('review'); return const Text('review'); }),
    ],
  );
  return ProviderScope(
    overrides: [
      todayProvider.overrideWith((ref) => view()),
      if (now != null) clockProvider.overrideWithValue(() => now),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: seedPacketTheme(dark: dark),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        var c = child!;
        if (rtl) c = Directionality(textDirection: TextDirection.rtl, child: c);
        if (disableAnimations) c = MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: c);
        return c;
      },
    ),
  );
}

/// A tall phone, so every card is built without scrolling.
Future<void> _pump(WidgetTester tester, TodayView v, {bool dark = false, String lang = 'en', bool rtl = false}) async {
  if (tester.view.physicalSize == const Size(2400, 1800)) {
    tester.view.physicalSize = const Size(412, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(_app(() async => v, dark: dark, lang: lang, rtl: rtl));
  await tester.pumpAndSettle();
}

Finder _id(String id) => find.bySemanticsIdentifier(id);

class _NoContent extends Fake implements ContentRepository {}

class _NoLearner extends Fake implements LearnerRepository {}

void main() {
  setUp(() => opened = []);

  testWidgets('shows the numbers from the view, and only those', (tester) async {
    await _pump(tester, fakeToday());
    expect(find.text('Turkish'), findsOneWidget);
    expect(find.text('Wednesday, December 9, 2026'), findsOneWidget);
    expect(find.text('2 of 4'), findsOneWidget);
    expect(find.text('6 sentences to review'), findsOneWidget);
    expect(find.text('14 more in the next 3 days'), findsOneWidget);
    expect(find.text('Names and greetings'), findsOneWidget);
    expect(find.text('Sentences started: 5 of 25'), findsOneWidget);
    expect(find.text('10 new sentences left today'), findsOneWidget);
    // No percentage, streak or score anywhere.
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining(RegExp('streak', caseSensitive: false)), findsNothing);
  });

  testWidgets('the calendar draws each day as the engine marked it, in order', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, fakeToday());
    expect(find.bySemanticsLabel('Monday, December 7, 2026: practised'), findsOneWidget);
    expect(find.bySemanticsLabel('Tuesday, December 8, 2026: practised'), findsOneWidget);
    expect(find.bySemanticsLabel('Wednesday, December 9, 2026: to do this week'), findsOneWidget);
    expect(find.bySemanticsLabel('Thursday, December 10, 2026: to do this week'), findsOneWidget);
    expect(find.bySemanticsLabel('Friday, December 11, 2026: rest day'), findsOneWidget);
    expect(find.bySemanticsLabel('Sunday, December 13, 2026: rest day'), findsOneWidget);
    final mon = tester.getCenter(find.bySemanticsLabel(RegExp('^Monday')));
    final sun = tester.getCenter(find.bySemanticsLabel(RegExp('^Sunday')));
    expect(mon.dx, lessThan(sun.dx));
    handle.dispose();
  });

  testWidgets('practised squares are marigold; the count reads as one sentence', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, fakeToday());
    final fills = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((b) => b.decoration)
        .whereType<ShapeDecoration>()
        .where((d) => d.color == SeedPacket.light.marigold);
    expect(fills.length, greaterThanOrEqualTo(2)); // two days, plus the legend swatch
    expect(find.bySemanticsLabel(RegExp(r'Days practised this week\s+2 of 4')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Review is off with nothing due; Start a lesson opens a lesson', (tester) async {
    await _pump(tester, fakeToday(dueNow: 0, dueSoon: 0));
    expect(find.text('Nothing to review right now.'), findsOneWidget);
    expect(find.text('No more due in the next 3 days'), findsOneWidget);
    final review = tester.widget<FilledButton>(find.descendant(of: _id('today-review'), matching: find.byType(FilledButton)));
    expect(review.onPressed, isNull);
    await tester.scrollUntilVisible(_id('today-start-lesson'), 120, scrollable: find.byType(Scrollable).first);
    await tester.tap(_id('today-start-lesson'));
    await tester.pumpAndSettle();
    expect(opened, ['lesson']);
  });

  testWidgets('after the browser goes back, Today is fresh and opens a lesson again', (tester) async {
    var views = 0;
    await tester.pumpWidget(_app(() async {
      views++;
      return fakeToday();
    }));
    await tester.pumpAndSettle();
    for (final times in [1, 2]) {
      await tester.ensureVisible(_id('today-start-lesson'));
      await tester.pumpAndSettle();
      await tester.tap(_id('today-start-lesson'));
      await tester.pumpAndSettle();
      expect(opened, hasLength(times));
      // As a browser does it: the address changes, nothing is popped.
      GoRouter.of(tester.element(find.text('lesson'))).go('/');
      await tester.pumpAndSettle();
      expect(views, times + 1);
    }
  });

  testWidgets('Review opens the reviews when some are due', (tester) async {
    await _pump(tester, fakeToday());
    await tester.tap(_id('today-review'));
    await tester.pumpAndSettle();
    expect(opened, ['review']);
  });

  testWidgets('no lesson left today and a finished course say so plainly', (tester) async {
    await _pump(tester, fakeToday(newLeft: 0, lessonReady: false, unit: null));
    expect(find.text('No new sentences left today. Come back tomorrow.'), findsOneWidget);
    expect(find.text('You have started every sentence in this course.'), findsOneWidget);
    final start = tester.widget<OutlinedButton>(find.descendant(of: _id('today-start-lesson'), matching: find.byType(OutlinedButton)));
    expect(start.onPressed, isNull);
  });

  testWidgets('a course that cannot be opened offers to try again', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_app(() async {
      calls++;
      if (calls == 1) throw StateError('no file');
      return fakeToday();
    }));
    await tester.pumpAndSettle();
    expect(find.text('The course could not be opened.'), findsOneWidget);
    await tester.tap(_id('today-retry'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 4'), findsOneWidget);
  });

  testWidgets('a lesson opened again with the browser\'s Forward refreshes Today when it closes', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_app(() async {
      calls++;
      return fakeToday();
    }));
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(TodayScreen)));
    await tester.ensureVisible(_id('today-start-lesson'));
    await tester.pumpAndSettle();
    await tester.tap(_id('today-start-lesson'));
    await tester.pumpAndSettle();
    final lesson = router.routerDelegate.currentConfiguration;
    router.go('/');
    await tester.pumpAndSettle();
    final before = calls;
    router.restore(lesson); // what the browser does on Forward
    await tester.pumpAndSettle();
    expect(find.text('lesson'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('lesson'), findsNothing);
    expect(calls, before + 1);
  });

  testWidgets('Try again shows that it is working, and cannot be tapped twice', (tester) async {
    var calls = 0;
    final second = Completer<TodayView>();
    await tester.pumpWidget(_app(() async {
      if (++calls == 1) throw StateError('no');
      return second.future;
    }));
    await tester.pumpAndSettle();
    await tester.tap(_id('today-retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(_id('today-retry'), findsNothing);
    second.complete(fakeToday());
    await tester.pumpAndSettle();
    expect(find.text('2 of 4'), findsOneWidget);
  });

  testWidgets('a review that falls due while Today is open unlocks by itself', (tester) async {
    final now = DateTime(2026, 12, 9, 20);
    var calls = 0;
    await tester.pumpWidget(_app(() async {
      calls++;
      return calls == 1 ? fakeToday(dueNow: 0, nextReviewAt: now.add(const Duration(minutes: 10))) : fakeToday(dueNow: 5);
    }, now: now));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.descendant(of: _id('today-review'), matching: find.byType(FilledButton))).onPressed, isNull);
    await tester.pump(const Duration(minutes: 9));
    expect(calls, 1);
    await tester.pump(const Duration(minutes: 1, seconds: 2));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('5 sentences to review'), findsOneWidget);
  });

  testWidgets('saved progress that cannot be opened says so, and trying again opens it anew', (tester) async {
    var opens = 0;
    final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const Scaffold(body: TodayScreen()))]);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          contentRepositoryProvider.overrideWithValue(AsyncData(_NoContent())),
          learnerRepositoryProvider.overrideWith((ref) {
            opens++;
            return _NoLearner();
          }),
          todayProvider.overrideWith((ref) async {
            await ref.watch(contentRepositoryProvider.future);
            ref.read(learnerRepositoryProvider);
            if (opens == 1) throw const UnreadableProgress('no database');
            return fakeToday();
          }),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: seedPacketTheme(dark: false),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your saved progress could not be opened.'), findsOneWidget);
    await tester.tap(_id('today-retry'));
    await tester.pumpAndSettle();
    expect(opens, 2);
    expect(find.text('2 of 4'), findsOneWidget);
  });

  testWidgets('in German: German labels and the date in German', (tester) async {
    await _pump(tester, fakeToday(), lang: 'de');
    expect(find.text('Diese Woche'), findsOneWidget);
    expect(find.text('2 von 4'), findsOneWidget);
    expect(find.text('Türkisch'), findsOneWidget);
    expect(find.textContaining('Dezember'), findsOneWidget);
  });

  testWidgets('right to left: the week runs from the right', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, fakeToday(), rtl: true);
    final mon = tester.getCenter(find.bySemanticsLabel(RegExp('^Monday')));
    final sun = tester.getCenter(find.bySemanticsLabel(RegExp('^Sunday')));
    expect(mon.dx, greaterThan(sun.dx));
    handle.dispose();
    expect(tester.takeException(), isNull);
  });

  for (final dark in [false, true]) {
    testWidgets('meets the tap-target, label and contrast guidelines (${dark ? 'dark' : 'light'})', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, fakeToday(), dark: dark);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  for (final size in [const Size(320, 640), const Size(1000, 800)]) {
    testWidgets('fits ${size.width.toInt()} px wide at 200% text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      await _pump(tester, fakeToday());
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(_id('today-start-lesson'), 200, scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('practised squares carry an ink edge, so they stand out on white', (tester) async {
    await _pump(tester, fakeToday());
    final filled = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((b) => b.decoration)
        .whereType<ShapeDecoration>()
        .where((d) => d.color == SeedPacket.light.marigold);
    final ink = seedPacketTheme(dark: false).colorScheme.onSurface;
    for (final d in filled) {
      expect((d.shape as RoundedRectangleBorder).side.color, ink);
    }
  });

  testWidgets('day letters are never clipped at 200% text on a 320 px phone', (tester) async {
    tester.view.physicalSize = const Size(320, 1400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await _pump(tester, fakeToday());
    for (final letter in ['M', 'W', 'F']) {
      final text = find.text(letter).first;
      final box = tester.getRect(find.ancestor(of: text, matching: find.byType(AspectRatio)).first);
      final glyph = tester.getRect(text);
      expect(box.contains(glyph.topLeft) && box.contains(glyph.bottomRight), isTrue, reason: letter);
      final p = tester.renderObject<RenderParagraph>(find.descendant(of: text, matching: find.byType(RichText)).first);
      expect(p.didExceedMaxLines, isFalse);
    }
  });

  Future<void> fillToday(WidgetTester tester, {bool disableAnimations = false, bool reduceMotion = false}) async {
    var view = fakeToday();
    await tester.pumpWidget(_app(() async => view, disableAnimations: disableAnimations));
    await tester.pumpAndSettle();
    const p = DayMark.practised, t = DayMark.target, r = DayMark.rest;
    view = TodayView(
      courseId: view.courseId,
      targetLanguage: view.targetLanguage,
      today: view.today,
      week: [for (final (i, d) in view.week.indexed) (date: d.date, mark: [p, p, p, t, r, r, r][i])],
      daysThisWeek: 3,
      weeklyTarget: 4,
      dueNow: 6,
      dueNextThreeDays: 14,
      unit: view.unit,
      newLeftToday: 10,
      lessonReady: true,
      reduceMotion: reduceMotion,
    );
    final container = ProviderScope.containerOf(tester.element(find.byType(TodayScreen)));
    container.invalidate(todayProvider);
    await tester.pump(); // new data arrives
    await tester.pump(const Duration(milliseconds: 80));
  }

  double scaleOfWednesday(WidgetTester tester) => tester
      .widget<ScaleTransition>(find.ancestor(of: find.text('W'), matching: find.byType(ScaleTransition)).first)
      .scale
      .value;

  testWidgets('a day that fills settles once into place', (tester) async {
    await fillToday(tester);
    expect(scaleOfWednesday(tester), lessThan(1));
    await tester.pumpAndSettle();
    expect(scaleOfWednesday(tester), 1);
    // Monday was already filled: no motion.
    final mon = tester.widget<ScaleTransition>(find.ancestor(of: find.text('M'), matching: find.byType(ScaleTransition)).first);
    expect(mon.scale.value, 1);
  });

  testWidgets('no settle motion with the device or the app set to reduce motion', (tester) async {
    await fillToday(tester, disableAnimations: true);
    expect(scaleOfWednesday(tester), 1);
    await fillToday(tester, reduceMotion: true);
    expect(scaleOfWednesday(tester), 1);
  });
}
