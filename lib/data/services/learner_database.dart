import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'learner_database.g.dart';

// One table per synced entity of docs/SPEC.md section 7. Times are stored as
// UTC milliseconds since the epoch; enums by name. Every row has a
// pendingSync flag (spec 6: "N answers haven't synced yet"). Cards and
// practice days are derived and never stored.

@DataClassName('ReviewLogRow')
class ReviewLogs extends Table {
  TextColumn get id => text()();
  TextColumn get courseId => text()();
  TextColumn get itemId => text()();
  IntColumn get atMs => integer()();
  IntColumn get utcOffsetMinutes => integer()();
  TextColumn get format => text()();
  BoolColumn get firstTryCorrect => boolean()();
  BoolColumn get retried => boolean()();
  BoolColumn get hintUsed => boolean()();
  BoolColumn get revealed => boolean()();
  BoolColumn get skipped => boolean()();
  TextColumn get grade => text().nullable()();
  IntColumn get responseTimeMs => integer()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EnrolmentRow')
class Enrolments extends Table {
  TextColumn get id => text()();
  TextColumn get courseId => text()();
  IntColumn get startedAtMs => integer()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CanDoResultRow')
class CanDoResults extends Table {
  TextColumn get id => text()();
  TextColumn get courseId => text()();
  TextColumn get unitId => text()();
  TextColumn get selfRating => text()();
  IntColumn get taskCorrect => integer()();
  IntColumn get taskTotal => integer()();
  IntColumn get atMs => integer()();
  IntColumn get utcOffsetMinutes => integer()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DrillResultRow')
class DrillResults extends Table {
  TextColumn get id => text()();
  TextColumn get courseId => text()();
  TextColumn get contrast => text()();
  TextColumn get itemPlayed => text()();
  TextColumn get itemChosen => text()();
  IntColumn get atMs => integer()();
  IntColumn get utcOffsetMinutes => integer()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TargetChangeRow')
class TargetChanges extends Table {
  TextColumn get id => text()();
  IntColumn get weeklyTarget => integer()();
  IntColumn get atMs => integer()();
  IntColumn get utcOffsetMinutes => integer()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// The learner's settings: a single row (slot 1), last write wins.
@DataClassName('SettingsRow')
class LearnerSettings extends Table {
  // drift's documented form for a column check refers to the column itself.
  // ignore: recursive_getters
  IntColumn get slot => integer().check(slot.equals(1))();
  TextColumn get interfaceLanguage => text()();
  IntColumn get dailyNewLimit => integer()();
  BoolColumn get reminderOn => boolean()();
  IntColumn get reminderMinuteOfDay => integer().nullable()();
  IntColumn get weeklyTarget => integer()();
  BoolColumn get soundOn => boolean()();
  BoolColumn get reduceMotion => boolean()();
  BoolColumn get analyticsConsent => boolean()();
  BoolColumn get crashReportConsent => boolean()();
  IntColumn get updatedAtMs => integer()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {slot};
}

/// The learner's data on this device (spec 9: SQLite through drift on every
/// platform; on the web, sqlite3.wasm and the drift worker from the app's
/// own origin).
@DriftDatabase(tables: [ReviewLogs, Enrolments, CanDoResults, DrillResults, TargetChanges, LearnerSettings])
class LearnerDatabase extends _$LearnerDatabase {
  LearnerDatabase(super.executor);

  /// The database file of this app on this device.
  factory LearnerDatabase.open() => LearnerDatabase(
    driftDatabase(
      name: 'learner',
      // Relative to <base href> in web/index.html, so the files load from the
      // app's own folder under any path; keep that base tag.
      web: DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js')),
    ),
  );

  /// Version 1 of the data model (spec 7). A change bumps it and ships a
  /// migration with a test that upgrades a v(n-1) database.
  @override
  int get schemaVersion => 1;

  /// There is no migration yet, so a database of any other version is
  /// refused and left as it is: never rebuilt, never wiped.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async => throw UnsupportedError('Saved data is version $from; this app reads version $to.'),
  );
}

/// The learner's saved data cannot be opened or read. It is never replaced by
/// an empty one: that would look like lost progress.
class UnreadableProgress implements Exception {
  const UnreadableProgress(this.cause);
  final Object cause;
  @override
  String toString() => 'UnreadableProgress: $cause';
}
