import 'package:drift/drift.dart';

import 'content_database.dart' show readOnlyContent;

part 'gloss_database.g.dart';

// The gloss file that tool/content builds (glosses.py), opened read-only.

@DataClassName('GlossMetaRow')
class GlossMeta extends Table {
  @override
  String get tableName => 'meta';
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('GlossRow')
class Glosses extends Table {
  @override
  String get tableName => 'gloss';
  TextColumn get wordId => text()();
  IntColumn get n => integer()();
  TextColumn get gloss => text().named('text')();
  @override
  Set<Column> get primaryKey => {wordId, n};
}

/// The course's word meanings from Wiktionary, kept apart because their
/// licence (CC BY-SA 4.0) differs from the sentences' (spec 11).
@DriftDatabase(tables: [GlossMeta, Glosses])
class GlossDatabase extends _$GlossDatabase {
  GlossDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => readOnlyContent('gloss');
}
