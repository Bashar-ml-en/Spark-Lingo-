import 'package:go_router/go_router.dart';

import '../features/lesson/lesson_screen.dart';
import '../features/read/read_screen.dart';
import '../features/read/reader_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/start/course_picker_screen.dart';
import '../features/start/rhythm_screen.dart';
import '../features/start/welcome_screen.dart';
import '../features/today/today_screen.dart';
import '../features/you/licences_screen.dart';
import '../features/you/you_screen.dart';

/// The four tabs (docs/SPEC.md, section 8), with a lesson, the reviews and
/// the reader opening full screen above them. Progress is still to come (M3).
///
/// A new learner ([firstRun]) goes through Welcome and the course picker first
/// (section 3), whatever address they opened; anyone else never sees them.
GoRouter buildRouter({required bool Function() firstRun}) => GoRouter(
  redirect: (context, state) {
    final choosing = state.matchedLocation.startsWith('/welcome');
    if (firstRun()) return choosing ? null : '/welcome';
    return choosing ? '/' : null;
  },
  routes: [
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeScreen(),
      routes: [
        GoRoute(
          path: 'course',
          builder: (context, state) => const CoursePickerScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/rhythm',
      builder: (context, state) => const RhythmScreen(),
    ),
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
              builder: (context, state) => const ReadScreen(),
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
      path: '/read/:shelf',
      builder: (context, state) => ReaderScreen(shelfId: state.pathParameters['shelf']!),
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
