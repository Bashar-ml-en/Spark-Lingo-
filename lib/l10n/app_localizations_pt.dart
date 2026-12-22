// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Começar uma lição';

  @override
  String get homeReview => 'Revisar';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count frases novas hoje',
      one: 'Resta $count frase nova hoje',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frases para revisar',
      one: '$count frase para revisar',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew => 'Não há mais frases novas hoje. Volte amanhã.';

  @override
  String get homeNothingDue => 'Nada para revisar agora.';

  @override
  String get loadError => 'Não foi possível abrir o curso.';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String sessionPosition(int position, int total) {
    return '$position de $total';
  }

  @override
  String get sessionClose => 'Fechar';

  @override
  String get meetPrompt => 'O que significa?';

  @override
  String get answerRight => 'Certo.';

  @override
  String get meetWrong => 'Não é esta. O significado certo está marcado.';

  @override
  String get continueButton => 'Continuar';

  @override
  String get recallBuild => 'Monte a frase';

  @override
  String get recallType => 'Digite a frase';

  @override
  String get recallCheck => 'Verificar';

  @override
  String get recallStartOver => 'Recomeçar';

  @override
  String get recallShowAnswer => 'Mostrar resposta';

  @override
  String get recallLocated =>
      'Olhe de novo para a palavra marcada. Mais uma tentativa.';

  @override
  String get recallRevealed => 'Esta é a frase. Ela voltará em breve.';

  @override
  String get recallAnswerLabel => 'Sua resposta';

  @override
  String get tileAddHint => 'Adicionar à resposta';

  @override
  String get tileRemoveHint => 'Remover da resposta';

  @override
  String markedWord(String word) {
    return '$word: olhe de novo';
  }

  @override
  String credit(String author, String translator) {
    return 'Frase de $author, tradução de $translator, do Tatoeba';
  }

  @override
  String get lessonDone => 'Lição concluída';

  @override
  String get reviewDone => 'Revisão concluída';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você respondeu $count frases nesta sessão.',
      one: 'Você respondeu $count frase nesta sessão.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Pronto';

  @override
  String get saveError =>
      'Não foi possível salvar sua resposta. Tente de novo.';

  @override
  String get rightMeaning => 'Significado certo';

  @override
  String get missingWord => 'Falta uma palavra aqui';
}
