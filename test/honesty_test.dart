// Honesty gate for the Flutter app (mirrors tests/honesty.test.mjs).
// Fails if shipped code shows a fabricated metric, names a feature that does
// not exist, or loads third-party resources. The archived Flutter app showed
// fake scores (pitch match 96.0, "94% NATURAL"), fake streak/XP (21, 1480),
// a fake quota and an "FSRS" queue with invented numbers; see docs/FAKES_REMOVED.md.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Everything that ships in the Flutter app.
List<File> shipped() => [
      ...Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')),
      File('pubspec.yaml'),
      ...Directory('web').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'\.(html|json|js)$').hasMatch(f.path)),
    ];

String rel(File f) => f.path.replaceAll(r'\', '/');

final scoreWords = RegExp(
  r'(mastery|match|natural|accuracy|intonation|fluency|score|retention|retrievab|stability|confidence|pronunciation|native|acoustic|quota|remaining|proficien|recall)',
  caseSensitive: false,
);

/// Files where Sparky, the optional AI partner, may be named. It is a real
/// feature only where the client calls the server's `converse` action.
bool sparkyAllowed(String path) =>
    path.startsWith('lib/features/sparky/') ||
    path.startsWith('lib/services/sparky') ||
    // The tab is part of the agreed layout; its screen is ported in Step 3.
    path == 'lib/app/router.dart' ||
    path == 'lib/features/shell/tab_shell.dart';

/// Saves keep the web app's own values so backups round-trip: the
/// `sparkyVoice` setting, and `'sparky'` as the source and unit of a saved
/// sentence. Only those exact values are exempt, not the rest of the file.
String withoutSaveKeys(String path, String src) => switch (path) {
      'lib/engine/store.dart' => src.replaceAll("'sparkyVoice'", ''),
      'lib/engine/session.dart' => src.replaceAll("'sparky'", ''),
      _ => src,
    };

void main() {
  final files = shipped();

  test('the shipped surface is not empty (guards against a broken file list)', () {
    expect(files.any((f) => rel(f) == 'lib/main.dart'), isTrue);
    expect(files.any((f) => rel(f).startsWith('lib/design/')), isTrue);
  });

  test('no hardcoded percentages presented as scores or measurements', () {
    final problems = <String>[];
    for (final f in files) {
      final src = f.readAsStringSync();
      for (final m in RegExp(r'\b\d{1,3}(?:\.\d+)?\s?%').allMatches(src)) {
        final around = src.substring((m.start - 60).clamp(0, src.length), (m.end + 60).clamp(0, src.length));
        if (scoreWords.hasMatch(around)) problems.add('${rel(f)}: ${around.replaceAll(RegExp(r'\s+'), ' ')}');
      }
    }
    expect(problems, isEmpty);
  });

  test('no invented default stats', () {
    final problems = <String>[];
    final patterns = [
      RegExp(r'streak\w*\s*[=:]\s*[1-9]\d*', caseSensitive: false),
      RegExp(r'\bxp\w*\s*[=:]\s*[1-9]\d{2,}', caseSensitive: false),
      RegExp(r'\b(pitchMatch|matchScore|recall|retention)\w*\s*[=:]\s*\d', caseSensitive: false),
      // The archive's exact fakes.
      RegExp(r'\b(1480|96\.0)\b'),
      RegExp(r'UNLIMITED\s+PRO', caseSensitive: false),
    ];
    for (final f in files.where((f) => rel(f).startsWith('lib/'))) {
      final src = f.readAsStringSync();
      for (final re in patterns) {
        if (re.hasMatch(src)) problems.add('${rel(f)}: ${re.pattern}');
      }
    }
    expect(problems, isEmpty);
  });

  test('no references to features that do not exist', () {
    final banned = <(RegExp, bool Function(String))>[
      (RegExp(r'\bGemini\b'), (_) => false),
      (RegExp(r'acoustic|formant|articulation lab', caseSensitive: false), (_) => false),
      (RegExp(r'\bmock\b', caseSensitive: false), (_) => false),
      (RegExp(r'live engine', caseSensitive: false), (_) => false),
      (RegExp(r'exam drills?|writing academy|band score|leagues?\b', caseSensitive: false), (_) => false),
      // FSRS is named only where the real scheduler lives (Step 2).
      (RegExp(r'FSRS'), (p) => p.startsWith('lib/engine/')),
      // Firebase and RevenueCat arrive in Step 4, behind consent, in lib/services/ only.
      (RegExp(r'Crashlytics|Firebase|RevenueCat|restore purchases', caseSensitive: false), (p) => p.startsWith('lib/services/')),
      (RegExp(r'subscribe now|upgrade to (plus|premium)', caseSensitive: false), (_) => false),
      (RegExp(r'sparky', caseSensitive: false), sparkyAllowed),
      (RegExp(r'\bAI\s+(tutor|tutoring|coach|response|engine|powered|chat)', caseSensitive: false), sparkyAllowed),
    ];
    final problems = <String>[];
    for (final f in files) {
      final path = rel(f);
      final src = withoutSaveKeys(path, f.readAsStringSync());
      for (final (re, allowed) in banned) {
        if (re.hasMatch(src) && !allowed(path)) problems.add('$path: ${re.pattern}');
      }
    }
    expect(problems, isEmpty);
  });

  test('no third-party resources are loaded (fonts, CDNs, trackers)', () {
    final thirdParty = RegExp(r'(fonts\.googleapis|fonts\.gstatic|google_fonts|getwidget|cdn\.jsdelivr|unpkg\.com|googletagmanager|google-analytics)');
    final problems = [for (final f in files) if (thirdParty.hasMatch(f.readAsStringSync())) rel(f)];
    expect(problems, isEmpty);
  });
}
