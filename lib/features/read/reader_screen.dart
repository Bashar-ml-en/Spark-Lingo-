import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/content/course.dart';
import '../../design/banded_page.dart';
import '../../l10n/app_localizations.dart';
import '../lesson/recall_card.dart' show CreditLine, SentenceText, courseLabel;
import '../shell/load_error.dart';

/// The reader (spec 5.6, 8): one shelf, sentence under sentence. Tapping a
/// word shows its meaning; the translation and its authors come on request.
class ReaderScreen extends ConsumerWidget {
  const ReaderScreen({super.key, required this.shelfId});

  final String shelfId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final reader = ref.watch(readerProvider(shelfId));
    return Scaffold(
      body: BandedPage(
        title: reader.value?.title ?? t.tabRead,
        titleLanguage: switch (reader.value) {
          final view? => Locale(view.baseLanguage),
          null => null,
        },
        onBack: () => context.canPop() ? context.pop() : context.go('/read'),
        children: reader.when(
          skipLoadingOnRefresh: !reader.hasError,
          loading: () => [Center(child: CircularProgressIndicator(semanticsLabel: t.loading))],
          error: (error, _) => [LoadError(error: error, identifier: 'reader-retry', onRetry: () => openAgain(ref))],
          data: (view) => view == null
              ? [Text(t.shelfClosed, style: Theme.of(context).textTheme.bodyLarge)]
              : [
                  for (final (i, item) in view.items.indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    _Sentence(key: ValueKey(item.id), item: item, language: view.language, baseLanguage: view.baseLanguage),
                  ],
                ],
        ),
      ),
    );
  }
}

class _Sentence extends StatefulWidget {
  const _Sentence({super.key, required this.item, required this.language, required this.baseLanguage});

  final CourseItem item;
  final String language;
  final String baseLanguage;

  @override
  State<_Sentence> createState() => _SentenceState();
}

class _SentenceState extends State<_Sentence> {
  late final _groups = unbrokenGroups(sentencePieces(widget.item));
  var _meaning = false;

  /// The piece whose word is being looked up.
  int? _asked;

  Future<void> _lookUp(int piece, String wordId) async {
    setState(() => _asked = piece);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context) ? AnimationStyle.noAnimation : null,
      builder: (_) => _WordSheet(wordId: wordId, language: widget.language, baseLanguage: widget.baseLanguage),
    );
    if (mounted) setState(() => _asked = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final id = widget.item.id;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The whole sentence first, then each word with a meaning to open.
          Semantics(
            container: true,
            explicitChildNodes: true,
            attributedLabel: courseLabel(widget.item.sentence.text, widget.language),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final group in _groups)
                  if (group case [(final i, final piece)])
                    _piece(theme, t, i, piece)
                  else
                    // Words written together stay on one line.
                    Wrap(children: [for (final (i, piece) in group) _piece(theme, t, i, piece, glued: true)]),
              ],
            ),
          ),
          // One stop that says whether the meaning is open; the meaning comes
          // after it, so the button stays where it was pressed.
          MergeSemantics(
            child: Semantics(
              identifier: 'meaning-$id',
              expanded: _meaning,
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: EdgeInsetsDirectional.zero,
                  alignment: AlignmentDirectional.centerStart,
                ),
                onPressed: () => setState(() => _meaning = !_meaning),
                child: Text(_meaning ? t.hideMeaning : t.showMeaning),
              ),
            ),
          ),
          if (_meaning) ...[
            SentenceText(widget.item.translation.text, language: widget.baseLanguage, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 4),
            CreditLine(item: widget.item, showIds: true),
          ],
        ],
      ),
    );
  }

  Widget _piece(ThemeData theme, AppLocalizations t, int i, SentencePiece piece, {bool glued = false}) {
    final wordId = piece.wordId;
    final shown = ConstrainedBox(
      // A short word such as "su" is as easy to hit as a long one; the room it
      // needs is shared on both sides.
      constraints: BoxConstraints(minHeight: 48, minWidth: wordId == null || glued ? 0 : 48),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Text.rich(
          TextSpan(text: piece.text, locale: Locale(widget.language)),
          style: theme.textTheme.titleLarge?.copyWith(
            decoration: _asked == i ? TextDecoration.underline : null,
            decorationColor: theme.colorScheme.primary,
            decorationThickness: 2,
          ),
        ),
      ),
    );
    // A name or a mark has no meaning to show; the sentence's label says it.
    if (wordId == null) return ExcludeSemantics(child: shown);
    return Semantics(
      identifier: 'word-${widget.item.id}-$i',
      button: true,
      hint: t.wordHint,
      attributedLabel: courseLabel(piece.text.trim(), widget.language),
      onTap: () => _lookUp(i, wordId),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _lookUp(i, wordId),
        child: shown,
      ),
    );
  }
}

class _WordSheet extends ConsumerWidget {
  const _WordSheet({required this.wordId, required this.language, required this.baseLanguage});

  final String wordId;
  final String language;
  final String baseLanguage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final word = ref.watch(wordProvider(wordId));
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24 + MediaQuery.paddingOf(context).bottom),
      child: SizedBox(
        width: double.infinity,
        child: word.when(
          skipLoadingOnRefresh: !word.hasError,
          loading: () => Center(child: CircularProgressIndicator(semanticsLabel: t.loading)),
          error: (error, _) => LoadError(error: error, identifier: 'word-retry', onRetry: () => openAgain(ref)),
          data: (found) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (found != null)
                Semantics(
                  header: true,
                  child: Text.rich(
                    TextSpan(text: found.word.lemma, locale: Locale(language)),
                    style: text.headlineMedium,
                  ),
                ),
              const SizedBox(height: 12),
              if (found == null || found.word.meanings.isEmpty)
                Text(t.wordNoMeaning, style: text.bodyLarge)
              else ...[
                for (final meaning in found.word.meanings)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 8),
                    child: SentenceText(meaning, language: baseLanguage, style: text.bodyLarge),
                  ),
                const SizedBox(height: 8),
                Text(t.meaningFrom(found.source), style: text.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
