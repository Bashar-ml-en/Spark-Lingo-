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
}
