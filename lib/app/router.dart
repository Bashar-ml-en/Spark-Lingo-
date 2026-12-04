import 'package:go_router/go_router.dart';

import '../features/shell/tab_shell.dart';

/// The five tabs, in the web app's order. Each tab keeps its own stack.
enum AppTab {
  learn('/learn', 'Learn'),
  practice('/practice', 'Practice'),
  sparky('/sparky', 'Sparky'),
  explore('/explore', 'Explore'),
  profile('/profile', 'Profile');

  const AppTab(this.path, this.label);
  final String path;

  /// English key for the interface strings.
  final String label;
}

GoRouter buildRouter() => GoRouter(
      initialLocation: AppTab.learn.path,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => TabShell(shell: shell),
          branches: [
            for (final tab in AppTab.values)
              StatefulShellBranch(routes: [
                GoRoute(path: tab.path, builder: (context, state) => TabPage(tab: tab)),
              ]),
          ],
        ),
      ],
    );
