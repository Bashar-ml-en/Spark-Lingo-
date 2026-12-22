// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Starta en lektion';

  @override
  String get homeReview => 'Repetera';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nya meningar kvar i dag',
      one: '1 ny mening kvar i dag',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meningar att repetera',
      one: '1 mening att repetera',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew =>
      'Inga fler nya meningar i dag. Kom tillbaka i morgon.';

  @override
  String get homeNothingDue => 'Inget att repetera just nu.';

  @override
  String get loadError => 'Kursen kunde inte öppnas.';

  @override
  String get tryAgain => 'Försök igen';

  @override
  String sessionPosition(int position, int total) {
    return '$position av $total';
  }

  @override
  String get sessionClose => 'Stäng';

  @override
  String get meetPrompt => 'Vad betyder det?';

  @override
  String get answerRight => 'Rätt.';

  @override
  String get meetWrong => 'Inte den här. Rätt betydelse är markerad.';

  @override
  String get continueButton => 'Fortsätt';

  @override
  String get recallBuild => 'Bygg meningen';

  @override
  String get recallType => 'Skriv meningen';

  @override
  String get recallCheck => 'Kontrollera';

  @override
  String get recallStartOver => 'Börja om';

  @override
  String get recallShowAnswer => 'Visa svaret';

  @override
  String get recallLocated =>
      'Titta en gång till på det markerade ordet. Ett försök till.';

  @override
  String get recallRevealed => 'Här är meningen. Den kommer tillbaka snart.';

  @override
  String get recallAnswerLabel => 'Ditt svar';

  @override
  String get tileAddHint => 'Lägg till i svaret';

  @override
  String get tileRemoveHint => 'Ta bort från svaret';

  @override
  String markedWord(String word) {
    return '$word: titta igen';
  }

  @override
  String credit(String author, String translator) {
    return 'Mening av $author, översättning av $translator, från Tatoeba';
  }

  @override
  String get lessonDone => 'Lektionen är klar';

  @override
  String get reviewDone => 'Repetitionen är klar';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du svarade på $count meningar den här gången.',
      one: 'Du svarade på 1 mening den här gången.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Klar';

  @override
  String get saveError => 'Ditt svar kunde inte sparas. Försök igen.';

  @override
  String get rightMeaning => 'Rätt betydelse';

  @override
  String get missingWord => 'Här saknas ett ord';
}
