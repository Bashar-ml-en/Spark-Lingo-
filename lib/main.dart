import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/locales.dart';
import 'app/providers.dart';
import 'app/router.dart';
import 'design/theme.dart';
import 'platform/url_strategy.dart';

void main() {
  useCleanUrls();
  runApp(const ProviderScope(child: SparkLingoApp()));
}

class SparkLingoApp extends ConsumerStatefulWidget {
  const SparkLingoApp({super.key});

  @override
  ConsumerState<SparkLingoApp> createState() => _SparkLingoAppState();
}

class _SparkLingoAppState extends ConsumerState<SparkLingoApp> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    final course = ref.watch(courseProvider);
    // The interface language's locale: Flutter's own labels and the text
    // direction follow it (Arabic is right to left from the first frame).
    final locale = interfaceLocale(ref.watch(uiLanguageProvider));
    return MaterialApp.router(
      title: 'Spark Lingo',
      debugShowCheckedModeBanner: false,
      theme: airmailTheme(dark: false, lang: course),
      darkTheme: airmailTheme(dark: true, lang: course),
      routerConfig: _router,
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
