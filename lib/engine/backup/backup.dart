import 'dart:convert';

import '../fsrs/rating.dart';
import '../measures/records.dart';
import '../model/model.dart';
import '../review/review_log.dart';
import '../rhythm/rhythm.dart';

/// The backup file's schema version (spec 7). A change bumps it and ships a
/// migration with a test.
const int backupSchemaVersion = 1;

/// Every synced entity of one learner (spec 7). Cards and practice days are
/// derived and rebuilt from the review log, so they are not here.
class LearnerData {
  LearnerData({
    required this.settings,
    required Iterable<Enrolment> enrolments,
    required Iterable<ReviewLog> reviewLogs,
    required Iterable<CanDoResult> canDoResults,
    required Iterable<DrillResult> drillResults,
    required Iterable<TargetChange> targetChanges,
  }) : enrolments = _union(enrolments, (e) => e.id, (e) => e.canonical, (e) => e.startedAt),
       reviewLogs = _union(reviewLogs, (l) => l.id, (l) => l.canonical, (l) => l.at),
       canDoResults = _union(canDoResults, (r) => r.id, (r) => r.canonical, (r) => r.at),
       drillResults = _union(drillResults, (r) => r.id, (r) => r.canonical, (r) => r.at),
       targetChanges = _union(targetChanges, (t) => t.id, (t) => t.canonical, (t) => t.at);

  static final LearnerData empty = LearnerData(
    settings: null,
    enrolments: const [],
    reviewLogs: const [],
    canDoResults: const [],
    drillResults: const [],
    targetChanges: const [],
  );

  /// Null until the learner has saved settings once.
  final Settings? settings;

  /// Each list holds one record per id, ordered by time, then id.
  final List<Enrolment> enrolments;
  final List<ReviewLog> reviewLogs;
  final List<CanDoResult> canDoResults;
  final List<DrillResult> drillResults;
  final List<TargetChange> targetChanges;

  /// Union by id for records, last write wins for settings (spec 6). Order-
  /// free and idempotent.
  LearnerData merge(LearnerData other) => LearnerData(
    settings: Settings.merge(settings, other.settings),
    enrolments: [...enrolments, ...other.enrolments],
    reviewLogs: [...reviewLogs, ...other.reviewLogs],
    canDoResults: [...canDoResults, ...other.canDoResults],
    drillResults: [...drillResults, ...other.drillResults],
    targetChanges: [...targetChanges, ...other.targetChanges],
  );

  static List<T> _union<T>(
    Iterable<T> records,
    String Function(T) id,
    String Function(T) canonical,
    DateTime Function(T) at,
  ) => List.unmodifiable(
    unionById(records, id, canonical).values.toList()..sort((a, b) {
      final byTime = at(a).compareTo(at(b));
      return byTime != 0 ? byTime : id(a).compareTo(id(b));
    }),
  );
}

/// The backup file: one JSON object, the same bytes for the same data.
String exportBackup(LearnerData data) => const JsonEncoder.withIndent(' ').convert({
  'schemaVersion': backupSchemaVersion,
  'settings': data.settings == null ? null : settingsToJson(data.settings!),
  'enrolments': [for (final e in data.enrolments) enrolmentToJson(e)],
  'reviewLogs': [for (final l in data.reviewLogs) reviewLogToJson(l)],
  'canDoResults': [for (final r in data.canDoResults) canDoResultToJson(r)],
  'drillResults': [for (final r in data.drillResults) drillResultToJson(r)],
  'targetChanges': [for (final t in data.targetChanges) targetChangeToJson(t)],
});

const _parts = {
  'schemaVersion',
  'settings',
  'enrolments',
  'reviewLogs',
  'canDoResults',
  'drillResults',
  'targetChanges',
};

/// Reads a backup file. Throws [FormatException] naming the first problem;
/// nothing is returned for a file that is not entirely valid.
LearnerData importBackup(String file) {
  final Object? decoded;
  try {
    decoded = jsonDecode(file);
  } on FormatException {
    throw const FormatException('The file is not a Spark Lingo backup (not JSON).');
  }
  if (decoded is! Map<String, dynamic>) throw const FormatException('The file is not a Spark Lingo backup.');
  final Map<String, dynamic> root = decoded;
  if (!root.containsKey('schemaVersion')) {
    throw const FormatException('The file is not a Spark Lingo backup (no schema version).');
  }
  final version = root['schemaVersion'];
  if (version is! int || version != backupSchemaVersion) {
    throw FormatException('Backup schema version $version is not supported (expected $backupSchemaVersion).');
  }
  _exactKeys(root, _parts, 'backup');

  List<T> list<T>(String part, T Function(_Fields) read) {
    final value = root[part];
    if (value is! List) throw FormatException('$part must be a list.');
    return [for (var i = 0; i < value.length; i++) _record('$part[$i]', value[i], read)];
  }

  final settingsJson = root['settings'];
  return LearnerData(
    settings: settingsJson == null ? null : _record('settings', settingsJson, _settingsFromFields),
    enrolments: list('enrolments', _enrolmentFromFields),
    reviewLogs: list('reviewLogs', _reviewLogFromFields),
    canDoResults: list('canDoResults', _canDoResultFromFields),
    drillResults: list('drillResults', _drillResultFromFields),
    targetChanges: list('targetChanges', _targetChangeFromFields),
  );
}

T _record<T>(String where, Object? json, T Function(_Fields) read) {
  if (json is! Map<String, dynamic>) throw FormatException('$where must be an object.');
  try {
    final fields = _Fields(json);
    final record = read(fields);
    fields.checkAllRead();
    return record;
  } on ArgumentError catch (e) {
    throw FormatException('$where: ${e.message ?? e}${e.name == null ? '' : ' (${e.name})'}');
  } on FormatException catch (e) {
    throw FormatException('$where: ${e.message}');
  }
}

void _exactKeys(Map<String, dynamic> json, Set<String> expected, String where) {
  final missing = expected.difference(json.keys.toSet());
  final unknown = json.keys.toSet().difference(expected);
  if (missing.isNotEmpty) throw FormatException('$where is missing ${missing.join(', ')}.');
  if (unknown.isNotEmpty) throw FormatException('$where has unknown ${unknown.join(', ')}.');
}

/// Strict field reader: every field must be present with the right type,
/// and no unknown field may remain.
class _Fields {
  _Fields(this._json);

  final Map<String, dynamic> _json;
  final _read = <String>{};

  Object? _get(String key) {
    if (!_json.containsKey(key)) throw FormatException('missing field "$key"');
    _read.add(key);
    return _json[key];
  }

  T _typed<T>(String key) {
    final v = _get(key);
    if (v is! T) throw FormatException('field "$key" must be a ${T.toString().replaceAll('?', '')}');
    return v;
  }

  String string(String key) => _typed<String>(key);
  bool boolean(String key) => _typed<bool>(key);
  int integer(String key) => _typed<int>(key);
  int? integerOrNull(String key) => _typed<int?>(key);
  String? stringOrNull(String key) => _typed<String?>(key);

  /// A UTC time written as ISO 8601 with a Z and whole milliseconds.
  DateTime time(String key) {
    final s = string(key);
    if (!RegExp(r'^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z$').hasMatch(s)) {
      throw FormatException('field "$key" must be a UTC time like 2026-12-01T09:00:00.000Z');
    }
    final parsed = DateTime.parse(s);
    // DateTime.parse rolls impossible dates over (Feb 30 becomes Mar 2).
    if (_time(parsed) != s) throw FormatException('field "$key" is not a real date and time');
    return parsed;
  }

  T oneOf<T extends Enum>(String key, List<T> values) {
    final s = string(key);
    for (final v in values) {
      if (v.name == s) return v;
    }
    throw FormatException('field "$key" has unknown value "$s"');
  }

  void checkAllRead() {
    final unknown = _json.keys.toSet().difference(_read);
    if (unknown.isNotEmpty) throw FormatException('unknown field "${unknown.first}"');
  }
}

String _time(DateTime t) => t.toUtc().toIso8601String();

Map<String, Object?> settingsToJson(Settings s) => {
  'interfaceLanguage': s.interfaceLanguage,
  'dailyNewLimit': s.dailyNewLimit,
  'reminderOn': s.reminderOn,
  'reminderMinuteOfDay': s.reminderMinuteOfDay,
  'weeklyTarget': s.weeklyTarget,
  'soundOn': s.soundOn,
  'reduceMotion': s.reduceMotion,
  'analyticsConsent': s.analyticsConsent,
  'crashReportConsent': s.crashReportConsent,
  'updatedAt': _time(s.updatedAt),
};

Settings _settingsFromFields(_Fields f) => Settings(
  interfaceLanguage: f.string('interfaceLanguage'),
  dailyNewLimit: f.integer('dailyNewLimit'),
  reminderOn: f.boolean('reminderOn'),
  reminderMinuteOfDay: f.integerOrNull('reminderMinuteOfDay'),
  weeklyTarget: f.integer('weeklyTarget'),
  soundOn: f.boolean('soundOn'),
  reduceMotion: f.boolean('reduceMotion'),
  analyticsConsent: f.boolean('analyticsConsent'),
  crashReportConsent: f.boolean('crashReportConsent'),
  updatedAt: f.time('updatedAt'),
);

Map<String, Object?> enrolmentToJson(Enrolment e) => {
  'id': e.id,
  'courseId': e.courseId,
  'startedAt': _time(e.startedAt),
};

Enrolment _enrolmentFromFields(_Fields f) =>
    Enrolment(id: f.string('id'), courseId: f.string('courseId'), startedAt: f.time('startedAt'));

Map<String, Object?> reviewLogToJson(ReviewLog l) => {
  'id': l.id,
  'courseId': l.courseId,
  'itemId': l.itemId,
  'at': _time(l.at),
  'utcOffsetMinutes': l.utcOffsetMinutes,
  'format': l.format.name,
  'firstTryCorrect': l.firstTryCorrect,
  'retried': l.retried,
  'hintUsed': l.hintUsed,
  'revealed': l.revealed,
  'skipped': l.skipped,
  'grade': l.grade?.name,
  'responseTimeMs': l.responseTimeMs,
};

ReviewLog _reviewLogFromFields(_Fields f) {
  final grade = f.stringOrNull('grade');
  Rating? rating;
  if (grade != null) {
    rating = Rating.values.where((r) => r.name == grade).firstOrNull;
    if (rating == null) throw FormatException('field "grade" has unknown value "$grade"');
  }
  return ReviewLog(
    id: f.string('id'),
    courseId: f.string('courseId'),
    itemId: f.string('itemId'),
    at: f.time('at'),
    utcOffsetMinutes: f.integer('utcOffsetMinutes'),
    format: f.oneOf('format', AnswerFormat.values),
    firstTryCorrect: f.boolean('firstTryCorrect'),
    retried: f.boolean('retried'),
    hintUsed: f.boolean('hintUsed'),
    revealed: f.boolean('revealed'),
    skipped: f.boolean('skipped'),
    grade: rating,
    responseTimeMs: f.integer('responseTimeMs'),
  );
}

Map<String, Object?> canDoResultToJson(CanDoResult r) => {
  'id': r.id,
  'courseId': r.courseId,
  'unitId': r.unitId,
  'selfRating': r.selfRating.name,
  'taskCorrect': r.taskCorrect,
  'taskTotal': r.taskTotal,
  'at': _time(r.at),
  'utcOffsetMinutes': r.utcOffsetMinutes,
};

CanDoResult _canDoResultFromFields(_Fields f) => CanDoResult(
  id: f.string('id'),
  courseId: f.string('courseId'),
  unitId: f.string('unitId'),
  selfRating: f.oneOf('selfRating', SelfRating.values),
  taskCorrect: f.integer('taskCorrect'),
  taskTotal: f.integer('taskTotal'),
  at: f.time('at'),
  utcOffsetMinutes: f.integer('utcOffsetMinutes'),
);

Map<String, Object?> drillResultToJson(DrillResult r) => {
  'id': r.id,
  'courseId': r.courseId,
  'contrast': r.contrast,
  'itemPlayed': r.itemPlayed,
  'itemChosen': r.itemChosen,
  'at': _time(r.at),
  'utcOffsetMinutes': r.utcOffsetMinutes,
};

DrillResult _drillResultFromFields(_Fields f) => DrillResult(
  id: f.string('id'),
  courseId: f.string('courseId'),
  contrast: f.string('contrast'),
  itemPlayed: f.string('itemPlayed'),
  itemChosen: f.string('itemChosen'),
  at: f.time('at'),
  utcOffsetMinutes: f.integer('utcOffsetMinutes'),
);

Map<String, Object?> targetChangeToJson(TargetChange t) => {
  'id': t.id,
  'weeklyTarget': t.weeklyTarget,
  'at': _time(t.at),
  'utcOffsetMinutes': t.utcOffsetMinutes,
};

TargetChange _targetChangeFromFields(_Fields f) => TargetChange(
  id: f.string('id'),
  weeklyTarget: f.integer('weeklyTarget'),
  at: f.time('at'),
  utcOffsetMinutes: f.integer('utcOffsetMinutes'),
);

/// Reads one record of each kind from a JSON map, for the database layer.
ReviewLog reviewLogFromJson(Map<String, dynamic> json) => _record('reviewLog', json, _reviewLogFromFields);
Settings settingsFromJson(Map<String, dynamic> json) => _record('settings', json, _settingsFromFields);
Enrolment enrolmentFromJson(Map<String, dynamic> json) => _record('enrolment', json, _enrolmentFromFields);
CanDoResult canDoResultFromJson(Map<String, dynamic> json) => _record('canDoResult', json, _canDoResultFromFields);
DrillResult drillResultFromJson(Map<String, dynamic> json) => _record('drillResult', json, _drillResultFromFields);
TargetChange targetChangeFromJson(Map<String, dynamic> json) => _record('targetChange', json, _targetChangeFromFields);
