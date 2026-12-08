import 'package:material_ui/material_ui.dart';

import '../../design/seed_packet.dart';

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
                    'Spark Lingo',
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
