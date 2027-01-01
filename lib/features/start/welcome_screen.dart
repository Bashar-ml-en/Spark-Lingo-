import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/banded_page.dart';
import '../../design/seed_packet.dart';
import '../../l10n/app_localizations.dart';
import 'seedling.dart';

/// Welcome (spec 3, 8; Stitch draft A, chosen by the owner): the front of a
/// seed packet, what the app is in one sentence, and Start.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, page) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Two thirds pine; on a small screen or with large text it
            // scrolls, and Start stays below it.
            Expanded(
              child: PineBand(
                child: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(horizontal: 32, vertical: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Semantics(
                                header: true,
                                namesRoute: titleNamesRoute,
                                child: Text(
                                  t.appName,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.displaySmall?.copyWith(color: onPine, fontWeight: FontWeight.w600),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                t.welcomeLine,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium?.copyWith(color: onPine, fontWeight: FontWeight.w400),
                              ),
                              const SizedBox(height: 40),
                              const Seedling(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: page.maxHeight / 3),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 24),
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: SizedBox(
                        width: double.infinity,
                        child: Semantics(
                          identifier: 'welcome-start',
                          child: FilledButton(
                            // The first run leaves nothing in a browser's history: its
                            // pages cannot be opened again.
                            onPressed: () => Router.neglect(context, () => context.go('/welcome/course')),
                            child: Text(t.startButton),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
