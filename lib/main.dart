import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/error_handling.dart';
import 'app/locales.dart';
import 'app/providers.dart';
import 'app/router.dart';
import 'design/seed_packet.dart';
import 'l10n/app_localizations.dart';
import 'platform/error_log.dart';
import 'platform/url_strategy.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final log = ErrorLog();
  installErrorHandlers(log);
  useCleanUrls();
  runApp(
    ProviderScope(
      // No silent retries: a failure shows at once, with "Try again".
      retry: (_, _) => null,
      observers: [ErrorLogObserver(log)],
      overrides: [errorLogProvider.overrideWithValue(log)],
      child: const SparkLingoApp(),
    ),
  );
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
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: seedPacketTheme(dark: false),
      darkTheme: seedPacketTheme(dark: true),
      routerConfig: _router,
      // The app's strings and Flutter's own labels follow the interface language.
      locale: Locale(ref.watch(uiLanguageProvider)),
      supportedLocales: supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
