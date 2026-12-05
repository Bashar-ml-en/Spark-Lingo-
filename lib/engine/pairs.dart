// Language pairs, ported 1:1 from app/pairs.js. Pure logic, no storage.
//
// A course is a pair: the language a learner speaks (native) and the one they
// learn (target). No language is a default on either side.

/// The only language a target could be learned from before pairs existed.
String legacyNative(Object? target) => target == 'en' ? 'ms' : 'en';

/// Where a course's progress is kept. Saves made before pairs existed used
/// the target alone, so those two kinds of pair keep their old key.
String? courseKey(String? native, String? target) {
  if (native == null || native.isEmpty || target == null || target.isEmpty) return null;
  return legacyNative(target) == native ? target : '$target-$native';
}

({String target, String native}) parseKey(String key) {
  final parts = key.split('-');
  return (target: parts[0], native: parts.length > 1 ? parts[1] : legacyNative(parts[0]));
}

bool isPair(String native, String target, List<String> codes) =>
    native != target && codes.contains(native) && codes.contains(target);

/// Sentence lessons for a pair, or null when it has words only.
Map<String, Object?>? sentenceCourse(Map<String, Object?> catalog, String native, String target) =>
    (catalog['courses'] as Map?)?['$native-$target'] as Map<String, Object?>?;

String courseUrl(String native, String target) =>
    legacyNative(target) == native ? 'content/$target.json' : 'content/pairs/$native-$target.json';

/// A course with the facts every screen needs, whatever the file contains.
Map<String, Object?> makeCourse(Map<String, Object?> catalog, String native, String target, Map<String, Object?>? file) {
  final languages = (catalog['languages'] as List).cast<Map<String, Object?>>();
  // An unknown target still gives a course (without its facts), as on the web.
  final meta = languages.firstWhere((l) => l['code'] == target, orElse: () => const {});
  final from = languages.firstWhere((l) => l['code'] == native);
  return {
    ...meta,
    'source': file?['source'],
    'key': courseKey(native, target),
    'native': native,
    'meaning': {'locale': from['locale'], 'dir': from['dir']},
    'units': file?['units'] ?? <Object?>[],
  };
}

/// Letter notes carry word meanings in one language; hide them from everyone else.
Map<String, Object?>? lettersFor(Map<String, Object?>? letters, String native) {
  if (letters == null || native == legacyNative(letters['code'])) return letters;
  Map<String, Object?> blank(Map<String, Object?> w) => {...w, 'g': ''};
  return {
    ...letters,
    'words': [for (final w in (letters['words'] as List).cast<Map<String, Object?>>()) blank(w)],
    'groups': [
      for (final g in (letters['groups'] as List).cast<Map<String, Object?>>())
        {
          ...g,
          'items': [
            for (final i in (g['items'] as List).cast<Map<String, Object?>>())
              i['ex'] != null ? {...i, 'ex': blank((i['ex'] as Map).cast<String, Object?>())} : i,
          ],
        },
    ],
  };
}
