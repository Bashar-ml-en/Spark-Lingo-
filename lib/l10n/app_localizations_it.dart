// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Inizia una lezione';

  @override
  String get homeReview => 'Ripassa';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ti restano $count frasi nuove oggi',
      one: 'Ti resta 1 frase nuova oggi',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frasi da ripassare',
      one: '1 frase da ripassare',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew =>
      'Per oggi non ci sono più frasi nuove. Torna domani.';

  @override
  String get homeNothingDue => 'Per ora non c’è niente da ripassare.';

  @override
  String get loadError => 'Impossibile aprire il corso.';

  @override
  String get progressError => 'Impossibile aprire i tuoi progressi salvati.';

  @override
  String get tryAgain => 'Riprova';

  @override
  String sessionPosition(int position, int total) {
    return '$position di $total';
  }

  @override
  String get sessionClose => 'Chiudi';

  @override
  String get meetPrompt => 'Che cosa significa?';

  @override
  String get answerRight => 'Giusto.';

  @override
  String get meetWrong => 'Non è questa. Il significato giusto è segnato.';

  @override
  String get continueButton => 'Continua';

  @override
  String get recallBuild => 'Componi la frase';

  @override
  String get recallType => 'Scrivi la frase';

  @override
  String get recallCheck => 'Controlla';

  @override
  String get recallStartOver => 'Ricomincia';

  @override
  String get recallShowAnswer => 'Mostra la risposta';

  @override
  String get recallLocated =>
      'Guarda di nuovo la parola segnata. Ancora un tentativo.';

  @override
  String get recallRevealed => 'Ecco la frase. Tornerà presto.';

  @override
  String get recallAnswerLabel => 'La tua risposta';

  @override
  String get tileAddHint => 'Aggiungi alla risposta';

  @override
  String get tileRemoveHint => 'Togli dalla risposta';

  @override
  String markedWord(String word) {
    return '$word: guarda di nuovo';
  }

  @override
  String credit(String author, String translator) {
    return 'Frase di $author, traduzione di $translator, da Tatoeba';
  }

  @override
  String get lessonDone => 'Lezione completata';

  @override
  String get reviewDone => 'Ripasso completato';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hai risposto a $count frasi in questa sessione.',
      one: 'Hai risposto a 1 frase in questa sessione.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Fatto';

  @override
  String get saveError =>
      'Non è stato possibile salvare la tua risposta. Riprova.';

  @override
  String get rightMeaning => 'Significato giusto';

  @override
  String get missingWord => 'Qui manca una parola';

  @override
  String get tabToday => 'Oggi';

  @override
  String get tabRead => 'Leggi';

  @override
  String get tabProgress => 'Progressi';

  @override
  String get tabYou => 'Tu';

  @override
  String get notBuiltYet => 'Questa parte dell’app non è ancora pronta.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'Inglese',
      'tr': 'Turco',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'Questa settimana';

  @override
  String get daysPractised => 'Giorni di pratica questa settimana';

  @override
  String daysOfTarget(int days, int target) {
    return '$days su $target';
  }

  @override
  String dayPractised(String date) {
    return '$date: praticato';
  }

  @override
  String dayToDo(String date) {
    return '$date: da fare questa settimana';
  }

  @override
  String dayRest(String date) {
    return '$date: giorno di riposo';
  }

  @override
  String get legendPractised => 'Praticato';

  @override
  String get legendToDo => 'Da fare';

  @override
  String get legendRest => 'Riposo';

  @override
  String get reviewsTitle => 'Ripassi';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count nei prossimi 3 giorni',
      one: 'Ancora 1 nei prossimi 3 giorni',
      zero: 'Nessun altro nei prossimi 3 giorni',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'Prossimo nel tuo corso';

  @override
  String sentencesStarted(int started, int size) {
    return 'Frasi iniziate: $started su $size';
  }

  @override
  String get courseAllStarted => 'Hai iniziato tutte le frasi di questo corso.';

  @override
  String get loading => 'Caricamento';

  @override
  String get practiceTitle => 'Pratica';

  @override
  String get courseLabel => 'Corso';

  @override
  String get targetLabel => 'Giorni di pratica a settimana';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni a settimana',
      one: '$count giorno a settimana',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'Frasi nuove al giorno';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frasi nuove al giorno',
      one: '$count frase nuova al giorno',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Meno frasi nuove';

  @override
  String get moreNew => 'Più frasi nuove';

  @override
  String get reduceMotion => 'Riduci movimento';

  @override
  String get choiceSaveError =>
      'Non è stato possibile salvare la tua scelta. Riprova.';

  @override
  String get aboutTitle => 'Informazioni';

  @override
  String get licencesTitle => 'Fonti e licenze';

  @override
  String get versionLabel => 'Versione';

  @override
  String get licencesIntro =>
      'Le frasi di questa app sono state scritte e tradotte da volontari. Sono mostrate senza modifiche.';

  @override
  String get sourceSentences => 'Frasi e traduzioni';

  @override
  String get sourceGlosses =>
      'Significati delle parole: una selezione, testo invariato';

  @override
  String get sourceTiming => 'Tempi dei ripassi';

  @override
  String get sourceFonts => 'Caratteri';

  @override
  String get sentenceAuthors => 'Autori delle frasi';

  @override
  String get sentenceAuthorsIntro =>
      'Queste persone hanno scritto o tradotto le frasi di questo corso su Tatoeba.';

  @override
  String get softwareLicences => 'Licenze del software';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'Turco per chi parla inglese',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'I tuoi progressi';

  @override
  String get backupIntro =>
      'Le tue risposte sono salvate su questo dispositivo. Conserva un file di backup nel caso perdessi il dispositivo o disinstallassi l’app.';

  @override
  String get backupSave => 'Salva un backup';

  @override
  String get backupRestore => 'Ripristina un backup';

  @override
  String get backupSaved => 'Backup salvato.';

  @override
  String get backupDownloading =>
      'Il browser sta scaricando il backup. Controlla i download.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile includere $count dati danneggiati.',
      one: 'Non è stato possibile includere $count dato danneggiato.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError =>
      'Non è stato possibile salvare il backup. Riprova.';

  @override
  String get backupNotReadable =>
      'Questo file non è un backup leggibile da questa versione di Spark Lingo. Non è stato modificato nulla.';

  @override
  String get restoreQuestion => 'Ripristinare questo backup?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il file contiene $count risposte.',
      one: 'Il file contiene $count risposta.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'Il backup viene aggiunto a ciò che è salvato qui. Nessuna risposta viene eliminata. Le impostazioni più recenti nel file sostituiscono quelle presenti qui.';

  @override
  String get restoreNow => 'Ripristina';

  @override
  String get backupRestored => 'Backup ripristinato.';

  @override
  String get restoreError =>
      'Non è stato possibile ripristinare il backup. Non è stato modificato nulla.';

  @override
  String get welcomeLine =>
      'Impara una lingua con frasi vere, pochi minuti al giorno.';

  @override
  String get startButton => 'Inizia';

  @override
  String get coursePickerTitle => 'Scegli il tuo corso';

  @override
  String get iSpeak => 'Parlo';

  @override
  String get iWantToLearn => 'Voglio imparare';

  @override
  String get rhythmTitle => 'La tua settimana';

  @override
  String get rhythmQuestion => 'Quanti giorni a settimana vuoi esercitarti?';

  @override
  String get rhythmAnyDays =>
      'I giorni che preferisci. I giorni di riposo fanno parte del piano.';

  @override
  String rhythmLater(String tab) {
    return 'Puoi cambiarlo più avanti in “$tab”.';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Letture brevi fatte di frasi vere. Uno scaffale si apre quando conosci il $percentString delle sue parole.';
  }

  @override
  String shelfSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frasi',
      one: '$count frase',
    );
    return '$_temp0';
  }

  @override
  String shelfWordsKnown(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString di parole conosciute';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Si apre al $percentString';
  }

  @override
  String get easyRead => 'Lettura facile';

  @override
  String get shelfNote =>
      'Quota delle parole di questo scaffale che conosci, non un livello di lettura.';

  @override
  String get knownWordNote =>
      'Conosci una parola quando l’hai ricordata, con le sue desinenze, più di un giorno dopo averla incontrata e probabilmente la ricordi ancora.';

  @override
  String get shelvesEmpty => 'Questo corso non ha ancora scaffali di lettura.';

  @override
  String get shelfClosed => 'Questo scaffale non è aperto.';

  @override
  String get showMeaning => 'Mostra il significato';

  @override
  String get hideMeaning => 'Nascondi il significato';

  @override
  String get wordHint => 'Mostra il suo significato';

  @override
  String get wordNoMeaning =>
      'Il dizionario non ha un significato per questa parola.';

  @override
  String meaningFrom(String source) {
    return 'Significato da $source';
  }
}
