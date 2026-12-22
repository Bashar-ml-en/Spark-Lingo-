import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/design/seed_packet.dart';
import 'package:spark_lingo/main.dart';

Widget app({String lang = 'en'}) => ProviderScope(
      overrides: [
        uiLanguageProvider.overrideWithValue(lang),
        sessionSummaryProvider.overrideWith((ref) async => (due: 2, newLeft: 5, lessonReady: true)),
      ],
      child: const SparkLingoApp(),
    );

void main() {
  testWidgets('boots on the placeholder: the pine band and the name, no tabs', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Spark Lingo'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(BottomNavigationBar), findsNothing);
    final band = tester.widget<ColoredBox>(find.ancestor(of: find.text('Spark Lingo'), matching: find.byType(ColoredBox)).first);
    expect(band.color, SeedPacket.light.pine);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the name is announced as a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(tester.getSemantics(find.text('Spark Lingo')), matchesSemantics(label: 'Spark Lingo', isHeader: true));
    handle.dispose();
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

  test('Android shows the app as "Spark Lingo" with its own icon', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:label="Spark Lingo"'));
    expect(File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml').existsSync(), isTrue);
  });
}
