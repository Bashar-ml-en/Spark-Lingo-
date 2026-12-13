// Spec 7: Settings sync by last-write-wins on their timestamp; enrolments by
// union. Defaults from 5.4, 5.8, 13.2 and 13.14.
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/model/model.dart';

final t = DateTime.utc(2026, 12, 13, 9);

void main() {
  group('Settings', () {
    test('defaults: 10 new a day, target 4, reminder on with no time yet, sound on, both consents off', () {
      final s = Settings.defaults(t, interfaceLanguage: 'en');
      expect(s.dailyNewLimit, 10);
      expect(s.weeklyTarget, 4);
      expect(s.reminderOn, isTrue);
      expect(s.reminderMinuteOfDay, isNull);
      expect(s.soundOn, isTrue);
      expect(s.reduceMotion, isFalse);
      expect(s.analyticsConsent, isFalse);
      expect(s.crashReportConsent, isFalse);
      expect(s.updatedAt, t);
      expect(s.interfaceLanguage, 'en');
      expect(Settings.defaults(t, interfaceLanguage: 'tr').interfaceLanguage, 'tr');
    });

    test('the interface language is one of the 11 in the spec, and synced like any setting', () {
      expect(interfaceLanguages, ['en', 'es', 'pt', 'fr', 'it', 'de', 'id', 'nl', 'tr', 'sv', 'ru']);
      final s = Settings.defaults(t, interfaceLanguage: 'en');
      expect(() => Settings.defaults(t, interfaceLanguage: 'ja'), throwsArgumentError);
      expect(() => Settings.defaults(t, interfaceLanguage: 'EN'), throwsArgumentError);
      expect(() => s.copyWith(interfaceLanguage: '', updatedAt: t), throwsArgumentError);
      final later = s.copyWith(interfaceLanguage: 'sv', updatedAt: t.add(const Duration(minutes: 1)));
      expect(later.interfaceLanguage, 'sv');
      expect(Settings.merge(s, later), later);
      expect(
        s.copyWith(interfaceLanguage: 'de', updatedAt: t) == s,
        isFalse,
        reason: 'part of the canonical form',
      );
    });

    test('values are checked: limit 5–20, target 3–7, reminder time within the day, UTC whole ms', () {
      final s = Settings.defaults(t, interfaceLanguage: 'en');
      expect(() => s.copyWith(dailyNewLimit: 4, updatedAt: t), throwsArgumentError);
      expect(() => s.copyWith(dailyNewLimit: 21, updatedAt: t), throwsArgumentError);
      expect(() => s.copyWith(weeklyTarget: 2, updatedAt: t), throwsArgumentError);
      expect(() => s.copyWith(weeklyTarget: 8, updatedAt: t), throwsArgumentError);
      expect(() => s.copyWith(reminderMinuteOfDay: 1440, updatedAt: t), throwsArgumentError);
      expect(() => s.copyWith(reminderMinuteOfDay: -1, updatedAt: t), throwsArgumentError);
      expect(() => Settings.defaults(DateTime(2026), interfaceLanguage: 'en'), throwsArgumentError);
      expect(
        () => Settings.defaults(DateTime.utc(2026, 1, 1, 0, 0, 0, 0, 5), interfaceLanguage: 'en'),
        throwsArgumentError,
      );
      expect(s.copyWith(reminderMinuteOfDay: 1439, updatedAt: t).reminderMinuteOfDay, 1439);
    });

    test('a change needs a new timestamp', () {
      final s = Settings.defaults(t, interfaceLanguage: 'en');
      final later = t.add(const Duration(minutes: 1));
      final changed = s.copyWith(dailyNewLimit: 15, updatedAt: later);
      expect((changed.dailyNewLimit, changed.updatedAt, changed.weeklyTarget), (15, later, 4));
    });

    test('merge keeps the latest write; a tie resolves the same way in either order', () {
      final a = Settings.defaults(
        t,
        interfaceLanguage: 'en',
      ).copyWith(dailyNewLimit: 12, updatedAt: t.add(const Duration(minutes: 1)));
      final b = Settings.defaults(
        t,
        interfaceLanguage: 'en',
      ).copyWith(weeklyTarget: 6, updatedAt: t.add(const Duration(minutes: 2)));
      expect(Settings.merge(a, b), b);
      expect(Settings.merge(b, a), b);
      final tieA = a.copyWith(updatedAt: b.updatedAt);
      expect(Settings.merge(tieA, b), Settings.merge(b, tieA));
      expect(Settings.merge(null, a), a);
      expect(Settings.merge(a, null), a);
      expect(Settings.merge(null, null), isNull);
    });
  });

  group('Enrolment', () {
    test('a course id is checked like the review log\'s; start time is UTC whole ms', () {
      final e = Enrolment(id: 'e1', courseId: 'es-en', startedAt: t);
      expect(e.courseId, 'es-en');
      expect(() => Enrolment(id: '', courseId: 'es-en', startedAt: t), throwsArgumentError);
      expect(() => Enrolment(id: 'e', courseId: 'es/en', startedAt: t), throwsArgumentError);
      expect(() => Enrolment(id: 'e', courseId: 'es-en', startedAt: DateTime(2026)), throwsArgumentError);
    });
  });

  test('the reminder time can be cleared again', () {
    final at = DateTime.utc(2026, 12, 1);
    final s = Settings.defaults(at, interfaceLanguage: 'en').copyWith(reminderMinuteOfDay: 1170, updatedAt: at);
    expect(s.copyWith(clearReminderTime: true, updatedAt: at).reminderMinuteOfDay, isNull);
    expect(s.copyWith(soundOn: false, updatedAt: at).reminderMinuteOfDay, 1170);
  });

  test('text fields keep within the server limits, counted in characters', () {
    final at = DateTime.utc(2026, 12, 1);
    expect(Enrolment(id: '😀' * 100, courseId: 'es-en', startedAt: at).id.runes.length, 100);
    expect(() => Enrolment(id: 'x' * 101, courseId: 'es-en', startedAt: at), throwsArgumentError);
    expect(() => Enrolment(id: 'e', courseId: 'c' * 41, startedAt: at), throwsArgumentError);
    expect(() => Enrolment(id: '', courseId: 'es-en', startedAt: at), throwsArgumentError);
  });
}
