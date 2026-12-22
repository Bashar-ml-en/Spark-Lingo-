import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/seed_packet.dart';
import '../../l10n/app_localizations.dart';

/// Stands in until Phase 2 builds Today (docs/SPEC.md, section 8): the pine
/// band with the app's name, and the way into a lesson and the due reviews.
class PlaceholderScreen extends ConsumerWidget {
  const PlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final band = SeedPacket.of(context).pine;
    Future<void> open(String path) async {
      await context.push(path);
      ref.invalidate(sessionSummaryProvider);
    }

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
                    t.appName,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ref
                    .watch(sessionSummaryProvider)
                    .when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          Text(t.loadError, style: theme.textTheme.titleLarge),
                          const SizedBox(height: 24),
                          Semantics(
                            identifier: 'home-retry',
                            child: FilledButton(
                              onPressed: () {
                                if (ref
                                    .read(contentRepositoryProvider)
                                    .hasError) {
                                  ref.invalidate(contentRepositoryProvider);
                                }
                                ref.invalidate(sessionSummaryProvider);
                              },
                              child: Text(t.tryAgain),
                            ),
                          ),
                        ],
                      ),
                      data: (s) => ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          Text(
                            s.newLeft > 0
                                ? t.homeNewLeft(s.newLeft)
                                : t.homeNothingNew,
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 12),
                          Semantics(
                            identifier: 'home-start-lesson',
                            child: FilledButton(
                              onPressed: s.lessonReady
                                  ? () => open('/lesson')
                                  : null,
                              child: Text(t.homeStartLesson),
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            s.due > 0 ? t.homeDue(s.due) : t.homeNothingDue,
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 12),
                          Semantics(
                            identifier: 'home-review',
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(64, 48),
                              ),
                              onPressed: s.due > 0
                                  ? () => open('/review')
                                  : null,
                              child: Text(t.homeReview),
                            ),
                          ),
                        ],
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
