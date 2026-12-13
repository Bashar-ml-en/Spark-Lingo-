// Spec 6 and 7: the backup file holds every synced entity with a schema
// version; derived data (cards, practice days) is rebuilt on import. Import
// merges by union (settings: last write wins), rejects anything malformed or
// from the old app, and never applies half a file.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/backup/backup.dart';
import 'package:spark_lingo/engine/measures/measures.dart';
import 'package:spark_lingo/engine/model/model.dart';
import 'package:spark_lingo/engine/review/review.dart';
import 'package:spark_lingo/engine/rhythm/rhythm.dart';

final t0 = DateTime.utc(2026, 12, 1, 9);

ReviewLog log(String id, String item, Duration after, {bool ok = true, AnswerFormat format = AnswerFormat.tiles}) =>
    ReviewLog.answered(
      id: id,
      courseId: 'es-en',
      itemId: item,
      at: t0.add(after),
      utcOffsetMinutes: 60,
      format: format,
      firstTryCorrect: ok,
      retried: false,
      hintUsed: false,
      revealed: !ok,
      responseTimeMs: 2100,
    );

LearnerData phone() => LearnerData(
  settings: Settings.defaults(
    t0,
    interfaceLanguage: 'en',
  ).copyWith(dailyNewLimit: 15, reminderMinuteOfDay: 1170, updatedAt: t0),
  enrolments: [Enrolment(id: 'en1', courseId: 'es-en', startedAt: t0)],
  reviewLogs: [
    log('p1', 's1', Duration.zero, format: AnswerFormat.multipleChoice),
    log('p2', 's1', const Duration(minutes: 1)),
    log('p3', 's1', const Duration(days: 2), ok: false),
  ],
  canDoResults: [
    CanDoResult(
      id: 'c1',
      courseId: 'es-en',
      unitId: 'u1',
      selfRating: SelfRating.notYet,
      taskCorrect: 3,
      taskTotal: 5,
      at: t0.add(const Duration(days: 3)),
      utcOffsetMinutes: 60,
    ),
  ],
  drillResults: [
    DrillResult(
      id: 'd1',
      courseId: 'es-en',
      contrast: 'r/rr',
      itemPlayed: 'perro',
      itemChosen: 'pero',
      at: t0.add(const Duration(days: 1)),
      utcOffsetMinutes: 60,
    ),
  ],
  targetChanges: [TargetChange(id: 'tc1', weeklyTarget: 5, at: t0, utcOffsetMinutes: 60)],
);

LearnerData tablet() => LearnerData(
  settings: Settings.defaults(
    t0,
    interfaceLanguage: 'en',
  ).copyWith(weeklyTarget: 6, updatedAt: t0.add(const Duration(days: 4))),
  enrolments: [Enrolment(id: 'en1', courseId: 'es-en', startedAt: t0)],
  reviewLogs: [
    log('p2', 's1', const Duration(minutes: 1)), // already on the phone
    log('t1', 's1', const Duration(days: 5)),
    log('t2', 's2', const Duration(days: 5, minutes: 1), format: AnswerFormat.multipleChoice),
  ],
  canDoResults: const [],
  drillResults: const [],
  targetChanges: const [],
);

Map<String, dynamic> decode(String s) => jsonDecode(s) as Map<String, dynamic>;

void main() {
  group('export', () {
    test('has the schema version and every synced entity, and nothing derived', () {
      final json = decode(exportBackup(phone()));
      expect(json.keys.toSet(), {
        'schemaVersion',
        'settings',
        'enrolments',
        'reviewLogs',
        'canDoResults',
        'drillResults',
        'targetChanges',
      });
      expect(json['schemaVersion'], 1);
      expect((json['reviewLogs'] as List).first, {
        'id': 'p1',
        'courseId': 'es-en',
        'itemId': 's1',
        'at': '2026-12-01T09:00:00.000Z',
        'utcOffsetMinutes': 60,
        'format': 'multipleChoice',
        'firstTryCorrect': true,
        'retried': false,
        'hintUsed': false,
        'revealed': false,
        'skipped': false,
        'grade': null,
        'responseTimeMs': 2100,
      });
      expect((json['reviewLogs'] as List)[2]['grade'], 'again');
    });

    test('the same data in any order gives the same file', () {
      final a = phone();
      final shuffled = LearnerData(
        settings: a.settings,
        enrolments: a.enrolments,
        reviewLogs: a.reviewLogs.reversed.toList(),
        canDoResults: a.canDoResults,
        drillResults: a.drillResults,
        targetChanges: a.targetChanges,
      );
      expect(exportBackup(shuffled), exportBackup(a));
    });
  });

  group('import', () {
    test('round-trips: export, import, export gives the same file', () {
      final file = exportBackup(phone());
      expect(exportBackup(importBackup(file)), file);
    });

    test('an empty learner exports and imports', () {
      final file = exportBackup(LearnerData.empty);
      expect(importBackup(file).reviewLogs, isEmpty);
      expect(importBackup(file).settings, isNull);
    });

    void rejects(Object json, String reason) {
      expect(() => importBackup(json is String ? json : jsonEncode(json)), throwsFormatException, reason: reason);
    }

    test('rejects other schema versions, missing parts, unknown parts and non-JSON', () {
      final ok = decode(exportBackup(phone()));
      rejects({...ok, 'schemaVersion': 2}, 'future version');
      rejects({...ok, 'schemaVersion': '1'}, 'version as text');
      rejects(Map.of(ok)..remove('reviewLogs'), 'missing entity');
      rejects({...ok, 'cards': []}, 'derived data is not a backup part');
      rejects('not json', 'not JSON');
      rejects([], 'not an object');
    });

    test('rejects the old app\'s save', () {
      rejects({'v': 2, 'lang': 'es', 'onboarded': true, 'courses': {}}, 'old app save');
    });

    test('rejects a malformed record and names it', () {
      final ok = decode(exportBackup(phone()));
      final logs = (ok['reviewLogs'] as List).map((e) => Map<String, dynamic>.of(e as Map<String, dynamic>)).toList();
      Map<String, dynamic> withLog(Map<String, dynamic> Function(Map<String, dynamic>) f) => {
        ...ok,
        'reviewLogs': [logs[0], f(Map.of(logs[1]))],
      };
      expect(
        () => importBackup(jsonEncode(withLog((l) => l..['grade'] = 'easy'))),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('reviewLogs[1]'))),
      );
      rejects(withLog((l) => l..remove('itemId')), 'missing field');
      rejects(withLog((l) => l..['extra'] = 1), 'unknown field');
      rejects(withLog((l) => l..['at'] = '2026-12-01T09:00:00'), 'time without Z');
      rejects(withLog((l) => l..['at'] = '2026-12-01T09:00:00.000001Z'), 'microseconds');
      rejects(withLog((l) => l..['format'] = 'shouting'), 'unknown format');
      rejects(withLog((l) => l..['responseTimeMs'] = 2.5), 'fractional number');
      rejects(withLog((l) => l..['firstTryCorrect'] = 'yes'), 'wrong type');
      rejects({
        ...ok,
        'targetChanges': [
          {'id': 'x', 'weeklyTarget': 9, 'at': '2026-12-01T09:00:00.000Z', 'utcOffsetMinutes': 0},
        ],
      }, 'target out of range');
      rejects({
        ...ok,
        'settings': {...(ok['settings'] as Map<String, dynamic>), 'dailyNewLimit': 50},
      }, 'setting out of range');
      rejects({
        ...ok,
        'settings': {...(ok['settings'] as Map<String, dynamic>), 'interfaceLanguage': 'ja'},
      }, 'interface language not offered');
    });
  });

  group('merge', () {
    test('union by id for records; latest settings win; a repeated answer counts once', () {
      final merged = phone().merge(tablet());
      expect(merged.reviewLogs.map((l) => l.id), ['p1', 'p2', 'p3', 't1', 't2']);
      expect(merged.enrolments, hasLength(1));
      expect(merged.settings!.weeklyTarget, 6);
      expect(merged.settings!.dailyNewLimit, 10, reason: 'settings merge whole, by the latest write');
      expect(merged.canDoResults, hasLength(1));
    });

    test('order-free, and merging the same backup twice changes nothing', () {
      final ab = phone().merge(tablet());
      expect(exportBackup(tablet().merge(phone())), exportBackup(ab));
      expect(exportBackup(ab.merge(phone())), exportBackup(ab));
      expect(exportBackup(ab.merge(importBackup(exportBackup(tablet())))), exportBackup(ab));
    });

    test('two devices that swap backups rebuild identical cards', () {
      final onPhone = phone().merge(importBackup(exportBackup(tablet())));
      final onTablet = tablet().merge(importBackup(exportBackup(phone())));
      expect(replay(onPhone.reviewLogs).cards, replay(onTablet.reviewLogs).cards);
      expect(replay(onPhone.reviewLogs).cards, isNotEmpty);
    });
  });

  test('impossible dates are refused, not rolled over', () {
    final file = exportBackup(
      LearnerData(
        settings: null,
        enrolments: [Enrolment(id: 'e1', courseId: 'es-en', startedAt: DateTime.utc(2026, 2, 28))],
        reviewLogs: const [],
        canDoResults: const [],
        drillResults: const [],
        targetChanges: const [],
      ),
    );
    for (final bad in ['2026-02-30T00:00:00.000Z', '2026-13-01T00:00:00.000Z', '2026-02-28T24:61:61.000Z']) {
      expect(
        () => importBackup(file.replaceFirst('2026-02-28T00:00:00.000Z', bad)),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('enrolments[0]'))),
        reason: bad,
      );
    }
  });

  test('ids longer than the server allows are refused on import', () {
    final file = exportBackup(
      LearnerData(
        settings: null,
        enrolments: [Enrolment(id: 'e1', courseId: 'es-en', startedAt: DateTime.utc(2026, 2, 28))],
        reviewLogs: const [],
        canDoResults: const [],
        drillResults: const [],
        targetChanges: const [],
      ),
    );
    expect(() => importBackup(file.replaceFirst('"e1"', '"${'e' * 101}"')), throwsFormatException);
    expect(() => importBackup(file.replaceFirst('"es-en"', '"${'c' * 41}"')), throwsFormatException);
  });
}
