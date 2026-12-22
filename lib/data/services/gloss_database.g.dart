// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gloss_database.dart';

// ignore_for_file: type=lint
class $GlossMetaTable extends GlossMeta
    with TableInfo<$GlossMetaTable, GlossMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GlossMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<GlossMetaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  GlossMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GlossMetaRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $GlossMetaTable createAlias(String alias) {
    return $GlossMetaTable(attachedDatabase, alias);
  }
}

class GlossMetaRow extends DataClass implements Insertable<GlossMetaRow> {
  final String key;
  final String value;
  const GlossMetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  GlossMetaCompanion toCompanion(bool nullToAbsent) {
    return GlossMetaCompanion(key: Value(key), value: Value(value));
  }

  factory GlossMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GlossMetaRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  GlossMetaRow copyWith({String? key, String? value}) =>
      GlossMetaRow(key: key ?? this.key, value: value ?? this.value);
  GlossMetaRow copyWithCompanion(GlossMetaCompanion data) {
    return GlossMetaRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GlossMetaRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GlossMetaRow &&
          other.key == this.key &&
          other.value == this.value);
}

class GlossMetaCompanion extends UpdateCompanion<GlossMetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const GlossMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GlossMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<GlossMetaRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GlossMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return GlossMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GlossMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GlossesTable extends Glosses with TableInfo<$GlossesTable, GlossRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GlossesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nMeta = const VerificationMeta('n');
  @override
  late final GeneratedColumn<int> n = GeneratedColumn<int>(
    'n',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _glossMeta = const VerificationMeta('gloss');
  @override
  late final GeneratedColumn<String> gloss = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [wordId, n, gloss];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gloss';
  @override
  VerificationContext validateIntegrity(
    Insertable<GlossRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _glossMeta,
        gloss.isAcceptableOrUnknown(data['text']!, _glossMeta),
      );
    } else if (isInserting) {
      context.missing(_glossMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId, n};
  @override
  GlossRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GlossRow(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n'],
      )!,
      gloss: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
    );
  }

  @override
  $GlossesTable createAlias(String alias) {
    return $GlossesTable(attachedDatabase, alias);
  }
}

class GlossRow extends DataClass implements Insertable<GlossRow> {
  final String wordId;
  final int n;
  final String gloss;
  const GlossRow({required this.wordId, required this.n, required this.gloss});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<String>(wordId);
    map['n'] = Variable<int>(n);
    map['text'] = Variable<String>(gloss);
    return map;
  }

  GlossesCompanion toCompanion(bool nullToAbsent) {
    return GlossesCompanion(
      wordId: Value(wordId),
      n: Value(n),
      gloss: Value(gloss),
    );
  }

  factory GlossRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GlossRow(
      wordId: serializer.fromJson<String>(json['wordId']),
      n: serializer.fromJson<int>(json['n']),
      gloss: serializer.fromJson<String>(json['gloss']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<String>(wordId),
      'n': serializer.toJson<int>(n),
      'gloss': serializer.toJson<String>(gloss),
    };
  }

  GlossRow copyWith({String? wordId, int? n, String? gloss}) => GlossRow(
    wordId: wordId ?? this.wordId,
    n: n ?? this.n,
    gloss: gloss ?? this.gloss,
  );
  GlossRow copyWithCompanion(GlossesCompanion data) {
    return GlossRow(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      n: data.n.present ? data.n.value : this.n,
      gloss: data.gloss.present ? data.gloss.value : this.gloss,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GlossRow(')
          ..write('wordId: $wordId, ')
          ..write('n: $n, ')
          ..write('gloss: $gloss')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(wordId, n, gloss);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GlossRow &&
          other.wordId == this.wordId &&
          other.n == this.n &&
          other.gloss == this.gloss);
}

class GlossesCompanion extends UpdateCompanion<GlossRow> {
  final Value<String> wordId;
  final Value<int> n;
  final Value<String> gloss;
  final Value<int> rowid;
  const GlossesCompanion({
    this.wordId = const Value.absent(),
    this.n = const Value.absent(),
    this.gloss = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GlossesCompanion.insert({
    required String wordId,
    required int n,
    required String gloss,
    this.rowid = const Value.absent(),
  }) : wordId = Value(wordId),
       n = Value(n),
       gloss = Value(gloss);
  static Insertable<GlossRow> custom({
    Expression<String>? wordId,
    Expression<int>? n,
    Expression<String>? gloss,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (n != null) 'n': n,
      if (gloss != null) 'text': gloss,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GlossesCompanion copyWith({
    Value<String>? wordId,
    Value<int>? n,
    Value<String>? gloss,
    Value<int>? rowid,
  }) {
    return GlossesCompanion(
      wordId: wordId ?? this.wordId,
      n: n ?? this.n,
      gloss: gloss ?? this.gloss,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (gloss.present) {
      map['text'] = Variable<String>(gloss.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GlossesCompanion(')
          ..write('wordId: $wordId, ')
          ..write('n: $n, ')
          ..write('gloss: $gloss, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$GlossDatabase extends GeneratedDatabase {
  _$GlossDatabase(QueryExecutor e) : super(e);
  $GlossDatabaseManager get managers => $GlossDatabaseManager(this);
  late final $GlossMetaTable glossMeta = $GlossMetaTable(this);
  late final $GlossesTable glosses = $GlossesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [glossMeta, glosses];
}

typedef $$GlossMetaTableCreateCompanionBuilder = GlossMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$GlossMetaTableUpdateCompanionBuilder = GlossMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$GlossMetaTableFilterComposer
    extends Composer<_$GlossDatabase, $GlossMetaTable> {
  $$GlossMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GlossMetaTableOrderingComposer
    extends Composer<_$GlossDatabase, $GlossMetaTable> {
  $$GlossMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GlossMetaTableAnnotationComposer
    extends Composer<_$GlossDatabase, $GlossMetaTable> {
  $$GlossMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$GlossMetaTableTableManager
    extends
        RootTableManager<
          _$GlossDatabase,
          $GlossMetaTable,
          GlossMetaRow,
          $$GlossMetaTableFilterComposer,
          $$GlossMetaTableOrderingComposer,
          $$GlossMetaTableAnnotationComposer,
          $$GlossMetaTableCreateCompanionBuilder,
          $$GlossMetaTableUpdateCompanionBuilder,
          (
            GlossMetaRow,
            BaseReferences<_$GlossDatabase, $GlossMetaTable, GlossMetaRow>,
          ),
          GlossMetaRow,
          PrefetchHooks Function()
        > {
  $$GlossMetaTableTableManager(_$GlossDatabase db, $GlossMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GlossMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GlossMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GlossMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => GlossMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => GlossMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GlossMetaTable, GlossMetaRow>(table),
                  BaseReferences<
                    _$GlossDatabase,
                    $GlossMetaTable,
                    GlossMetaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GlossMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$GlossDatabase,
      $GlossMetaTable,
      GlossMetaRow,
      $$GlossMetaTableFilterComposer,
      $$GlossMetaTableOrderingComposer,
      $$GlossMetaTableAnnotationComposer,
      $$GlossMetaTableCreateCompanionBuilder,
      $$GlossMetaTableUpdateCompanionBuilder,
      (
        GlossMetaRow,
        BaseReferences<_$GlossDatabase, $GlossMetaTable, GlossMetaRow>,
      ),
      GlossMetaRow,
      PrefetchHooks Function()
    >;
typedef $$GlossesTableCreateCompanionBuilder = GlossesCompanion Function({
  required String wordId,
  required int n,
  required String gloss,
  Value<int> rowid,
});
typedef $$GlossesTableUpdateCompanionBuilder = GlossesCompanion Function({
  Value<String> wordId,
  Value<int> n,
  Value<String> gloss,
  Value<int> rowid,
});

class $$GlossesTableFilterComposer
    extends Composer<_$GlossDatabase, $GlossesTable> {
  $$GlossesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gloss => $composableBuilder(
    column: $table.gloss,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GlossesTableOrderingComposer
    extends Composer<_$GlossDatabase, $GlossesTable> {
  $$GlossesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gloss => $composableBuilder(
    column: $table.gloss,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GlossesTableAnnotationComposer
    extends Composer<_$GlossDatabase, $GlossesTable> {
  $$GlossesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<String> get gloss =>
      $composableBuilder(column: $table.gloss, builder: (column) => column);
}

class $$GlossesTableTableManager
    extends
        RootTableManager<
          _$GlossDatabase,
          $GlossesTable,
          GlossRow,
          $$GlossesTableFilterComposer,
          $$GlossesTableOrderingComposer,
          $$GlossesTableAnnotationComposer,
          $$GlossesTableCreateCompanionBuilder,
          $$GlossesTableUpdateCompanionBuilder,
          (GlossRow, BaseReferences<_$GlossDatabase, $GlossesTable, GlossRow>),
          GlossRow,
          PrefetchHooks Function()
        > {
  $$GlossesTableTableManager(_$GlossDatabase db, $GlossesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GlossesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GlossesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GlossesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> wordId = const Value.absent(),
                Value<int> n = const Value.absent(),
                Value<String> gloss = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GlossesCompanion(
                wordId: wordId,
                n: n,
                gloss: gloss,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wordId,
                required int n,
                required String gloss,
                Value<int> rowid = const Value.absent(),
              }) => GlossesCompanion.insert(
                wordId: wordId,
                n: n,
                gloss: gloss,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GlossesTable, GlossRow>(table),
                  BaseReferences<_$GlossDatabase, $GlossesTable, GlossRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GlossesTableProcessedTableManager =
    ProcessedTableManager<
      _$GlossDatabase,
      $GlossesTable,
      GlossRow,
      $$GlossesTableFilterComposer,
      $$GlossesTableOrderingComposer,
      $$GlossesTableAnnotationComposer,
      $$GlossesTableCreateCompanionBuilder,
      $$GlossesTableUpdateCompanionBuilder,
      (GlossRow, BaseReferences<_$GlossDatabase, $GlossesTable, GlossRow>),
      GlossRow,
      PrefetchHooks Function()
    >;

class $GlossDatabaseManager {
  final _$GlossDatabase _db;
  $GlossDatabaseManager(this._db);
  $$GlossMetaTableTableManager get glossMeta =>
      $$GlossMetaTableTableManager(_db, _db.glossMeta);
  $$GlossesTableTableManager get glosses =>
      $$GlossesTableTableManager(_db, _db.glosses);
}
