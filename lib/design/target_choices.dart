import 'package:material_ui/material_ui.dart';

import 'seed_packet.dart';

/// The weekly targets side by side, one of them chosen (spec 5.4).
class TargetChoices extends StatelessWidget {
  const TargetChoices({
    super.key,
    required this.choices,
    required this.chosen,
    required this.label,
    required this.identifier,
    required this.onChosen,
  });

  final List<int> choices;
  final int chosen;

  /// What a screen reader says for a number, such as "4 days a week".
  final String Function(int days) label;

  /// Finds a choice in a journey test, as `identifier-4`.
  final String identifier;
  final ValueChanged<int> onChosen;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final n in choices)
        _TargetChoice(
          days: n,
          label: label(n),
          identifier: '$identifier-$n',
          chosen: n == chosen,
          onTap: () => onChosen(n),
        ),
    ],
  );
}

/// One weekly target: marigold with an ink edge when chosen, so colour is
/// never the only sign.
class _TargetChoice extends StatelessWidget {
  const _TargetChoice({
    required this.days,
    required this.label,
    required this.identifier,
    required this.chosen,
    required this.onTap,
  });

  final int days;
  final String label;
  final String identifier;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    return Semantics(
      container: true,
      identifier: identifier,
      label: label,
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: chosen,
      child: Material(
        color: chosen ? SeedPacket.of(context).marigold : theme.colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: chosen ? ink : theme.colorScheme.outline,
            width: chosen ? 2 : 1,
          ),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          // Still a button when chosen, so the keyboard's focus stays on it.
          onTap: chosen ? () {} : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: ExcludeSemantics(
                child: Text(
                  '$days',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: chosen ? onMarigold : ink,
                    fontWeight: chosen ? FontWeight.w700 : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
