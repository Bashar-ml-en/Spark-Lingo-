import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// One tab of [AirmailTabBar].
class AirmailTab {
  const AirmailTab({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

/// The bottom tab bar, as in the web app: letter paper, a hairline on top,
/// the current tab's icon in the course accent on a soft tile and its label
/// in ink. Labels stay on one line: at large text sizes they shrink to fit
/// the tab instead of wrapping out of the bar. Each tab is at least 48 dp.
class AirmailTabBar extends StatelessWidget {
  const AirmailTabBar({super.key, required this.tabs, required this.current, required this.onSelect});

  final List<AirmailTab> tabs;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final a = Airmail.of(context);
    final p = a.palette;
    final labels = Theme.of(context).navigationBarTheme.labelTextStyle!;
    return DecoratedBox(
      decoration: BoxDecoration(color: p.letter, border: Border(top: BorderSide(color: p.line))),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (final (i, tab) in tabs.indexed)
                Expanded(
                  child: Semantics(
                    selected: i == current,
                    button: true,
                    child: InkWell(
                      onTap: () => onSelect(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                            decoration: BoxDecoration(
                              color: i == current ? a.accent.withValues(alpha: 0.12) : null,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(tab.icon, size: 24, color: i == current ? a.accent : p.ink2),
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                tab.label,
                                maxLines: 1,
                                style: labels.resolve({if (i == current) WidgetState.selected}),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
