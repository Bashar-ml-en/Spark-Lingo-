import 'package:material_ui/material_ui.dart';

/// Paper on the sage ground with a hairline edge (spec 10), under an optional
/// heading. With [onTap] the whole card is a button; a [quiet] card has no
/// paper of its own.
class PaperCard extends StatelessWidget {
  const PaperCard({super.key, this.title, this.onTap, this.quiet = false, required this.children});

  final String? title;
  final VoidCallback? onTap;
  final bool quiet;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: quiet ? theme.colorScheme.surface : theme.colorScheme.surfaceContainerLowest,
      clipBehavior: onTap == null ? Clip.none : Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: _tappable(Padding(
        padding: const EdgeInsetsDirectional.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title case final title?) ...[
              Semantics(
                container: true,
                header: true,
                child: Text(title, style: theme.textTheme.titleLarge),
              ),
              const SizedBox(height: 8),
            ],
            ...children,
          ],
        ),
      )),
    );
  }

  Widget _tappable(Widget child) => onTap == null ? child : InkWell(onTap: onTap, child: child);
}

/// A row in a card that opens another page.
class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.identifier, required this.label, required this.onTap});

  /// Finds the row in a journey test.
  final String identifier;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: identifier,
    button: true,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}
