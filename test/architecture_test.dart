// The layers stay apart (Flutter's architecture guide): the engine is pure
// Dart, core depends only on the engine, data never on screens, and screens
// reach data only through lib/app/providers.dart.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The lib/ folders a file imports, from relative and package imports.
Set<String> importedLayers(File f) {
  final layers = <String>{};
  final dir = f.parent.uri;
  for (final m in RegExp(r'''^(?:import|export)\s+'([^']+)';''', multiLine: true).allMatches(f.readAsStringSync())) {
    final spec = m[1]!;
    String? path;
    if (spec.startsWith('package:spark_lingo/')) {
      path = 'lib/${spec.substring('package:spark_lingo/'.length)}';
    } else if (!spec.contains(':')) {
      path = Directory.current.uri
          .resolveUri(dir)
          .resolve(spec)
          .toFilePath()
          .replaceFirst('${Directory.current.path}/', '');
    } else if (spec.startsWith('package:flutter/') ||
        spec.startsWith('package:material_ui/') ||
        spec.startsWith('package:flutter_web_plugins/') ||
        spec.startsWith('dart:ui')) {
      layers.add('flutter');
    }
    if (path != null && path.startsWith('lib/')) {
      final parts = path.split('/');
      layers.add(parts.length > 2 ? parts[1] : 'main');
    }
  }
  return layers;
}

void main() {
  final files = Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));

  Map<String, Set<String>> layersOf(String folder) => {
    for (final f in files.where((f) => f.path.startsWith('lib/$folder/'))) f.path: importedLayers(f),
  };

  void expectOnly(String folder, Set<String> allowed) {
    final found = layersOf(folder);
    expect(found, isNotEmpty, reason: 'lib/$folder has no files');
    for (final MapEntry(key: path, value: layers) in found.entries) {
      expect(layers.difference(allowed), isEmpty, reason: '$path imports ${layers.difference(allowed)}');
    }
  }

  // The engine is rewritten from the spec in Stage 3; until then the folder does not exist.
  test(
    'the engine is pure Dart and imports nothing else of the app',
    () => expectOnly('engine', {'engine'}),
    skip: Directory('lib/engine').existsSync() ? false : 'lib/engine is not written yet',
  );

  test('the engine imports no package at all, only dart: libraries', () {
    final bad = <String>[
      for (final f in files.where((f) => f.path.startsWith('lib/engine/')))
        for (final m in RegExp(
          r'''^(?:import|export)\s+'([^']+)';''',
          multiLine: true,
        ).allMatches(f.readAsStringSync()))
          if (m[1]!.startsWith('package:') || m[1]!.startsWith('dart:ui')) '${f.path}: ${m[1]}',
    ];
    expect(bad, isEmpty);
  });

  test(
    'core holds models and building blocks, over the engine only',
    () => expectOnly('core', {'core', 'engine', 'flutter'}),
  );

  test(
    'data never depends on screens, design or the app wiring',
    () => expectOnly('data', {'data', 'core', 'engine', 'flutter'}),
    skip: Directory('lib/data').existsSync() ? false : 'lib/data has no files yet',
  );

  test(
    'platform answers what the device can do, and nothing else',
    () => expectOnly('platform', {'platform', 'flutter'}),
  );

  test('design is drawing only', () => expectOnly('design', {'design', 'core', 'flutter'}));

  test(
    'screens reach data only through the providers',
    () => expectOnly('features', {'features', 'app', 'core', 'design', 'l10n', 'flutter'}),
  );

  test('interface strings are generated code only', () => expectOnly('l10n', {'l10n', 'flutter'}));

  test('the only app file screens import is lib/app/providers.dart', () {
    final bad = <String>[
      for (final f in files.where((f) => f.path.startsWith('lib/features/')))
        for (final m in RegExp(r'''^import\s+'([^']*app/[^']+)';''', multiLine: true).allMatches(f.readAsStringSync()))
          if (!m[1]!.endsWith('app/providers.dart')) '${f.path}: ${m[1]}',
    ];
    expect(bad, isEmpty);
  });

  test('the import check sees relative and package imports', () {
    expect(importedLayers(File('lib/features/home/placeholder_screen.dart')), containsAll(['design', 'flutter']));
    expect(importedLayers(File('lib/main.dart')), containsAll(['app', 'platform']));
  });
}
