import 'package:go_router/go_router.dart';

import '../features/lesson/lesson_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/today/today_screen.dart';
import '../features/you/licences_screen.dart';
import '../features/you/you_screen.dart';

/// The four tabs (docs/SPEC.md, section 8), with a lesson and the reviews
/// opening full screen above them. Read and Progress are still to come (M3).
GoRouter buildRouter() => GoRouter(
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const TodayScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/read',
              builder: (context, state) => NotBuiltTab(title: (t) => t.tabRead),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/progress',
              builder: (context, state) =>
                  NotBuiltTab(title: (t) => t.tabProgress),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/you',
              builder: (context, state) => const YouScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/lesson',
      builder: (context, state) => const LessonScreen(review: false),
    ),
    GoRoute(
      path: '/licences',
      builder: (context, state) => const LicencesScreen(),
      routes: [
        GoRoute(
          path: 'authors',
          builder: (context, state) => const SentenceAuthorsScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/review',
      builder: (context, state) => const LessonScreen(review: true),
    ),
  ],
);
