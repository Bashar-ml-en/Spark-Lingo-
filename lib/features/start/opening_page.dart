import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// While saved progress is read: it is not known yet whether Welcome or Today
/// comes next, so neither is shown.
class OpeningPage extends StatelessWidget {
  const OpeningPage({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Center(
      child: CircularProgressIndicator(semanticsLabel: AppLocalizations.of(context).loading),
    ),
  );
}
