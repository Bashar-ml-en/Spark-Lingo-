import 'package:drift/drift.dart';

import '../../engine/backup/backup.dart' show LearnerData, exportBackup;
import '../../engine/backup/backup.dart' as backup show importBackup;
import '../../engine/fsrs/rating.dart';
import '../../engine/measures/records.dart';
import '../../engine/model/model.dart';
import '../../engine/review/review_log.dart';
import '../../engine/rhythm/rhythm.dart';
import '../services/learner_database.dart';

/// The only code that reads or writes the learner's saved data (spec 6, 7).
/// Rows become engine records through the engine's own constructors, so a
/// damaged row fails loudly instead of feeding a wrong number to a screen.
class LearnerRepository {
  LearnerRepository(this._db) {
    // Saves made elsewhere too, such as in another browser tab.
    _db.tableUpdates().listen((_) => _changed());
  }

  final LearnerDatabase _db;

  // Writes. Records merge by union (spec 6): a repeated id keeps the copy
  // whose canonical form sorts lowest, the same rule as LearnerData.merge, so
  // every device ends with the same record whatever order copies arrive in.

  Future<void> addReviewLog(ReviewLog l) => _addRecord(
    l,
    (r) => r.canonical,
    () => (_db.select(_db.reviewLogs)..where((t) => t.id.equals(l.id))).map(_reviewLog).getSingleOrNull(),
    () => _db.into(_db.reviewLogs).insert(_reviewLogRow(l), mode: InsertMode.insertOrReplace),
  );

  /// Saves an answer from a lesson. A first miss is saved at once, so closing
  /// the app cannot lose it; the retry then completes the same record (5.2).
  /// A record the server already has is final and stays as it is, so sync must
  /// not send a miss whose lesson is still open.
  Future<void> saveAnswer(ReviewLog l) {
    _changed();
    return _db.transaction(() async {
      final kept = await (_db.select(_db.reviewLogs)..where((t) => t.id.equals(l.id))).getSingleOrNull();
      if (kept != null && !kept.pendingSync) return;
      await _db.into(_db.reviewLogs).insert(_reviewLogRow(l), mode: InsertMode.insertOrReplace);
    });
  }

  Future<void> addEnrolment(Enrolment e) => _addRecord(
    e,
    (r) => r.canonical,
    () => (_db.select(_db.enrolments)..where((t) => t.id.equals(e.id))).map(_enrolment).getSingleOrNull(),
    () => _db.into(_db.enrolments).insert(_enrolmentRow(e), mode: InsertMode.insertOrReplace),
  );

  Future<void> addCanDoResult(CanDoResult c) => _addRecord(
    c,
    (r) => r.canonical,
    () => (_db.select(_db.canDoResults)..where((t) => t.id.equals(c.id))).map(_canDo).getSingleOrNull(),
    () => _db.into(_db.canDoResults).insert(_canDoRow(c), mode: InsertMode.insertOrReplace),
  );

  Future<void> addDrillResult(DrillResult d) => _addRecord(
    d,
    (r) => r.canonical,
    () => (_db.select(_db.drillResults)..where((t) => t.id.equals(d.id))).map(_drill).getSingleOrNull(),
    () => _db.into(_db.drillResults).insert(_drillRow(d), mode: InsertMode.insertOrReplace),
  );

  Future<void> addTargetChange(TargetChange t) => _addRecord(
    t,
    (r) => r.canonical,
    () => (_db.select(_db.targetChanges)..where((x) => x.id.equals(t.id))).map(_target).getSingleOrNull(),
    () => _db.into(_db.targetChanges).insert(_targetRow(t), mode: InsertMode.insertOrReplace),
  );

  /// Keeps the saved copy unless [record] sorts lower; a replaced row is
  /// pending again, because the server must learn the winning copy.
  Future<void> _addRecord<T>(
    T record,
    String Function(T) canonical,
    Future<T?> Function() saved,
    Future<void> Function() write,
  ) {
    _changed();
    return _db.transaction(() async {
    final kept = await saved();
    if (kept != null && canonical(kept).compareTo(canonical(record)) <= 0) return;
    await write();
    });
  }

  /// Saves [settings] unless the saved ones are newer or the same (last write
  /// wins). Saving the same settings again leaves their sync state alone.
  Future<void> saveSettings(Settings settings) {
    _changed();
    return _db.transaction(() async {
      final current = await _loadSettings();
      if (current == settings || Settings.merge(current, settings) != settings) return;
      await _db.into(_db.learnerSettings).insertOnConflictUpdate(_settingsRow(settings));
    });
  }

  /// Saves a new weekly target with its history, both or neither: Today reads
  /// the history, the settings carry the choice to other devices (spec 7).
  Future<void> saveWeeklyTarget(Settings? settings, List<TargetChange> changes) {
    _changed();
    return _db.transaction(() async {
      for (final c in changes) {
        await addTargetChange(c);
      }
      if (settings != null) await saveSettings(settings);
    });
  }

  // Reads.

  Future<LearnerData>? _snapshot;

  /// [loadAll], done once and shared until something is saved. A failed load
  /// is not kept, so "Try again" loads again.
  Future<LearnerData> snapshot() {
    final kept = _snapshot;
    if (kept != null) return kept;
    final load = _snapshot = loadAll();
    load.then<void>((_) {}, onError: (Object _) {
      if (identical(_snapshot, load)) _snapshot = null;
    });
    return load;
  }

  /// Called as a save starts: a load asked for after this runs behind it.
  void _changed() => _snapshot = null;

  /// Everything saved, as one merged, validated snapshot.
  Future<LearnerData> loadAll() => _db.transaction(() async {
    return LearnerData(
      settings: await _loadSettings(),
      enrolments: (await _db.select(_db.enrolments).get()).map(_enrolment),
      reviewLogs: (await _db.select(_db.reviewLogs).get()).map(_reviewLog),
      canDoResults: (await _db.select(_db.canDoResults).get()).map(_canDo),
      drillResults: (await _db.select(_db.drillResults).get()).map(_drill),
      targetChanges: (await _db.select(_db.targetChanges).get()).map(_target),
    );
  });

  /// Answers not yet on the server: the "N answers" of spec 6's sign-out.
  Future<int> unsyncedAnswerCount() async {
    final count = _db.reviewLogs.id.count();
    final query = _db.selectOnly(_db.reviewLogs)
      ..addColumns([count])
      ..where(_db.reviewLogs.pendingSync.equals(true));
    return (await query.getSingle()).read(count) ?? 0;
  }

  /// Whether any record of any kind still waits for the server.
  Future<bool> hasUnsynced() async {
    Future<bool> any(TableInfo<Table, dynamic> table, GeneratedColumn<bool> pending) async =>
        (await (_db.selectOnly(table)
                  ..addColumns([pending])
                  ..where(pending.equals(true))
                  ..limit(1))
                .get())
            .isNotEmpty;
    return await any(_db.reviewLogs, _db.reviewLogs.pendingSync) ||
        await any(_db.enrolments, _db.enrolments.pendingSync) ||
        await any(_db.canDoResults, _db.canDoResults.pendingSync) ||
        await any(_db.drillResults, _db.drillResults.pendingSync) ||
        await any(_db.targetChanges, _db.targetChanges.pendingSync) ||
        await any(_db.learnerSettings, _db.learnerSettings.pendingSync);
  }

  /// Marks records the server has confirmed.
  Future<void> markSynced({
    Iterable<String> reviewLogIds = const [],
    Iterable<String> enrolmentIds = const [],
    Iterable<String> canDoResultIds = const [],
    Iterable<String> drillResultIds = const [],
    Iterable<String> targetChangeIds = const [],
    DateTime? settingsUpdatedAt,
  }) => _db.transaction(() async {
    await (_db.update(
      _db.reviewLogs,
    )..where((t) => t.id.isIn(reviewLogIds))).write(const ReviewLogsCompanion(pendingSync: Value(false)));
    await (_db.update(
      _db.enrolments,
    )..where((t) => t.id.isIn(enrolmentIds))).write(const EnrolmentsCompanion(pendingSync: Value(false)));
    await (_db.update(
      _db.canDoResults,
    )..where((t) => t.id.isIn(canDoResultIds))).write(const CanDoResultsCompanion(pendingSync: Value(false)));
    await (_db.update(
      _db.drillResults,
    )..where((t) => t.id.isIn(drillResultIds))).write(const DrillResultsCompanion(pendingSync: Value(false)));
    await (_db.update(
      _db.targetChanges,
    )..where((t) => t.id.isIn(targetChangeIds))).write(const TargetChangesCompanion(pendingSync: Value(false)));
    if (settingsUpdatedAt != null) {
      // Only the version the server confirmed; a newer local change stays pending.
      await (_db.update(_db.learnerSettings)
            ..where((t) => t.updatedAtMs.equals(settingsUpdatedAt.millisecondsSinceEpoch)))
          .write(const LearnerSettingsCompanion(pendingSync: Value(false)));
    }
  });

  // Backup (spec 6, 7).

  /// The one place a damaged row does not fail: it is left out and counted,
  /// so it cannot block the learner's rescue copy (owner, 2026-12-23).
  Future<({String file, int skipped})> exportBackupFile() => _db.transaction(() async {
    var skipped = 0;
    // Raw rows: drift's own reading fails the whole query on one bad value.
    Future<List<T>> readable<R, T>(TableInfo<Table, R> table, T Function(R) read) async {
      final out = <T>[];
      for (final row in await _db.customSelect('SELECT * FROM ${table.actualTableName}').get()) {
        try {
          out.add(read(await table.map(row.data)));
        } catch (_) {
          skipped++;
        }
      }
      return out;
    }

    final data = LearnerData(
      settings: (await readable(_db.learnerSettings, _settings)).firstOrNull,
      enrolments: await readable(_db.enrolments, _enrolment),
      reviewLogs: await readable(_db.reviewLogs, _reviewLog),
      canDoResults: await readable(_db.canDoResults, _canDo),
      drillResults: await readable(_db.drillResults, _drill),
      targetChanges: await readable(_db.targetChanges, _target),
    );
    return (file: exportBackup(data), skipped: skipped);
  });

  /// Reads the whole file first, so a bad file changes nothing; then merges
  /// it in one transaction (union, settings by last write wins). Consent is
  /// asked on each device, so a file never changes it (owner, 2026-12-23).
  Future<void> importBackup(String file) async {
    final data = backup.importBackup(file);
    _changed();
    await _db.transaction(() async {
      for (final e in data.enrolments) {
        await addEnrolment(e);
      }
      for (final l in data.reviewLogs) {
        await addReviewLog(l);
      }
      for (final r in data.canDoResults) {
        await addCanDoResult(r);
      }
      for (final r in data.drillResults) {
        await addDrillResult(r);
      }
      for (final t in data.targetChanges) {
        await addTargetChange(t);
      }
      if (data.settings case final theirs?) {
        final here = await _loadSettings();
        await saveSettings(
          theirs.copyWith(
            analyticsConsent: here?.analyticsConsent ?? false,
            crashReportConsent: here?.crashReportConsent ?? false,
            updatedAt: theirs.updatedAt,
          ),
        );
      }
    });
  }

  /// Removes everything on this device: sign-out and account deletion (spec 6).
  Future<void> clearAll() {
    _changed();
    return _db.transaction(() async {
      for (final table in _db.allTables) {
        await _db.delete(table).go();
      }
    });
  }

  // Rows to records and back.

  Future<Settings?> _loadSettings() async {
    final row = await _db.select(_db.learnerSettings).getSingleOrNull();
    return row == null ? null : _settings(row);
  }

  static DateTime _utc(int ms) => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static T _byName<T extends Enum>(List<T> values, String name) =>
      values.firstWhere((v) => v.name == name, orElse: () => throw StateError('Saved value "$name" is not valid.'));

  static ReviewLog _reviewLog(ReviewLogRow r) => ReviewLog(
    id: r.id,
    courseId: r.courseId,
    itemId: r.itemId,
    at: _utc(r.atMs),
    utcOffsetMinutes: r.utcOffsetMinutes,
    format: _byName(AnswerFormat.values, r.format),
    firstTryCorrect: r.firstTryCorrect,
    retried: r.retried,
    hintUsed: r.hintUsed,
    revealed: r.revealed,
    skipped: r.skipped,
    grade: r.grade == null ? null : _byName(Rating.values, r.grade!),
    responseTimeMs: r.responseTimeMs,
  );

  static ReviewLogsCompanion _reviewLogRow(ReviewLog l) => ReviewLogsCompanion.insert(
    id: l.id,
    courseId: l.courseId,
    itemId: l.itemId,
    atMs: l.at.millisecondsSinceEpoch,
    utcOffsetMinutes: l.utcOffsetMinutes,
    format: l.format.name,
    firstTryCorrect: l.firstTryCorrect,
    retried: l.retried,
    hintUsed: l.hintUsed,
    revealed: l.revealed,
    skipped: l.skipped,
    grade: Value(l.grade?.name),
    responseTimeMs: l.responseTimeMs,
  );

  static Enrolment _enrolment(EnrolmentRow r) =>
      Enrolment(id: r.id, courseId: r.courseId, startedAt: _utc(r.startedAtMs));

  static EnrolmentsCompanion _enrolmentRow(Enrolment e) =>
      EnrolmentsCompanion.insert(id: e.id, courseId: e.courseId, startedAtMs: e.startedAt.millisecondsSinceEpoch);

  static CanDoResult _canDo(CanDoResultRow r) => CanDoResult(
    id: r.id,
    courseId: r.courseId,
    unitId: r.unitId,
    selfRating: _byName(SelfRating.values, r.selfRating),
    taskCorrect: r.taskCorrect,
    taskTotal: r.taskTotal,
    at: _utc(r.atMs),
    utcOffsetMinutes: r.utcOffsetMinutes,
  );

  static CanDoResultsCompanion _canDoRow(CanDoResult r) => CanDoResultsCompanion.insert(
    id: r.id,
    courseId: r.courseId,
    unitId: r.unitId,
    selfRating: r.selfRating.name,
    taskCorrect: r.taskCorrect,
    taskTotal: r.taskTotal,
    atMs: r.at.millisecondsSinceEpoch,
    utcOffsetMinutes: r.utcOffsetMinutes,
  );

  static DrillResult _drill(DrillResultRow r) => DrillResult(
    id: r.id,
    courseId: r.courseId,
    contrast: r.contrast,
    itemPlayed: r.itemPlayed,
    itemChosen: r.itemChosen,
    at: _utc(r.atMs),
    utcOffsetMinutes: r.utcOffsetMinutes,
  );

  static DrillResultsCompanion _drillRow(DrillResult r) => DrillResultsCompanion.insert(
    id: r.id,
    courseId: r.courseId,
    contrast: r.contrast,
    itemPlayed: r.itemPlayed,
    itemChosen: r.itemChosen,
    atMs: r.at.millisecondsSinceEpoch,
    utcOffsetMinutes: r.utcOffsetMinutes,
  );

  static TargetChange _target(TargetChangeRow r) =>
      TargetChange(id: r.id, weeklyTarget: r.weeklyTarget, at: _utc(r.atMs), utcOffsetMinutes: r.utcOffsetMinutes);

  static TargetChangesCompanion _targetRow(TargetChange t) => TargetChangesCompanion.insert(
    id: t.id,
    weeklyTarget: t.weeklyTarget,
    atMs: t.at.millisecondsSinceEpoch,
    utcOffsetMinutes: t.utcOffsetMinutes,
  );

  static Settings _settings(SettingsRow r) => Settings(
    interfaceLanguage: r.interfaceLanguage,
    dailyNewLimit: r.dailyNewLimit,
    reminderOn: r.reminderOn,
    reminderMinuteOfDay: r.reminderMinuteOfDay,
    weeklyTarget: r.weeklyTarget,
    soundOn: r.soundOn,
    reduceMotion: r.reduceMotion,
    analyticsConsent: r.analyticsConsent,
    crashReportConsent: r.crashReportConsent,
    updatedAt: _utc(r.updatedAtMs),
  );

  static LearnerSettingsCompanion _settingsRow(Settings s) => LearnerSettingsCompanion.insert(
    slot: const Value(1),
    interfaceLanguage: s.interfaceLanguage,
    dailyNewLimit: s.dailyNewLimit,
    reminderOn: s.reminderOn,
    reminderMinuteOfDay: Value(s.reminderMinuteOfDay),
    weeklyTarget: s.weeklyTarget,
    soundOn: s.soundOn,
    reduceMotion: s.reduceMotion,
    analyticsConsent: s.analyticsConsent,
    crashReportConsent: s.crashReportConsent,
    updatedAtMs: s.updatedAt.millisecondsSinceEpoch,
    pendingSync: const Value(true),
  );
}
