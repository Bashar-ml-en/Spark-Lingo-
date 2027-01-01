// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Empezar una lección';

  @override
  String get homeReview => 'Repasar';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te quedan $count frases nuevas hoy',
      one: 'Te queda 1 frase nueva hoy',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frases para repasar',
      one: '1 frase para repasar',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew => 'Hoy no quedan frases nuevas. Vuelve mañana.';

  @override
  String get homeNothingDue => 'Ahora no hay nada que repasar.';

  @override
  String get loadError => 'No se pudo abrir el curso.';

  @override
  String get progressError => 'No se pudo abrir tu progreso guardado.';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String sessionPosition(int position, int total) {
    return '$position de $total';
  }

  @override
  String get sessionClose => 'Cerrar';

  @override
  String get meetPrompt => '¿Qué significa?';

  @override
  String get answerRight => 'Correcto.';

  @override
  String get meetWrong => 'Esa no es. El significado correcto está marcado.';

  @override
  String get continueButton => 'Continuar';

  @override
  String get recallBuild => 'Forma la frase';

  @override
  String get recallType => 'Escribe la frase';

  @override
  String get recallCheck => 'Comprobar';

  @override
  String get recallStartOver => 'Empezar de nuevo';

  @override
  String get recallShowAnswer => 'Mostrar respuesta';

  @override
  String get recallLocated =>
      'Vuelve a mirar la palabra marcada. Un intento más.';

  @override
  String get recallRevealed => 'Esta es la frase. Volverá pronto.';

  @override
  String get recallAnswerLabel => 'Tu respuesta';

  @override
  String get tileAddHint => 'Añadir a tu respuesta';

  @override
  String get tileRemoveHint => 'Quitar de tu respuesta';

  @override
  String markedWord(String word) {
    return '$word: vuelve a mirar';
  }

  @override
  String credit(String author, String translator) {
    return 'Frase de $author, traducción de $translator, en Tatoeba';
  }

  @override
  String get lessonDone => 'Lección terminada';

  @override
  String get reviewDone => 'Repaso terminado';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Has respondido $count frases en esta sesión.',
      one: 'Has respondido 1 frase en esta sesión.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Listo';

  @override
  String get saveError =>
      'No se pudo guardar tu respuesta. Inténtalo de nuevo.';

  @override
  String get rightMeaning => 'Significado correcto';

  @override
  String get missingWord => 'Aquí falta una palabra';

  @override
  String get tabToday => 'Hoy';

  @override
  String get tabRead => 'Leer';

  @override
  String get tabProgress => 'Progreso';

  @override
  String get tabYou => 'Tú';

  @override
  String get notBuiltYet => 'Esta parte de la app aún no está hecha.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'Inglés',
      'tr': 'Turco',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get daysPractised => 'Días de práctica esta semana';

  @override
  String daysOfTarget(int days, int target) {
    return '$days de $target';
  }

  @override
  String dayPractised(String date) {
    return '$date: practicado';
  }

  @override
  String dayToDo(String date) {
    return '$date: por hacer esta semana';
  }

  @override
  String dayRest(String date) {
    return '$date: día de descanso';
  }

  @override
  String get legendPractised => 'Practicado';

  @override
  String get legendToDo => 'Por hacer';

  @override
  String get legendRest => 'Descanso';

  @override
  String get reviewsTitle => 'Repasos';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count más en los próximos 3 días',
      one: '1 más en los próximos 3 días',
      zero: 'Ninguno más en los próximos 3 días',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'Siguiente en tu curso';

  @override
  String sentencesStarted(int started, int size) {
    return 'Frases empezadas: $started de $size';
  }

  @override
  String get courseAllStarted =>
      'Ya has empezado todas las frases de este curso.';

  @override
  String get loading => 'Cargando';

  @override
  String get practiceTitle => 'Práctica';

  @override
  String get courseLabel => 'Curso';

  @override
  String get targetLabel => 'Días de práctica por semana';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días por semana',
      one: '$count día por semana',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'Frases nuevas al día';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frases nuevas al día',
      one: '$count frase nueva al día',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Menos frases nuevas';

  @override
  String get moreNew => 'Más frases nuevas';

  @override
  String get reduceMotion => 'Reducir movimiento';

  @override
  String get choiceSaveError =>
      'No se pudo guardar tu elección. Inténtalo de nuevo.';

  @override
  String get aboutTitle => 'Acerca de';

  @override
  String get licencesTitle => 'Fuentes y licencias';

  @override
  String get versionLabel => 'Versión';

  @override
  String get licencesIntro =>
      'Personas voluntarias escribieron y tradujeron las frases de esta aplicación. Se muestran sin cambios.';

  @override
  String get sourceSentences => 'Frases y traducciones';

  @override
  String get sourceGlosses =>
      'Significados de las palabras: una selección, sin cambios en el texto';

  @override
  String get sourceTiming => 'Momento de los repasos';

  @override
  String get sourceFonts => 'Tipos de letra';

  @override
  String get sentenceAuthors => 'Autores de las frases';

  @override
  String get sentenceAuthorsIntro =>
      'Estas personas escribieron o tradujeron las frases de este curso en Tatoeba.';

  @override
  String get softwareLicences => 'Licencias de software';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'Turco para angloparlantes',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'Tu progreso';

  @override
  String get backupIntro =>
      'Tus respuestas están guardadas en este dispositivo. Guarda una copia de seguridad por si pierdes el dispositivo o desinstalas la aplicación.';

  @override
  String get backupSave => 'Guardar una copia';

  @override
  String get backupRestore => 'Restaurar una copia';

  @override
  String get backupSaved => 'Copia guardada.';

  @override
  String get backupDownloading =>
      'Tu navegador está descargando la copia. Mira en tus descargas.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron incluir $count registros dañados.',
      one: 'No se pudo incluir $count registro dañado.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError =>
      'No se pudo guardar la copia. Inténtalo de nuevo.';

  @override
  String get backupNotReadable =>
      'Este archivo no es una copia que esta versión de Spark Lingo pueda leer. No se ha cambiado nada.';

  @override
  String get restoreQuestion => '¿Restaurar esta copia?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'El archivo contiene $count respuestas.',
      one: 'El archivo contiene $count respuesta.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'La copia se añade a lo que está guardado aquí. No se borra ninguna respuesta. Los ajustes más recientes del archivo sustituyen a los de aquí.';

  @override
  String get restoreNow => 'Restaurar';

  @override
  String get backupRestored => 'Copia restaurada.';

  @override
  String get restoreError =>
      'No se pudo restaurar la copia. No se ha cambiado nada.';

  @override
  String get welcomeLine =>
      'Aprende un idioma con frases reales, unos minutos al día.';

  @override
  String get startButton => 'Empezar';

  @override
  String get coursePickerTitle => 'Elige tu curso';

  @override
  String get iSpeak => 'Hablo';

  @override
  String get iWantToLearn => 'Quiero aprender';

  @override
  String get rhythmTitle => 'Tu semana';

  @override
  String get rhythmQuestion => '¿Cuántos días por semana quieres practicar?';

  @override
  String get rhythmAnyDays =>
      'Los días que quieras. Los días de descanso son parte del plan.';

  @override
  String rhythmLater(String tab) {
    return 'Puedes cambiarlo más adelante en «$tab».';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Lecturas cortas hechas de frases reales. Un estante se abre cuando conoces el $percentString de sus palabras.';
  }

  @override
  String shelfSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frases',
      one: '$count frase',
    );
    return '$_temp0';
  }

  @override
  String shelfWordsKnown(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString de palabras conocidas';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Se abre con el $percentString';
  }

  @override
  String get easyRead => 'Lectura fácil';

  @override
  String get shelfNote =>
      'Parte de las palabras de este estante que conoces, no un nivel de lectura.';

  @override
  String get knownWordNote =>
      'Conoces una palabra cuando la has recordado, con sus terminaciones, más de un día después de verla por primera vez y es probable que aún la recuerdes.';

  @override
  String get shelvesEmpty => 'Este curso todavía no tiene estantes de lectura.';

  @override
  String get shelfClosed => 'Este estante no está abierto.';

  @override
  String get showMeaning => 'Mostrar significado';

  @override
  String get hideMeaning => 'Ocultar significado';

  @override
  String get wordHint => 'Muestra su significado';

  @override
  String get wordNoMeaning =>
      'El diccionario no tiene un significado para esta palabra.';

  @override
  String meaningFrom(String source) {
    return 'Significado tomado de $source';
  }
}
