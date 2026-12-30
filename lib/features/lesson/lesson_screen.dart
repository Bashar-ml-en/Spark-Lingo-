import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/seed_packet.dart';
import '../../l10n/app_localizations.dart';
import 'lesson_end_view.dart';
import 'recall_card.dart';

/// A lesson of new sentences (spec 3: first exposure with one choice, then one
/// recall round) or the due reviews (recall only). One screen for both, since
/// a review card is the lesson's recall card.
class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key, required this.review});

  /// Due reviews instead of new sentences.
  final bool review;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = review ? reviewFlowProvider : lessonFlowProvider;
    final t = AppLocalizations.of(context);
    final lesson = ref.watch(provider);
    return lesson.when(
          // Trying again after an error shows that it is working.
          skipLoadingOnRefresh: !lesson.hasError,
          loading: () =>
              const _Frame(child: Center(child: CircularProgressIndicator())),
          error: (error, _) => _Frame(
            child: _Message(
              text: loadErrorText(t, error),
              action: t.tryAgain,
              onPressed: () {
                openAgain(ref);
                ref.invalidate(provider);
              },
              id: 'lesson-retry',
            ),
          ),
          data: (flow) => ListenableBuilder(
            listenable: flow,
            builder: (context, _) {
              if (flow.total == 0) {
                return _Frame(
                  child: _Message(
                    text: review ? t.homeNothingDue : t.homeNothingNew,
                    action: t.doneButton,
                    onPressed: () => leaveLesson(context),
                    id: 'lesson-empty-done',
                  ),
                );
              }
              if (flow.stage == LessonStage.done) {
                return _Frame(
                  child: LessonEndView(
                    review: review,
                    answered: flow.answeredCount,
                  ),
                );
              }
              return _Frame(
                position: t.sessionPosition(flow.position, flow.total),
                child:
                    flow.stage == LessonStage.meet ||
                        flow.stage == LessonStage.chosen
                    ? _MeetCard(flow: flow)
                    : RecallCard(
                        key: ValueKey('recall-${flow.card!.item.id}'),
                        flow: flow,
                      ),
              );
            },
          ),
        );
  }
}

/// The pine band with the close button and the position, over a centred
/// column that never grows wider than a phone's reading width (foldables and
/// tablets keep the same line length).
class _Frame extends StatelessWidget {
  const _Frame({required this.child, this.position});

  final Widget child;
  final String? position;

  @override
  Widget build(BuildContext context) {
    final p = SeedPacket.of(context);
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: p.pine,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 20, 4),
                child: Row(
                  children: [
                    Semantics(
                      identifier: 'lesson-close',
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        color: Colors.white,
                        tooltip: t.sessionClose,
                        onPressed: () => leaveLesson(context),
                      ),
                    ),
                    const Spacer(),
                    if (position != null)
                      Text(
                        position!,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Colors.white),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.text,
    required this.action,
    required this.onPressed,
    required this.id,
  });

  final String text;
  final String action;
  final VoidCallback onPressed;
  final String id;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text(text, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 24),
      Semantics(
        identifier: id,
        child: FilledButton(onPressed: onPressed, child: Text(action)),
      ),
    ],
  );
}

/// First exposure: the sentence, its credit and one multiple-choice question
/// whose options are human translations (owner, 2026-12-22). Never graded.
class _MeetCard extends StatelessWidget {
  const _MeetCard({required this.flow});

  final LessonFlow flow;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = SeedPacket.of(context);
    final card = flow.card!;
    final right = card.item.translation.text;
    final chosen = flow.stage == LessonStage.chosen;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        SentenceText(card.item.sentence.text, language: flow.learnLanguage),
        const SizedBox(height: 8),
        CreditLine(item: card.item),
        const SizedBox(height: 28),
        Text(t.meetPrompt, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        for (final (i, option) in card.options.indexed)
          // The right meaning with a thick ink outline and a tick (marigold on
          // sage is too faint for an outline); a wrong pick in umber, never
          // red (spec 10). One screen-reader stop per option.
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: MergeSemantics(
              child: Semantics(
                identifier: 'choice-$i',
                selected: chosen && option == flow.picked,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    alignment: AlignmentDirectional.centerStart,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    minimumSize: const Size.fromHeight(52),
                    side: BorderSide(
                      color: !chosen
                          ? theme.colorScheme.outline
                          : option == right
                          ? theme.colorScheme.onSurface
                          : option == flow.picked
                          ? p.umber
                          : theme.colorScheme.outline,
                      width:
                          chosen && (option == right || option == flow.picked)
                          ? 3
                          : 1,
                    ),
                  ),
                  onPressed: chosen || flow.busy
                      ? null
                      : () => flow.choose(option),
                  child: Row(
                    children: [
                      Expanded(
                        child: SentenceText(
                          option,
                          language: flow.baseLanguage,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                      if (chosen && option == right)
                        Icon(
                          Icons.check,
                          color: theme.colorScheme.onSurface,
                          semanticLabel: t.rightMeaning,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (flow.saveFailed)
          Semantics(
            liveRegion: true,
            child: Text(t.saveError, style: theme.textTheme.bodyLarge),
          ),
        if (chosen) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              flow.picked == right ? t.answerRight : t.meetWrong,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 20),
          Semantics(
            identifier: 'lesson-continue',
            child: FilledButton(
              autofocus: true,
              onPressed: flow.next,
              child: Text(t.continueButton),
            ),
          ),
        ],
      ],
    );
  }
}
