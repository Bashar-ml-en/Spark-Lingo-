// The interface locale drives Flutter's own labels and the text direction.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/locales.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/main.dart';

void main() {
  test('every interface language is a supported locale with Material translations', () {
    for (final l in supportedLocales) {
      expect(GlobalMaterialLocalizations.delegate.isSupported(l), isTrue, reason: '$l');
    }
    expect(interfaceLocale('zh').scriptCode, 'Hans');
  });

  Future<BuildContext> boot(WidgetTester tester, String ui) async {
    await tester.pumpWidget(
      ProviderScope(overrides: [uiLanguageProvider.overrideWithValue(ui)], child: const SparkLingoApp()),
    );
    await tester.pumpAndSettle();
    return tester.element(find.byType(Scaffold).first);
  }

  testWidgets('an Arabic interface is right to left with Arabic system labels', (tester) async {
    final context = await boot(tester, 'ar');
    expect(Localizations.localeOf(context).languageCode, 'ar');
    expect(Directionality.of(context), TextDirection.rtl);
    expect(RegExp(r'[؀-ۿ]').hasMatch(MaterialLocalizations.of(context).backButtonTooltip), isTrue);
  });

  testWidgets('a Japanese interface is left to right with Japanese system labels', (tester) async {
    final context = await boot(tester, 'ja');
    expect(Directionality.of(context), TextDirection.ltr);
    expect(MaterialLocalizations.of(context).backButtonTooltip, isNot('Back'));
  });
}
