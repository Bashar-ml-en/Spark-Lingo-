// You and its licence pages (spec 8): the learner's own choices, and nothing
// that does not work yet.
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/data/services/content_database.dart' show UnreadableContent;
import 'package:spark_lingo/main.dart';

import '../support/course_fake.dart';
import '../support/today_fake.dart';
import '../support/you_fake.dart';

const _credits = CourseCredits(
  people: ['AKINCI81', 'CK', 'duran'],
  sentenceLicences: ['CC BY 2.0 FR', 'CC0 1.0'],
  glossSource: 'English Wiktionary, extracted by Kaikki (wiktextract)',
  glossLicence: 'CC BY-SA 4.0',
  glossLicenceUrl: 'https://creativecommons.org/licenses/by-sa/4.0/',
);

Finder _id(String id) => find.bySemanticsIdentifier(id);

Future<void> _openYou(
  WidgetTester tester, {
  String lang = 'en',
  Size size = const Size(412, 1400),
  double text = 1,
  YouNotifier Function() you = FakeYou.new,
  bool noCredits = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        uiLanguageProvider.overrideWithValue(lang),
        todayProvider.overrideWith((ref) async => fakeToday()),
        youProvider.overrideWith(you),
        chosenCourseProvider.overrideWith(FakeCourse.new),
        courseCreditsProvider.overrideWith((ref) async => noCredits ? throw const UnreadableContent('gone') : _credits),
      ],
      child: const SparkLingoApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.person_outline));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the choices, the course and the version', (tester) async {
    await _openYou(tester);
    expect(find.text('Turkish for English speakers'), findsOneWidget);
    expect(find.text('0.1.0'), findsOneWidget);
    expect(tester.getSemantics(_id('you-target-4')), isSemantics(isChecked: true, label: '4 days a week'));
    expect(tester.getSemantics(_id('you-target-5')), isSemantics(isChecked: false, hasTapAction: true));
  });

  testWidgets('a new choice shows at once, and the limit stops at its end', (tester) async {
    await _openYou(tester);
    await tester.tap(_id('you-target-6'));
    await tester.tap(_id('you-more'));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(_id('you-target-6')), isSemantics(isChecked: true));
    expect(find.text('20'), findsOneWidget);
    expect(find.bySemanticsLabel('20 new sentences a day'), findsOneWidget);
    final more = tester.widget<IconButton>(find.descendant(of: _id('you-more'), matching: find.byType(IconButton)));
    expect(more.onPressed, isNull);
  });

  testWidgets('a target chosen with the keyboard keeps the focus', (tester) async {
    await _openYou(tester);
    for (var i = 0; i < 20 && tester.getSemantics(_id('you-target-6')).getSemanticsData().flagsCollection.isFocused.toBoolOrNull() != true; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    final focused = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(_id('you-target-6')), isSemantics(isChecked: true));
    expect(FocusManager.instance.primaryFocus, focused);
  });

  testWidgets('Reduce motion reaches the whole app', (tester) async {
    await _openYou(tester);
    bool still() => MediaQuery.disableAnimationsOf(tester.element(find.byType(NavigationBar)));
    expect(still(), isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(still(), isTrue);
  });

  testWidgets('a choice that could not be saved says so', (tester) async {
    await _openYou(tester, you: () => FakeYou(saves: false));
    await tester.tap(_id('you-target-6'));
    await tester.pumpAndSettle();
    expect(find.text('Your choice could not be saved. Please try again.'), findsOneWidget);
    expect(tester.getSemantics(_id('you-target-4')), isSemantics(isChecked: true));
  });

  testWidgets('progress that cannot be opened: try again, and the credits stay', (tester) async {
    await _openYou(tester, you: () => FakeYou(broken: true));
    expect(find.text('Your saved progress could not be opened.'), findsOneWidget);
    expect(_id('you-retry'), findsOneWidget);
    expect(_id('you-licences'), findsOneWidget);
    expect(_id('you-backup-save'), findsOneWidget);
  });

  testWidgets('saving a backup says how it ended, and only what is known', (tester) async {
    final you = FakeYou();
    await _openYou(tester, you: () => you);
    Future<void> save(FileSave result, {int skipped = 0}) async {
      you.onSave = () async => (result: result, skipped: skipped);
      await tester.tap(_id('you-backup-save'));
      await tester.pumpAndSettle();
    }

    await save(FileSave.saved);
    expect(find.text('Backup saved.'), findsOneWidget);
    await save(FileSave.cancelled);
    expect(find.textContaining('Backup saved'), findsNothing);
    await save(FileSave.saved, skipped: 2);
    expect(find.text('Backup saved. 2 damaged records could not be included.'), findsOneWidget);
    await save(FileSave.handedToBrowser);
    expect(find.textContaining('Your browser is downloading'), findsOneWidget);
    you.onSave = () async => throw StateError('full');
    await tester.tap(_id('you-backup-save'));
    await tester.pumpAndSettle();
    expect(find.text('The backup could not be saved. Please try again.'), findsOneWidget);
  });

  testWidgets('a failed backup is seen on a small phone with large text, and focus stays', (tester) async {
    final you = FakeYou()..onSave = () async => throw StateError('full');
    await _openYou(tester, you: () => you, size: const Size(320, 568), text: 2);
    final button = find.descendant(of: _id('you-backup-save'), matching: find.byType(FilledButton));
    await tester.scrollUntilVisible(button, 100, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    Focus.of(tester.element(find.descendant(of: button, matching: find.byType(Text)))).requestFocus();
    await tester.pumpAndSettle();
    final focused = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final said = find.text('The backup could not be saved. Please try again.');
    expect(tester.getRect(said).bottom, lessThanOrEqualTo(tester.getRect(find.byType(NavigationBar)).top));
    expect(FocusManager.instance.primaryFocus, focused);
  });

  testWidgets('restoring asks first, and Cancel restores nothing', (tester) async {
    final you = FakeYou();
    await _openYou(tester, you: () => you);
    await tester.tap(_id('you-backup-restore'));
    await tester.pumpAndSettle();
    expect(find.text('The file holds 12 answers. The backup is added to what is saved here. No answers are deleted. '
        'Newer choices in the file replace those here.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect((you.restored, find.text('Backup restored.').evaluate().length), (0, 0));
    await tester.tap(_id('you-backup-restore'));
    await tester.pumpAndSettle();
    await tester.tap(_id('you-restore-confirm'));
    await tester.pumpAndSettle();
    expect(you.restored, 1);
    expect(find.text('Backup restored.'), findsOneWidget);
  });

  testWidgets('a wrong file and a failed restore say that nothing changed', (tester) async {
    final you = FakeYou()..onPick = () async => throw const NotABackup('x');
    await _openYou(tester, you: () => you);
    await tester.tap(_id('you-backup-restore'));
    await tester.pumpAndSettle();
    expect(find.textContaining('This file is not a backup'), findsOneWidget);
    you
      ..onPick = (() async => const PickedBackup(file: '', answers: 1))
      ..onRestore = () async => throw StateError('full');
    await tester.tap(_id('you-backup-restore'));
    await tester.pumpAndSettle();
    await tester.tap(_id('you-restore-confirm'));
    await tester.pumpAndSettle();
    expect(find.text('The backup could not be restored. Nothing was changed.'), findsOneWidget);
  });

  testWidgets('sources, authors and software licences open, and lead back', (tester) async {
    await _openYou(tester);
    await tester.tap(_id('you-licences'));
    await tester.pumpAndSettle();
    for (final text in ['Tatoeba', 'CC BY 2.0 FR', 'CC0 1.0', 'CC BY-SA 4.0', 'py-fsrs', 'MIT', 'SIL OFL 1.1']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    await tester.tap(_id('licences-authors'));
    await tester.pumpAndSettle();
    expect(find.text('AKINCI81'), findsOneWidget);
    expect(tester.getSemantics(find.text('Sentence authors')), isSemantics(namesRoute: true, isHeader: true));
    // The whole 48 px of the arrow works, to its outer edge.
    final arrow = tester.getRect(find.widgetWithIcon(IconButton, Icons.arrow_back));
    expect(arrow.size, const Size(48, 48));
    await tester.tapAt(arrow.centerLeft + const Offset(1, 0));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_id('licences-software'));
    await tester.pumpAndSettle();
    await tester.tap(_id('licences-software'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LicensePage), findsOneWidget);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.byTooltip('Back'));
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(_id('you-licences'), findsOneWidget);
  });

  testWidgets('without the course file, the other credits still show', (tester) async {
    await _openYou(tester, noCredits: true);
    await tester.tap(_id('you-licences'));
    await tester.pumpAndSettle();
    expect(_id('licences-retry'), findsOneWidget);
    expect(find.text('py-fsrs'), findsOneWidget);
  });

  testWidgets('fits a 320 px phone at 200% text and a wide screen, in every language', (tester) async {
    for (final lang in ['en', 'de', 'es', 'fr', 'id', 'it', 'nl', 'pt', 'ru', 'sv', 'tr']) {
      for (final (size, text) in [(const Size(320, 800), 2.0), (const Size(1000, 700), 1.0)]) {
        await _openYou(tester, lang: lang, size: size, text: text);
        expect(tester.takeException(), isNull, reason: '$lang $size');
        await tester.scrollUntilVisible(_id('you-backup-restore'), 200, scrollable: find.byType(Scrollable).last);
        await tester.pumpAndSettle();
        await tester.tap(_id('you-backup-restore'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$lang $size restore question');
        await tester.ensureVisible(_id('you-restore-confirm'));
        await tester.tap(_id('you-restore-confirm'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(_id('you-licences'), 200, scrollable: find.byType(Scrollable).last);
        await tester.pumpAndSettle();
        await tester.tap(_id('you-licences'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$lang $size licences');
        await tester.ensureVisible(_id('licences-authors'));
        await tester.pumpAndSettle();
        await tester.tap(_id('licences-authors'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$lang $size authors');
      }
    }
  });

  testWidgets('every control is large enough and labelled', (tester) async {
    final handle = tester.ensureSemantics();
    await _openYou(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
