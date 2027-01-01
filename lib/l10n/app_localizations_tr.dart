// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Spark Lingo';

  @override
  String get homeStartLesson => 'Derse başla';

  @override
  String get homeReview => 'Tekrar et';

  @override
  String homeNewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bugün $count yeni cümle kaldı',
    );
    return '$_temp0';
  }

  @override
  String homeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tekrar edilecek $count cümle',
    );
    return '$_temp0';
  }

  @override
  String get homeNothingNew => 'Bugünlük yeni cümle kalmadı. Yarın yine gel.';

  @override
  String get homeNothingDue => 'Şu an tekrar edilecek bir şey yok.';

  @override
  String get loadError => 'Kurs açılamadı.';

  @override
  String get progressError => 'Kayıtlı ilerlemen açılamadı.';

  @override
  String get tryAgain => 'Yeniden dene';

  @override
  String sessionPosition(int position, int total) {
    return '$position / $total';
  }

  @override
  String get sessionClose => 'Kapat';

  @override
  String get meetPrompt => 'Ne anlama geliyor?';

  @override
  String get answerRight => 'Doğru.';

  @override
  String get meetWrong => 'Bu değil. Doğru anlam işaretlendi.';

  @override
  String get continueButton => 'Devam';

  @override
  String get recallBuild => 'Cümleyi kur';

  @override
  String get recallType => 'Cümleyi yaz';

  @override
  String get recallCheck => 'Kontrol et';

  @override
  String get recallStartOver => 'Baştan başla';

  @override
  String get recallShowAnswer => 'Cevabı göster';

  @override
  String get recallLocated =>
      'İşaretli kelimeye bir daha bak. Bir deneme hakkın daha var.';

  @override
  String get recallRevealed => 'Cümle bu. Yakında yeniden karşına çıkacak.';

  @override
  String get recallAnswerLabel => 'Cevabın';

  @override
  String get tileAddHint => 'Cevaba ekle';

  @override
  String get tileRemoveHint => 'Cevaptan çıkar';

  @override
  String markedWord(String word) {
    return '$word: bir daha bak';
  }

  @override
  String credit(String author, String translator) {
    return 'Cümle: $author, çeviri: $translator, Tatoeba’dan';
  }

  @override
  String get lessonDone => 'Ders bitti';

  @override
  String get reviewDone => 'Tekrar bitti';

  @override
  String answeredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu oturumda $count cümle cevapladın.',
    );
    return '$_temp0';
  }

  @override
  String get doneButton => 'Tamam';

  @override
  String get saveError => 'Cevabın kaydedilemedi. Lütfen yeniden dene.';

  @override
  String get rightMeaning => 'Doğru anlam';

  @override
  String get missingWord => 'Burada bir kelime eksik';

  @override
  String get tabToday => 'Bugün';

  @override
  String get tabRead => 'Oku';

  @override
  String get tabProgress => 'İlerleme';

  @override
  String get tabYou => 'Sen';

  @override
  String get notBuiltYet => 'Uygulamanın bu bölümü henüz hazır değil.';

  @override
  String courseName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'en': 'İngilizce',
      'tr': 'Türkçe',
      'other': '$language',
    });
    return '$_temp0';
  }

  @override
  String get thisWeek => 'Bu hafta';

  @override
  String get daysPractised => 'Bu hafta çalışılan günler';

  @override
  String daysOfTarget(int days, int target) {
    return '$target günün $days günü';
  }

  @override
  String dayPractised(String date) {
    return '$date: çalışıldı';
  }

  @override
  String dayToDo(String date) {
    return '$date: bu hafta yapılacak';
  }

  @override
  String dayRest(String date) {
    return '$date: dinlenme günü';
  }

  @override
  String get legendPractised => 'Çalışıldı';

  @override
  String get legendToDo => 'Yapılacak';

  @override
  String get legendRest => 'Dinlenme';

  @override
  String get reviewsTitle => 'Tekrarlar';

  @override
  String dueSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Önümüzdeki 3 günde $count tane daha',
      zero: 'Önümüzdeki 3 günde başka yok',
    );
    return '$_temp0';
  }

  @override
  String get nextInCourse => 'Kursunda sıradaki';

  @override
  String sentencesStarted(int started, int size) {
    return 'Başlanan cümleler: $size cümleden $started tanesi';
  }

  @override
  String get courseAllStarted => 'Bu kurstaki tüm cümlelere başladın.';

  @override
  String get loading => 'Yükleniyor';

  @override
  String get practiceTitle => 'Çalışma';

  @override
  String get courseLabel => 'Kurs';

  @override
  String get targetLabel => 'Haftalık çalışma günü';

  @override
  String targetChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Haftada $count gün',
      one: 'Haftada $count gün',
    );
    return '$_temp0';
  }

  @override
  String get newADayLabel => 'Günlük yeni cümle';

  @override
  String newADayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Günde $count yeni cümle',
      one: 'Günde $count yeni cümle',
    );
    return '$_temp0';
  }

  @override
  String get fewerNew => 'Daha az yeni cümle';

  @override
  String get moreNew => 'Daha çok yeni cümle';

  @override
  String get reduceMotion => 'Hareketi azalt';

  @override
  String get choiceSaveError => 'Seçimin kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get aboutTitle => 'Hakkında';

  @override
  String get licencesTitle => 'Kaynaklar ve lisanslar';

  @override
  String get versionLabel => 'Sürüm';

  @override
  String get licencesIntro =>
      'Bu uygulamadaki cümleleri gönüllüler yazdı ve çevirdi. Cümleler değiştirilmeden gösterilir.';

  @override
  String get sourceSentences => 'Cümleler ve çeviriler';

  @override
  String get sourceGlosses =>
      'Kelime anlamları: bir seçki, metin değiştirilmedi';

  @override
  String get sourceTiming => 'Tekrar zamanları';

  @override
  String get sourceFonts => 'Yazı tipleri';

  @override
  String get sentenceAuthors => 'Cümlelerin yazarları';

  @override
  String get sentenceAuthorsIntro =>
      'Bu kursun cümlelerini Tatoeba’da bu kişiler yazdı veya çevirdi.';

  @override
  String get softwareLicences => 'Yazılım lisansları';

  @override
  String courseFullName(String course) {
    String _temp0 = intl.Intl.selectLogic(course, {
      'tr_en': 'İngilizce bilenler için Türkçe',
      'other': '$course',
    });
    return '$_temp0';
  }

  @override
  String get yourProgress => 'İlerlemen';

  @override
  String get backupIntro =>
      'Cevapların bu cihazda kayıtlı. Cihazı kaybedersen veya uygulamayı kaldırırsan diye bir yedek dosyası sakla.';

  @override
  String get backupSave => 'Yedek kaydet';

  @override
  String get backupRestore => 'Yedeği geri yükle';

  @override
  String get backupSaved => 'Yedek kaydedildi.';

  @override
  String get backupDownloading =>
      'Tarayıcın yedeği indiriyor. İndirilenler klasörüne bak.';

  @override
  String backupSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bozuk kayıt eklenemedi.',
      one: '$count bozuk kayıt eklenemedi.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaveError => 'Yedek kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get backupNotReadable =>
      'Bu dosya, Spark Lingo’nun bu sürümünün okuyabileceği bir yedek değil. Hiçbir şey değiştirilmedi.';

  @override
  String get restoreQuestion => 'Bu yedek geri yüklensin mi?';

  @override
  String restoreAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dosyada $count cevap var.',
      one: 'Dosyada $count cevap var.',
    );
    return '$_temp0';
  }

  @override
  String get restoreExplain =>
      'Yedek, burada kayıtlı olanlara eklenir. Hiçbir cevap silinmez. Dosyadaki daha yeni ayarlar buradakilerin yerine geçer.';

  @override
  String get restoreNow => 'Geri yükle';

  @override
  String get backupRestored => 'Yedek geri yüklendi.';

  @override
  String get restoreError =>
      'Yedek geri yüklenemedi. Hiçbir şey değiştirilmedi.';

  @override
  String get welcomeLine =>
      'Gerçek cümlelerle bir dil öğren, günde birkaç dakika.';

  @override
  String get startButton => 'Başla';

  @override
  String get coursePickerTitle => 'Kursunu seç';

  @override
  String get iSpeak => 'Konuştuğum dil';

  @override
  String get iWantToLearn => 'Öğrenmek istediğim dil';

  @override
  String get rhythmTitle => 'Haftan';

  @override
  String get rhythmQuestion => 'Haftada kaç gün çalışmak istiyorsun?';

  @override
  String get rhythmAnyDays =>
      'İstediğin günler. Dinlenme günleri planın parçası.';

  @override
  String rhythmLater(String tab) {
    return 'Bunu daha sonra “$tab” sekmesinde değiştirebilirsin.';
  }

  @override
  String readIntro(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Gerçek cümlelerden kısa okumalar. Bir raf, içindeki kelimelerden bildiklerinin oranı en az $percentString olduğunda açılır.';
  }

  @override
  String shelfSentences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cümle',
      one: '$count cümle',
    );
    return '$_temp0';
  }

  @override
  String shelfWordsKnown(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Bilinen kelimeler: $percentString';
  }

  @override
  String shelfOpensAt(double percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Açılma sınırı: $percentString';
  }

  @override
  String get easyRead => 'Kolay okuma';

  @override
  String get shelfNote =>
      'Bu raftaki kelimelerden bildiklerinin payı, okuma seviyesi değil.';

  @override
  String get knownWordNote =>
      'Bir kelimeyi, ilk karşılaşmandan bir günden fazla sonra ekleriyle birlikte hatırladıysan ve şimdi de büyük olasılıkla hatırlıyorsan biliyorsun demektir.';

  @override
  String get shelvesEmpty => 'Bu kursun henüz okuma rafı yok.';

  @override
  String get shelfClosed => 'Bu raf açık değil.';

  @override
  String get showMeaning => 'Anlamını göster';

  @override
  String get hideMeaning => 'Anlamını gizle';

  @override
  String get wordHint => 'Anlamını gösterir';

  @override
  String get wordNoMeaning => 'Sözlükte bu kelime için anlam yok.';

  @override
  String meaningFrom(String source) {
    return 'Anlamın kaynağı: $source';
  }
}
