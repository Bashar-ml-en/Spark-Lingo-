import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../l10n/app_localizations.dart';

/// What could not be opened, with "Try again".
class LoadError extends StatelessWidget {
  const LoadError({super.key, required this.error, required this.identifier, required this.onRetry});

  final Object error;

  /// Finds the button in a journey test.
  final String identifier;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(loadErrorText(t, error), style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(height: 24),
        Semantics(
          identifier: identifier,
          child: FilledButton(onPressed: onRetry, child: Text(t.tryAgain)),
        ),
      ],
    );
  }
}
