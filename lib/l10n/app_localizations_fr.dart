// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Commencer une leçon';

  @override
  String get homeReview => 'Réviser';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il vous reste $count nouvelles phrases aujourd’hui',
      one: 'Il vous reste $count nouvelle phrase aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phrases à réviser',
      one: '$count phrase à réviser',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew =>
      'Il n’y a plus de nouvelles phrases aujourd’hui. Revenez demain.';

  @override
  String get homeNothingDue => 'Rien à réviser pour le moment.';

  @override
  String get loadError => 'Impossible d’ouvrir le cours.';

  @override
  String get progressError =>
      'Impossible d’ouvrir votre progression enregistrée.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String sessionPosition(int position, int total) {
    return '$position sur $total';
  }

  @override
  String get sessionClose => 'Fermer';

  @override
  String get meetPrompt => 'Qu’est-ce que cela veut dire ?';

  @override
  String get answerRight => 'Exact.';

  @override
  String get meetWrong =>
      'Ce n’est pas celle-ci. La bonne traduction est indiquée.';

  @override
  String get continueButton => 'Continuer';

  @override
  String get recallBuild => 'Construisez la phrase';

  @override
  String get recallType => 'Écrivez la phrase';

  @override
  String get recallCheck => 'Vérifier';

  @override
  String get recallStartOver => 'Recommencer';

  @override
  String get recallShowAnswer => 'Voir la réponse';

  @override
  String get recallLocated =>
      'Regardez à nouveau le mot indiqué. Encore un essai.';

  @override
  String get recallRevealed => 'Voici la phrase. Elle reviendra bientôt.';

  @override
  String get recallAnswerLabel => 'Votre réponse';

  @override
  String get tileAddHint => 'Ajouter à votre réponse';

  @override
  String get tileRemoveHint => 'Retirer de votre réponse';

  @override
  String markedWord(String word) {
    return '$word : à revoir';
  }

  @override
  String credit(String author, String translator) {
    return 'Phrase de $author, traduction de $translator, sur Tatoeba';
  }

  @override
  String get lessonDone => 'Leçon terminée';

  @override
  String get reviewDone => 'Révision terminée';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez répondu à $count phrases pendant cette séance.',
      one: 'Vous avez répondu à $count phrase pendant cette séance.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Terminé';

  @override
  String get saveError =>
      'Votre réponse n’a pas pu être enregistrée. Veuillez réessayer.';

  @override
  String get rightMeaning => 'Bonne traduction';

  @override
  String get missingWord => 'Il manque un mot ici';

  @override
  String get tabToday => 'Aujourd’hui';

  @override
  String get tabRead => 'Lire';

  @override
  String get tabProgress => 'Progrès';

  @override
  String get tabYou => 'Vous';

  @override
  String get notBuiltYet =>
      'Cette partie de l’application n’est pas encore prête.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'Anglais',
      'tr': 'Turc',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get daysPractised => 'Jours de pratique cette semaine';

  @override
  String daysOfTarget(int days, int target) {
    return '$days sur $target';
  }

  @override
  String dayPractised(String date) {
    return '$date : pratiqué';
  }

  @override
  String dayToDo(String date) {
    return '$date : à faire cette semaine';
  }

  @override
  String dayRest(String date) {
    return '$date : jour de repos';
  }

  @override
  String get legendPractised => 'Pratiqué';

  @override
  String get legendToDo => 'À faire';

  @override
  String get legendRest => 'Repos';

  @override
  String get reviewsTitle => 'Révisions';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de plus dans les 3 prochains jours',
      one: '1 de plus dans les 3 prochains jours',
      zero: 'Aucune autre dans les 3 prochains jours',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'À suivre dans votre cours';

  @override
  String sentencesStarted(int started, int size) {
    return 'Phrases commencées : $started sur $size';
  }

  @override
  String get courseAllStarted =>
      'Vous avez commencé toutes les phrases de ce cours.';

  @override
  String get loading => 'Chargement';

  @override
  String get practiceTitle => 'Pratique';

  @override
  String get courseLabel => 'Cours';

  @override
  String get targetLabel => 'Jours de pratique par semaine';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours par semaine',
      one: '$count jour par semaine',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'Nouvelles phrases par jour';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles phrases par jour',
      one: '$count nouvelle phrase par jour',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Moins de nouvelles phrases';

  @override
  String get moreNew => 'Plus de nouvelles phrases';

  @override
  String get reduceMotion => 'Réduire les animations';

  @override
  String get choiceSaveError =>
      'Votre choix n’a pas pu être enregistré. Veuillez réessayer.';

  @override
  String get aboutTitle => 'À propos';

  @override
  String get licencesTitle => 'Sources et licences';

  @override
  String get versionLabel => 'Version';

  @override
  String get licencesIntro =>
      'Des bénévoles ont écrit et traduit les phrases de cette application. Elles sont affichées sans modification.';

  @override
  String get sourceSentences => 'Phrases et traductions';

  @override
  String get sourceGlosses => 'Sens des mots : une sélection, texte inchangé';

  @override
  String get sourceTiming => 'Moment des révisions';

  @override
  String get sourceFonts => 'Polices';

  @override
  String get sentenceAuthors => 'Auteurs des phrases';

  @override
  String get sentenceAuthorsIntro =>
      'Ces personnes ont écrit ou traduit les phrases de ce cours sur Tatoeba.';

  @override
  String get softwareLicences => 'Licences des logiciels';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'Turc pour anglophones',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'Vos progrès';

  @override
  String get backupIntro =>
      'Vos réponses sont enregistrées sur cet appareil. Gardez un fichier de sauvegarde au cas où vous perdriez l’appareil ou désinstalleriez l’application.';

  @override
  String get backupSave => 'Enregistrer une sauvegarde';

  @override
  String get backupRestore => 'Restaurer une sauvegarde';

  @override
  String get backupSaved => 'Sauvegarde enregistrée.';

  @override
  String get backupDownloading =>
      'Votre navigateur télécharge la sauvegarde. Regardez dans vos téléchargements.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments endommagés n’ont pas pu être inclus.',
      one: '$count élément endommagé n’a pas pu être inclus.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError =>
      'La sauvegarde n’a pas pu être enregistrée. Veuillez réessayer.';

  @override
  String get backupNotReadable =>
      'Ce fichier n’est pas une sauvegarde que cette version de Spark Lingo peut lire. Rien n’a été modifié.';

  @override
  String get restoreQuestion => 'Restaurer cette sauvegarde ?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le fichier contient $count réponses.',
      one: 'Le fichier contient $count réponse.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'La sauvegarde s’ajoute à ce qui est enregistré ici. Aucune réponse n’est supprimée. Les réglages plus récents du fichier remplacent ceux d’ici.';

  @override
  String get restoreNow => 'Restaurer';

  @override
  String get backupRestored => 'Sauvegarde restaurée.';

  @override
  String get restoreError =>
      'La sauvegarde n’a pas pu être restaurée. Rien n’a été modifié.';

  @override
  String get welcomeLine =>
      'Apprenez une langue avec de vraies phrases, quelques minutes par jour.';

  @override
  String get startButton => 'Commencer';

  @override
  String get coursePickerTitle => 'Choisissez votre cours';

  @override
  String get iSpeak => 'Je parle';

  @override
  String get iWantToLearn => 'Je veux apprendre';

  @override
  String get rhythmTitle => 'Votre semaine';

  @override
  String get rhythmQuestion =>
      'Combien de jours par semaine voulez-vous pratiquer ?';

  @override
  String get rhythmAnyDays =>
      'Les jours que vous voulez. Les jours de repos font partie du programme.';

  @override
  String rhythmLater(String tab) {
    return 'Vous pourrez changer ce choix plus tard dans « $tab ».';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'De courtes lectures faites de vraies phrases. Une étagère s’ouvre quand vous connaissez $percentString de ses mots.';
  }

  @override
  String shelfSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phrases',
      one: '$count phrase',
    );
    return '$_temp0';
  }

  @override
  String shelfWordsKnown(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString de mots connus';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'S’ouvre à $percentString';
  }

  @override
  String get easyRead => 'Lecture facile';

  @override
  String get shelfNote =>
      'Part des mots de cette étagère que vous connaissez, pas un niveau de lecture.';

  @override
  String get knownWordNote =>
      'Vous connaissez un mot quand vous l’avez retenu, avec ses terminaisons, plus d’un jour après l’avoir découvert, et que vous vous en souvenez probablement encore.';

  @override
  String get shelvesEmpty => 'Ce cours n’a pas encore d’étagères de lecture.';

  @override
  String get shelfClosed => 'Cette étagère n’est pas ouverte.';

  @override
  String get showMeaning => 'Afficher le sens';

  @override
  String get hideMeaning => 'Masquer le sens';

  @override
  String get wordHint => 'Affiche son sens';

  @override
  String get wordNoMeaning =>
      'Le dictionnaire ne donne pas de sens pour ce mot.';

  @override
  String meaningFrom(String source) {
    return 'Sens tiré de $source';
  }
}
