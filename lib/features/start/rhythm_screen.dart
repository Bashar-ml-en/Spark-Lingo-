import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/paper_card.dart';
import '../../design/target_choices.dart';
import '../../l10n/app_localizations.dart';
import 'step_page.dart';

/// The weekly rhythm, asked after the first lesson (spec 3, 5.4). The
/// reminder time joins it with the phone features (M3).
class RhythmScreen extends ConsumerStatefulWidget {
  const RhythmScreen({super.key});

  @override
  ConsumerState<RhythmScreen> createState() => _RhythmScreenState();
}

class _RhythmScreenState extends ConsumerState<RhythmScreen> {
  /// Null until the learner taps one; the saved target, or the default, shows.
  int? _days;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final days = _days ?? ref.watch(youProvider).value?.weeklyTarget ?? defaultWeeklyTarget;
    void toToday() => Router.neglect(context, () => context.go('/'));
    return PopScope(
      // Nothing is open beneath: the phone's Back leads to Today too.
      canPop: false,
      onPopInvokedWithResult: (_, _) => toToday(),
      child: StepPage(
        title: t.rhythmTitle,
        onBack: toToday,
        identifier: 'rhythm-continue',
        onContinue: () async {
          final saved = await ref.read(youProvider.notifier).setWeeklyTarget(days);
          if (saved && context.mounted) toToday();
          return saved;
        },
        children: [
          PaperCard(
            title: t.rhythmQuestion,
            children: [
              const SizedBox(height: 8),
              TargetChoices(
                choices: weeklyTargetChoices,
                chosen: days,
                label: t.targetChoice,
                identifier: 'rhythm-target',
                onChosen: (n) => setState(() => _days = n),
              ),
              const SizedBox(height: 20),
              Text(t.rhythmAnyDays, style: text.bodyLarge),
              const SizedBox(height: 8),
              Text(t.rhythmLater(t.tabYou), style: text.bodyLarge),
            ],
          ),
        ],
      ),
    );
  }
}
