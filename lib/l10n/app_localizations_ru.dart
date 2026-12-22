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
}
