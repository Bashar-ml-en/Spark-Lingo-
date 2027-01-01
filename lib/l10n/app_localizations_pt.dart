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
  String get progressError => 'Não foi possível abrir seu progresso salvo.';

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

  @override
  String get tabToday => 'Hoje';

  @override
  String get tabRead => 'Ler';

  @override
  String get tabProgress => 'Progresso';

  @override
  String get tabYou => 'Você';

  @override
  String get notBuiltYet => 'Esta parte do app ainda não está pronta.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'Inglês',
      'tr': 'Turco',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get daysPractised => 'Dias praticados nesta semana';

  @override
  String daysOfTarget(int days, int target) {
    return '$days de $target';
  }

  @override
  String dayPractised(String date) {
    return '$date: praticado';
  }

  @override
  String dayToDo(String date) {
    return '$date: a fazer nesta semana';
  }

  @override
  String dayRest(String date) {
    return '$date: dia de descanso';
  }

  @override
  String get legendPractised => 'Praticado';

  @override
  String get legendToDo => 'A fazer';

  @override
  String get legendRest => 'Descanso';

  @override
  String get reviewsTitle => 'Revisões';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count nos próximos 3 dias',
      one: 'Mais 1 nos próximos 3 dias',
      zero: 'Nenhuma outra nos próximos 3 dias',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'A seguir no seu curso';

  @override
  String sentencesStarted(int started, int size) {
    return 'Frases começadas: $started de $size';
  }

  @override
  String get courseAllStarted => 'Você já começou todas as frases deste curso.';

  @override
  String get loading => 'Carregando';

  @override
  String get practiceTitle => 'Prática';

  @override
  String get courseLabel => 'Curso';

  @override
  String get targetLabel => 'Dias de prática por semana';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias por semana',
      one: '$count dia por semana',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'Frases novas por dia';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frases novas por dia',
      one: '$count frase nova por dia',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Menos frases novas';

  @override
  String get moreNew => 'Mais frases novas';

  @override
  String get reduceMotion => 'Reduzir movimento';

  @override
  String get choiceSaveError =>
      'Não foi possível salvar sua escolha. Tente de novo.';

  @override
  String get aboutTitle => 'Sobre';

  @override
  String get licencesTitle => 'Fontes e licenças';

  @override
  String get versionLabel => 'Versão';

  @override
  String get licencesIntro =>
      'Voluntários escreveram e traduziram as frases deste aplicativo. Elas são mostradas sem alterações.';

  @override
  String get sourceSentences => 'Frases e traduções';

  @override
  String get sourceGlosses =>
      'Significados das palavras: uma seleção, texto sem alterações';

  @override
  String get sourceTiming => 'Momento das revisões';

  @override
  String get sourceFonts => 'Fontes tipográficas';

  @override
  String get sentenceAuthors => 'Autores das frases';

  @override
  String get sentenceAuthorsIntro =>
      'Estas pessoas escreveram ou traduziram as frases deste curso no Tatoeba.';

  @override
  String get softwareLicences => 'Licenças de software';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'Turco para falantes de inglês',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'Seu progresso';

  @override
  String get backupIntro =>
      'Suas respostas estão salvas neste dispositivo. Guarde um arquivo de backup caso perca o dispositivo ou desinstale o aplicativo.';

  @override
  String get backupSave => 'Salvar um backup';

  @override
  String get backupRestore => 'Restaurar um backup';

  @override
  String get backupSaved => 'Backup salvo.';

  @override
  String get backupDownloading =>
      'Seu navegador está baixando o backup. Confira seus downloads.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível incluir $count registros danificados.',
      one: 'Não foi possível incluir $count registro danificado.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError =>
      'Não foi possível salvar o backup. Tente de novo.';

  @override
  String get backupNotReadable =>
      'Este arquivo não é um backup que esta versão do Spark Lingo consiga ler. Nada foi alterado.';

  @override
  String get restoreQuestion => 'Restaurar este backup?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'O arquivo contém $count respostas.',
      one: 'O arquivo contém $count resposta.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'O backup é somado ao que está salvo aqui. Nenhuma resposta é apagada. As configurações mais recentes do arquivo substituem as daqui.';

  @override
  String get restoreNow => 'Restaurar';

  @override
  String get backupRestored => 'Backup restaurado.';

  @override
  String get restoreError =>
      'Não foi possível restaurar o backup. Nada foi alterado.';

  @override
  String get welcomeLine =>
      'Aprenda um idioma com frases reais, alguns minutos por dia.';

  @override
  String get startButton => 'Começar';

  @override
  String get coursePickerTitle => 'Escolha seu curso';

  @override
  String get iSpeak => 'Eu falo';

  @override
  String get iWantToLearn => 'Quero aprender';

  @override
  String get rhythmTitle => 'Sua semana';

  @override
  String get rhythmQuestion => 'Quantos dias por semana você quer praticar?';

  @override
  String get rhythmAnyDays =>
      'Os dias que quiser. Os dias de descanso fazem parte do plano.';

  @override
  String rhythmLater(String tab) {
    return 'Você pode mudar isso depois em “$tab”.';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Leituras curtas feitas de frases reais. Uma prateleira abre quando você conhece $percentString das palavras dela.';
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

    return '$percentString de palavras conhecidas';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Abre com $percentString';
  }

  @override
  String get easyRead => 'Leitura fácil';

  @override
  String get shelfNote =>
      'Parte das palavras desta prateleira que você conhece, não um nível de leitura.';

  @override
  String get knownWordNote =>
      'Você conhece uma palavra quando se lembrou dela, com suas terminações, mais de um dia depois de vê-la pela primeira vez e provavelmente ainda se lembra dela.';

  @override
  String get shelvesEmpty => 'Este curso ainda não tem prateleiras de leitura.';

  @override
  String get shelfClosed => 'Esta prateleira não está aberta.';

  @override
  String get showMeaning => 'Mostrar significado';

  @override
  String get hideMeaning => 'Ocultar significado';

  @override
  String get wordHint => 'Mostra o significado';

  @override
  String get wordNoMeaning =>
      'O dicionário não tem um significado para esta palavra.';

  @override
  String meaningFrom(String source) {
    return 'Significado extraído de $source';
  }
}
