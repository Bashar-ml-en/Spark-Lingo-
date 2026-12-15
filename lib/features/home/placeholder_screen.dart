import 'package:material_ui/material_ui.dart';

import '../../design/seed_packet.dart';
import '../../l10n/app_localizations.dart';

/// Stands in until Stage 5 builds the screens in docs/SPEC.md: the pine band
/// with the app's name, and nothing else.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final band = SeedPacket.of(context).pine;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: band,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                child: Semantics(
                  header: true,
                  child: Text(
                    AppLocalizations.of(context).appName,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
