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
  String get progressError => 'Dina sparade framsteg kunde inte öppnas.';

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

  @override
  String get tabToday => 'I dag';

  @override
  String get tabRead => 'Läs';

  @override
  String get tabProgress => 'Framsteg';

  @override
  String get tabYou => 'Du';

  @override
  String get notBuiltYet => 'Den här delen av appen är inte klar än.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'Engelska',
      'tr': 'Turkiska',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'Den här veckan';

  @override
  String get daysPractised => 'Dagar du övat den här veckan';

  @override
  String daysOfTarget(int days, int target) {
    return '$days av $target';
  }

  @override
  String dayPractised(String date) {
    return '$date: övat';
  }

  @override
  String dayToDo(String date) {
    return '$date: kvar att göra den här veckan';
  }

  @override
  String dayRest(String date) {
    return '$date: vilodag';
  }

  @override
  String get legendPractised => 'Övat';

  @override
  String get legendToDo => 'Kvar';

  @override
  String get legendRest => 'Vila';

  @override
  String get reviewsTitle => 'Repetitioner';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count till de närmaste 3 dagarna',
      one: '1 till de närmaste 3 dagarna',
      zero: 'Inga fler de närmaste 3 dagarna',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'Nästa i din kurs';

  @override
  String sentencesStarted(int started, int size) {
    return 'Påbörjade meningar: $started av $size';
  }

  @override
  String get courseAllStarted =>
      'Du har påbörjat alla meningar i den här kursen.';

  @override
  String get loading => 'Laddar';

  @override
  String get practiceTitle => 'Övning';

  @override
  String get courseLabel => 'Kurs';

  @override
  String get targetLabel => 'Övningsdagar i veckan';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar i veckan',
      one: '$count dag i veckan',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'Nya meningar om dagen';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nya meningar om dagen',
      one: '$count ny mening om dagen',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Färre nya meningar';

  @override
  String get moreNew => 'Fler nya meningar';

  @override
  String get reduceMotion => 'Minska rörelse';

  @override
  String get choiceSaveError => 'Ditt val kunde inte sparas. Försök igen.';

  @override
  String get aboutTitle => 'Om appen';

  @override
  String get licencesTitle => 'Källor och licenser';

  @override
  String get versionLabel => 'Version';

  @override
  String get licencesIntro =>
      'Volontärer har skrivit och översatt meningarna i den här appen. De visas oförändrade.';

  @override
  String get sourceSentences => 'Meningar och översättningar';

  @override
  String get sourceGlosses => 'Ordens betydelser: ett urval, texten oförändrad';

  @override
  String get sourceTiming => 'Tidpunkt för repetition';

  @override
  String get sourceFonts => 'Typsnitt';

  @override
  String get sentenceAuthors => 'Meningarnas författare';

  @override
  String get sentenceAuthorsIntro =>
      'De här personerna har skrivit eller översatt kursens meningar på Tatoeba.';

  @override
  String get softwareLicences => 'Programvarulicenser';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'Turkiska för engelsktalande',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'Dina framsteg';

  @override
  String get backupIntro =>
      'Dina svar sparas på den här enheten. Spara en säkerhetskopia ifall du tappar bort enheten eller avinstallerar appen.';

  @override
  String get backupSave => 'Spara en säkerhetskopia';

  @override
  String get backupRestore => 'Återställ en säkerhetskopia';

  @override
  String get backupSaved => 'Säkerhetskopian är sparad.';

  @override
  String get backupDownloading =>
      'Webbläsaren laddar ner säkerhetskopian. Titta bland dina nedladdningar.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skadade poster kunde inte tas med.',
      one: '$count skadad post kunde inte tas med.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError =>
      'Säkerhetskopian kunde inte sparas. Försök igen.';

  @override
  String get backupNotReadable =>
      'Filen är inte en säkerhetskopia som den här versionen av Spark Lingo kan läsa. Inget har ändrats.';

  @override
  String get restoreQuestion => 'Återställa den här säkerhetskopian?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filen innehåller $count svar.',
      one: 'Filen innehåller $count svar.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'Säkerhetskopian läggs till det som är sparat här. Inga svar tas bort. Nyare inställningar i filen ersätter dem som finns här.';

  @override
  String get restoreNow => 'Återställ';

  @override
  String get backupRestored => 'Säkerhetskopian är återställd.';

  @override
  String get restoreError =>
      'Säkerhetskopian kunde inte återställas. Inget har ändrats.';

  @override
  String get welcomeLine =>
      'Lär dig ett språk med riktiga meningar, några minuter om dagen.';

  @override
  String get startButton => 'Börja';

  @override
  String get coursePickerTitle => 'Välj din kurs';

  @override
  String get iSpeak => 'Jag talar';

  @override
  String get iWantToLearn => 'Jag vill lära mig';

  @override
  String get rhythmTitle => 'Din vecka';

  @override
  String get rhythmQuestion => 'Hur många dagar i veckan vill du öva?';

  @override
  String get rhythmAnyDays => 'Vilka dagar du vill. Vilodagar ingår i planen.';

  @override
  String rhythmLater(String tab) {
    return 'Du kan ändra det senare under ”$tab”.';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Korta texter av riktiga meningar. En hylla öppnas när du kan $percentString av orden.';
  }

  @override
  String shelfSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meningar',
      one: '$count mening',
    );
    return '$_temp0';
  }

  @override
  String shelfWordsKnown(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString av orden är kända';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Öppnas vid $percentString';
  }

  @override
  String get easyRead => 'Lättläst';

  @override
  String get shelfNote =>
      'Andel av orden på hyllan som du kan, inte en läsnivå.';

  @override
  String get knownWordNote =>
      'Du kan ett ord när du har kommit ihåg det, med dess ändelser, mer än ett dygn efter att du först mötte det och troligen fortfarande minns det.';

  @override
  String get shelvesEmpty => 'Den här kursen har inga läshyllor än.';

  @override
  String get shelfClosed => 'Den här hyllan är inte öppen.';

  @override
  String get showMeaning => 'Visa betydelse';

  @override
  String get hideMeaning => 'Dölj betydelse';

  @override
  String get wordHint => 'Visar betydelsen';

  @override
  String get wordNoMeaning => 'Ordboken har ingen betydelse för det här ordet.';

  @override
  String meaningFrom(String source) {
    return 'Betydelse från $source';
  }
}
