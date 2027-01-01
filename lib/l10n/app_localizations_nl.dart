// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Les starten';

  @override
  String get homeReview => 'Herhalen';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count nieuwe zinnen vandaag',
      one: 'Nog 1 nieuwe zin vandaag',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zinnen om te herhalen',
      one: '1 zin om te herhalen',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew =>
      'Vandaag geen nieuwe zinnen meer. Kom morgen terug.';

  @override
  String get homeNothingDue => 'Er valt nu niets te herhalen.';

  @override
  String get loadError => 'De cursus kon niet worden geopend.';

  @override
  String get progressError =>
      'Je opgeslagen voortgang kon niet worden geopend.';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String sessionPosition(int position, int total) {
    return '$position van $total';
  }

  @override
  String get sessionClose => 'Sluiten';

  @override
  String get meetPrompt => 'Wat betekent dit?';

  @override
  String get answerRight => 'Goed.';

  @override
  String get meetWrong =>
      'Deze is het niet. De juiste betekenis is gemarkeerd.';

  @override
  String get continueButton => 'Verder';

  @override
  String get recallBuild => 'Maak de zin';

  @override
  String get recallType => 'Typ de zin';

  @override
  String get recallCheck => 'Controleren';

  @override
  String get recallStartOver => 'Opnieuw beginnen';

  @override
  String get recallShowAnswer => 'Antwoord tonen';

  @override
  String get recallLocated =>
      'Kijk nog eens naar het gemarkeerde woord. Nog één poging.';

  @override
  String get recallRevealed => 'Dit is de zin. Hij komt binnenkort terug.';

  @override
  String get recallAnswerLabel => 'Jouw antwoord';

  @override
  String get tileAddHint => 'Toevoegen aan je antwoord';

  @override
  String get tileRemoveHint => 'Verwijderen uit je antwoord';

  @override
  String markedWord(String word) {
    return '$word: kijk nog eens';
  }

  @override
  String credit(String author, String translator) {
    return 'Zin van $author, vertaling van $translator, via Tatoeba';
  }

  @override
  String get lessonDone => 'Les voltooid';

  @override
  String get reviewDone => 'Herhaling voltooid';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Je hebt deze sessie $count zinnen beantwoord.',
      one: 'Je hebt deze sessie 1 zin beantwoord.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Klaar';

  @override
  String get saveError =>
      'Je antwoord kon niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String get rightMeaning => 'Juiste betekenis';

  @override
  String get missingWord => 'Hier ontbreekt een woord';

  @override
  String get tabToday => 'Vandaag';

  @override
  String get tabRead => 'Lezen';

  @override
  String get tabProgress => 'Voortgang';

  @override
  String get tabYou => 'Jij';

  @override
  String get notBuiltYet => 'Dit deel van de app is nog niet gemaakt.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'Engels',
      'tr': 'Turks',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'Deze week';

  @override
  String get daysPractised => 'Dagen geoefend deze week';

  @override
  String daysOfTarget(int days, int target) {
    return '$days van $target';
  }

  @override
  String dayPractised(String date) {
    return '$date: geoefend';
  }

  @override
  String dayToDo(String date) {
    return '$date: nog te doen deze week';
  }

  @override
  String dayRest(String date) {
    return '$date: rustdag';
  }

  @override
  String get legendPractised => 'Geoefend';

  @override
  String get legendToDo => 'Te doen';

  @override
  String get legendRest => 'Rust';

  @override
  String get reviewsTitle => 'Herhalingen';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count in de komende 3 dagen',
      one: 'Nog 1 in de komende 3 dagen',
      zero: 'Geen meer in de komende 3 dagen',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'Volgende in je cursus';

  @override
  String sentencesStarted(int started, int size) {
    return 'Zinnen begonnen: $started van $size';
  }

  @override
  String get courseAllStarted =>
      'Je bent aan alle zinnen van deze cursus begonnen.';

  @override
  String get loading => 'Laden';

  @override
  String get practiceTitle => 'Oefenen';

  @override
  String get courseLabel => 'Cursus';

  @override
  String get targetLabel => 'Oefendagen per week';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen per week',
      one: '$count dag per week',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'Nieuwe zinnen per dag';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieuwe zinnen per dag',
      one: '$count nieuwe zin per dag',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Minder nieuwe zinnen';

  @override
  String get moreNew => 'Meer nieuwe zinnen';

  @override
  String get reduceMotion => 'Minder beweging';

  @override
  String get choiceSaveError =>
      'Je keuze kon niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String get aboutTitle => 'Over de app';

  @override
  String get licencesTitle => 'Bronnen en licenties';

  @override
  String get versionLabel => 'Versie';

  @override
  String get licencesIntro =>
      'Vrijwilligers hebben de zinnen in deze app geschreven en vertaald. Ze worden ongewijzigd getoond.';

  @override
  String get sourceSentences => 'Zinnen en vertalingen';

  @override
  String get sourceGlosses =>
      'Woordbetekenissen: een selectie, tekst ongewijzigd';

  @override
  String get sourceTiming => 'Moment van herhalen';

  @override
  String get sourceFonts => 'Lettertypen';

  @override
  String get sentenceAuthors => 'Auteurs van de zinnen';

  @override
  String get sentenceAuthorsIntro =>
      'Deze mensen hebben de zinnen van deze cursus op Tatoeba geschreven of vertaald.';

  @override
  String get softwareLicences => 'Softwarelicenties';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'Turks voor Engelstaligen',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'Je voortgang';

  @override
  String get backupIntro =>
      'Je antwoorden staan op dit apparaat. Bewaar een back-upbestand voor het geval je het apparaat kwijtraakt of de app verwijdert.';

  @override
  String get backupSave => 'Back-up opslaan';

  @override
  String get backupRestore => 'Back-up terugzetten';

  @override
  String get backupSaved => 'Back-up opgeslagen.';

  @override
  String get backupDownloading =>
      'Je browser downloadt de back-up. Kijk bij je downloads.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beschadigde gegevens konden niet worden opgenomen.',
      one: '$count beschadigd gegeven kon niet worden opgenomen.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError =>
      'De back-up kon niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String get backupNotReadable =>
      'Dit bestand is geen back-up die deze versie van Spark Lingo kan lezen. Er is niets gewijzigd.';

  @override
  String get restoreQuestion => 'Deze back-up terugzetten?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Het bestand bevat $count antwoorden.',
      one: 'Het bestand bevat $count antwoord.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'De back-up wordt toegevoegd aan wat hier is opgeslagen. Er worden geen antwoorden verwijderd. Nieuwere instellingen in het bestand vervangen die van hier.';

  @override
  String get restoreNow => 'Terugzetten';

  @override
  String get backupRestored => 'Back-up teruggezet.';

  @override
  String get restoreError =>
      'De back-up kon niet worden teruggezet. Er is niets gewijzigd.';

  @override
  String get welcomeLine =>
      'Leer een taal met echte zinnen, een paar minuten per dag.';

  @override
  String get startButton => 'Beginnen';

  @override
  String get coursePickerTitle => 'Kies je cursus';

  @override
  String get iSpeak => 'Ik spreek';

  @override
  String get iWantToLearn => 'Ik wil leren';

  @override
  String get rhythmTitle => 'Jouw week';

  @override
  String get rhythmQuestion => 'Hoeveel dagen per week wil je oefenen?';

  @override
  String get rhythmAnyDays =>
      'Welke dagen je maar wilt. Rustdagen horen erbij.';

  @override
  String rhythmLater(String tab) {
    return 'Je kunt dit later wijzigen bij ‘$tab’.';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Korte leesstukken van echte zinnen. Een plank gaat open als je $percentString van de woorden kent.';
  }

  @override
  String shelfSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zinnen',
      one: '$count zin',
    );
    return '$_temp0';
  }

  @override
  String shelfWordsKnown(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString van de woorden bekend';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Gaat open bij $percentString';
  }

  @override
  String get easyRead => 'Makkelijk te lezen';

  @override
  String get shelfNote =>
      'Deel van de woorden op deze plank dat je kent, geen leesniveau.';

  @override
  String get knownWordNote =>
      'Je kent een woord als je het, met zijn uitgangen, meer dan een dag na de eerste keer nog wist en het nu waarschijnlijk nog steeds weet.';

  @override
  String get shelvesEmpty => 'Deze cursus heeft nog geen leesplanken.';

  @override
  String get shelfClosed => 'Deze plank is niet open.';

  @override
  String get showMeaning => 'Betekenis tonen';

  @override
  String get hideMeaning => 'Betekenis verbergen';

  @override
  String get wordHint => 'Toont de betekenis';

  @override
  String get wordNoMeaning =>
      'Het woordenboek heeft geen betekenis voor dit woord.';

  @override
  String meaningFrom(String source) {
    return 'Betekenis uit $source';
  }
}
