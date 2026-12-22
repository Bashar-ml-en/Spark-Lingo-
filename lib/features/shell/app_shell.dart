import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/banded_page.dart';
import '../../l10n/app_localizations.dart';

/// The four tabs (spec 8): Today · Read · Progress · You. Each tab keeps its
/// own place; a lesson or review opens full screen above them.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.today_outlined),
            selectedIcon: const Icon(Icons.today),
            label: t.tabToday,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: t.tabRead,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: t.tabProgress,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: t.tabYou,
          ),
        ],
      ),
    );
  }
}

/// A tab whose screen comes in a later Phase 2 PR: its name and one honest
/// line, nothing pretended.
class NotBuiltTab extends StatelessWidget {
  const NotBuiltTab({super.key, required this.title});

  final String Function(AppLocalizations) title;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return BandedPage(
      title: title(t),
      children: [
        Text(t.notBuiltYet, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
