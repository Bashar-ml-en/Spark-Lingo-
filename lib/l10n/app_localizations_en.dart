// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Start a lesson';

  @override
  String get homeReview => 'Review';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new sentences left today',
      one: '1 new sentence left today',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sentences to review',
      one: '1 sentence to review',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew =>
      'No new sentences left today. Come back tomorrow.';

  @override
  String get homeNothingDue => 'Nothing to review right now.';

  @override
  String get loadError => 'The course could not be opened.';

  @override
  String get progressError => 'Your saved progress could not be opened.';

  @override
  String get tryAgain => 'Try again';

  @override
  String sessionPosition(int position, int total) {
    return '$position of $total';
  }

  @override
  String get sessionClose => 'Close';

  @override
  String get meetPrompt => 'What does it mean?';

  @override
  String get answerRight => 'Right.';

  @override
  String get meetWrong => 'Not this one. The right meaning is marked.';

  @override
  String get continueButton => 'Continue';

  @override
  String get recallBuild => 'Build the sentence';

  @override
  String get recallType => 'Type the sentence';

  @override
  String get recallCheck => 'Check';

  @override
  String get recallStartOver => 'Start over';

  @override
  String get recallShowAnswer => 'Show answer';

  @override
  String get recallLocated => 'Look again at the marked word. One more try.';

  @override
  String get recallRevealed => 'Here is the sentence. It will come back soon.';

  @override
  String get recallAnswerLabel => 'Your answer';

  @override
  String get tileAddHint => 'Add to your answer';

  @override
  String get tileRemoveHint => 'Remove from your answer';

  @override
  String markedWord(String word) {
    return '$word: look again';
  }

  @override
  String credit(String author, String translator) {
    return 'Sentence by $author, translation by $translator, from Tatoeba';
  }

  @override
  String get lessonDone => 'Lesson done';

  @override
  String get reviewDone => 'Reviews done';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You answered $count sentences this session.',
      one: 'You answered 1 sentence this session.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Done';

  @override
  String get saveError => 'Your answer could not be saved. Please try again.';

  @override
  String get rightMeaning => 'Right meaning';

  @override
  String get missingWord => 'A word is missing here';

  @override
  String get tabToday => 'Today';

  @override
  String get tabRead => 'Read';

  @override
  String get tabProgress => 'Progress';

  @override
  String get tabYou => 'You';

  @override
  String get notBuiltYet => 'This part of the app is not built yet.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'English',
      'tr': 'Turkish',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'This week';

  @override
  String get daysPractised => 'Days practised this week';

  @override
  String daysOfTarget(int days, int target) {
    return '$days of $target';
  }

  @override
  String dayPractised(String date) {
    return '$date: practised';
  }

  @override
  String dayToDo(String date) {
    return '$date: to do this week';
  }

  @override
  String dayRest(String date) {
    return '$date: rest day';
  }

  @override
  String get legendPractised => 'Practised';

  @override
  String get legendToDo => 'To do';

  @override
  String get legendRest => 'Rest';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more in the next 3 days',
      one: '1 more in the next 3 days',
      zero: 'No more due in the next 3 days',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'Next in your course';

  @override
  String sentencesStarted(int started, int size) {
    return 'Sentences started: $started of $size';
  }

  @override
  String get courseAllStarted =>
      'You have started every sentence in this course.';

  @override
  String get loading => 'Loading';

  @override
  String get practiceTitle => 'Practice';

  @override
  String get courseLabel => 'Course';

  @override
  String get targetLabel => 'Practice days a week';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days a week',
      one: '$count day a week',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'New sentences a day';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new sentences a day',
      one: '$count new sentence a day',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Fewer new sentences';

  @override
  String get moreNew => 'More new sentences';

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get choiceSaveError =>
      'Your choice could not be saved. Please try again.';

  @override
  String get aboutTitle => 'About';

  @override
  String get licencesTitle => 'Sources and licences';

  @override
  String get versionLabel => 'Version';

  @override
  String get licencesIntro =>
      'Volunteers wrote and translated the sentences in this app. They are shown unchanged.';

  @override
  String get sourceSentences => 'Sentences and translations';

  @override
  String get sourceGlosses => 'Word meanings: a selection, wording unchanged';

  @override
  String get sourceTiming => 'Review timing';

  @override
  String get sourceFonts => 'Typefaces';

  @override
  String get sentenceAuthors => 'Sentence authors';

  @override
  String get sentenceAuthorsIntro =>
      'These people wrote or translated the sentences of this course on Tatoeba.';

  @override
  String get softwareLicences => 'Software licences';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'Turkish for English speakers',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'Your progress';

  @override
  String get backupIntro =>
      'Your answers are saved on this device. Keep a backup file in case you lose the device or uninstall the app.';

  @override
  String get backupSave => 'Save a backup';

  @override
  String get backupRestore => 'Restore a backup';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String get backupDownloading =>
      'Your browser is downloading the backup. Check your downloads.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count damaged records could not be included.',
      one: '$count damaged record could not be included.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError =>
      'The backup could not be saved. Please try again.';

  @override
  String get backupNotReadable =>
      'This file is not a backup that this version of Spark Lingo can read. Nothing was changed.';

  @override
  String get restoreQuestion => 'Restore this backup?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The file holds $count answers.',
      one: 'The file holds $count answer.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'The backup is added to what is saved here. No answers are deleted. Newer choices in the file replace those here.';

  @override
  String get restoreNow => 'Restore';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get restoreError =>
      'The backup could not be restored. Nothing was changed.';

  @override
  String get welcomeLine =>
      'Learn a language from real sentences, a few minutes a day.';

  @override
  String get startButton => 'Start';

  @override
  String get coursePickerTitle => 'Choose your course';

  @override
  String get iSpeak => 'I speak';

  @override
  String get iWantToLearn => 'I want to learn';

  @override
  String get rhythmTitle => 'Your week';

  @override
  String get rhythmQuestion => 'How many days a week do you want to practise?';

  @override
  String get rhythmAnyDays =>
      'Any days you like. Rest days are part of the plan.';

  @override
  String rhythmLater(String tab) {
    return 'You can change this later on “$tab”.';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Short reads made of real sentences. A shelf opens when you know $percentString of its words.';
  }

  @override
  String shelfSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sentences',
      one: '$count sentence',
    );
    return '$_temp0';
  }

  @override
  String shelfWordsKnown(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString of words known';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Opens at $percentString';
  }

  @override
  String get easyRead => 'Easy read';

  @override
  String get shelfNote =>
      'Share of this shelf’s words you know, not a reading level.';

  @override
  String get knownWordNote =>
      'You know a word when you have remembered it, with its endings, more than a day after you first met it, and are still likely to remember it now.';

  @override
  String get shelvesEmpty => 'This course has no reading shelves yet.';

  @override
  String get shelfClosed => 'This shelf is not open.';

  @override
  String get showMeaning => 'Show meaning';

  @override
  String get hideMeaning => 'Hide meaning';

  @override
  String get wordHint => 'Shows its meaning';

  @override
  String get wordNoMeaning => 'The dictionary has no meaning for this word.';

  @override
  String meaningFrom(String source) {
    return 'Meaning from $source';
  }
}
