import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/banded_page.dart';
import '../../design/paper_card.dart';
import '../../design/seed_packet.dart';
import '../../l10n/app_localizations.dart';
import '../lesson/recall_card.dart' show SentenceText;
import '../shell/load_error.dart';
import '../shell/refresh_on_return.dart';

/// Read (spec 5.6, 8; Stitch draft A chosen 2027-01-01): the shelves, each
/// with the share of its words the learner knows now.
class ReadScreen extends ConsumerWidget {
  const ReadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final shelves = ref.watch(readProvider);
    return RefreshOnReturn(
      path: '/read',
      onReturn: () => ref.invalidate(readProvider),
      child: BandedPage(
        title: t.tabRead,
        children: shelves.when(
          // Trying again after an error shows that it is working.
          skipLoadingOnRefresh: !shelves.hasError,
          loading: () => [Center(child: CircularProgressIndicator(semanticsLabel: t.loading))],
          error: (error, _) => [LoadError(error: error, identifier: 'read-retry', onRetry: () => openAgain(ref))],
          data: (shelves) => shelves.isEmpty
              ? [Text(t.shelvesEmpty, style: text.bodyLarge)]
              : [
                  Text(t.readIntro(shelfOpensAt / 100), style: text.bodyLarge),
                  const SizedBox(height: 16),
                  for (final shelf in shelves) ...[_ShelfCard(shelf: shelf), const SizedBox(height: 16)],
                  Text(t.shelfNote, style: text.bodyMedium),
                  const SizedBox(height: 8),
                  Text(t.knownWordNote, style: text.bodyMedium),
                ],
        ),
      ),
    );
  }
}

class _ShelfCard extends StatelessWidget {
  const _ShelfCard({required this.shelf});

  final ShelfView shelf;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final open = shelf.isOpen;
    return MergeSemantics(
      child: Semantics(
        identifier: 'shelf-${shelf.id}',
        button: open,
        child: PaperCard(
          quiet: !open,
          onTap: open ? () => unawaited(context.push('/read/${shelf.id}')) : null,
          children: [
            Row(
              children: [
                Expanded(child: SentenceText(shelf.title, language: shelf.language, style: theme.textTheme.titleLarge)),
                const SizedBox(width: 12),
                Icon(open ? Icons.chevron_right : Icons.lock_outline, color: theme.colorScheme.onSurfaceVariant),
              ],
            ),
            const SizedBox(height: 4),
            Text(t.shelfSentences(shelf.sentences), style: muted),
            const SizedBox(height: 16),
            // The number below says the same.
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: shelf.percent / 100,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: SeedPacket.of(context).marigold,
                backgroundColor: theme.colorScheme.outlineVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(t.shelfWordsKnown(shelf.percent / 100), style: theme.textTheme.bodyLarge),
                if (!open)
                  Text(t.shelfOpensAt(shelfOpensAt / 100), style: theme.textTheme.bodyLarge)
                else if (shelf.isEasy)
                  Text(
                    t.easyRead,
                    style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
