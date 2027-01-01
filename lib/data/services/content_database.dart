import 'package:drift/drift.dart';

part 'content_database.g.dart';

// The course file that tool/content builds (course_db.py), opened read-only.
// The file is made by the build, never by the app: these classes describe it,
// and test/data/content_repository_test.dart compares them with a built file.

@DataClassName('CourseMetaRow')
class CourseMeta extends Table {
  @override
  String get tableName => 'meta';
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('ItemRow')
class Items extends Table {
  @override
  String get tableName => 'item';
  IntColumn get id => integer()();
  TextColumn get sentence => text().named('text')();
  TextColumn get author => text()();
  TextColumn get licence => text()();
  IntColumn get translationId => integer()();
  TextColumn get translation => text()();
  TextColumn get translationAuthor => text()();
  TextColumn get translationLicence => text()();
  BoolColumn get retired => boolean()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WordRow')
class Words extends Table {
  @override
  String get tableName => 'word';
  TextColumn get id => text()();
  TextColumn get lemma => text()();
  TextColumn get upos => text()();
  IntColumn get rank => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TokenRow')
class Tokens extends Table {
  @override
  String get tableName => 'token';
  IntColumn get itemId => integer()();
  IntColumn get n => integer()();
  IntColumn get start => integer()();
  IntColumn get length => integer()();
  TextColumn get wordId => text().nullable()();
  TextColumn get affixes => text()();
  @override
  Set<Column> get primaryKey => {itemId, n};
}

@DataClassName('UnitRow')
class Units extends Table {
  @override
  String get tableName => 'unit';
  TextColumn get id => text()();
  IntColumn get n => integer()();
  TextColumn get level => text()();
  TextColumn get goal => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StatementRow')
class Statements extends Table {
  @override
  String get tableName => 'statement';
  TextColumn get unitId => text()();
  IntColumn get n => integer()();
  TextColumn get statement => text().named('text')();
  @override
  Set<Column> get primaryKey => {unitId, n};
}

@DataClassName('UnitItemRow')
class UnitItems extends Table {
  @override
  String get tableName => 'unit_item';
  TextColumn get unitId => text()();
  TextColumn get role => text()();
  IntColumn get n => integer()();
  IntColumn get itemId => integer()();
  @override
  Set<Column> get primaryKey => {unitId, role, n};
}

@DataClassName('ShelfRow')
class Shelves extends Table {
  @override
  String get tableName => 'shelf';
  TextColumn get id => text()();
  IntColumn get n => integer()();
  TextColumn get title => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ShelfItemRow')
class ShelfItems extends Table {
  @override
  String get tableName => 'shelf_item';
  TextColumn get shelfId => text()();
  IntColumn get n => integer()();
  IntColumn get itemId => integer()();
  @override
  Set<Column> get primaryKey => {shelfId, n};
}

@DataClassName('AliasRow')
class Aliases extends Table {
  @override
  String get tableName => 'alias';
  IntColumn get oldId => integer()();
  IntColumn get itemId => integer()();
  @override
  Set<Column> get primaryKey => {oldId};
}

/// A content file whose version this app cannot read, or a missing one.
class UnreadableContent implements Exception {
  const UnreadableContent(this.message);
  final String message;
  @override
  String toString() => 'UnreadableContent: $message';
}

/// Never creates or changes a content file: a new, empty or other-version
/// file means the app was packed wrongly, and that must not look like an
/// empty course.
MigrationStrategy readOnlyContent(String name) => MigrationStrategy(
  onCreate: (_) async =>
      throw UnreadableContent('$name file is missing or empty'),
  onUpgrade: (_, from, to) async => throw UnreadableContent(
    '$name file has version $from, the app reads $to',
  ),
);

/// One course's sentences, words, units and reading shelves.
@DriftDatabase(
  tables: [
    CourseMeta,
    Items,
    Words,
    Tokens,
    Units,
    Statements,
    UnitItems,
    Shelves,
    ShelfItems,
    Aliases,
  ],
)
class CourseDatabase extends _$CourseDatabase {
  CourseDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => readOnlyContent('course');
}
