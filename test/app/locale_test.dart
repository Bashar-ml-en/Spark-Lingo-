// The interface locale drives Flutter's own labels and the text direction.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/locales.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/main.dart';

import '../support/course_fake.dart';
import '../support/today_fake.dart';
import '../support/you_fake.dart';

void main() {
  test('the 11 interface languages in the spec, each with Material translations', () {
    expect(interfaceLanguages, ['en', 'es', 'pt', 'fr', 'it', 'de', 'id', 'nl', 'tr', 'sv', 'ru']);
    for (final l in supportedLocales) {
      expect(GlobalMaterialLocalizations.delegate.isSupported(l), isTrue, reason: '$l');
    }
  });

  testWidgets('a Russian interface gets Russian system labels', (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: [
        uiLanguageProvider.overrideWithValue('ru'),
        todayProvider.overrideWith((ref) async => fakeToday(dueNow: 0, newLeft: 0, lessonReady: false)), youProvider.overrideWith(FakeYou.new), chosenCourseProvider.overrideWith(FakeCourse.new),
      ], child: const SparkLingoApp()),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    expect(Localizations.localeOf(context).languageCode, 'ru');
    expect(Directionality.of(context), TextDirection.ltr);
    expect(MaterialLocalizations.of(context).backButtonTooltip, isNot('Back'));
  });

  testWidgets('changing the phone\'s language changes the app without a restart', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'GB')];
    tester.platformDispatcher.localeTestValue = const Locale('en', 'GB');
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(overrides: [todayProvider.overrideWith((ref) async => fakeToday()), youProvider.overrideWith(FakeYou.new), chosenCourseProvider.overrideWith(FakeCourse.new)], child: const SparkLingoApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('This week'), findsOneWidget);

    tester.platformDispatcher.localeTestValue = const Locale('de', 'DE');
    tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE')];
    await tester.pumpAndSettle();
    expect(find.text('This week'), findsNothing);
    expect(Localizations.localeOf(tester.element(find.byType(Scaffold).first)).languageCode, 'de');
  });
}
