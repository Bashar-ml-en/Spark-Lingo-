// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Mulai pelajaran';

  @override
  String get homeReview => 'Ulangi';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kalimat baru tersisa hari ini',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kalimat untuk diulang',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew =>
      'Tidak ada kalimat baru lagi hari ini. Kembali lagi besok.';

  @override
  String get homeNothingDue => 'Belum ada yang perlu diulang.';

  @override
  String get loadError => 'Kursus tidak dapat dibuka.';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String sessionPosition(int position, int total) {
    return '$position dari $total';
  }

  @override
  String get sessionClose => 'Tutup';

  @override
  String get meetPrompt => 'Apa artinya?';

  @override
  String get answerRight => 'Benar.';

  @override
  String get meetWrong => 'Bukan yang ini. Arti yang benar sudah ditandai.';

  @override
  String get continueButton => 'Lanjut';

  @override
  String get recallBuild => 'Susun kalimatnya';

  @override
  String get recallType => 'Ketik kalimatnya';

  @override
  String get recallCheck => 'Periksa';

  @override
  String get recallStartOver => 'Ulangi dari awal';

  @override
  String get recallShowAnswer => 'Tunjukkan jawaban';

  @override
  String get recallLocated =>
      'Lihat lagi kata yang ditandai. Coba sekali lagi.';

  @override
  String get recallRevealed =>
      'Ini kalimatnya. Kalimat ini akan segera muncul lagi.';

  @override
  String get recallAnswerLabel => 'Jawabanmu';

  @override
  String get tileAddHint => 'Tambahkan ke jawaban';

  @override
  String get tileRemoveHint => 'Hapus dari jawaban';

  @override
  String markedWord(String word) {
    return '$word: lihat lagi';
  }

  @override
  String credit(String author, String translator) {
    return 'Kalimat oleh $author, terjemahan oleh $translator, dari Tatoeba';
  }

  @override
  String get lessonDone => 'Pelajaran selesai';

  @override
  String get reviewDone => 'Pengulangan selesai';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kamu menjawab $count kalimat di sesi ini.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Selesai';

  @override
  String get saveError => 'Jawabanmu tidak dapat disimpan. Coba lagi.';

  @override
  String get rightMeaning => 'Arti yang benar';

  @override
  String get missingWord => 'Ada kata yang hilang di sini';
}
