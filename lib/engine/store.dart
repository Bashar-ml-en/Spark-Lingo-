// Local-first saved progress, ported 1:1 from app/store.js. All learner data
// stays on this device. The state is kept as plain JSON maps in the exact
// shape of the web app's `sparklingo:v2` save, so a backup exported from the
// web app restores here unchanged, and one exported here restores there.

import 'dart:convert';

import 'pairs.dart';

const storageKey = 'sparklingo:v2';

typedef Json = Map<String, Object?>;

Json defaultState() => {
      'v': 2,
      'native': null, // the language the learner speaks
      'nativeConfirmed': false,
      'lang': null, // the language they learn
      'onboarded': false,
      'settings': {
        'goal': 50,
        'theme': 'system',
        'rate': 0.9,
        'speaking': false,
        'sfx': true,
        'haptics': true,
        'sparkyVoice': true,
        'motion': 'full',
        'weekTarget': 5,
      },
      'cosmetics': {'owned': <Object?>[], 'worn': null}, // climber outfits from landings
      'courses': <String, Object?>{},
      'activity': <String, Object?>{}, // 'YYYY-MM-DD' -> xp earned that day
    };

/// Words and letters have their own maps so they can never inflate the
/// number of sentences a learner is said to know.
Json emptyProgress(int now) => {
      'cards': <String, Object?>{},
      'customCards': <String, Object?>{},
      'words': <String, Object?>{},
      'letters': <String, Object?>{},
      'skills': <String, Object?>{},
      'mistakes': <String, Object?>{},
      'landings': <String, Object?>{},
      'lessonsDone': <Object?>[],
      'started': now,
    };

bool _isMap(Object? v) => v is Map;

/// JavaScript truthiness, for fields read from old or hand-edited saves.
bool _truthy(Object? v) => !(v == null || v == false || v == 0 || v == '' || (v is double && v.isNaN));

/// What `{...v}` gives in JavaScript: a map's entries, a string's or list's indexes.
Json _spread(Object? v) {
  if (v is Map) return {for (final e in v.entries) '${e.key}': e.value};
  if (v is String) return {for (var i = 0; i < v.length; i++) '$i': v[i]};
  if (v is List) return {for (var i = 0; i < v.length; i++) '$i': v[i]};
  return {};
}

const _progressMaps = ['cards', 'customCards', 'words', 'letters', 'skills', 'mistakes', 'landings'];

/// Fills in parts that saves from older versions do not have.
Json _upgradeProgress(Map p, int now) {
  final out = {...emptyProgress(now), ..._spread(p)};
  for (final k in _progressMaps) {
    if (!_isMap(out[k])) out[k] = <String, Object?>{};
  }
  if (out['lessonsDone'] is! List) out['lessonsDone'] = <Object?>[];
  return out;
}

/// The learner's local calendar day of [t], as `YYYY-MM-DD`.
String dayKey(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

/// XP saved for a day. A hand-edited save may hold it as text ("5"); the web
/// app counts that too.
num _xpOn(Object? activity, String key) {
  final v = activity is Map ? activity[key] : null;
  if (v is num) return v.isNaN ? 0 : v;
  if (v is String) return num.tryParse(v.trim()) ?? 0;
  return 0;
}

/// Consecutive days with activity, ending today (or yesterday if today has none yet).
int streak(Object? activity, DateTime now) {
  // Calendar days only: stepping a UTC date by one day never meets a DST change.
  var d = DateTime.utc(now.year, now.month, now.day);
  if (!_truthy(activity is Map ? activity[dayKey(d)] : null)) d = DateTime.utc(d.year, d.month, d.day - 1);
  var n = 0;
  while (_xpOn(activity, dayKey(d)) > 0) {
    n += 1;
    d = DateTime.utc(d.year, d.month, d.day - 1);
  }
  return n;
}

/// A save read from storage or a backup file, completed and cleaned, or null
/// when it is not a Spark Lingo v2 save.
Json? validate(Object? raw, int now) {
  if (raw is! Map || raw['v'] is! num || raw['v'] != 2) return null;
  final cosmetics = raw['cosmetics'];
  final owned = cosmetics is Map ? cosmetics['owned'] : null;
  final worn = cosmetics is Map ? cosmetics['worn'] : null;
  final courses = raw['courses'];
  final activity = raw['activity'];
  return {
    ...defaultState(),
    ..._spread(raw),
    // Saves from before pairs existed: the course told us the native language.
    'native': raw['native'] ?? (_truthy(raw['lang']) ? legacyNative(raw['lang']) : null),
    'nativeConfirmed': raw['nativeConfirmed'] == true,
    'settings': {...defaultState()['settings']! as Map<String, Object?>, ..._spread(raw['settings'])},
    'courses': courses is Map
        ? {
            for (final e in courses.entries)
              if (_isMap(e.value)) '${e.key}': _upgradeProgress(e.value as Map, now),
          }
        : <String, Object?>{},
    'cosmetics': {
      'owned': owned is List ? owned.whereType<String>().toList() : <Object?>[],
      'worn': worn is String ? worn : null,
    },
    'activity': activity is Map || activity is List ? activity : <String, Object?>{},
  };
}

/// Numbers as JavaScript writes them: 10.0 becomes 10, and NaN or Infinity
/// become null (Dart's encoder refuses them), so backups read the same in both apps.
Object? _jsNumbers(Object? v) {
  if (v is double && !v.isFinite) return null;
  if (v is double && v.isFinite && v == v.truncateToDouble() && v.abs() < 1e21) return v.toInt();
  if (v is Map) return {for (final e in v.entries) '${e.key}': _jsNumbers(e.value)};
  if (v is List) return [for (final x in v) _jsNumbers(x)];
  return v;
}

/// A backup file as the web app writes it.
String encodeBackup(Json state) => const JsonEncoder.withIndent('  ').convert(_jsNumbers(state));

/// The file is not a Spark Lingo backup. The message is the interface string to show.
class NotABackup implements Exception {
  const NotABackup();
  static const message = 'This file is not a Spark Lingo backup.';
  @override
  String toString() => message;
}

/// Where the save is kept: shared preferences on the phone, memory in tests.
abstract interface class SaveSlot {
  String? read();
  void write(String text);
}

class MemorySlot implements SaveSlot {
  MemorySlot([this.text]);
  String? text;
  @override
  String? read() => text;
  @override
  void write(String text) => this.text = text;
}

/// The learner's saved progress, with the same operations as the web store.
class ProgressStore {
  ProgressStore(this._slot, {int Function()? clock}) : _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch) {
    Json? loaded;
    try {
      final text = _slot.read();
      loaded = validate(text == null ? null : jsonDecode(text), _clock());
    } catch (_) {
      // Unreadable storage or a broken save: start fresh, as the web app does.
      loaded = null;
    }
    _state = loaded ?? defaultState();
  }

  final SaveSlot _slot;
  final int Function() _clock;
  late Json _state;
  final _listeners = <void Function(Json)>{};

  Json get state => _state;

  void Function() subscribe(void Function(Json) fn) {
    _listeners.add(fn);
    return () => _listeners.remove(fn);
  }

  void _save() {
    try {
      _slot.write(jsonEncode(_jsNumbers(_state)));
    } catch (_) {
      // Storage full or blocked: keep working in memory.
    }
    for (final fn in [..._listeners]) {
      fn(_state);
    }
  }

  /// Changes the state through [fn], which gets a deep copy.
  void update(Json? Function(Json) fn) {
    final copy = jsonDecode(jsonEncode(_jsNumbers(_state))) as Json;
    _state = fn(copy) ?? _state;
    _save();
  }

  Json progress(String code) => ((_state['courses'] as Map)[code] as Json?) ?? emptyProgress(_clock());

  void addXp(num xp, [DateTime? at]) {
    final k = dayKey(at ?? DateTime.fromMillisecondsSinceEpoch(_clock()));
    // An old save may hold something other than a map here, or a map typed
    // for text only; a fresh general map takes the number either way.
    final old = _state['activity'];
    final activity = <String, Object?>{if (old is Map) for (final e in old.entries) '${e.key}': e.value};
    _state['activity'] = activity;
    activity[k] = _xpOn(activity, k) + xp;
    _save();
  }

  String exportJson() => encodeBackup(_state);

  /// Replaces the state with a backup. Throws [NotABackup] when [text] is not one.
  void importJson(String text) {
    Object? raw;
    try {
      raw = jsonDecode(text);
    } on FormatException {
      throw const NotABackup();
    }
    final next = validate(raw, _clock());
    if (next == null) throw const NotABackup();
    _state = next;
    _save();
  }

  void reset() {
    _state = defaultState();
    _save();
  }
}
