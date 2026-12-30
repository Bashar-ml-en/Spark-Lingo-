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
}
