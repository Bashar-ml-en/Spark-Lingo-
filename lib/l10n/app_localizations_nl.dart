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
}
