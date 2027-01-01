import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/paper_card.dart';
import '../../l10n/app_localizations.dart';
import 'step_page.dart';

/// "I speak" and "I want to learn" (spec 3, 8): only courses this app holds.
class CoursePickerScreen extends ConsumerStatefulWidget {
  const CoursePickerScreen({super.key, this.courses = shippedCourses});

  final List<String> courses;

  @override
  ConsumerState<CoursePickerScreen> createState() => _CoursePickerScreenState();
}

class _CoursePickerScreenState extends ConsumerState<CoursePickerScreen> {
  late final List<String> _spoken = {for (final c in widget.courses) spokenLanguage(c)}.toList();
  late String _speak;
  String? _course;

  /// The courses for the language the learner speaks.
  List<String> get _offered => [
    for (final c in widget.courses)
      if (spokenLanguage(c) == _speak) c,
  ];

  @override
  void initState() {
    super.initState();
    final phone = ref.read(uiLanguageProvider);
    _choose(_spoken.contains(phone) ? phone : _spoken.first);
  }

  void _choose(String language) {
    _speak = language;
    // One course needs no choice; with more, the learner makes it.
    final offered = _offered;
    _course = offered.length == 1 ? offered.single : null;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final course = _course;
    return StepPage(
      title: t.coursePickerTitle,
      onBack: () => Router.neglect(context, () => context.go('/welcome')),
      identifier: 'course-continue',
      onContinue: course == null
          ? null
          : () async {
              final saved = await ref.read(chosenCourseProvider.notifier).choose(course);
              if (!saved || !context.mounted) return saved;
              // Sign-in comes here when it is built (spec 3). Today first, so
              // that Back from the lesson leads there.
              final router = GoRouter.of(context);
              Router.neglect(context, () => router.go('/'));
              await WidgetsBinding.instance.endOfFrame;
              unawaited(router.push('/lesson'));
              return true;
            },
      children: [
        RadioGroup<String>(
          groupValue: _speak,
          onChanged: (language) => setState(() => _choose(language!)),
          child: PaperCard(
            title: t.iSpeak,
            children: [for (final l in _spoken) _LanguageRow(identifier: 'speak-$l', list: t.iSpeak, language: l, value: l)],
          ),
        ),
        const SizedBox(height: 16),
        RadioGroup<String>(
          groupValue: course,
          onChanged: (c) => setState(() => _course = c),
          child: PaperCard(
            title: t.iWantToLearn,
            children: [
              for (final c in _offered)
                _LanguageRow(
                  identifier: 'learn-${learnedLanguage(c)}',
                  list: t.iWantToLearn,
                  language: learnedLanguage(c),
                  value: c,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A language to choose, in the interface language and in its own.
class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.identifier, required this.list, required this.language, required this.value});

  final String identifier;

  /// The heading of the list it stands in, for a screen reader that lands on it directly.
  final String list;
  final String language;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = AppLocalizations.of(context).courseName(language);
    final own = nativeLanguageNames[language]!;
    return MergeSemantics(
      child: Semantics(
        identifier: identifier,
        hint: list,
        child: RadioListTile<String>(
          value: value,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.trailing,
          title: Text(name, style: theme.textTheme.bodyLarge),
          subtitle: own == name ? null : Text(own, locale: Locale(language)),
        ),
      ),
    );
  }
}
