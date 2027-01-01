import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../l10n/app_localizations.dart';

/// Back to where the lesson was opened from, or home when it was opened
/// directly (a web link or a reload).
void leaveLesson(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/');

/// Lesson end (spec 8): only the number of sentences answered this session.
/// No score, no percentage, nothing the learner did not earn.
class LessonEndView extends ConsumerWidget {
  const LessonEndView({
    super.key,
    required this.review,
    required this.answered,
  });

  final bool review;
  final int answered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Semantics(
          header: true,
          child: Text(
            review ? t.reviewDone : t.lessonDone,
            style: theme.textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 12),
        Text(t.answeredCount(answered), style: theme.textTheme.bodyLarge),
        const SizedBox(height: 28),
        Semantics(
          identifier: 'lesson-end-done',
          child: FilledButton(
            onPressed: () {
              // After the first lesson comes the weekly rhythm (spec 3), until
              // the learner has chosen one.
              final asked = ref.read(youProvider).value?.targetChosen ?? true;
              if (review || asked) return leaveLesson(context);
              // In place of the lesson: a browser's Back does not ask again.
              Router.neglect(context, () => context.go('/rhythm'));
            },
            child: Text(t.doneButton),
          ),
        ),
      ],
    );
  }
}
