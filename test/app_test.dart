import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/data/ui_strings.dart';
import 'package:spark_lingo/design/tab_bar.dart';
import 'package:spark_lingo/design/tokens.dart';
import 'package:spark_lingo/design/widgets.dart';
import 'package:spark_lingo/main.dart';

Widget app({String lang = 'en'}) => ProviderScope(
      overrides: [uiLanguageProvider.overrideWithValue(lang)],
      child: const SparkLingoApp(),
    );

/// The test font draws every glyph as a square, so size checks load the real fonts.
Future<void> loadBrandFonts() async {
  for (final (family, file) in [('PlusJakartaSans', 'PlusJakartaSans-Variable.ttf'), ('BricolageGrotesque', 'BricolageGrotesque-Variable.ttf')]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBrandFonts);

  testWidgets('boots on Learn with the five tabs and the envelope', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    for (final label in ['Learn', 'Practice', 'Sparky', 'Explore', 'Profile']) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.byType(AirmailEnvelope), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching tabs shows that tab', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.byType(LetterSheet), findsOneWidget);
    expect(find.byType(AirmailEnvelope), findsNothing);
  });

  testWidgets('Arabic interface runs right to left with translated tabs', (tester) async {
    final ar = await UiStrings.load('ar');
    await tester.pumpWidget(ProviderScope(
      overrides: [
        uiLanguageProvider.overrideWithValue('ar'),
        uiStringsProvider.overrideWith((ref) async => ar),
      ],
      child: const SparkLingoApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text(ar.tr('Learn')), findsWidgets);
    expect(Directionality.of(tester.element(find.byType(AirmailEnvelope))), TextDirection.rtl);
  });

  testWidgets('tab labels stay inside the bar at 200% text on a 320 px phone', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(AirmailTabBar));
    for (final label in ['Learn', 'Practice', 'Sparky', 'Explore', 'Profile']) {
      final r = tester.getRect(find.descendant(of: find.byType(AirmailTabBar), matching: find.text(label)));
      expect(r.top >= bar.top && r.bottom <= bar.bottom, isTrue, reason: '$label $r outside $bar');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide screens get the side rail and one 760 px column', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(AirmailTabBar), findsNothing);
    expect(tester.getSize(find.byType(AirmailEnvelope)).width, lessThanOrEqualTo(contentMaxWidth));
  });

  testWidgets('the stamp is announced by the course name, not a letter', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(scriptNames['en']!), findsOneWidget);
    handle.dispose();
  });

  test('Android shows the app as "Spark Lingo" with its own icon', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:label="Spark Lingo"'));
    expect(File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml').existsSync(), isTrue);
  });
}
