// The Flutter app is a new app built from research and docs/SPEC.md, not a
// port of the old JS app (owner's decision, 2026-12-07). This fails when the
// app, its assets, its tests or its build scripts lean on the old app: its
// code (app/*.js), its course files (content/<lang>.json, pairs, words,
// letters, catalog), its save format (sparklingo:v2) or its JS-made fixtures.
//
// Temporary leftovers already on main, to be replaced (not extended): the
// interface strings in content/ui/ (Stage 4) and the Airmail theme (Stage 2).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final oldApp = RegExp(
  r'(sparklingo:v2|\bapp/[\w-]+\.js\b|content/(?!ui/)[\w/-]+\.json|content/(pairs|words|letters)/|test/fixtures/engine|export_fixtures)',
);

/// Files on main that still carry old-app parts. Each is replaced in its stage;
/// remove it from this list then. Adding a file here needs the owner's yes.
const knownLeftovers = {
  'lib/design/tokens.dart', // Airmail tokens from app/styles.css and app/theme.js (Stage 2)
  'test/design_test.dart', // checks colours against app/theme.js (Stage 2)
  'lib/data/ui_strings.dart', // port of app/i18n.js (Stage 4)
};

/// The new app's files: code, tests, assets list and the scripts that build it.
Iterable<File> newAppFiles() sync* {
  for (final dir in ['lib', 'test', 'web']) {
    yield* Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => RegExp(r'\.(dart|js|json|html)$').hasMatch(f.path) && !f.path.endsWith('no_old_app_test.dart'));
  }
  yield File('pubspec.yaml');
  for (final s in ['build_flutter_web.sh', 'fetch_fallback_fonts.mjs', 'fallback_fonts.mjs', 'check_flutter_web.mjs']) {
    yield File('scripts/$s');
  }
}

void main() {
  test('nothing in the new app reads the old app\'s code, course files, saves or fixtures', () {
    final hits = <String>[
      for (final f in newAppFiles().where((f) => !knownLeftovers.contains(f.path)))
        for (final (i, line) in f.readAsLinesSync().indexed)
          if (oldApp.hasMatch(line)) '${f.path}:${i + 1}: ${line.trim()}',
    ];
    expect(hits, isEmpty, reason: 'Build from docs/SPEC.md instead; reuse needs the owner\'s yes.');
  });

  test('every known leftover still exists (drop it from the list once replaced)', () {
    for (final path in knownLeftovers) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('the course content folders are not bundled with the new app', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final old in ['content/\n', 'content/pairs/', 'content/words/', 'content/letters/']) {
      expect(pubspec.contains('    - $old'), isFalse, reason: old);
    }
  });

  test('the check recognises the old app when it appears', () {
    for (final s in [
      "localStorage['sparklingo:v2']",
      "import '../app/session.js'",
      'content/es.json',
      'content/pairs/es-ja.json',
    ]) {
      expect(oldApp.hasMatch(s), isTrue, reason: s);
    }
    expect(oldApp.hasMatch('content/ui/ar.json'), isFalse);
  });
}
