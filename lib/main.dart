import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/providers.dart';
import 'app/router.dart';
import 'design/theme.dart';

void main() {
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
    // Direction comes from the language code, so Arabic never flashes left to right.
    final rtl = ref.watch(uiLanguageProvider) == 'ar';
    return MaterialApp.router(
      title: 'Spark Lingo',
      debugShowCheckedModeBanner: false,
      theme: airmailTheme(dark: false, lang: course),
      darkTheme: airmailTheme(dark: true, lang: course),
      routerConfig: _router,
      // The interface follows its language's direction (Arabic is right to left).
      builder: (context, child) => Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
    );
  }
}
