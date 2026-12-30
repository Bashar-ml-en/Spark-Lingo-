// Spec 5.4: the week starts on the locale's first day, taken from the
// device's region rather than the interface language.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/providers.dart';

void main() {
  final cases = {
    const Locale('en', 'US'): DateTime.sunday,
    const Locale('en', 'GB'): DateTime.monday,
    const Locale('pt', 'BR'): DateTime.sunday,
    const Locale('fr', 'FR'): DateTime.monday,
    const Locale('de', 'DE'): DateTime.monday,
    const Locale('ar', 'EG'): DateTime.saturday,
    const Locale('tr'): DateTime.monday,
    // The country decides, not the language of the phone.
    const Locale('en', 'TR'): DateTime.monday,
    const Locale('en', 'DE'): DateTime.monday,
    const Locale('en', 'NL'): DateTime.monday,
    const Locale('en', 'JP'): DateTime.sunday,
    const Locale('de', 'US'): DateTime.sunday,
    const Locale('en', 'AE'): DateTime.monday,
    const Locale('en'): DateTime.sunday,
  };
  for (final MapEntry(key: locale, value: first) in cases.entries) {
    testWidgets('$locale starts the week on day $first', (tester) async {
      tester.platformDispatcher.localeTestValue = locale;
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(firstDayOfWeekProvider), first);
    });
  }
}
