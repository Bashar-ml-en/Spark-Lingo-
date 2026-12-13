// Spec 7: the data model is versioned. drift_schemas/learner/ holds the saved
// shape of every version; a change to the tables without a new version (and
// a migration test that upgrades the previous one) fails here.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DriftSqlType;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/data/services/learner_database.dart';

import 'drift/learner/generated/schema.dart';

/// The same SQL whether or not drift quoted the identifiers.
String _normal(String sql) =>
    sql.replaceAll('"', '').replaceAll(RegExp(r'CHECK\s*\('), 'CHECK (').replaceAll(RegExp(r'\s+'), ' ');

void main() {
  test('the live tables match the saved schema of their version', () async {
    final db = LearnerDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final file = File('drift_schemas/learner/drift_schema_v${db.schemaVersion}.json');
    expect(file.existsSync(), isTrue, reason: 'run: dart run drift_dev make-migrations');
    final saved = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final savedTables = {
      for (final e in (saved['entities'] as List).cast<Map<String, dynamic>>())
        if (e['type'] == 'table')
          (e['data'] as Map<String, dynamic>)['name'] as String: [
            for (final c in ((e['data'] as Map<String, dynamic>)['columns'] as List).cast<Map<String, dynamic>>())
              '${c['name']}:${c['moor_type']}:${c['nullable']}',
          ],
    };
    final liveTables = {
      for (final t in db.allTables)
        t.actualTableName: [for (final c in t.$columns) '${c.name}:${(c.type as DriftSqlType).name}:${c.$nullable}'],
    };
    expect(liveTables, savedTables);
  });

  test('version 1 has one table per synced entity of spec 7, and nothing derived', () {
    final db = LearnerDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, 1);
    expect(db.allTables.map((t) => t.actualTableName).toSet(), {
      'review_logs',
      'enrolments',
      'can_do_results',
      'drill_results',
      'target_changes',
      'learner_settings',
    });
  });

  test('the live tables are created exactly as the saved schema: keys, checks, defaults', () async {
    // drift's own verifier compares columns but not CHECK clauses, so this
    // compares each table's CREATE statement as SQLite stores it: a database
    // built from the saved v1 schema against one built by today's code.
    final verifier = SchemaVerifier(GeneratedHelper());
    final saved = await verifier.schemaAt(1);
    addTearDown(saved.rawDatabase.close);
    final live = LearnerDatabase(NativeDatabase.memory());
    addTearDown(live.close);
    const query = "select name, sql from sqlite_master where type = 'table' and name not like 'sqlite_%'";
    final savedSql = {
      for (final r in saved.rawDatabase.select(query)) r['name'] as String: _normal(r['sql'] as String),
    };
    final liveSql = {
      for (final r in await live.customSelect(query).get()) r.read<String>('name'): _normal(r.read<String>('sql')),
    };
    expect(liveSql, savedSql);
    expect(liveSql['learner_settings'], contains('CHECK (slot = 1)'));
  });
}
