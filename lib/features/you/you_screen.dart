import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/banded_page.dart';
import '../../design/paper_card.dart';
import '../../design/seed_packet.dart';
import '../../l10n/app_localizations.dart';
import '../shell/load_error.dart';

/// You (spec 8, Stitch draft A chosen 2027-01-01): the learner's own choices.
/// It shows only what works; the rest of spec 8's row joins as it is built.
class YouScreen extends ConsumerWidget {
  const YouScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final you = ref.watch(youProvider);
    return BandedPage(
      title: t.tabYou,
      children: [
        ...you.when(
          skipLoadingOnRefresh: !you.hasError,
          loading: () => [
            Center(
              child: CircularProgressIndicator(semanticsLabel: t.loading),
            ),
          ],
          error: (error, _) => [
            LoadError(
              error: error,
              identifier: 'you-retry',
              onRetry: () => openAgain(ref),
            ),
          ],
          data: (v) => [_PracticeCard(view: v)],
        ),
        const SizedBox(height: 16),
        // Credits stay within reach whatever else fails (spec 11).
        PaperCard(
          title: t.aboutTitle,
          children: [
            LinkRow(
              identifier: 'you-licences',
              label: t.licencesTitle,
              onTap: () => unawaited(context.push('/licences')),
            ),
            const Divider(height: 1),
            _ValueRow(label: t.versionLabel, value: appVersionLabel),
          ],
        ),
      ],
    );
  }
}

class _PracticeCard extends ConsumerWidget {
  const _PracticeCard({required this.view});

  final YouView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final you = ref.read(youProvider.notifier);
    final limit = view.dailyNewLimit;

    Future<void> change(Future<bool> saving) async {
      final messenger = ScaffoldMessenger.of(context);
      final still = MediaQuery.disableAnimationsOf(context);
      if (await saving || !messenger.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(t.choiceSaveError)),
          snackBarAnimationStyle: still ? AnimationStyle.noAnimation : null,
        );
    }

    return PaperCard(
      title: t.practiceTitle,
      children: [
        _ValueRow(
          label: t.courseLabel,
          value: t.courseFullName(ref.watch(currentCourseProvider).replaceAll('-', '_')),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.targetLabel, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in weeklyTargetChoices)
                    _TargetChoice(
                      days: n,
                      chosen: n == view.weeklyTarget,
                      onTap: () => unawaited(change(you.setWeeklyTarget(n))),
                    ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            children: [
              ExcludeSemantics(
                child: Text(t.newADayLabel, style: theme.textTheme.bodyLarge),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    identifier: 'you-fewer',
                    child: IconButton.outlined(
                      onPressed: limit > minDailyNewLimit
                          ? () => unawaited(change(you.setDailyNewLimit(limit - 1)))
                          : null,
                      icon: const Icon(Icons.remove),
                      tooltip: t.fewerNew,
                    ),
                  ),
                  Semantics(
                    container: true,
                    liveRegion: true,
                    label: t.newADayCount(limit),
                    excludeSemantics: true,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 48),
                      child: Text(
                        '$limit',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ),
                  Semantics(
                    identifier: 'you-more',
                    child: IconButton.outlined(
                      onPressed: limit < maxDailyNewLimit
                          ? () => unawaited(change(you.setDailyNewLimit(limit + 1)))
                          : null,
                      icon: const Icon(Icons.add),
                      tooltip: t.moreNew,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Semantics(
          identifier: 'you-reduce-motion',
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.reduceMotion, style: theme.textTheme.bodyLarge),
            value: view.reduceMotion,
            onChanged: (on) => unawaited(change(you.setReduceMotion(on))),
          ),
        ),
      ],
    );
  }
}

/// One weekly target: marigold with an ink edge when chosen, so colour is
/// never the only sign.
class _TargetChoice extends StatelessWidget {
  const _TargetChoice({required this.days, required this.chosen, required this.onTap});

  final int days;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    return Semantics(
      container: true,
      identifier: 'you-target-$days',
      label: AppLocalizations.of(context).targetChoice(days),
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

/// A label and its value, read as one; the value drops below at large text.
class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            children: [
              Text(label, style: theme.textTheme.bodyLarge),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
