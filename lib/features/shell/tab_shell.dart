import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../data/ui_strings.dart';
import '../../design/tab_bar.dart';
import '../../design/theme.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';

const _icons = {
  AppTab.learn: Icons.school_outlined,
  AppTab.practice: Icons.style_outlined,
  AppTab.sparky: Icons.bolt_outlined,
  AppTab.explore: Icons.explore_outlined,
  AppTab.profile: Icons.person_outline,
};

/// The tab bar round every tab page.
class TabShell extends ConsumerWidget {
  const TabShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(uiStringsProvider).value ?? UiStrings.english;
    void go(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);
    final p = Airmail.of(context).palette;
    // From 960 px the tabs become a side rail, as in the web app.
    if (MediaQuery.sizeOf(context).width >= wideBreakpoint) {
      return Scaffold(
        body: SafeArea(
          child: Row(children: [
            DecoratedBox(
              decoration: BoxDecoration(border: BorderDirectional(end: BorderSide(color: p.line))),
              child: NavigationRail(
                extended: true,
                minExtendedWidth: 248,
                selectedIndex: shell.currentIndex,
                onDestinationSelected: go,
                destinations: [
                  for (final tab in AppTab.values)
                    NavigationRailDestination(icon: Icon(_icons[tab]), label: Text(ui.tr(tab.label))),
                ],
              ),
            ),
            Expanded(child: shell),
          ]),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(child: shell),
      // Labels stay on one line (they shrink to fit); page text still scales fully.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: AirmailTabBar(
          current: shell.currentIndex,
          onSelect: go,
          tabs: [for (final tab in AppTab.values) AirmailTab(icon: _icons[tab]!, label: ui.tr(tab.label))],
        ),
      ),
    );
  }
}

/// A tab's page. The screens themselves are ported in Step 3; until then a
/// tab shows only its title, never invented content or numbers.
class TabPage extends ConsumerWidget {
  const TabPage({super.key, required this.tab});

  final AppTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(uiStringsProvider).value ?? UiStrings.english;
    final course = ref.watch(courseProvider);
    final title = Text(ui.tr(tab.label), style: Theme.of(context).textTheme.headlineSmall);
    return Align(
      alignment: Alignment.topCenter,
      // One reading column, as the web app's 760 px main view.
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: contentMaxWidth),
        child: ListView(
          padding: const EdgeInsets.all(Space.s4),
          children: [
            if (tab == AppTab.learn)
              AirmailEnvelope(
                child: Row(children: [
                  Expanded(child: title),
                  Stamp(label: scriptNames[course]!.characters.first, semanticLabel: scriptNames[course]),
                ]),
              )
            else
              LetterSheet(child: title),
          ],
        ),
      ),
    );
  }
}
