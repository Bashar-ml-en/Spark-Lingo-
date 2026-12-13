import 'package:go_router/go_router.dart';

import '../features/home/placeholder_screen.dart';

/// One route until Stage 5 adds the screens in docs/SPEC.md, section 8.
GoRouter buildRouter() => GoRouter(
      routes: [GoRoute(path: '/', builder: (context, state) => const PlaceholderScreen())],
    );
