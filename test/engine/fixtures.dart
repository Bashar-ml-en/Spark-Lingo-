// Loads what the JS engine returned (scripts/export_fixtures.mjs).
// ENGINE_FIXTURES=<folder> runs the tests on the full set instead of the sample.

import 'dart:convert';
import 'dart:io';

Map<String, Object?> fixture(String name) {
  final dir = Platform.environment['ENGINE_FIXTURES'] ?? 'test/fixtures/engine';
  return jsonDecode(File('$dir/$name').readAsStringSync()) as Map<String, Object?>;
}

/// Equal as JSON values: numbers by value (1 == 1.0), maps in any key order.
bool sameJson(Object? a, Object? b) {
  if (a is num && b is num) return a == b;
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final k in a.keys) {
      if (!b.containsKey(k) || !sameJson(a[k], b[k])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!sameJson(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}
