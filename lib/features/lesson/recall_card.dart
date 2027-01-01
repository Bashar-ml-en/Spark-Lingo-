import 'package:flutter/semantics.dart'
    show AttributedString, LocaleStringAttribute;
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/content/course.dart';
import '../../design/seed_packet.dart';
import '../../l10n/app_localizations.dart';

/// A sentence in the language being learned, exactly as its author wrote it.
class SentenceText extends StatelessWidget {
  const SentenceText(
    this.text, {
    super.key,
    required this.language,
    this.style,
  });

  final String text;

  /// The text's own language, so a screen reader reads it with that voice.
  final String language;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(text: text, locale: Locale(language)),
    style: style ?? Theme.of(context).textTheme.headlineSmall,
  );
}

/// A screen-reader label for a course word, in the word's own language.
AttributedString courseLabel(String text, String language) => AttributedString(
  text,
  attributes: [
    LocaleStringAttribute(
      range: TextRange(start: 0, end: text.length),
      locale: Locale(language),
    ),
  ],
);

/// The Tatoeba credit both authors are owed (spec 11), with the sentence
/// numbers where the learner has asked for it.
class CreditLine extends StatelessWidget {
  const CreditLine({super.key, required this.item, this.showIds = false});

  final CourseItem item;
  final bool showIds;

  String _name(CreditedText t) => showIds ? '${t.author} (#${t.sentenceId})' : t.author;

  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context)
        .credit(_name(item.sentence), _name(item.translation)),
    style: Theme.of(context).textTheme.bodySmall,
  );
}

/// Recall (spec 5.1, 5.2): the cue in the learner's language; the learner
/// builds the sentence from tiles or types it. A wrong answer marks
/// the first wrong word in umber and allows one retry; then the sentence is
/// shown. Every answer is saved by the [LessonFlow].
class RecallCard extends StatefulWidget {
  const RecallCard({super.key, required this.flow});

  final LessonFlow flow;

  @override
  State<RecallCard> createState() => _RecallCardState();
}

class _RecallCardState extends State<RecallCard> {
  /// Indexes into the card's tiles, in the order laid.
  final _placed = <int>[];
  final _typed = TextEditingController();
  final _field = FocusNode();

  /// The answer changed since it was checked: the mark no longer points at
  /// what is on screen, so it is hidden (the retry message stays).
  var _edited = false;

  int? get _mark => _edited ? null : flow.wrongWord;

  void _edit(VoidCallback change) => setState(() {
    change();
    _edited = true;
  });

  Future<void> _check() async {
    _edited = false;
    await flow.submit(_answer);
    // A located retry keeps the keyboard where the learner is typing.
    if (mounted && typing && flow.stage == LessonStage.located) {
      _field.requestFocus();
    }
  }

  bool get _busy => flow.busy;

  LessonFlow get flow => widget.flow;
  LessonCard get card => flow.card!;
  bool get typing => card.typing;
  bool get answering =>
      flow.stage == LessonStage.recall || flow.stage == LessonStage.located;

  @override
  void dispose() {
    _typed.dispose();
    _field.dispose();
    super.dispose();
  }

  List<String> get _answer => typing
      ? _typed.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList()
      : [for (final i in _placed) card.tiles[i]];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stage = flow.stage;
    final canCheck =
        !_busy && (typing ? _typed.text.trim().isNotEmpty : _placed.isNotEmpty);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        SentenceText(card.item.translation.text, language: flow.baseLanguage),
        const SizedBox(height: 8),
        Text(
          typing ? t.recallType : t.recallBuild,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 20),
        if (answering) ...[
          if (typing) _typedAnswer(t) else _tileAnswer(t),
          if (stage == LessonStage.located) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(t.recallLocated, style: theme.textTheme.bodyLarge),
            ),
          ],
          if (flow.saveFailed) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(t.saveError, style: theme.textTheme.bodyLarge),
            ),
          ],
          const SizedBox(height: 20),
          Semantics(
            identifier: 'recall-check',
            child: FilledButton(
              onPressed: canCheck ? _check : null,
              child: Text(t.recallCheck),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              if (!typing)
                Semantics(
                  identifier: 'recall-start-over',
                  child: TextButton(
                    onPressed: _placed.isEmpty
                        ? null
                        : () => _edit(_placed.clear),
                    child: Text(t.recallStartOver),
                  ),
                ),
              Semantics(
                identifier: 'recall-show-answer',
                child: TextButton(
                  onPressed: _busy ? null : flow.reveal,
                  child: Text(t.recallShowAnswer),
                ),
              ),
            ],
          ),
        ] else ...[
          SentenceText(card.item.sentence.text, language: flow.learnLanguage),
          const SizedBox(height: 8),
          CreditLine(item: card.item),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              stage == LessonStage.right ? t.answerRight : t.recallRevealed,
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

  Widget _typedAnswer(AppLocalizations t) {
    final wrong = _mark;
    final words = _answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          identifier: 'recall-input',
          child: TextField(
            controller: _typed,
            focusNode: _field,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: t.recallAnswerLabel,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => _edit(() {}),
            // Enter checks the answer and keeps the field focused.
            onEditingComplete: () {},
            onSubmitted: (_) {
              if (_typed.text.trim().isNotEmpty && !_busy) _check();
            },
          ),
        ),
        if (wrong != null) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              for (final (i, w) in words.indexed)
                _Word(word: w, marked: i == wrong),
              if (wrong >= words.length) const _MissingMark(),
            ],
          ),
        ],
      ],
    );
  }

  Widget _tileAnswer(AppLocalizations t) {
    final wrong = _mark;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The answer line: tap a word to send it back.
        Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outline, width: 2),
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (pos, i) in _placed.indexed)
                _Tile(
                  language: flow.learnLanguage,
                  word: card.tiles[i],
                  hint: t.tileRemoveHint,
                  marked: pos == wrong,
                  id: 'answer-tile-$pos',
                  onTap: _busy
                      ? null
                      : () => _edit(() => _placed.removeAt(pos)),
                ),
              // A missing word: the mark sits where the next word should go.
              if (wrong != null && wrong >= _placed.length)
                const _MissingMark(),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // The word bank keeps its height as it empties, so Check does not
        // move under the learner's finger.
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, w) in card.tiles.indexed)
                if (!_placed.contains(i))
                  _Tile(
                    language: flow.learnLanguage,
                    word: w,
                    hint: t.tileAddHint,
                    marked: false,
                    id: 'bank-tile-$i',
                    onTap: _busy ? null : () => _edit(() => _placed.add(i)),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A word tile. The word that needs another look gets a thick umber border
/// and says so to screen readers; red is never used for mistakes (spec 10).
class _Tile extends StatelessWidget {
  const _Tile({
    required this.language,
    required this.word,
    required this.hint,
    required this.marked,
    required this.id,
    this.onTap,
  });

  final String language;
  final String word;
  final String hint;
  final bool marked;
  final String id;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = SeedPacket.of(context);
    final theme = Theme.of(context);
    // One screen-reader stop per tile: the word (or "word: look again"), its
    // hint and the button's own tap action.
    return MergeSemantics(
      child: Semantics(
        identifier: id,
        hint: hint,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            backgroundColor: theme.colorScheme.surfaceContainerLowest,
            side: BorderSide(
              color: marked ? p.umber : theme.colorScheme.outline,
              width: marked ? 3 : 1,
            ),
          ),
          onPressed: onTap,
          child: Semantics(
            label: marked
                ? AppLocalizations.of(context).markedWord(word)
                : null,
            attributedLabel: marked ? null : courseLabel(word, language),
            excludeSemantics: true,
            child: Text(word, style: theme.textTheme.titleMedium),
          ),
        ),
      ),
    );
  }
}

/// A typed word, marked in umber when it needs another look.
class _Word extends StatelessWidget {
  const _Word({required this.word, required this.marked});

  final String word;
  final bool marked;

  @override
  Widget build(BuildContext context) {
    final p = SeedPacket.of(context);
    final text = Text(word, style: Theme.of(context).textTheme.titleMedium);
    if (!marked) return text;
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).markedWord(word),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: p.umber, width: 3)),
        ),
        child: text,
      ),
    );
  }
}

/// Where a word is missing at the end of the answer.
class _MissingMark extends StatelessWidget {
  const _MissingMark();

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: AppLocalizations.of(context).missingWord,
    child: SizedBox(
      width: 48,
      height: 48,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(height: 4, color: SeedPacket.of(context).umber),
      ),
    ),
  );
}
