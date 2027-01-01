import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/error_handling.dart';
import 'app/locales.dart';
import 'app/providers.dart';
import 'app/router.dart';
import 'app/software_licences.dart';
import 'design/seed_packet.dart';
import 'features/start/opening_page.dart';
import 'l10n/app_localizations.dart';
import 'platform/error_log.dart';
import 'platform/url_strategy.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final log = ErrorLog();
  installErrorHandlers(log);
  useCleanUrls();
  registerSoftwareLicences();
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
  late final GoRouter _router = buildRouter(firstRun: () => ref.read(firstRunProvider) ?? false);

  @override
  Widget build(BuildContext context) {
    final still = ref.watch(reduceMotionProvider);
    final opening = ref.watch(firstRunProvider) == null;
    // A learner can turn out to be new only later, as after "Try again".
    ref.listen(firstRunProvider, (_, firstRun) {
      if (firstRun ?? false) _router.refresh();
    });
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: seedPacketTheme(dark: false, still: still),
      darkTheme: seedPacketTheme(dark: true, still: still),
      routerConfig: _router,
      // The learner's "Reduce motion": page changes and the app's own
      // animations stop. Small ones inside Flutter's controls, such as the
      // switch itself, follow only the phone's setting.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still || MediaQuery.disableAnimationsOf(context)),
        child: opening ? const OpeningPage() : child!,
      ),
      // The app's strings and Flutter's own labels follow the interface language.
      locale: Locale(ref.watch(uiLanguageProvider)),
      supportedLocales: supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
