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
  String get progressError => 'Kemajuanmu yang tersimpan tidak dapat dibuka.';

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

  @override
  String get tabToday => 'Hari ini';

  @override
  String get tabRead => 'Baca';

  @override
  String get tabProgress => 'Kemajuan';

  @override
  String get tabYou => 'Kamu';

  @override
  String get notBuiltYet => 'Bagian aplikasi ini belum selesai dibuat.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'Bahasa Inggris',
      'tr': 'Bahasa Turki',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'Minggu ini';

  @override
  String get daysPractised => 'Hari berlatih minggu ini';

  @override
  String daysOfTarget(int days, int target) {
    return '$days dari $target';
  }

  @override
  String dayPractised(String date) {
    return '$date: sudah berlatih';
  }

  @override
  String dayToDo(String date) {
    return '$date: masih perlu minggu ini';
  }

  @override
  String dayRest(String date) {
    return '$date: hari istirahat';
  }

  @override
  String get legendPractised => 'Berlatih';

  @override
  String get legendToDo => 'Belum';

  @override
  String get legendRest => 'Istirahat';

  @override
  String get reviewsTitle => 'Pengulangan';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lagi dalam 3 hari ke depan',
      zero: 'Tidak ada lagi dalam 3 hari ke depan',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'Berikutnya di kursusmu';

  @override
  String sentencesStarted(int started, int size) {
    return 'Kalimat dimulai: $started dari $size';
  }

  @override
  String get courseAllStarted =>
      'Kamu sudah memulai semua kalimat di kursus ini.';

  @override
  String get loading => 'Memuat';

  @override
  String get practiceTitle => 'Latihan';

  @override
  String get courseLabel => 'Kursus';

  @override
  String get targetLabel => 'Hari latihan per minggu';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari per minggu',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'Kalimat baru per hari';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kalimat baru per hari',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Kurangi kalimat baru';

  @override
  String get moreNew => 'Tambah kalimat baru';

  @override
  String get reduceMotion => 'Kurangi gerakan';

  @override
  String get choiceSaveError => 'Pilihanmu tidak dapat disimpan. Coba lagi.';

  @override
  String get aboutTitle => 'Tentang';

  @override
  String get licencesTitle => 'Sumber dan lisensi';

  @override
  String get versionLabel => 'Versi';

  @override
  String get licencesIntro =>
      'Kalimat di aplikasi ini ditulis dan diterjemahkan oleh sukarelawan. Kalimat ditampilkan tanpa perubahan.';

  @override
  String get sourceSentences => 'Kalimat dan terjemahan';

  @override
  String get sourceGlosses => 'Arti kata: pilihan, teks tidak diubah';

  @override
  String get sourceTiming => 'Waktu pengulangan';

  @override
  String get sourceFonts => 'Jenis huruf';

  @override
  String get sentenceAuthors => 'Penulis kalimat';

  @override
  String get sentenceAuthorsIntro =>
      'Orang-orang ini menulis atau menerjemahkan kalimat kursus ini di Tatoeba.';

  @override
  String get softwareLicences => 'Lisensi perangkat lunak';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'Bahasa Turki untuk penutur bahasa Inggris',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'Kemajuanmu';

  @override
  String get backupIntro =>
      'Jawabanmu disimpan di perangkat ini. Simpan berkas cadangan untuk berjaga-jaga jika perangkat hilang atau aplikasi dihapus.';

  @override
  String get backupSave => 'Simpan cadangan';

  @override
  String get backupRestore => 'Pulihkan cadangan';

  @override
  String get backupSaved => 'Cadangan disimpan.';

  @override
  String get backupDownloading =>
      'Peramban sedang mengunduh cadangan. Periksa unduhanmu.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catatan rusak tidak dapat disertakan.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError => 'Cadangan tidak dapat disimpan. Coba lagi.';

  @override
  String get backupNotReadable =>
      'Berkas ini bukan cadangan yang dapat dibaca versi Spark Lingo ini. Tidak ada yang diubah.';

  @override
  String get restoreQuestion => 'Pulihkan cadangan ini?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Berkas ini berisi $count jawaban.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'Cadangan ditambahkan ke yang tersimpan di sini. Tidak ada jawaban yang dihapus. Pengaturan yang lebih baru di berkas menggantikan yang ada di sini.';

  @override
  String get restoreNow => 'Pulihkan';

  @override
  String get backupRestored => 'Cadangan dipulihkan.';

  @override
  String get restoreError =>
      'Cadangan tidak dapat dipulihkan. Tidak ada yang diubah.';

  @override
  String get welcomeLine =>
      'Belajar bahasa dari kalimat nyata, beberapa menit sehari.';

  @override
  String get startButton => 'Mulai';

  @override
  String get coursePickerTitle => 'Pilih kursusmu';

  @override
  String get iSpeak => 'Saya berbicara';

  @override
  String get iWantToLearn => 'Saya ingin belajar';

  @override
  String get rhythmTitle => 'Minggumu';

  @override
  String get rhythmQuestion => 'Berapa hari seminggu kamu ingin berlatih?';

  @override
  String get rhythmAnyDays =>
      'Hari apa saja boleh. Hari istirahat adalah bagian dari rencana.';

  @override
  String rhythmLater(String tab) {
    return 'Kamu bisa mengubahnya nanti di “$tab”.';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Bacaan pendek dari kalimat nyata. Rak terbuka saat kamu mengenal $percentString kata di dalamnya.';
  }

  @override
  String shelfSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kalimat',
    );
    return '$_temp0';
  }

  @override
  String shelfWordsKnown(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString kata dikenal';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Terbuka pada $percentString';
  }

  @override
  String get easyRead => 'Mudah dibaca';

  @override
  String get shelfNote =>
      'Bagian kata di rak ini yang kamu kenal, bukan tingkat membaca.';

  @override
  String get knownWordNote =>
      'Kamu mengenal sebuah kata jika kamu mengingatnya, beserta imbuhannya, lebih dari sehari setelah pertama kali bertemu dan kemungkinan besar masih mengingatnya sekarang.';

  @override
  String get shelvesEmpty => 'Kursus ini belum punya rak bacaan.';

  @override
  String get shelfClosed => 'Rak ini tidak terbuka.';

  @override
  String get showMeaning => 'Tampilkan arti';

  @override
  String get hideMeaning => 'Sembunyikan arti';

  @override
  String get wordHint => 'Menampilkan artinya';

  @override
  String get wordNoMeaning => 'Kamus tidak punya arti untuk kata ini.';

  @override
  String meaningFrom(String source) {
    return 'Sumber arti: $source';
  }
}
