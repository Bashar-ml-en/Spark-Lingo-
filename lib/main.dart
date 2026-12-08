import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/locales.dart';
import 'app/providers.dart';
import 'app/router.dart';
import 'design/seed_packet.dart';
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
    return MaterialApp.router(
      title: 'Spark Lingo',
      debugShowCheckedModeBanner: false,
      theme: seedPacketTheme(dark: false),
      darkTheme: seedPacketTheme(dark: true),
      routerConfig: _router,
      // Flutter's own labels follow the interface language.
      locale: Locale(ref.watch(uiLanguageProvider)),
      supportedLocales: supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
