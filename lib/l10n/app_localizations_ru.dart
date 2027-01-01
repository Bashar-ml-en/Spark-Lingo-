// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Начать урок';

  @override
  String get homeReview => 'Повторить';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сегодня осталось $count нового предложения',
      many: 'Сегодня осталось $count новых предложений',
      few: 'Сегодня осталось $count новых предложения',
      one: 'Сегодня осталось $count новое предложение',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count предложения для повторения',
      many: '$count предложений для повторения',
      few: '$count предложения для повторения',
      one: '$count предложение для повторения',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew =>
      'На сегодня новых предложений больше нет. Возвращайтесь завтра.';

  @override
  String get homeNothingDue => 'Сейчас повторять нечего.';

  @override
  String get loadError => 'Не удалось открыть курс.';

  @override
  String get progressError => 'Не удалось открыть сохранённый прогресс.';

  @override
  String get tryAgain => 'Повторить попытку';

  @override
  String sessionPosition(int position, int total) {
    return '$position из $total';
  }

  @override
  String get sessionClose => 'Закрыть';

  @override
  String get meetPrompt => 'Что это значит?';

  @override
  String get answerRight => 'Верно.';

  @override
  String get meetWrong => 'Не это. Правильное значение отмечено.';

  @override
  String get continueButton => 'Дальше';

  @override
  String get recallBuild => 'Составьте предложение';

  @override
  String get recallType => 'Напишите предложение';

  @override
  String get recallCheck => 'Проверить';

  @override
  String get recallStartOver => 'Начать заново';

  @override
  String get recallShowAnswer => 'Показать ответ';

  @override
  String get recallLocated =>
      'Посмотрите ещё раз на отмеченное слово. Ещё одна попытка.';

  @override
  String get recallRevealed =>
      'Вот правильный вариант. Это предложение скоро вернётся.';

  @override
  String get recallAnswerLabel => 'Ваш ответ';

  @override
  String get tileAddHint => 'Добавить в ответ';

  @override
  String get tileRemoveHint => 'Убрать из ответа';

  @override
  String markedWord(String word) {
    return '$word: посмотрите ещё раз';
  }

  @override
  String credit(String author, String translator) {
    return 'Предложение: $author, перевод: $translator, с сайта Tatoeba';
  }

  @override
  String get lessonDone => 'Урок пройден';

  @override
  String get reviewDone => 'Повторение завершено';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'За это занятие вы ответили на $count предложения.',
      many: 'За это занятие вы ответили на $count предложений.',
      few: 'За это занятие вы ответили на $count предложения.',
      one: 'За это занятие вы ответили на $count предложение.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Готово';

  @override
  String get saveError => 'Не удалось сохранить ваш ответ. Попробуйте ещё раз.';

  @override
  String get rightMeaning => 'Правильное значение';

  @override
  String get missingWord => 'Здесь не хватает слова';

  @override
  String get tabToday => 'Сегодня';

  @override
  String get tabRead => 'Чтение';

  @override
  String get tabProgress => 'Прогресс';

  @override
  String get tabYou => 'Вы';

  @override
  String get notBuiltYet => 'Эта часть приложения ещё не готова.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'Английский',
      'tr': 'Турецкий',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'Эта неделя';

  @override
  String get daysPractised => 'Дни занятий на этой неделе';

  @override
  String daysOfTarget(int days, int target) {
    return '$days из $target';
  }

  @override
  String dayPractised(String date) {
    return '$date: занимались';
  }

  @override
  String dayToDo(String date) {
    return '$date: осталось на этой неделе';
  }

  @override
  String dayRest(String date) {
    return '$date: день отдыха';
  }

  @override
  String get legendPractised => 'Занимались';

  @override
  String get legendToDo => 'Осталось';

  @override
  String get legendRest => 'Отдых';

  @override
  String get reviewsTitle => 'Повторения';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count в ближайшие 3 дня',
      many: 'Ещё $count в ближайшие 3 дня',
      few: 'Ещё $count в ближайшие 3 дня',
      one: 'Ещё $count в ближайшие 3 дня',
      zero: 'Больше нет в ближайшие 3 дня',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'Далее в вашем курсе';

  @override
  String sentencesStarted(int started, int size) {
    return 'Начато предложений: $started из $size';
  }

  @override
  String get courseAllStarted => 'Вы начали все предложения этого курса.';

  @override
  String get loading => 'Загрузка';

  @override
  String get practiceTitle => 'Занятия';

  @override
  String get courseLabel => 'Курс';

  @override
  String get targetLabel => 'Дней занятий в неделю';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня в неделю',
      many: '$count дней в неделю',
      few: '$count дня в неделю',
      one: '$count день в неделю',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'Новых предложений в день';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нового предложения в день',
      many: '$count новых предложений в день',
      few: '$count новых предложения в день',
      one: '$count новое предложение в день',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Меньше новых предложений';

  @override
  String get moreNew => 'Больше новых предложений';

  @override
  String get reduceMotion => 'Меньше движения';

  @override
  String get choiceSaveError =>
      'Не удалось сохранить ваш выбор. Попробуйте ещё раз.';

  @override
  String get aboutTitle => 'О приложении';

  @override
  String get licencesTitle => 'Источники и лицензии';

  @override
  String get versionLabel => 'Версия';

  @override
  String get licencesIntro =>
      'Предложения в этом приложении написали и перевели волонтёры. Они показаны без изменений.';

  @override
  String get sourceSentences => 'Предложения и переводы';

  @override
  String get sourceGlosses => 'Значения слов: выборка, текст без изменений';

  @override
  String get sourceTiming => 'Время повторений';

  @override
  String get sourceFonts => 'Шрифты';

  @override
  String get sentenceAuthors => 'Авторы предложений';

  @override
  String get sentenceAuthorsIntro =>
      'Эти люди написали или перевели предложения этого курса на Tatoeba.';

  @override
  String get softwareLicences => 'Лицензии программ';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'Турецкий для говорящих по-английски',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'Ваш прогресс';

  @override
  String get backupIntro =>
      'Ваши ответы хранятся на этом устройстве. Сохраните резервную копию на случай, если вы потеряете устройство или удалите приложение.';

  @override
  String get backupSave => 'Сохранить копию';

  @override
  String get backupRestore => 'Восстановить из копии';

  @override
  String get backupSaved => 'Копия сохранена.';

  @override
  String get backupDownloading =>
      'Браузер скачивает копию. Проверьте загрузки.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повреждённой записи не вошло в копию.',
      many: '$count повреждённых записей не вошли в копию.',
      few: '$count повреждённые записи не вошли в копию.',
      one: '$count повреждённая запись не вошла в копию.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError =>
      'Не удалось сохранить копию. Попробуйте ещё раз.';

  @override
  String get backupNotReadable =>
      'Этот файл не является копией, которую может прочитать эта версия Spark Lingo. Ничего не изменилось.';

  @override
  String get restoreQuestion => 'Восстановить из этой копии?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В файле $count ответа.',
      many: 'В файле $count ответов.',
      few: 'В файле $count ответа.',
      one: 'В файле $count ответ.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'Копия добавится к тому, что сохранено здесь. Ответы не удаляются. Более новые настройки из файла заменят здешние.';

  @override
  String get restoreNow => 'Восстановить';

  @override
  String get backupRestored => 'Данные восстановлены.';

  @override
  String get restoreError =>
      'Не удалось восстановить данные. Ничего не изменилось.';

  @override
  String get welcomeLine =>
      'Учите язык на настоящих предложениях, несколько минут в день.';

  @override
  String get startButton => 'Начать';

  @override
  String get coursePickerTitle => 'Выберите курс';

  @override
  String get iSpeak => 'Мой язык';

  @override
  String get iWantToLearn => 'Я хочу выучить';

  @override
  String get rhythmTitle => 'Ваша неделя';

  @override
  String get rhythmQuestion => 'Сколько дней в неделю вы хотите заниматься?';

  @override
  String get rhythmAnyDays => 'В любые дни. Дни отдыха входят в план.';

  @override
  String rhythmLater(String tab) {
    return 'Это можно изменить позже на вкладке «$tab».';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Короткое чтение из настоящих предложений. Полка открывается, когда вы знаете $percentString её слов.';
  }

  @override
  String shelfSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count предложения',
      many: '$count предложений',
      few: '$count предложения',
      one: '$count предложение',
    );
    return '$_temp0';
  }

  @override
  String shelfWordsKnown(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Знакомых слов: $percentString';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Откроется при $percentString';
  }

  @override
  String get easyRead => 'Легко читать';

  @override
  String get shelfNote =>
      'Доля слов этой полки, которые вы знаете, а не уровень чтения.';

  @override
  String get knownWordNote =>
      'Слово считается знакомым, если вы вспомнили его вместе с окончаниями больше чем через день после первой встречи и, скорее всего, помните его сейчас.';

  @override
  String get shelvesEmpty => 'В этом курсе пока нет полок для чтения.';

  @override
  String get shelfClosed => 'Эта полка закрыта.';

  @override
  String get showMeaning => 'Показать значение';

  @override
  String get hideMeaning => 'Скрыть значение';

  @override
  String get wordHint => 'Показывает значение';

  @override
  String get wordNoMeaning => 'В словаре нет значения этого слова.';

  @override
  String meaningFrom(String source) {
    return 'Значение из $source';
  }
}
