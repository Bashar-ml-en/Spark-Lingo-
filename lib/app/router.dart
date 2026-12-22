import 'package:go_router/go_router.dart';

import '../features/home/placeholder_screen.dart';
import '../features/lesson/lesson_screen.dart';

/// The home stand-in, a lesson and the reviews, until Phase 2 adds the rest
/// of the screens in docs/SPEC.md, section 8.
GoRouter buildRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const PlaceholderScreen()),
    GoRoute(
      path: '/lesson',
      builder: (context, state) => const LessonScreen(review: false),
    ),
    GoRoute(
      path: '/review',
      builder: (context, state) => const LessonScreen(review: true),
    ),
  ],
);
