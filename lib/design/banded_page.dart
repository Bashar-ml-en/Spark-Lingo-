import 'package:flutter/foundation.dart' show defaultTargetPlatform;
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

/// For `Semantics.namesRoute` on a page's title, as AppBar does it: Android
/// says the title when the page opens; iOS finds it itself.
bool? get titleNamesRoute => switch (defaultTargetPlatform) {
  TargetPlatform.iOS || TargetPlatform.macOS => null,
  _ => true,
};

/// A main screen (spec 10): the pine band, then the content, capped at a
/// readable width. The band scrolls with the content, so large text and
/// landscape phones keep room to read; only the strip behind the phone's
/// status bar stays.
class BandedPage extends StatelessWidget {
  const BandedPage({
    super.key,
    required this.title,
    this.titleLanguage,
    this.overline,
    this.subtitle,
    this.onBack,
    bool? namesPage,
    required this.children,
  }) : namesPage = namesPage ?? onBack != null;

  final String title;

  /// The title's own language when it is not the interface's, so a screen
  /// reader reads it with that voice.
  final Locale? titleLanguage;
  final String? overline;
  final String? subtitle;

  /// Shows a back arrow above the title, for a page opened from another.
  final VoidCallback? onBack;

  /// Says the title when the page opens, as AppBar does. Not for a tab, which
  /// the learner has just named by pressing it.
  final bool namesPage;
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
                        padding: const EdgeInsetsDirectional.fromSTEB(12, 16, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // The arrow itself lines up with the title; its 48 px target reaches past it.
                            if (onBack case final onBack?)
                              IconButton(
                                onPressed: onBack,
                                color: onPine,
                                icon: const BackButtonIcon(),
                                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                              ),
                            if (overline case final overline?)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(start: 12, bottom: 12),
                                child: Text(
                                  overline,
                                  style: onBand(theme.textTheme.titleMedium),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsetsDirectional.only(start: 12),
                              child: Semantics(
                                header: true,
                                namesRoute: namesPage ? titleNamesRoute : null,
                                child: Text.rich(
                                  TextSpan(text: title, locale: titleLanguage),
                                  style: onBand(theme.textTheme.headlineLarge),
                                ),
                              ),
                            ),
                            if (subtitle case final subtitle?)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(start: 12, top: 4),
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
                          // Clear of the phone's own buttons when nothing stands below the page.
                          padding: EdgeInsetsDirectional.fromSTEB(16, 20, 16, 24 + MediaQuery.paddingOf(context).bottom),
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
