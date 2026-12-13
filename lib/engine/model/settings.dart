import '../rhythm/rhythm.dart';
import '../session/session_builder.dart';
import 'checks.dart';
import 'interface_languages.dart';

/// The learner's settings (spec 7): synced as one record, last write wins.
/// The interface language lives here, so it follows the learner to every
/// device; the learner's id is their sign-in account (owner, 2026-12-13).
class Settings {
  Settings({
    required this.interfaceLanguage,
    required this.dailyNewLimit,
    required this.reminderOn,
    required this.reminderMinuteOfDay,
    required this.weeklyTarget,
    required this.soundOn,
    required this.reduceMotion,
    required this.analyticsConsent,
    required this.crashReportConsent,
    required this.updatedAt,
  }) {
    if (!interfaceLanguages.contains(interfaceLanguage)) {
      throw ArgumentError.value(interfaceLanguage, 'interfaceLanguage', 'must be one of $interfaceLanguages');
    }
    if (dailyNewLimit < minDailyNewLimit || dailyNewLimit > maxDailyNewLimit) {
      throw ArgumentError.value(dailyNewLimit, 'dailyNewLimit', 'must be $minDailyNewLimit–$maxDailyNewLimit');
    }
    if (weeklyTarget < minWeeklyTarget || weeklyTarget > maxWeeklyTarget) {
      throw ArgumentError.value(weeklyTarget, 'weeklyTarget', 'must be $minWeeklyTarget–$maxWeeklyTarget');
    }
    final m = reminderMinuteOfDay;
    if (m != null && (m < 0 || m >= minutesPerDay)) {
      throw ArgumentError.value(m, 'reminderMinuteOfDay', 'must be 0–${minutesPerDay - 1}');
    }
    checkUtcMillis(updatedAt, 'updatedAt');
  }

  /// The defaults (5.4, 5.8, 13.2, 13.14). The reminder time is set when the
  /// first lesson ends, so it starts empty. The interface language is the
  /// one the learner chose (or the device's, if offered) at first launch.
  factory Settings.defaults(DateTime at, {required String interfaceLanguage}) => Settings(
    interfaceLanguage: interfaceLanguage,
    dailyNewLimit: defaultDailyNewLimit,
    reminderOn: true,
    reminderMinuteOfDay: null,
    weeklyTarget: defaultWeeklyTarget,
    soundOn: true,
    reduceMotion: false,
    analyticsConsent: false,
    crashReportConsent: false,
    updatedAt: at,
  );

  static const int minutesPerDay = 24 * 60;

  /// One of [interfaceLanguages].
  final String interfaceLanguage;
  final int dailyNewLimit;
  final bool reminderOn;

  /// Local time of day for the reminder, in minutes after midnight.
  final int? reminderMinuteOfDay;
  final int weeklyTarget;
  final bool soundOn;
  final bool reduceMotion;
  final bool analyticsConsent;
  final bool crashReportConsent;

  /// When these settings were last changed (UTC, whole milliseconds).
  final DateTime updatedAt;

  /// A changed copy. Every change carries its own time, for last-write-wins.
  Settings copyWith({
    String? interfaceLanguage,
    int? dailyNewLimit,
    bool? reminderOn,
    int? reminderMinuteOfDay,
    bool clearReminderTime = false,
    int? weeklyTarget,
    bool? soundOn,
    bool? reduceMotion,
    bool? analyticsConsent,
    bool? crashReportConsent,
    required DateTime updatedAt,
  }) => Settings(
    interfaceLanguage: interfaceLanguage ?? this.interfaceLanguage,
    dailyNewLimit: dailyNewLimit ?? this.dailyNewLimit,
    reminderOn: reminderOn ?? this.reminderOn,
    reminderMinuteOfDay: clearReminderTime ? null : reminderMinuteOfDay ?? this.reminderMinuteOfDay,
    weeklyTarget: weeklyTarget ?? this.weeklyTarget,
    soundOn: soundOn ?? this.soundOn,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    analyticsConsent: analyticsConsent ?? this.analyticsConsent,
    crashReportConsent: crashReportConsent ?? this.crashReportConsent,
    updatedAt: updatedAt,
  );

  /// Last write wins; on the same time, the lower canonical form, so every
  /// device keeps the same one.
  static Settings? merge(Settings? a, Settings? b) {
    if (a == null) return b;
    if (b == null) return a;
    final byTime = a.updatedAt.compareTo(b.updatedAt);
    if (byTime != 0) return byTime > 0 ? a : b;
    return a.canonical.compareTo(b.canonical) <= 0 ? a : b;
  }

  /// Every field in a fixed order.
  String get canonical => [
    updatedAt.millisecondsSinceEpoch, dailyNewLimit, reminderOn, reminderMinuteOfDay, weeklyTarget, soundOn, //
    reduceMotion, analyticsConsent, crashReportConsent, interfaceLanguage,
  ].join('\u0000');

  @override
  bool operator ==(Object other) => other is Settings && other.canonical == canonical;

  @override
  int get hashCode => canonical.hashCode;
}
