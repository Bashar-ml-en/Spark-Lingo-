import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/banded_page.dart';
import '../../design/paper_card.dart';
import '../../l10n/app_localizations.dart';
import '../shell/load_error.dart';

/// Where each licence can be read, as its text asks (spec 11).
const _licencePages = {
  'CC BY 2.0 FR': 'creativecommons.org/licenses/by/2.0/fr',
  'CC0 1.0': 'creativecommons.org/publicdomain/zero/1.0',
};

/// Back to the page before, or to You when a link opened this one.
void _back(BuildContext context) => context.canPop() ? context.pop() : context.go('/you');

/// Every source, its licence and its authors (spec 8, 11). Names and licences
/// of the course come from the files that shipped.
class LicencesScreen extends ConsumerWidget {
  const LicencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: BandedPage(
        title: t.licencesTitle,
        onBack: () => _back(context),
        children: [
          Text(t.licencesIntro, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          ..._credits(
            context,
            ref,
            (credits) => [
              _SourceCard(
                name: 'Tatoeba',
                gives: t.sourceSentences,
                lines: [
                  'tatoeba.org',
                  for (final l in credits.sentenceLicences) ...[l, ?_licencePages[l]],
                ],
              ),
              _SourceCard(
                name: credits.glossSource,
                gives: t.sourceGlosses,
                lines: ['kaikki.org', credits.glossLicence, credits.glossLicenceUrl.replaceFirst('https://', '')],
              ),
            ],
          ),
          _SourceCard(name: 'py-fsrs', gives: t.sourceTiming, lines: const ['github.com/open-spaced-repetition/py-fsrs', 'MIT']),
          _SourceCard(name: 'Bitter, Golos Text', gives: t.sourceFonts, lines: const ['SIL OFL 1.1']),
          PaperCard(
            children: [
              LinkRow(
                identifier: 'licences-authors',
                label: t.sentenceAuthors,
                onTap: () => unawaited(context.push('/licences/authors')),
              ),
              const Divider(height: 1),
              LinkRow(
                identifier: 'licences-software',
                label: t.softwareLicences,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: t.appName,
                  applicationVersion: appVersionLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Everyone who wrote or translated a sentence of the course.
class SentenceAuthorsScreen extends ConsumerWidget {
  const SentenceAuthorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: BandedPage(
        title: t.sentenceAuthors,
        onBack: () => _back(context),
        children: _credits(
          context,
          ref,
          (credits) => [
            Text(t.sentenceAuthorsIntro, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            PaperCard(
              children: [
                for (final name in credits.people)
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
                    child: Text(name, style: theme.textTheme.bodyLarge),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

List<Widget> _credits(BuildContext context, WidgetRef ref, List<Widget> Function(CourseCredits) show) {
  final credits = ref.watch(courseCreditsProvider);
  return credits.when(
    skipLoadingOnRefresh: !credits.hasError,
    loading: () => [
      Center(
        child: CircularProgressIndicator(semanticsLabel: AppLocalizations.of(context).loading),
      ),
    ],
    error: (error, _) => [
      LoadError(error: error, identifier: 'licences-retry', onRetry: () => openAgain(ref)),
      const SizedBox(height: 16),
    ],
    data: show,
  );
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.name, required this.gives, required this.lines});

  final String name;
  final String gives;

  /// Its address and licence, exactly as they are written everywhere.
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      child: PaperCard(
        title: name,
        children: [
          Text(gives, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 4),
          for (final line in lines)
            Text(
              line,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
