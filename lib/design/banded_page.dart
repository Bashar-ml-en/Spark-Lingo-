import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'seed_packet.dart';

/// Pine behind the phone's status bar, at the top of a screen. Pine is dark
/// in both themes, so the clock and icons on it are always light.
class PineBand extends StatelessWidget {
  const PineBand({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: ColoredBox(color: SeedPacket.of(context).pine, child: child),
  );
}

/// A main screen (spec 10): the pine band, then the content, capped at a
/// readable width. The band scrolls with the content, so large text and
/// landscape phones keep room to read; only the strip behind the phone's
/// status bar stays.
class BandedPage extends StatelessWidget {
  const BandedPage({
    super.key,
    required this.title,
    this.overline,
    this.subtitle,
    required this.children,
  });

  final String title;
  final String? overline;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    TextStyle? onBand(TextStyle? s) => s?.copyWith(color: onPine);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pine stays behind the phone's clock and icons; the page scrolls below them.
        PineBand(child: SizedBox(height: MediaQuery.paddingOf(context).top)),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ColoredBox(
                    color: SeedPacket.of(context).pine,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (overline case final overline?)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(bottom: 12),
                                child: Text(
                                  overline,
                                  style: onBand(theme.textTheme.titleMedium),
                                ),
                              ),
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                style: onBand(theme.textTheme.headlineLarge),
                              ),
                            ),
                            if (subtitle case final subtitle?)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(top: 4),
                                child: Text(
                                  subtitle,
                                  style: onBand(theme.textTheme.bodyLarge),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverSafeArea(
                  top: false,
                  bottom: false,
                  sliver: SliverToBoxAdapter(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: children,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
