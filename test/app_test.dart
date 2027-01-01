import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/design/seed_packet.dart';
import 'package:spark_lingo/main.dart';

import 'support/course_fake.dart';
import 'support/today_fake.dart';
import 'support/you_fake.dart';

Widget app({String lang = 'en'}) => ProviderScope(
      overrides: [
        uiLanguageProvider.overrideWithValue(lang),
        todayProvider.overrideWith((ref) async => fakeToday()), youProvider.overrideWith(FakeYou.new), chosenCourseProvider.overrideWith(FakeCourse.new),
      ],
      child: const SparkLingoApp(),
    );

void main() {
  testWidgets('boots on Today under the pine band, with the four tabs', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final bar = find.byType(NavigationBar);
    expect(bar, findsOneWidget);
    for (final tab in ['Today', 'Read', 'Progress', 'You']) {
      expect(find.descendant(of: bar, matching: find.text(tab)), findsOneWidget);
    }
    final title = find.descendant(of: find.byType(ColoredBox), matching: find.text('Today'));
    final band = tester.widget<ColoredBox>(find.ancestor(of: title.first, matching: find.byType(ColoredBox)).first);
    expect(band.color, SeedPacket.light.pine);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tab not built yet says so plainly, and Today comes back', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Progress')));
    await tester.pumpAndSettle();
    expect(find.text('This part of the app is not built yet.'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Today')));
    await tester.pumpAndSettle();
    expect(find.text('This week'), findsOneWidget);
  });

  testWidgets('fits a 320 px phone at 200% text', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('landscape at 200% text: the band scrolls away, nothing overflows', (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    for (final lang in ['en', 'fr', 'de', 'ru']) {
      await tester.pumpWidget(app(lang: lang));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: lang);
      await tester.scrollUntilVisible(find.bySemanticsIdentifier('today-start-lesson'), 200, scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull, reason: lang);
    }
  });

  testWidgets('tab labels are 13 px or larger', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    for (final tab in ['Today', 'Read', 'Progress', 'You']) {
      final text = tester.widget<Text>(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
      final style = DefaultTextStyle.of(tester.element(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)))).style.merge(text.style);
      expect(style.fontSize, greaterThanOrEqualTo(13), reason: tab);
    }
  });

  test('Android shows the app as "Spark Lingo" with its own icon', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:label="Spark Lingo"'));
    expect(File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml').existsSync(), isTrue);
  });
}
