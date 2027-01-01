import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('it'),
    Locale('nl'),
    Locale('pt'),
    Locale('ru'),
    Locale('sv'),
    Locale('tr'),
  ];

  /// The app's name. A brand name: the same in every language, never translated.
  ///
  /// In en, this message translates to:
  /// **'Spark Lingo'**
  String get appName;

  /// Button on the home screen that starts a lesson of new sentences.
  ///
  /// In en, this message translates to:
  /// **'Start a lesson'**
  String get homeStartLesson;

  /// Button on the home screen that starts the due reviews.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get homeReview;

  /// How many new sentences the learner can still start today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 new sentence left today} other{{count} new sentences left today}}'**
  String homeNewLeft(int count);

  /// How many sentences are due for review now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 sentence to review} other{{count} sentences to review}}'**
  String homeDue(int count);

  /// Shown when today's new sentences are used up.
  ///
  /// In en, this message translates to:
  /// **'No new sentences left today. Come back tomorrow.'**
  String get homeNothingNew;

  /// Shown when no sentence is due for review.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review right now.'**
  String get homeNothingDue;

  /// Shown when the course file cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'The course could not be opened.'**
  String get loadError;

  /// Shown when the learner's saved answers cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'Your saved progress could not be opened.'**
  String get progressError;

  /// Button that tries to open the course again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Position in the lesson, for example '4 of 5'.
  ///
  /// In en, this message translates to:
  /// **'{position} of {total}'**
  String sessionPosition(int position, int total);

  /// Tooltip of the button that leaves the lesson.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get sessionClose;

  /// Question under a new sentence: pick its meaning from the options.
  ///
  /// In en, this message translates to:
  /// **'What does it mean?'**
  String get meetPrompt;

  /// Short feedback after a right answer.
  ///
  /// In en, this message translates to:
  /// **'Right.'**
  String get answerRight;

  /// Feedback after picking a wrong meaning; the right option is now marked.
  ///
  /// In en, this message translates to:
  /// **'Not this one. The right meaning is marked.'**
  String get meetWrong;

  /// Button that moves on to the next sentence.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Instruction: build the sentence from the word tiles.
  ///
  /// In en, this message translates to:
  /// **'Build the sentence'**
  String get recallBuild;

  /// Instruction: type the sentence in the language being learned.
  ///
  /// In en, this message translates to:
  /// **'Type the sentence'**
  String get recallType;

  /// Button that checks the learner's answer.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get recallCheck;

  /// Button that puts all word tiles back.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get recallStartOver;

  /// Button that shows the right sentence.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get recallShowAnswer;

  /// Feedback after a wrong answer: one word is marked and the learner may try once more.
  ///
  /// In en, this message translates to:
  /// **'Look again at the marked word. One more try.'**
  String get recallLocated;

  /// Shown with the revealed sentence; the sentence will be practised again soon.
  ///
  /// In en, this message translates to:
  /// **'Here is the sentence. It will come back soon.'**
  String get recallRevealed;

  /// Label of the text field where the learner types the sentence.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get recallAnswerLabel;

  /// Screen-reader hint on a word tile that is not yet in the answer.
  ///
  /// In en, this message translates to:
  /// **'Add to your answer'**
  String get tileAddHint;

  /// Screen-reader hint on a word tile that is in the answer.
  ///
  /// In en, this message translates to:
  /// **'Remove from your answer'**
  String get tileRemoveHint;

  /// Screen-reader label for the word that needs another look.
  ///
  /// In en, this message translates to:
  /// **'{word}: look again'**
  String markedWord(String word);

  /// Credit under each sentence: who wrote it and who translated it on Tatoeba.
  ///
  /// In en, this message translates to:
  /// **'Sentence by {author}, translation by {translator}, from Tatoeba'**
  String credit(String author, String translator);

  /// Title at the end of a lesson.
  ///
  /// In en, this message translates to:
  /// **'Lesson done'**
  String get lessonDone;

  /// Title at the end of a review session.
  ///
  /// In en, this message translates to:
  /// **'Reviews done'**
  String get reviewDone;

  /// How many sentences the learner answered in this session.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{You answered 1 sentence this session.} other{You answered {count} sentences this session.}}'**
  String answeredCount(int count);

  /// Button that closes the end screen.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneButton;

  /// Shown when an answer could not be saved; the learner can answer again.
  ///
  /// In en, this message translates to:
  /// **'Your answer could not be saved. Please try again.'**
  String get saveError;

  /// Screen-reader label on the option that is the right meaning, after a choice.
  ///
  /// In en, this message translates to:
  /// **'Right meaning'**
  String get rightMeaning;

  /// Screen-reader label for the mark where a word is missing from the answer.
  ///
  /// In en, this message translates to:
  /// **'A word is missing here'**
  String get missingWord;

  /// Bottom tab: Today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// Bottom tab: Read (shelves of sentences).
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get tabRead;

  /// Bottom tab: Progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get tabProgress;

  /// Bottom tab: You (settings and account).
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tabYou;

  /// Shown on a tab whose screen is not built yet.
  ///
  /// In en, this message translates to:
  /// **'This part of the app is not built yet.'**
  String get notBuiltYet;

  /// A language, by its code: the one being learned or the one the learner speaks.
  ///
  /// In en, this message translates to:
  /// **'{language, select, en{English} tr{Turkish} other{{language}}}'**
  String courseName(String language);

  /// Title of Today's weekly rhythm card.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// Label above the count of days practised this week.
  ///
  /// In en, this message translates to:
  /// **'Days practised this week'**
  String get daysPractised;

  /// Days practised this week out of the weekly target, e.g. '2 of 4'.
  ///
  /// In en, this message translates to:
  /// **'{days} of {target}'**
  String daysOfTarget(int days, int target);

  /// Screen-reader label of a practised day; date is the full date.
  ///
  /// In en, this message translates to:
  /// **'{date}: practised'**
  String dayPractised(String date);

  /// Screen-reader label of a day still needed for this week's target.
  ///
  /// In en, this message translates to:
  /// **'{date}: to do this week'**
  String dayToDo(String date);

  /// Screen-reader label of a rest day.
  ///
  /// In en, this message translates to:
  /// **'{date}: rest day'**
  String dayRest(String date);

  /// Legend: filled square.
  ///
  /// In en, this message translates to:
  /// **'Practised'**
  String get legendPractised;

  /// Legend: outlined square, a day still needed this week.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get legendToDo;

  /// Legend: dashed square, a rest day.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get legendRest;

  /// Title of Today's reviews card.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// Reviews falling due in the next 3 days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No more due in the next 3 days} one{1 more in the next 3 days} other{{count} more in the next 3 days}}'**
  String dueSoon(int count);

  /// Title of Today's course card.
  ///
  /// In en, this message translates to:
  /// **'Next in your course'**
  String get nextInCourse;

  /// Sentences of the current unit the learner has started, of the unit's size.
  ///
  /// In en, this message translates to:
  /// **'Sentences started: {started} of {size}'**
  String sentencesStarted(int started, int size);

  /// Shown when every sentence of the course has been started.
  ///
  /// In en, this message translates to:
  /// **'You have started every sentence in this course.'**
  String get courseAllStarted;

  /// Screen-reader label of a loading indicator.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// Heading on You: the learner's practice settings.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceTitle;

  /// Row on You: the course being learned.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get courseLabel;

  /// Row on You: how many days a week the learner wants to practise.
  ///
  /// In en, this message translates to:
  /// **'Practice days a week'**
  String get targetLabel;

  /// Screen-reader label of one choice, 3 to 7.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day a week} other{{count} days a week}}'**
  String targetChoice(int count);

  /// Row on You: how many new sentences to start a day.
  ///
  /// In en, this message translates to:
  /// **'New sentences a day'**
  String get newADayLabel;

  /// Read by a screen reader with the number of new sentences a day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} new sentence a day} other{{count} new sentences a day}}'**
  String newADayCount(int count);

  /// Button that lowers the number of new sentences a day.
  ///
  /// In en, this message translates to:
  /// **'Fewer new sentences'**
  String get fewerNew;

  /// Button that raises the number of new sentences a day.
  ///
  /// In en, this message translates to:
  /// **'More new sentences'**
  String get moreNew;

  /// Switch on You that stops animations.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reduceMotion;

  /// Shown when a choice on You could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Your choice could not be saved. Please try again.'**
  String get choiceSaveError;

  /// Heading on You: about the app.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// Row on You, and the title of the page it opens: where the content comes from.
  ///
  /// In en, this message translates to:
  /// **'Sources and licences'**
  String get licencesTitle;

  /// Row on You: the app's version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// First lines of the sources page.
  ///
  /// In en, this message translates to:
  /// **'Volunteers wrote and translated the sentences in this app. They are shown unchanged.'**
  String get licencesIntro;

  /// What Tatoeba gives the course.
  ///
  /// In en, this message translates to:
  /// **'Sentences and translations'**
  String get sourceSentences;

  /// What Wiktionary gives the course. The licence asks us to say what was changed.
  ///
  /// In en, this message translates to:
  /// **'Word meanings: a selection, wording unchanged'**
  String get sourceGlosses;

  /// What py-fsrs gives the app: when a review comes back.
  ///
  /// In en, this message translates to:
  /// **'Review timing'**
  String get sourceTiming;

  /// What the two fonts are.
  ///
  /// In en, this message translates to:
  /// **'Typefaces'**
  String get sourceFonts;

  /// Row and page title: the people who wrote or translated the sentences.
  ///
  /// In en, this message translates to:
  /// **'Sentence authors'**
  String get sentenceAuthors;

  /// First line of the authors page.
  ///
  /// In en, this message translates to:
  /// **'These people wrote or translated the sentences of this course on Tatoeba.'**
  String get sentenceAuthorsIntro;

  /// Row that opens the licences of the software used.
  ///
  /// In en, this message translates to:
  /// **'Software licences'**
  String get softwareLicences;

  /// The course on You: the language learned and the language it is taught in.
  ///
  /// In en, this message translates to:
  /// **'{course, select, tr_en{Turkish for English speakers} other{{course}}}'**
  String courseFullName(String course);

  /// Heading on You: the card about the learner's saved progress and its backup.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get yourProgress;

  /// What a backup is for.
  ///
  /// In en, this message translates to:
  /// **'Your answers are saved on this device. Keep a backup file in case you lose the device or uninstall the app.'**
  String get backupIntro;

  /// Button: saves a backup file.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get backupSave;

  /// Button: opens a backup file.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get backupRestore;

  /// Shown after the file was saved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupSaved;

  /// On the web only: the browser took the file as a download and the app cannot know more.
  ///
  /// In en, this message translates to:
  /// **'Your browser is downloading the backup. Check your downloads.'**
  String get backupDownloading;

  /// Added after a backup was saved: records too damaged to read were left out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} damaged record could not be included.} other{{count} damaged records could not be included.}}'**
  String backupSkipped(int count);

  /// Shown when the file could not be saved.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be saved. Please try again.'**
  String get backupSaveError;

  /// Shown when the chosen file is not a backup or comes from a newer version.
  ///
  /// In en, this message translates to:
  /// **'This file is not a backup that this version of Spark Lingo can read. Nothing was changed.'**
  String get backupNotReadable;

  /// Title of the question before restoring.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreQuestion;

  /// In that question: how many answers the file holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The file holds {count} answer.} other{The file holds {count} answers.}}'**
  String restoreAnswers(int count);

  /// In that question: restoring merges; answers are kept, and newer settings in the file win.
  ///
  /// In en, this message translates to:
  /// **'The backup is added to what is saved here. No answers are deleted. Newer choices in the file replace those here.'**
  String get restoreExplain;

  /// Button that restores the chosen backup.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreNow;

  /// Shown after restoring.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupRestored;

  /// Shown when restoring failed; it is all or nothing.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be restored. Nothing was changed.'**
  String get restoreError;

  /// The one sentence on Welcome: what the app is.
  ///
  /// In en, this message translates to:
  /// **'Learn a language from real sentences, a few minutes a day.'**
  String get welcomeLine;

  /// The only button on Welcome.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startButton;

  /// Title of the course picker.
  ///
  /// In en, this message translates to:
  /// **'Choose your course'**
  String get coursePickerTitle;

  /// Heading above the learner's own language. Language names stand below it on their own line, as in a list.
  ///
  /// In en, this message translates to:
  /// **'I speak'**
  String get iSpeak;

  /// Heading above the languages to learn. Language names stand below it on their own line, as in a list.
  ///
  /// In en, this message translates to:
  /// **'I want to learn'**
  String get iWantToLearn;

  /// Title of the page asked once, after the first lesson.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get rhythmTitle;

  /// Heading above the choices 3 to 7.
  ///
  /// In en, this message translates to:
  /// **'How many days a week do you want to practise?'**
  String get rhythmQuestion;

  /// Under the choices: the days are free and resting is fine.
  ///
  /// In en, this message translates to:
  /// **'Any days you like. Rest days are part of the plan.'**
  String get rhythmAnyDays;

  /// Under the choices. {tab} is the name of the You tab.
  ///
  /// In en, this message translates to:
  /// **'You can change this later on “{tab}”.'**
  String rhythmLater(String tab);

  /// Under the title of Read. {percent} is the share that opens a shelf.
  ///
  /// In en, this message translates to:
  /// **'Short reads made of real sentences. A shelf opens when you know {percent} of its words.'**
  String readIntro(double percent);

  /// How many sentences stand on a shelf.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} sentence} other{{count} sentences}}'**
  String shelfSentences(int count);

  /// On a shelf: the share of its words the learner knows now.
  ///
  /// In en, this message translates to:
  /// **'{percent} of words known'**
  String shelfWordsKnown(double percent);

  /// On a closed shelf: the share of known words that opens it.
  ///
  /// In en, this message translates to:
  /// **'Opens at {percent}'**
  String shelfOpensAt(double percent);

  /// On a shelf whose words are almost all known.
  ///
  /// In en, this message translates to:
  /// **'Easy read'**
  String get easyRead;

  /// Under the shelves: what the percentage is, and is not.
  ///
  /// In en, this message translates to:
  /// **'Share of this shelf’s words you know, not a reading level.'**
  String get shelfNote;

  /// Under the shelves: when a word counts as known.
  ///
  /// In en, this message translates to:
  /// **'You know a word when you have remembered it, with its endings, more than a day after you first met it, and are still likely to remember it now.'**
  String get knownWordNote;

  /// Read, when the course has no shelves.
  ///
  /// In en, this message translates to:
  /// **'This course has no reading shelves yet.'**
  String get shelvesEmpty;

  /// When a link leads to a shelf that is closed or does not exist, so without "yet".
  ///
  /// In en, this message translates to:
  /// **'This shelf is not open.'**
  String get shelfClosed;

  /// Button under a sentence: shows its translation.
  ///
  /// In en, this message translates to:
  /// **'Show meaning'**
  String get showMeaning;

  /// Button under a sentence: hides its translation again.
  ///
  /// In en, this message translates to:
  /// **'Hide meaning'**
  String get hideMeaning;

  /// Screen-reader hint on a word of a sentence.
  ///
  /// In en, this message translates to:
  /// **'Shows its meaning'**
  String get wordHint;

  /// After tapping a word the dictionary does not explain.
  ///
  /// In en, this message translates to:
  /// **'The dictionary has no meaning for this word.'**
  String get wordNoMeaning;

  /// Under a word's meaning. {source} is the dictionary's name.
  ///
  /// In en, this message translates to:
  /// **'Meaning from {source}'**
  String meaningFrom(String source);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'id',
    'it',
    'nl',
    'pt',
    'ru',
    'sv',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'nl':
      return AppLocalizationsNl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sv':
      return AppLocalizationsSv();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
