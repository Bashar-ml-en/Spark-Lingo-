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
        // Outside the choices above: when saved progress cannot be read, a
        // backup of what can be is needed most.
        const _BackupCard(),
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

/// Saving and restoring everything as one file (spec 6, 7).
class _BackupCard extends ConsumerStatefulWidget {
  const _BackupCard();

  @override
  ConsumerState<_BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends ConsumerState<_BackupCard> {
  bool _busy = false;
  final _resultKey = GlobalKey();

  /// How the last save or restore ended; it stays until the next one.
  String? _result;

  Future<void> _run(Future<String?> Function(YouNotifier you, AppLocalizations t) work) async {
    if (_busy) return;
    final t = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _result = null;
    });
    final result = await work(ref.read(youProvider.notifier), t);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = result;
    });
    if (result == null) return;
    // The result sits below the buttons: bring it into view, so a backup
    // that failed is never missed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final said = _resultKey.currentContext;
      if (said == null || !said.mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          said,
          duration: MediaQuery.disableAnimationsOf(said) ? Duration.zero : const Duration(milliseconds: 200),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
    });
  }

  Future<String?> _save(YouNotifier you, AppLocalizations t) async {
    try {
      final (:result, :skipped) = await you.saveBackup();
      final said = switch (result) {
        FileSave.cancelled => null,
        FileSave.saved => t.backupSaved,
        FileSave.handedToBrowser => t.backupDownloading,
      };
      return said == null || skipped == 0 ? said : '$said ${t.backupSkipped(skipped)}';
    } on Object catch (_) {
      return t.backupSaveError;
    }
  }

  Future<String?> _restore(YouNotifier you, AppLocalizations t) async {
    try {
      final picked = await you.pickBackup();
      if (picked == null || !mounted) return null;
      final yes = await showDialog<bool>(
        context: context,
        animationStyle: MediaQuery.disableAnimationsOf(context) ? AnimationStyle.noAnimation : null,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(t.restoreQuestion),
          content: Text('${t.restoreAnswers(picked.answers)} ${t.restoreExplain}'),
          actions: [
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(64, 48), visualDensity: VisualDensity.standard),
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            Semantics(
              identifier: 'you-restore-confirm',
              child: FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(t.restoreNow),
              ),
            ),
          ],
        ),
      );
      if (yes != true) return null;
      await you.restoreBackup(picked);
      return t.backupRestored;
    } on NotABackup catch (_) {
      return t.backupNotReadable;
    } on Object catch (_) {
      return t.restoreError;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return PaperCard(
      title: t.yourProgress,
      children: [
        Text(t.backupIntro, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        Semantics(
          identifier: 'you-backup-save',
          child: FilledButton(
            // Never disabled, so the keyboard's focus stays; _run ignores a second tap.
            onPressed: () => unawaited(_run(_save)),
            child: Text(t.backupSave),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          identifier: 'you-backup-restore',
          child: OutlinedButton(
            onPressed: () => unawaited(_run(_restore)),
            child: Text(t.backupRestore),
          ),
        ),
        Semantics(
          liveRegion: true,
          child: _result == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  key: _resultKey,
                  padding: const EdgeInsetsDirectional.only(top: 16),
                  child: Text(_result!, style: theme.textTheme.bodyLarge),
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
