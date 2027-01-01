// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Lektion starten';

  @override
  String get homeReview => 'Wiederholen';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heute noch $count neue Sätze',
      one: 'Heute noch 1 neuer Satz',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze zum Wiederholen',
      one: '1 Satz zum Wiederholen',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew =>
      'Für heute keine neuen Sätze mehr. Komm morgen wieder.';

  @override
  String get homeNothingDue => 'Gerade gibt es nichts zu wiederholen.';

  @override
  String get loadError => 'Der Kurs konnte nicht geöffnet werden.';

  @override
  String get progressError =>
      'Dein gespeicherter Fortschritt konnte nicht geöffnet werden.';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String sessionPosition(int position, int total) {
    return '$position von $total';
  }

  @override
  String get sessionClose => 'Schließen';

  @override
  String get meetPrompt => 'Was bedeutet das?';

  @override
  String get answerRight => 'Richtig.';

  @override
  String get meetWrong =>
      'Das ist es nicht. Die richtige Bedeutung ist markiert.';

  @override
  String get continueButton => 'Weiter';

  @override
  String get recallBuild => 'Bilde den Satz';

  @override
  String get recallType => 'Schreib den Satz';

  @override
  String get recallCheck => 'Prüfen';

  @override
  String get recallStartOver => 'Neu anfangen';

  @override
  String get recallShowAnswer => 'Antwort zeigen';

  @override
  String get recallLocated =>
      'Schau dir das markierte Wort noch einmal an. Noch ein Versuch.';

  @override
  String get recallRevealed => 'Hier ist der Satz. Er kommt bald wieder.';

  @override
  String get recallAnswerLabel => 'Deine Antwort';

  @override
  String get tileAddHint => 'Zur Antwort hinzufügen';

  @override
  String get tileRemoveHint => 'Aus der Antwort entfernen';

  @override
  String markedWord(String word) {
    return '$word: noch einmal ansehen';
  }

  @override
  String credit(String author, String translator) {
    return 'Satz von $author, Übersetzung von $translator, auf Tatoeba';
  }

  @override
  String get lessonDone => 'Lektion geschafft';

  @override
  String get reviewDone => 'Wiederholung geschafft';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du hast in dieser Sitzung $count Sätze beantwortet.',
      one: 'Du hast in dieser Sitzung 1 Satz beantwortet.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Fertig';

  @override
  String get saveError =>
      'Deine Antwort konnte nicht gespeichert werden. Bitte versuch es noch einmal.';

  @override
  String get rightMeaning => 'Richtige Bedeutung';

  @override
  String get missingWord => 'Hier fehlt ein Wort';

  @override
  String get tabToday => 'Heute';

  @override
  String get tabRead => 'Lesen';

  @override
  String get tabProgress => 'Fortschritt';

  @override
  String get tabYou => 'Du';

  @override
  String get notBuiltYet => 'Dieser Teil der App ist noch nicht fertig.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'Englisch',
      'tr': 'Türkisch',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String get daysPractised => 'Übungstage diese Woche';

  @override
  String daysOfTarget(int days, int target) {
    return '$days von $target';
  }

  @override
  String dayPractised(String date) {
    return '$date: geübt';
  }

  @override
  String dayToDo(String date) {
    return '$date: diese Woche noch offen';
  }

  @override
  String dayRest(String date) {
    return '$date: Ruhetag';
  }

  @override
  String get legendPractised => 'Geübt';

  @override
  String get legendToDo => 'Offen';

  @override
  String get legendRest => 'Ruhetag';

  @override
  String get reviewsTitle => 'Wiederholungen';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere in den nächsten 3 Tagen',
      one: '1 weitere in den nächsten 3 Tagen',
      zero: 'Keine weiteren in den nächsten 3 Tagen',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'Als Nächstes in deinem Kurs';

  @override
  String sentencesStarted(int started, int size) {
    return 'Begonnene Sätze: $started von $size';
  }

  @override
  String get courseAllStarted => 'Du hast alle Sätze dieses Kurses begonnen.';

  @override
  String get loading => 'Wird geladen';

  @override
  String get practiceTitle => 'Üben';

  @override
  String get courseLabel => 'Kurs';

  @override
  String get targetLabel => 'Übungstage pro Woche';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage pro Woche',
      one: '$count Tag pro Woche',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'Neue Sätze pro Tag';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Sätze pro Tag',
      one: '$count neuer Satz pro Tag',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Weniger neue Sätze';

  @override
  String get moreNew => 'Mehr neue Sätze';

  @override
  String get reduceMotion => 'Weniger Bewegung';

  @override
  String get choiceSaveError =>
      'Deine Auswahl konnte nicht gespeichert werden. Bitte versuch es noch einmal.';

  @override
  String get aboutTitle => 'Über die App';

  @override
  String get licencesTitle => 'Quellen und Lizenzen';

  @override
  String get versionLabel => 'Version';

  @override
  String get licencesIntro =>
      'Freiwillige haben die Sätze in dieser App geschrieben und übersetzt. Sie werden unverändert gezeigt.';

  @override
  String get sourceSentences => 'Sätze und Übersetzungen';

  @override
  String get sourceGlosses =>
      'Wortbedeutungen: eine Auswahl, Wortlaut unverändert';

  @override
  String get sourceTiming => 'Zeitpunkt der Wiederholungen';

  @override
  String get sourceFonts => 'Schriften';

  @override
  String get sentenceAuthors => 'Autoren der Sätze';

  @override
  String get sentenceAuthorsIntro =>
      'Diese Menschen haben die Sätze dieses Kurses auf Tatoeba geschrieben oder übersetzt.';

  @override
  String get softwareLicences => 'Softwarelizenzen';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'Türkisch für Englischsprachige',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'Dein Fortschritt';

  @override
  String get backupIntro =>
      'Deine Antworten sind auf diesem Gerät gespeichert. Bewahre eine Sicherungsdatei auf, falls du das Gerät verlierst oder die App deinstallierst.';

  @override
  String get backupSave => 'Sicherung speichern';

  @override
  String get backupRestore => 'Sicherung wiederherstellen';

  @override
  String get backupSaved => 'Sicherung gespeichert.';

  @override
  String get backupDownloading =>
      'Dein Browser lädt die Sicherung herunter. Sieh in deinen Downloads nach.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beschädigte Einträge konnten nicht aufgenommen werden.',
      one: '$count beschädigter Eintrag konnte nicht aufgenommen werden.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError =>
      'Die Sicherung konnte nicht gespeichert werden. Bitte versuch es noch einmal.';

  @override
  String get backupNotReadable =>
      'Diese Datei ist keine Sicherung, die diese Version von Spark Lingo lesen kann. Es wurde nichts geändert.';

  @override
  String get restoreQuestion => 'Diese Sicherung wiederherstellen?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Datei enthält $count Antworten.',
      one: 'Die Datei enthält $count Antwort.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'Die Sicherung wird zu dem hinzugefügt, was hier gespeichert ist. Keine Antwort wird gelöscht. Neuere Einstellungen in der Datei ersetzen die hiesigen.';

  @override
  String get restoreNow => 'Wiederherstellen';

  @override
  String get backupRestored => 'Sicherung wiederhergestellt.';

  @override
  String get restoreError =>
      'Die Sicherung konnte nicht wiederhergestellt werden. Es wurde nichts geändert.';

  @override
  String get welcomeLine =>
      'Lerne eine Sprache mit echten Sätzen, ein paar Minuten am Tag.';

  @override
  String get startButton => 'Los geht’s';

  @override
  String get coursePickerTitle => 'Wähle deinen Kurs';

  @override
  String get iSpeak => 'Ich spreche';

  @override
  String get iWantToLearn => 'Ich möchte lernen';

  @override
  String get rhythmTitle => 'Deine Woche';

  @override
  String get rhythmQuestion =>
      'An wie vielen Tagen pro Woche möchtest du üben?';

  @override
  String get rhythmAnyDays =>
      'Welche Tage, entscheidest du. Ruhetage gehören dazu.';

  @override
  String rhythmLater(String tab) {
    return 'Du kannst das später unter „$tab“ ändern.';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Kurze Lesestücke aus echten Sätzen. Ein Regal öffnet sich, wenn du $percentString seiner Wörter kennst.';
  }

  @override
  String shelfSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze',
      one: '$count Satz',
    );
    return '$_temp0';
  }

  @override
  String shelfWordsKnown(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString der Wörter bekannt';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Öffnet sich bei $percentString';
  }

  @override
  String get easyRead => 'Leicht zu lesen';

  @override
  String get shelfNote =>
      'Anteil der Wörter in diesem Regal, die du kennst, kein Leseniveau.';

  @override
  String get knownWordNote =>
      'Du kennst ein Wort, wenn du es mit seinen Endungen mehr als einen Tag nach der ersten Begegnung noch wusstest und es wahrscheinlich auch jetzt noch weißt.';

  @override
  String get shelvesEmpty => 'Dieser Kurs hat noch keine Leseregale.';

  @override
  String get shelfClosed => 'Dieses Regal ist nicht offen.';

  @override
  String get showMeaning => 'Bedeutung zeigen';

  @override
  String get hideMeaning => 'Bedeutung ausblenden';

  @override
  String get wordHint => 'Zeigt die Bedeutung';

  @override
  String get wordNoMeaning =>
      'Das Wörterbuch hat keine Bedeutung für dieses Wort.';

  @override
  String meaningFrom(String source) {
    return 'Bedeutung aus $source';
  }
}
