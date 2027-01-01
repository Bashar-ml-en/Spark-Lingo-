// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_database.dart';

// ignore_for_file: type=lint
class $CourseMetaTable extends CourseMeta
    with TableInfo<$CourseMetaTable, CourseMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CourseMetaTable(this.attachedDatabase, [this._alias]);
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
    Insertable<CourseMetaRow> instance, {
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
  CourseMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourseMetaRow(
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
  $CourseMetaTable createAlias(String alias) {
    return $CourseMetaTable(attachedDatabase, alias);
  }
}

class CourseMetaRow extends DataClass implements Insertable<CourseMetaRow> {
  final String key;
  final String value;
  const CourseMetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  CourseMetaCompanion toCompanion(bool nullToAbsent) {
    return CourseMetaCompanion(key: Value(key), value: Value(value));
  }

  factory CourseMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourseMetaRow(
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

  CourseMetaRow copyWith({String? key, String? value}) =>
      CourseMetaRow(key: key ?? this.key, value: value ?? this.value);
  CourseMetaRow copyWithCompanion(CourseMetaCompanion data) {
    return CourseMetaRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourseMetaRow(')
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
      (other is CourseMetaRow &&
          other.key == this.key &&
          other.value == this.value);
}

class CourseMetaCompanion extends UpdateCompanion<CourseMetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const CourseMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CourseMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<CourseMetaRow> custom({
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

  CourseMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return CourseMetaCompanion(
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
    return (StringBuffer('CourseMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemsTable extends Items with TableInfo<$ItemsTable, ItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentenceMeta = const VerificationMeta(
    'sentence',
  );
  @override
  late final GeneratedColumn<String> sentence = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _licenceMeta = const VerificationMeta(
    'licence',
  );
  @override
  late final GeneratedColumn<String> licence = GeneratedColumn<String>(
    'licence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationIdMeta = const VerificationMeta(
    'translationId',
  );
  @override
  late final GeneratedColumn<int> translationId = GeneratedColumn<int>(
    'translation_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationMeta = const VerificationMeta(
    'translation',
  );
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationAuthorMeta = const VerificationMeta(
    'translationAuthor',
  );
  @override
  late final GeneratedColumn<String> translationAuthor =
      GeneratedColumn<String>(
        'translation_author',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _translationLicenceMeta =
      const VerificationMeta('translationLicence');
  @override
  late final GeneratedColumn<String> translationLicence =
      GeneratedColumn<String>(
        'translation_licence',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _retiredMeta = const VerificationMeta(
    'retired',
  );
  @override
  late final GeneratedColumn<bool> retired = GeneratedColumn<bool>(
    'retired',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("retired" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sentence,
    author,
    licence,
    translationId,
    translation,
    translationAuthor,
    translationLicence,
    retired,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('text')) {
      context.handle(
        _sentenceMeta,
        sentence.isAcceptableOrUnknown(data['text']!, _sentenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sentenceMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    } else if (isInserting) {
      context.missing(_authorMeta);
    }
    if (data.containsKey('licence')) {
      context.handle(
        _licenceMeta,
        licence.isAcceptableOrUnknown(data['licence']!, _licenceMeta),
      );
    } else if (isInserting) {
      context.missing(_licenceMeta);
    }
    if (data.containsKey('translation_id')) {
      context.handle(
        _translationIdMeta,
        translationId.isAcceptableOrUnknown(
          data['translation_id']!,
          _translationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationIdMeta);
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationMeta);
    }
    if (data.containsKey('translation_author')) {
      context.handle(
        _translationAuthorMeta,
        translationAuthor.isAcceptableOrUnknown(
          data['translation_author']!,
          _translationAuthorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationAuthorMeta);
    }
    if (data.containsKey('translation_licence')) {
      context.handle(
        _translationLicenceMeta,
        translationLicence.isAcceptableOrUnknown(
          data['translation_licence']!,
          _translationLicenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationLicenceMeta);
    }
    if (data.containsKey('retired')) {
      context.handle(
        _retiredMeta,
        retired.isAcceptableOrUnknown(data['retired']!, _retiredMeta),
      );
    } else if (isInserting) {
      context.missing(_retiredMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sentence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      licence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}licence'],
      )!,
      translationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}translation_id'],
      )!,
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      )!,
      translationAuthor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_author'],
      )!,
      translationLicence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_licence'],
      )!,
      retired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}retired'],
      )!,
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }
}

class ItemRow extends DataClass implements Insertable<ItemRow> {
  final int id;
  final String sentence;
  final String author;
  final String licence;
  final int translationId;
  final String translation;
  final String translationAuthor;
  final String translationLicence;
  final bool retired;
  const ItemRow({
    required this.id,
    required this.sentence,
    required this.author,
    required this.licence,
    required this.translationId,
    required this.translation,
    required this.translationAuthor,
    required this.translationLicence,
    required this.retired,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['text'] = Variable<String>(sentence);
    map['author'] = Variable<String>(author);
    map['licence'] = Variable<String>(licence);
    map['translation_id'] = Variable<int>(translationId);
    map['translation'] = Variable<String>(translation);
    map['translation_author'] = Variable<String>(translationAuthor);
    map['translation_licence'] = Variable<String>(translationLicence);
    map['retired'] = Variable<bool>(retired);
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      sentence: Value(sentence),
      author: Value(author),
      licence: Value(licence),
      translationId: Value(translationId),
      translation: Value(translation),
      translationAuthor: Value(translationAuthor),
      translationLicence: Value(translationLicence),
      retired: Value(retired),
    );
  }

  factory ItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemRow(
      id: serializer.fromJson<int>(json['id']),
      sentence: serializer.fromJson<String>(json['sentence']),
      author: serializer.fromJson<String>(json['author']),
      licence: serializer.fromJson<String>(json['licence']),
      translationId: serializer.fromJson<int>(json['translationId']),
      translation: serializer.fromJson<String>(json['translation']),
      translationAuthor: serializer.fromJson<String>(json['translationAuthor']),
      translationLicence: serializer.fromJson<String>(
        json['translationLicence'],
      ),
      retired: serializer.fromJson<bool>(json['retired']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sentence': serializer.toJson<String>(sentence),
      'author': serializer.toJson<String>(author),
      'licence': serializer.toJson<String>(licence),
      'translationId': serializer.toJson<int>(translationId),
      'translation': serializer.toJson<String>(translation),
      'translationAuthor': serializer.toJson<String>(translationAuthor),
      'translationLicence': serializer.toJson<String>(translationLicence),
      'retired': serializer.toJson<bool>(retired),
    };
  }

  ItemRow copyWith({
    int? id,
    String? sentence,
    String? author,
    String? licence,
    int? translationId,
    String? translation,
    String? translationAuthor,
    String? translationLicence,
    bool? retired,
  }) => ItemRow(
    id: id ?? this.id,
    sentence: sentence ?? this.sentence,
    author: author ?? this.author,
    licence: licence ?? this.licence,
    translationId: translationId ?? this.translationId,
    translation: translation ?? this.translation,
    translationAuthor: translationAuthor ?? this.translationAuthor,
    translationLicence: translationLicence ?? this.translationLicence,
    retired: retired ?? this.retired,
  );
  ItemRow copyWithCompanion(ItemsCompanion data) {
    return ItemRow(
      id: data.id.present ? data.id.value : this.id,
      sentence: data.sentence.present ? data.sentence.value : this.sentence,
      author: data.author.present ? data.author.value : this.author,
      licence: data.licence.present ? data.licence.value : this.licence,
      translationId: data.translationId.present
          ? data.translationId.value
          : this.translationId,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      translationAuthor: data.translationAuthor.present
          ? data.translationAuthor.value
          : this.translationAuthor,
      translationLicence: data.translationLicence.present
          ? data.translationLicence.value
          : this.translationLicence,
      retired: data.retired.present ? data.retired.value : this.retired,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemRow(')
          ..write('id: $id, ')
          ..write('sentence: $sentence, ')
          ..write('author: $author, ')
          ..write('licence: $licence, ')
          ..write('translationId: $translationId, ')
          ..write('translation: $translation, ')
          ..write('translationAuthor: $translationAuthor, ')
          ..write('translationLicence: $translationLicence, ')
          ..write('retired: $retired')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sentence,
    author,
    licence,
    translationId,
    translation,
    translationAuthor,
    translationLicence,
    retired,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemRow &&
          other.id == this.id &&
          other.sentence == this.sentence &&
          other.author == this.author &&
          other.licence == this.licence &&
          other.translationId == this.translationId &&
          other.translation == this.translation &&
          other.translationAuthor == this.translationAuthor &&
          other.translationLicence == this.translationLicence &&
          other.retired == this.retired);
}

class ItemsCompanion extends UpdateCompanion<ItemRow> {
  final Value<int> id;
  final Value<String> sentence;
  final Value<String> author;
  final Value<String> licence;
  final Value<int> translationId;
  final Value<String> translation;
  final Value<String> translationAuthor;
  final Value<String> translationLicence;
  final Value<bool> retired;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.sentence = const Value.absent(),
    this.author = const Value.absent(),
    this.licence = const Value.absent(),
    this.translationId = const Value.absent(),
    this.translation = const Value.absent(),
    this.translationAuthor = const Value.absent(),
    this.translationLicence = const Value.absent(),
    this.retired = const Value.absent(),
  });
  ItemsCompanion.insert({
    this.id = const Value.absent(),
    required String sentence,
    required String author,
    required String licence,
    required int translationId,
    required String translation,
    required String translationAuthor,
    required String translationLicence,
    required bool retired,
  }) : sentence = Value(sentence),
       author = Value(author),
       licence = Value(licence),
       translationId = Value(translationId),
       translation = Value(translation),
       translationAuthor = Value(translationAuthor),
       translationLicence = Value(translationLicence),
       retired = Value(retired);
  static Insertable<ItemRow> custom({
    Expression<int>? id,
    Expression<String>? sentence,
    Expression<String>? author,
    Expression<String>? licence,
    Expression<int>? translationId,
    Expression<String>? translation,
    Expression<String>? translationAuthor,
    Expression<String>? translationLicence,
    Expression<bool>? retired,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sentence != null) 'text': sentence,
      if (author != null) 'author': author,
      if (licence != null) 'licence': licence,
      if (translationId != null) 'translation_id': translationId,
      if (translation != null) 'translation': translation,
      if (translationAuthor != null) 'translation_author': translationAuthor,
      if (translationLicence != null) 'translation_licence': translationLicence,
      if (retired != null) 'retired': retired,
    });
  }

  ItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? sentence,
    Value<String>? author,
    Value<String>? licence,
    Value<int>? translationId,
    Value<String>? translation,
    Value<String>? translationAuthor,
    Value<String>? translationLicence,
    Value<bool>? retired,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      sentence: sentence ?? this.sentence,
      author: author ?? this.author,
      licence: licence ?? this.licence,
      translationId: translationId ?? this.translationId,
      translation: translation ?? this.translation,
      translationAuthor: translationAuthor ?? this.translationAuthor,
      translationLicence: translationLicence ?? this.translationLicence,
      retired: retired ?? this.retired,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sentence.present) {
      map['text'] = Variable<String>(sentence.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (licence.present) {
      map['licence'] = Variable<String>(licence.value);
    }
    if (translationId.present) {
      map['translation_id'] = Variable<int>(translationId.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (translationAuthor.present) {
      map['translation_author'] = Variable<String>(translationAuthor.value);
    }
    if (translationLicence.present) {
      map['translation_licence'] = Variable<String>(translationLicence.value);
    }
    if (retired.present) {
      map['retired'] = Variable<bool>(retired.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('sentence: $sentence, ')
          ..write('author: $author, ')
          ..write('licence: $licence, ')
          ..write('translationId: $translationId, ')
          ..write('translation: $translation, ')
          ..write('translationAuthor: $translationAuthor, ')
          ..write('translationLicence: $translationLicence, ')
          ..write('retired: $retired')
          ..write(')'))
        .toString();
  }
}

class $WordsTable extends Words with TableInfo<$WordsTable, WordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lemmaMeta = const VerificationMeta('lemma');
  @override
  late final GeneratedColumn<String> lemma = GeneratedColumn<String>(
    'lemma',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uposMeta = const VerificationMeta('upos');
  @override
  late final GeneratedColumn<String> upos = GeneratedColumn<String>(
    'upos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, lemma, upos, rank];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('lemma')) {
      context.handle(
        _lemmaMeta,
        lemma.isAcceptableOrUnknown(data['lemma']!, _lemmaMeta),
      );
    } else if (isInserting) {
      context.missing(_lemmaMeta);
    }
    if (data.containsKey('upos')) {
      context.handle(
        _uposMeta,
        upos.isAcceptableOrUnknown(data['upos']!, _uposMeta),
      );
    } else if (isInserting) {
      context.missing(_uposMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      lemma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma'],
      )!,
      upos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upos'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
    );
  }

  @override
  $WordsTable createAlias(String alias) {
    return $WordsTable(attachedDatabase, alias);
  }
}

class WordRow extends DataClass implements Insertable<WordRow> {
  final String id;
  final String lemma;
  final String upos;
  final int rank;
  const WordRow({
    required this.id,
    required this.lemma,
    required this.upos,
    required this.rank,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['lemma'] = Variable<String>(lemma);
    map['upos'] = Variable<String>(upos);
    map['rank'] = Variable<int>(rank);
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      id: Value(id),
      lemma: Value(lemma),
      upos: Value(upos),
      rank: Value(rank),
    );
  }

  factory WordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordRow(
      id: serializer.fromJson<String>(json['id']),
      lemma: serializer.fromJson<String>(json['lemma']),
      upos: serializer.fromJson<String>(json['upos']),
      rank: serializer.fromJson<int>(json['rank']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'lemma': serializer.toJson<String>(lemma),
      'upos': serializer.toJson<String>(upos),
      'rank': serializer.toJson<int>(rank),
    };
  }

  WordRow copyWith({String? id, String? lemma, String? upos, int? rank}) =>
      WordRow(
        id: id ?? this.id,
        lemma: lemma ?? this.lemma,
        upos: upos ?? this.upos,
        rank: rank ?? this.rank,
      );
  WordRow copyWithCompanion(WordsCompanion data) {
    return WordRow(
      id: data.id.present ? data.id.value : this.id,
      lemma: data.lemma.present ? data.lemma.value : this.lemma,
      upos: data.upos.present ? data.upos.value : this.upos,
      rank: data.rank.present ? data.rank.value : this.rank,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordRow(')
          ..write('id: $id, ')
          ..write('lemma: $lemma, ')
          ..write('upos: $upos, ')
          ..write('rank: $rank')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lemma, upos, rank);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordRow &&
          other.id == this.id &&
          other.lemma == this.lemma &&
          other.upos == this.upos &&
          other.rank == this.rank);
}

class WordsCompanion extends UpdateCompanion<WordRow> {
  final Value<String> id;
  final Value<String> lemma;
  final Value<String> upos;
  final Value<int> rank;
  final Value<int> rowid;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.lemma = const Value.absent(),
    this.upos = const Value.absent(),
    this.rank = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordsCompanion.insert({
    required String id,
    required String lemma,
    required String upos,
    required int rank,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       lemma = Value(lemma),
       upos = Value(upos),
       rank = Value(rank);
  static Insertable<WordRow> custom({
    Expression<String>? id,
    Expression<String>? lemma,
    Expression<String>? upos,
    Expression<int>? rank,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lemma != null) 'lemma': lemma,
      if (upos != null) 'upos': upos,
      if (rank != null) 'rank': rank,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordsCompanion copyWith({
    Value<String>? id,
    Value<String>? lemma,
    Value<String>? upos,
    Value<int>? rank,
    Value<int>? rowid,
  }) {
    return WordsCompanion(
      id: id ?? this.id,
      lemma: lemma ?? this.lemma,
      upos: upos ?? this.upos,
      rank: rank ?? this.rank,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (lemma.present) {
      map['lemma'] = Variable<String>(lemma.value);
    }
    if (upos.present) {
      map['upos'] = Variable<String>(upos.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('id: $id, ')
          ..write('lemma: $lemma, ')
          ..write('upos: $upos, ')
          ..write('rank: $rank, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TokensTable extends Tokens with TableInfo<$TokensTable, TokenRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TokensTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lengthMeta = const VerificationMeta('length');
  @override
  late final GeneratedColumn<int> length = GeneratedColumn<int>(
    'length',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _affixesMeta = const VerificationMeta(
    'affixes',
  );
  @override
  late final GeneratedColumn<String> affixes = GeneratedColumn<String>(
    'affixes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    n,
    start,
    length,
    wordId,
    affixes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'token';
  @override
  VerificationContext validateIntegrity(
    Insertable<TokenRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('length')) {
      context.handle(
        _lengthMeta,
        length.isAcceptableOrUnknown(data['length']!, _lengthMeta),
      );
    } else if (isInserting) {
      context.missing(_lengthMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    }
    if (data.containsKey('affixes')) {
      context.handle(
        _affixesMeta,
        affixes.isAcceptableOrUnknown(data['affixes']!, _affixesMeta),
      );
    } else if (isInserting) {
      context.missing(_affixesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId, n};
  @override
  TokenRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TokenRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start'],
      )!,
      length: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}length'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      ),
      affixes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}affixes'],
      )!,
    );
  }

  @override
  $TokensTable createAlias(String alias) {
    return $TokensTable(attachedDatabase, alias);
  }
}

class TokenRow extends DataClass implements Insertable<TokenRow> {
  final int itemId;
  final int n;
  final int start;
  final int length;
  final String? wordId;
  final String affixes;
  const TokenRow({
    required this.itemId,
    required this.n,
    required this.start,
    required this.length,
    this.wordId,
    required this.affixes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<int>(itemId);
    map['n'] = Variable<int>(n);
    map['start'] = Variable<int>(start);
    map['length'] = Variable<int>(length);
    if (!nullToAbsent || wordId != null) {
      map['word_id'] = Variable<String>(wordId);
    }
    map['affixes'] = Variable<String>(affixes);
    return map;
  }

  TokensCompanion toCompanion(bool nullToAbsent) {
    return TokensCompanion(
      itemId: Value(itemId),
      n: Value(n),
      start: Value(start),
      length: Value(length),
      wordId: wordId == null && nullToAbsent
          ? const Value.absent()
          : Value(wordId),
      affixes: Value(affixes),
    );
  }

  factory TokenRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TokenRow(
      itemId: serializer.fromJson<int>(json['itemId']),
      n: serializer.fromJson<int>(json['n']),
      start: serializer.fromJson<int>(json['start']),
      length: serializer.fromJson<int>(json['length']),
      wordId: serializer.fromJson<String?>(json['wordId']),
      affixes: serializer.fromJson<String>(json['affixes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<int>(itemId),
      'n': serializer.toJson<int>(n),
      'start': serializer.toJson<int>(start),
      'length': serializer.toJson<int>(length),
      'wordId': serializer.toJson<String?>(wordId),
      'affixes': serializer.toJson<String>(affixes),
    };
  }

  TokenRow copyWith({
    int? itemId,
    int? n,
    int? start,
    int? length,
    Value<String?> wordId = const Value.absent(),
    String? affixes,
  }) => TokenRow(
    itemId: itemId ?? this.itemId,
    n: n ?? this.n,
    start: start ?? this.start,
    length: length ?? this.length,
    wordId: wordId.present ? wordId.value : this.wordId,
    affixes: affixes ?? this.affixes,
  );
  TokenRow copyWithCompanion(TokensCompanion data) {
    return TokenRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      n: data.n.present ? data.n.value : this.n,
      start: data.start.present ? data.start.value : this.start,
      length: data.length.present ? data.length.value : this.length,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      affixes: data.affixes.present ? data.affixes.value : this.affixes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TokenRow(')
          ..write('itemId: $itemId, ')
          ..write('n: $n, ')
          ..write('start: $start, ')
          ..write('length: $length, ')
          ..write('wordId: $wordId, ')
          ..write('affixes: $affixes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, n, start, length, wordId, affixes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TokenRow &&
          other.itemId == this.itemId &&
          other.n == this.n &&
          other.start == this.start &&
          other.length == this.length &&
          other.wordId == this.wordId &&
          other.affixes == this.affixes);
}

class TokensCompanion extends UpdateCompanion<TokenRow> {
  final Value<int> itemId;
  final Value<int> n;
  final Value<int> start;
  final Value<int> length;
  final Value<String?> wordId;
  final Value<String> affixes;
  final Value<int> rowid;
  const TokensCompanion({
    this.itemId = const Value.absent(),
    this.n = const Value.absent(),
    this.start = const Value.absent(),
    this.length = const Value.absent(),
    this.wordId = const Value.absent(),
    this.affixes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TokensCompanion.insert({
    required int itemId,
    required int n,
    required int start,
    required int length,
    this.wordId = const Value.absent(),
    required String affixes,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       n = Value(n),
       start = Value(start),
       length = Value(length),
       affixes = Value(affixes);
  static Insertable<TokenRow> custom({
    Expression<int>? itemId,
    Expression<int>? n,
    Expression<int>? start,
    Expression<int>? length,
    Expression<String>? wordId,
    Expression<String>? affixes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (n != null) 'n': n,
      if (start != null) 'start': start,
      if (length != null) 'length': length,
      if (wordId != null) 'word_id': wordId,
      if (affixes != null) 'affixes': affixes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TokensCompanion copyWith({
    Value<int>? itemId,
    Value<int>? n,
    Value<int>? start,
    Value<int>? length,
    Value<String?>? wordId,
    Value<String>? affixes,
    Value<int>? rowid,
  }) {
    return TokensCompanion(
      itemId: itemId ?? this.itemId,
      n: n ?? this.n,
      start: start ?? this.start,
      length: length ?? this.length,
      wordId: wordId ?? this.wordId,
      affixes: affixes ?? this.affixes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (length.present) {
      map['length'] = Variable<int>(length.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (affixes.present) {
      map['affixes'] = Variable<String>(affixes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TokensCompanion(')
          ..write('itemId: $itemId, ')
          ..write('n: $n, ')
          ..write('start: $start, ')
          ..write('length: $length, ')
          ..write('wordId: $wordId, ')
          ..write('affixes: $affixes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnitsTable extends Units with TableInfo<$UnitsTable, UnitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, n, level, goal];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unit';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    } else if (isInserting) {
      context.missing(_goalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UnitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      )!,
    );
  }

  @override
  $UnitsTable createAlias(String alias) {
    return $UnitsTable(attachedDatabase, alias);
  }
}

class UnitRow extends DataClass implements Insertable<UnitRow> {
  final String id;
  final int n;
  final String level;
  final String goal;
  const UnitRow({
    required this.id,
    required this.n,
    required this.level,
    required this.goal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['n'] = Variable<int>(n);
    map['level'] = Variable<String>(level);
    map['goal'] = Variable<String>(goal);
    return map;
  }

  UnitsCompanion toCompanion(bool nullToAbsent) {
    return UnitsCompanion(
      id: Value(id),
      n: Value(n),
      level: Value(level),
      goal: Value(goal),
    );
  }

  factory UnitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnitRow(
      id: serializer.fromJson<String>(json['id']),
      n: serializer.fromJson<int>(json['n']),
      level: serializer.fromJson<String>(json['level']),
      goal: serializer.fromJson<String>(json['goal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'n': serializer.toJson<int>(n),
      'level': serializer.toJson<String>(level),
      'goal': serializer.toJson<String>(goal),
    };
  }

  UnitRow copyWith({String? id, int? n, String? level, String? goal}) =>
      UnitRow(
        id: id ?? this.id,
        n: n ?? this.n,
        level: level ?? this.level,
        goal: goal ?? this.goal,
      );
  UnitRow copyWithCompanion(UnitsCompanion data) {
    return UnitRow(
      id: data.id.present ? data.id.value : this.id,
      n: data.n.present ? data.n.value : this.n,
      level: data.level.present ? data.level.value : this.level,
      goal: data.goal.present ? data.goal.value : this.goal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnitRow(')
          ..write('id: $id, ')
          ..write('n: $n, ')
          ..write('level: $level, ')
          ..write('goal: $goal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, n, level, goal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnitRow &&
          other.id == this.id &&
          other.n == this.n &&
          other.level == this.level &&
          other.goal == this.goal);
}

class UnitsCompanion extends UpdateCompanion<UnitRow> {
  final Value<String> id;
  final Value<int> n;
  final Value<String> level;
  final Value<String> goal;
  final Value<int> rowid;
  const UnitsCompanion({
    this.id = const Value.absent(),
    this.n = const Value.absent(),
    this.level = const Value.absent(),
    this.goal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnitsCompanion.insert({
    required String id,
    required int n,
    required String level,
    required String goal,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       n = Value(n),
       level = Value(level),
       goal = Value(goal);
  static Insertable<UnitRow> custom({
    Expression<String>? id,
    Expression<int>? n,
    Expression<String>? level,
    Expression<String>? goal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (n != null) 'n': n,
      if (level != null) 'level': level,
      if (goal != null) 'goal': goal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnitsCompanion copyWith({
    Value<String>? id,
    Value<int>? n,
    Value<String>? level,
    Value<String>? goal,
    Value<int>? rowid,
  }) {
    return UnitsCompanion(
      id: id ?? this.id,
      n: n ?? this.n,
      level: level ?? this.level,
      goal: goal ?? this.goal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnitsCompanion(')
          ..write('id: $id, ')
          ..write('n: $n, ')
          ..write('level: $level, ')
          ..write('goal: $goal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StatementsTable extends Statements
    with TableInfo<$StatementsTable, StatementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StatementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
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
  static const VerificationMeta _statementMeta = const VerificationMeta(
    'statement',
  );
  @override
  late final GeneratedColumn<String> statement = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [unitId, n, statement];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'statement';
  @override
  VerificationContext validateIntegrity(
    Insertable<StatementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _statementMeta,
        statement.isAcceptableOrUnknown(data['text']!, _statementMeta),
      );
    } else if (isInserting) {
      context.missing(_statementMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {unitId, n};
  @override
  StatementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StatementRow(
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n'],
      )!,
      statement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
    );
  }

  @override
  $StatementsTable createAlias(String alias) {
    return $StatementsTable(attachedDatabase, alias);
  }
}

class StatementRow extends DataClass implements Insertable<StatementRow> {
  final String unitId;
  final int n;
  final String statement;
  const StatementRow({
    required this.unitId,
    required this.n,
    required this.statement,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['unit_id'] = Variable<String>(unitId);
    map['n'] = Variable<int>(n);
    map['text'] = Variable<String>(statement);
    return map;
  }

  StatementsCompanion toCompanion(bool nullToAbsent) {
    return StatementsCompanion(
      unitId: Value(unitId),
      n: Value(n),
      statement: Value(statement),
    );
  }

  factory StatementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StatementRow(
      unitId: serializer.fromJson<String>(json['unitId']),
      n: serializer.fromJson<int>(json['n']),
      statement: serializer.fromJson<String>(json['statement']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'unitId': serializer.toJson<String>(unitId),
      'n': serializer.toJson<int>(n),
      'statement': serializer.toJson<String>(statement),
    };
  }

  StatementRow copyWith({String? unitId, int? n, String? statement}) =>
      StatementRow(
        unitId: unitId ?? this.unitId,
        n: n ?? this.n,
        statement: statement ?? this.statement,
      );
  StatementRow copyWithCompanion(StatementsCompanion data) {
    return StatementRow(
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      n: data.n.present ? data.n.value : this.n,
      statement: data.statement.present ? data.statement.value : this.statement,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StatementRow(')
          ..write('unitId: $unitId, ')
          ..write('n: $n, ')
          ..write('statement: $statement')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(unitId, n, statement);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StatementRow &&
          other.unitId == this.unitId &&
          other.n == this.n &&
          other.statement == this.statement);
}

class StatementsCompanion extends UpdateCompanion<StatementRow> {
  final Value<String> unitId;
  final Value<int> n;
  final Value<String> statement;
  final Value<int> rowid;
  const StatementsCompanion({
    this.unitId = const Value.absent(),
    this.n = const Value.absent(),
    this.statement = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StatementsCompanion.insert({
    required String unitId,
    required int n,
    required String statement,
    this.rowid = const Value.absent(),
  }) : unitId = Value(unitId),
       n = Value(n),
       statement = Value(statement);
  static Insertable<StatementRow> custom({
    Expression<String>? unitId,
    Expression<int>? n,
    Expression<String>? statement,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (unitId != null) 'unit_id': unitId,
      if (n != null) 'n': n,
      if (statement != null) 'text': statement,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StatementsCompanion copyWith({
    Value<String>? unitId,
    Value<int>? n,
    Value<String>? statement,
    Value<int>? rowid,
  }) {
    return StatementsCompanion(
      unitId: unitId ?? this.unitId,
      n: n ?? this.n,
      statement: statement ?? this.statement,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (statement.present) {
      map['text'] = Variable<String>(statement.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StatementsCompanion(')
          ..write('unitId: $unitId, ')
          ..write('n: $n, ')
          ..write('statement: $statement, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnitItemsTable extends UnitItems
    with TableInfo<$UnitItemsTable, UnitItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnitItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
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
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [unitId, role, n, itemId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unit_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnitItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {unitId, role, n};
  @override
  UnitItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnitItemRow(
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
    );
  }

  @override
  $UnitItemsTable createAlias(String alias) {
    return $UnitItemsTable(attachedDatabase, alias);
  }
}

class UnitItemRow extends DataClass implements Insertable<UnitItemRow> {
  final String unitId;
  final String role;
  final int n;
  final int itemId;
  const UnitItemRow({
    required this.unitId,
    required this.role,
    required this.n,
    required this.itemId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['unit_id'] = Variable<String>(unitId);
    map['role'] = Variable<String>(role);
    map['n'] = Variable<int>(n);
    map['item_id'] = Variable<int>(itemId);
    return map;
  }

  UnitItemsCompanion toCompanion(bool nullToAbsent) {
    return UnitItemsCompanion(
      unitId: Value(unitId),
      role: Value(role),
      n: Value(n),
      itemId: Value(itemId),
    );
  }

  factory UnitItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnitItemRow(
      unitId: serializer.fromJson<String>(json['unitId']),
      role: serializer.fromJson<String>(json['role']),
      n: serializer.fromJson<int>(json['n']),
      itemId: serializer.fromJson<int>(json['itemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'unitId': serializer.toJson<String>(unitId),
      'role': serializer.toJson<String>(role),
      'n': serializer.toJson<int>(n),
      'itemId': serializer.toJson<int>(itemId),
    };
  }

  UnitItemRow copyWith({String? unitId, String? role, int? n, int? itemId}) =>
      UnitItemRow(
        unitId: unitId ?? this.unitId,
        role: role ?? this.role,
        n: n ?? this.n,
        itemId: itemId ?? this.itemId,
      );
  UnitItemRow copyWithCompanion(UnitItemsCompanion data) {
    return UnitItemRow(
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      role: data.role.present ? data.role.value : this.role,
      n: data.n.present ? data.n.value : this.n,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnitItemRow(')
          ..write('unitId: $unitId, ')
          ..write('role: $role, ')
          ..write('n: $n, ')
          ..write('itemId: $itemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(unitId, role, n, itemId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnitItemRow &&
          other.unitId == this.unitId &&
          other.role == this.role &&
          other.n == this.n &&
          other.itemId == this.itemId);
}

class UnitItemsCompanion extends UpdateCompanion<UnitItemRow> {
  final Value<String> unitId;
  final Value<String> role;
  final Value<int> n;
  final Value<int> itemId;
  final Value<int> rowid;
  const UnitItemsCompanion({
    this.unitId = const Value.absent(),
    this.role = const Value.absent(),
    this.n = const Value.absent(),
    this.itemId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnitItemsCompanion.insert({
    required String unitId,
    required String role,
    required int n,
    required int itemId,
    this.rowid = const Value.absent(),
  }) : unitId = Value(unitId),
       role = Value(role),
       n = Value(n),
       itemId = Value(itemId);
  static Insertable<UnitItemRow> custom({
    Expression<String>? unitId,
    Expression<String>? role,
    Expression<int>? n,
    Expression<int>? itemId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (unitId != null) 'unit_id': unitId,
      if (role != null) 'role': role,
      if (n != null) 'n': n,
      if (itemId != null) 'item_id': itemId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnitItemsCompanion copyWith({
    Value<String>? unitId,
    Value<String>? role,
    Value<int>? n,
    Value<int>? itemId,
    Value<int>? rowid,
  }) {
    return UnitItemsCompanion(
      unitId: unitId ?? this.unitId,
      role: role ?? this.role,
      n: n ?? this.n,
      itemId: itemId ?? this.itemId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnitItemsCompanion(')
          ..write('unitId: $unitId, ')
          ..write('role: $role, ')
          ..write('n: $n, ')
          ..write('itemId: $itemId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShelvesTable extends Shelves with TableInfo<$ShelvesTable, ShelfRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShelvesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, n, title];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shelf';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShelfRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShelfRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShelfRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
    );
  }

  @override
  $ShelvesTable createAlias(String alias) {
    return $ShelvesTable(attachedDatabase, alias);
  }
}

class ShelfRow extends DataClass implements Insertable<ShelfRow> {
  final String id;
  final int n;
  final String title;
  const ShelfRow({required this.id, required this.n, required this.title});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['n'] = Variable<int>(n);
    map['title'] = Variable<String>(title);
    return map;
  }

  ShelvesCompanion toCompanion(bool nullToAbsent) {
    return ShelvesCompanion(id: Value(id), n: Value(n), title: Value(title));
  }

  factory ShelfRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShelfRow(
      id: serializer.fromJson<String>(json['id']),
      n: serializer.fromJson<int>(json['n']),
      title: serializer.fromJson<String>(json['title']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'n': serializer.toJson<int>(n),
      'title': serializer.toJson<String>(title),
    };
  }

  ShelfRow copyWith({String? id, int? n, String? title}) =>
      ShelfRow(id: id ?? this.id, n: n ?? this.n, title: title ?? this.title);
  ShelfRow copyWithCompanion(ShelvesCompanion data) {
    return ShelfRow(
      id: data.id.present ? data.id.value : this.id,
      n: data.n.present ? data.n.value : this.n,
      title: data.title.present ? data.title.value : this.title,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShelfRow(')
          ..write('id: $id, ')
          ..write('n: $n, ')
          ..write('title: $title')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, n, title);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShelfRow &&
          other.id == this.id &&
          other.n == this.n &&
          other.title == this.title);
}

class ShelvesCompanion extends UpdateCompanion<ShelfRow> {
  final Value<String> id;
  final Value<int> n;
  final Value<String> title;
  final Value<int> rowid;
  const ShelvesCompanion({
    this.id = const Value.absent(),
    this.n = const Value.absent(),
    this.title = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShelvesCompanion.insert({
    required String id,
    required int n,
    required String title,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       n = Value(n),
       title = Value(title);
  static Insertable<ShelfRow> custom({
    Expression<String>? id,
    Expression<int>? n,
    Expression<String>? title,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (n != null) 'n': n,
      if (title != null) 'title': title,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShelvesCompanion copyWith({
    Value<String>? id,
    Value<int>? n,
    Value<String>? title,
    Value<int>? rowid,
  }) {
    return ShelvesCompanion(
      id: id ?? this.id,
      n: n ?? this.n,
      title: title ?? this.title,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShelvesCompanion(')
          ..write('id: $id, ')
          ..write('n: $n, ')
          ..write('title: $title, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShelfItemsTable extends ShelfItems
    with TableInfo<$ShelfItemsTable, ShelfItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShelfItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shelfIdMeta = const VerificationMeta(
    'shelfId',
  );
  @override
  late final GeneratedColumn<String> shelfId = GeneratedColumn<String>(
    'shelf_id',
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
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [shelfId, n, itemId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shelf_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShelfItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shelf_id')) {
      context.handle(
        _shelfIdMeta,
        shelfId.isAcceptableOrUnknown(data['shelf_id']!, _shelfIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shelfIdMeta);
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shelfId, n};
  @override
  ShelfItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShelfItemRow(
      shelfId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shelf_id'],
      )!,
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
    );
  }

  @override
  $ShelfItemsTable createAlias(String alias) {
    return $ShelfItemsTable(attachedDatabase, alias);
  }
}

class ShelfItemRow extends DataClass implements Insertable<ShelfItemRow> {
  final String shelfId;
  final int n;
  final int itemId;
  const ShelfItemRow({
    required this.shelfId,
    required this.n,
    required this.itemId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shelf_id'] = Variable<String>(shelfId);
    map['n'] = Variable<int>(n);
    map['item_id'] = Variable<int>(itemId);
    return map;
  }

  ShelfItemsCompanion toCompanion(bool nullToAbsent) {
    return ShelfItemsCompanion(
      shelfId: Value(shelfId),
      n: Value(n),
      itemId: Value(itemId),
    );
  }

  factory ShelfItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShelfItemRow(
      shelfId: serializer.fromJson<String>(json['shelfId']),
      n: serializer.fromJson<int>(json['n']),
      itemId: serializer.fromJson<int>(json['itemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shelfId': serializer.toJson<String>(shelfId),
      'n': serializer.toJson<int>(n),
      'itemId': serializer.toJson<int>(itemId),
    };
  }

  ShelfItemRow copyWith({String? shelfId, int? n, int? itemId}) => ShelfItemRow(
    shelfId: shelfId ?? this.shelfId,
    n: n ?? this.n,
    itemId: itemId ?? this.itemId,
  );
  ShelfItemRow copyWithCompanion(ShelfItemsCompanion data) {
    return ShelfItemRow(
      shelfId: data.shelfId.present ? data.shelfId.value : this.shelfId,
      n: data.n.present ? data.n.value : this.n,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShelfItemRow(')
          ..write('shelfId: $shelfId, ')
          ..write('n: $n, ')
          ..write('itemId: $itemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(shelfId, n, itemId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShelfItemRow &&
          other.shelfId == this.shelfId &&
          other.n == this.n &&
          other.itemId == this.itemId);
}

class ShelfItemsCompanion extends UpdateCompanion<ShelfItemRow> {
  final Value<String> shelfId;
  final Value<int> n;
  final Value<int> itemId;
  final Value<int> rowid;
  const ShelfItemsCompanion({
    this.shelfId = const Value.absent(),
    this.n = const Value.absent(),
    this.itemId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShelfItemsCompanion.insert({
    required String shelfId,
    required int n,
    required int itemId,
    this.rowid = const Value.absent(),
  }) : shelfId = Value(shelfId),
       n = Value(n),
       itemId = Value(itemId);
  static Insertable<ShelfItemRow> custom({
    Expression<String>? shelfId,
    Expression<int>? n,
    Expression<int>? itemId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shelfId != null) 'shelf_id': shelfId,
      if (n != null) 'n': n,
      if (itemId != null) 'item_id': itemId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShelfItemsCompanion copyWith({
    Value<String>? shelfId,
    Value<int>? n,
    Value<int>? itemId,
    Value<int>? rowid,
  }) {
    return ShelfItemsCompanion(
      shelfId: shelfId ?? this.shelfId,
      n: n ?? this.n,
      itemId: itemId ?? this.itemId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shelfId.present) {
      map['shelf_id'] = Variable<String>(shelfId.value);
    }
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShelfItemsCompanion(')
          ..write('shelfId: $shelfId, ')
          ..write('n: $n, ')
          ..write('itemId: $itemId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AliasesTable extends Aliases with TableInfo<$AliasesTable, AliasRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AliasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _oldIdMeta = const VerificationMeta('oldId');
  @override
  late final GeneratedColumn<int> oldId = GeneratedColumn<int>(
    'old_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [oldId, itemId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alias';
  @override
  VerificationContext validateIntegrity(
    Insertable<AliasRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('old_id')) {
      context.handle(
        _oldIdMeta,
        oldId.isAcceptableOrUnknown(data['old_id']!, _oldIdMeta),
      );
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {oldId};
  @override
  AliasRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AliasRow(
      oldId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}old_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
    );
  }

  @override
  $AliasesTable createAlias(String alias) {
    return $AliasesTable(attachedDatabase, alias);
  }
}

class AliasRow extends DataClass implements Insertable<AliasRow> {
  final int oldId;
  final int itemId;
  const AliasRow({required this.oldId, required this.itemId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['old_id'] = Variable<int>(oldId);
    map['item_id'] = Variable<int>(itemId);
    return map;
  }

  AliasesCompanion toCompanion(bool nullToAbsent) {
    return AliasesCompanion(oldId: Value(oldId), itemId: Value(itemId));
  }

  factory AliasRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AliasRow(
      oldId: serializer.fromJson<int>(json['oldId']),
      itemId: serializer.fromJson<int>(json['itemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'oldId': serializer.toJson<int>(oldId),
      'itemId': serializer.toJson<int>(itemId),
    };
  }

  AliasRow copyWith({int? oldId, int? itemId}) =>
      AliasRow(oldId: oldId ?? this.oldId, itemId: itemId ?? this.itemId);
  AliasRow copyWithCompanion(AliasesCompanion data) {
    return AliasRow(
      oldId: data.oldId.present ? data.oldId.value : this.oldId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AliasRow(')
          ..write('oldId: $oldId, ')
          ..write('itemId: $itemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(oldId, itemId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AliasRow &&
          other.oldId == this.oldId &&
          other.itemId == this.itemId);
}

class AliasesCompanion extends UpdateCompanion<AliasRow> {
  final Value<int> oldId;
  final Value<int> itemId;
  const AliasesCompanion({
    this.oldId = const Value.absent(),
    this.itemId = const Value.absent(),
  });
  AliasesCompanion.insert({
    this.oldId = const Value.absent(),
    required int itemId,
  }) : itemId = Value(itemId);
  static Insertable<AliasRow> custom({
    Expression<int>? oldId,
    Expression<int>? itemId,
  }) {
    return RawValuesInsertable({
      if (oldId != null) 'old_id': oldId,
      if (itemId != null) 'item_id': itemId,
    });
  }

  AliasesCompanion copyWith({Value<int>? oldId, Value<int>? itemId}) {
    return AliasesCompanion(
      oldId: oldId ?? this.oldId,
      itemId: itemId ?? this.itemId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (oldId.present) {
      map['old_id'] = Variable<int>(oldId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AliasesCompanion(')
          ..write('oldId: $oldId, ')
          ..write('itemId: $itemId')
          ..write(')'))
        .toString();
  }
}

abstract class _$CourseDatabase extends GeneratedDatabase {
  _$CourseDatabase(QueryExecutor e) : super(e);
  $CourseDatabaseManager get managers => $CourseDatabaseManager(this);
  late final $CourseMetaTable courseMeta = $CourseMetaTable(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $WordsTable words = $WordsTable(this);
  late final $TokensTable tokens = $TokensTable(this);
  late final $UnitsTable units = $UnitsTable(this);
  late final $StatementsTable statements = $StatementsTable(this);
  late final $UnitItemsTable unitItems = $UnitItemsTable(this);
  late final $ShelvesTable shelves = $ShelvesTable(this);
  late final $ShelfItemsTable shelfItems = $ShelfItemsTable(this);
  late final $AliasesTable aliases = $AliasesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    courseMeta,
    items,
    words,
    tokens,
    units,
    statements,
    unitItems,
    shelves,
    shelfItems,
    aliases,
  ];
}

typedef $$CourseMetaTableCreateCompanionBuilder = CourseMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$CourseMetaTableUpdateCompanionBuilder = CourseMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$CourseMetaTableFilterComposer
    extends Composer<_$CourseDatabase, $CourseMetaTable> {
  $$CourseMetaTableFilterComposer({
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

class $$CourseMetaTableOrderingComposer
    extends Composer<_$CourseDatabase, $CourseMetaTable> {
  $$CourseMetaTableOrderingComposer({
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

class $$CourseMetaTableAnnotationComposer
    extends Composer<_$CourseDatabase, $CourseMetaTable> {
  $$CourseMetaTableAnnotationComposer({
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

class $$CourseMetaTableTableManager
    extends
        RootTableManager<
          _$CourseDatabase,
          $CourseMetaTable,
          CourseMetaRow,
          $$CourseMetaTableFilterComposer,
          $$CourseMetaTableOrderingComposer,
          $$CourseMetaTableAnnotationComposer,
          $$CourseMetaTableCreateCompanionBuilder,
          $$CourseMetaTableUpdateCompanionBuilder,
          (
            CourseMetaRow,
            BaseReferences<_$CourseDatabase, $CourseMetaTable, CourseMetaRow>,
          ),
          CourseMetaRow,
          PrefetchHooks Function()
        > {
  $$CourseMetaTableTableManager(_$CourseDatabase db, $CourseMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CourseMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CourseMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CourseMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CourseMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => CourseMetaCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CourseMetaTable, CourseMetaRow>(table),
                  BaseReferences<
                    _$CourseDatabase,
                    $CourseMetaTable,
                    CourseMetaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CourseMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$CourseDatabase,
      $CourseMetaTable,
      CourseMetaRow,
      $$CourseMetaTableFilterComposer,
      $$CourseMetaTableOrderingComposer,
      $$CourseMetaTableAnnotationComposer,
      $$CourseMetaTableCreateCompanionBuilder,
      $$CourseMetaTableUpdateCompanionBuilder,
      (
        CourseMetaRow,
        BaseReferences<_$CourseDatabase, $CourseMetaTable, CourseMetaRow>,
      ),
      CourseMetaRow,
      PrefetchHooks Function()
    >;
typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  required String sentence,
  required String author,
  required String licence,
  required int translationId,
  required String translation,
  required String translationAuthor,
  required String translationLicence,
  required bool retired,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  Value<String> sentence,
  Value<String> author,
  Value<String> licence,
  Value<int> translationId,
  Value<String> translation,
  Value<String> translationAuthor,
  Value<String> translationLicence,
  Value<bool> retired,
});

class $$ItemsTableFilterComposer
    extends Composer<_$CourseDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licence => $composableBuilder(
    column: $table.licence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get translationId => $composableBuilder(
    column: $table.translationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationAuthor => $composableBuilder(
    column: $table.translationAuthor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationLicence => $composableBuilder(
    column: $table.translationLicence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get retired => $composableBuilder(
    column: $table.retired,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemsTableOrderingComposer
    extends Composer<_$CourseDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licence => $composableBuilder(
    column: $table.licence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get translationId => $composableBuilder(
    column: $table.translationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationAuthor => $composableBuilder(
    column: $table.translationAuthor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationLicence => $composableBuilder(
    column: $table.translationLicence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get retired => $composableBuilder(
    column: $table.retired,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$CourseDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sentence =>
      $composableBuilder(column: $table.sentence, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get licence =>
      $composableBuilder(column: $table.licence, builder: (column) => column);

  GeneratedColumn<int> get translationId => $composableBuilder(
    column: $table.translationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translationAuthor => $composableBuilder(
    column: $table.translationAuthor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translationLicence => $composableBuilder(
    column: $table.translationLicence,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get retired =>
      $composableBuilder(column: $table.retired, builder: (column) => column);
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$CourseDatabase,
          $ItemsTable,
          ItemRow,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (ItemRow, BaseReferences<_$CourseDatabase, $ItemsTable, ItemRow>),
          ItemRow,
          PrefetchHooks Function()
        > {
  $$ItemsTableTableManager(_$CourseDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sentence = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> licence = const Value.absent(),
                Value<int> translationId = const Value.absent(),
                Value<String> translation = const Value.absent(),
                Value<String> translationAuthor = const Value.absent(),
                Value<String> translationLicence = const Value.absent(),
                Value<bool> retired = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                sentence: sentence,
                author: author,
                licence: licence,
                translationId: translationId,
                translation: translation,
                translationAuthor: translationAuthor,
                translationLicence: translationLicence,
                retired: retired,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sentence,
                required String author,
                required String licence,
                required int translationId,
                required String translation,
                required String translationAuthor,
                required String translationLicence,
                required bool retired,
              }) => ItemsCompanion.insert(
                id: id,
                sentence: sentence,
                author: author,
                licence: licence,
                translationId: translationId,
                translation: translation,
                translationAuthor: translationAuthor,
                translationLicence: translationLicence,
                retired: retired,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsTable, ItemRow>(table),
                  BaseReferences<_$CourseDatabase, $ItemsTable, ItemRow>(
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

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourseDatabase,
      $ItemsTable,
      ItemRow,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (ItemRow, BaseReferences<_$CourseDatabase, $ItemsTable, ItemRow>),
      ItemRow,
      PrefetchHooks Function()
    >;
typedef $$WordsTableCreateCompanionBuilder = WordsCompanion Function({
  required String id,
  required String lemma,
  required String upos,
  required int rank,
  Value<int> rowid,
});
typedef $$WordsTableUpdateCompanionBuilder = WordsCompanion Function({
  Value<String> id,
  Value<String> lemma,
  Value<String> upos,
  Value<int> rank,
  Value<int> rowid,
});

class $$WordsTableFilterComposer
    extends Composer<_$CourseDatabase, $WordsTable> {
  $$WordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get upos => $composableBuilder(
    column: $table.upos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordsTableOrderingComposer
    extends Composer<_$CourseDatabase, $WordsTable> {
  $$WordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get upos => $composableBuilder(
    column: $table.upos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordsTableAnnotationComposer
    extends Composer<_$CourseDatabase, $WordsTable> {
  $$WordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lemma =>
      $composableBuilder(column: $table.lemma, builder: (column) => column);

  GeneratedColumn<String> get upos =>
      $composableBuilder(column: $table.upos, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);
}

class $$WordsTableTableManager
    extends
        RootTableManager<
          _$CourseDatabase,
          $WordsTable,
          WordRow,
          $$WordsTableFilterComposer,
          $$WordsTableOrderingComposer,
          $$WordsTableAnnotationComposer,
          $$WordsTableCreateCompanionBuilder,
          $$WordsTableUpdateCompanionBuilder,
          (WordRow, BaseReferences<_$CourseDatabase, $WordsTable, WordRow>),
          WordRow,
          PrefetchHooks Function()
        > {
  $$WordsTableTableManager(_$CourseDatabase db, $WordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> lemma = const Value.absent(),
                Value<String> upos = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion(
                id: id,
                lemma: lemma,
                upos: upos,
                rank: rank,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String lemma,
                required String upos,
                required int rank,
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion.insert(
                id: id,
                lemma: lemma,
                upos: upos,
                rank: rank,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordsTable, WordRow>(table),
                  BaseReferences<_$CourseDatabase, $WordsTable, WordRow>(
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

typedef $$WordsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourseDatabase,
      $WordsTable,
      WordRow,
      $$WordsTableFilterComposer,
      $$WordsTableOrderingComposer,
      $$WordsTableAnnotationComposer,
      $$WordsTableCreateCompanionBuilder,
      $$WordsTableUpdateCompanionBuilder,
      (WordRow, BaseReferences<_$CourseDatabase, $WordsTable, WordRow>),
      WordRow,
      PrefetchHooks Function()
    >;
typedef $$TokensTableCreateCompanionBuilder = TokensCompanion Function({
  required int itemId,
  required int n,
  required int start,
  required int length,
  Value<String?> wordId,
  required String affixes,
  Value<int> rowid,
});
typedef $$TokensTableUpdateCompanionBuilder = TokensCompanion Function({
  Value<int> itemId,
  Value<int> n,
  Value<int> start,
  Value<int> length,
  Value<String?> wordId,
  Value<String> affixes,
  Value<int> rowid,
});

class $$TokensTableFilterComposer
    extends Composer<_$CourseDatabase, $TokensTable> {
  $$TokensTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get affixes => $composableBuilder(
    column: $table.affixes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TokensTableOrderingComposer
    extends Composer<_$CourseDatabase, $TokensTable> {
  $$TokensTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get affixes => $composableBuilder(
    column: $table.affixes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TokensTableAnnotationComposer
    extends Composer<_$CourseDatabase, $TokensTable> {
  $$TokensTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get length =>
      $composableBuilder(column: $table.length, builder: (column) => column);

  GeneratedColumn<String> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<String> get affixes =>
      $composableBuilder(column: $table.affixes, builder: (column) => column);
}

class $$TokensTableTableManager
    extends
        RootTableManager<
          _$CourseDatabase,
          $TokensTable,
          TokenRow,
          $$TokensTableFilterComposer,
          $$TokensTableOrderingComposer,
          $$TokensTableAnnotationComposer,
          $$TokensTableCreateCompanionBuilder,
          $$TokensTableUpdateCompanionBuilder,
          (TokenRow, BaseReferences<_$CourseDatabase, $TokensTable, TokenRow>),
          TokenRow,
          PrefetchHooks Function()
        > {
  $$TokensTableTableManager(_$CourseDatabase db, $TokensTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TokensTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TokensTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TokensTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> itemId = const Value.absent(),
                Value<int> n = const Value.absent(),
                Value<int> start = const Value.absent(),
                Value<int> length = const Value.absent(),
                Value<String?> wordId = const Value.absent(),
                Value<String> affixes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TokensCompanion(
                itemId: itemId,
                n: n,
                start: start,
                length: length,
                wordId: wordId,
                affixes: affixes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int itemId,
                required int n,
                required int start,
                required int length,
                Value<String?> wordId = const Value.absent(),
                required String affixes,
                Value<int> rowid = const Value.absent(),
              }) => TokensCompanion.insert(
                itemId: itemId,
                n: n,
                start: start,
                length: length,
                wordId: wordId,
                affixes: affixes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TokensTable, TokenRow>(table),
                  BaseReferences<_$CourseDatabase, $TokensTable, TokenRow>(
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

typedef $$TokensTableProcessedTableManager =
    ProcessedTableManager<
      _$CourseDatabase,
      $TokensTable,
      TokenRow,
      $$TokensTableFilterComposer,
      $$TokensTableOrderingComposer,
      $$TokensTableAnnotationComposer,
      $$TokensTableCreateCompanionBuilder,
      $$TokensTableUpdateCompanionBuilder,
      (TokenRow, BaseReferences<_$CourseDatabase, $TokensTable, TokenRow>),
      TokenRow,
      PrefetchHooks Function()
    >;
typedef $$UnitsTableCreateCompanionBuilder = UnitsCompanion Function({
  required String id,
  required int n,
  required String level,
  required String goal,
  Value<int> rowid,
});
typedef $$UnitsTableUpdateCompanionBuilder = UnitsCompanion Function({
  Value<String> id,
  Value<int> n,
  Value<String> level,
  Value<String> goal,
  Value<int> rowid,
});

class $$UnitsTableFilterComposer
    extends Composer<_$CourseDatabase, $UnitsTable> {
  $$UnitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnitsTableOrderingComposer
    extends Composer<_$CourseDatabase, $UnitsTable> {
  $$UnitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnitsTableAnnotationComposer
    extends Composer<_$CourseDatabase, $UnitsTable> {
  $$UnitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);
}

class $$UnitsTableTableManager
    extends
        RootTableManager<
          _$CourseDatabase,
          $UnitsTable,
          UnitRow,
          $$UnitsTableFilterComposer,
          $$UnitsTableOrderingComposer,
          $$UnitsTableAnnotationComposer,
          $$UnitsTableCreateCompanionBuilder,
          $$UnitsTableUpdateCompanionBuilder,
          (UnitRow, BaseReferences<_$CourseDatabase, $UnitsTable, UnitRow>),
          UnitRow,
          PrefetchHooks Function()
        > {
  $$UnitsTableTableManager(_$CourseDatabase db, $UnitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> n = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> goal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitsCompanion(
                id: id,
                n: n,
                level: level,
                goal: goal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int n,
                required String level,
                required String goal,
                Value<int> rowid = const Value.absent(),
              }) => UnitsCompanion.insert(
                id: id,
                n: n,
                level: level,
                goal: goal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UnitsTable, UnitRow>(table),
                  BaseReferences<_$CourseDatabase, $UnitsTable, UnitRow>(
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

typedef $$UnitsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourseDatabase,
      $UnitsTable,
      UnitRow,
      $$UnitsTableFilterComposer,
      $$UnitsTableOrderingComposer,
      $$UnitsTableAnnotationComposer,
      $$UnitsTableCreateCompanionBuilder,
      $$UnitsTableUpdateCompanionBuilder,
      (UnitRow, BaseReferences<_$CourseDatabase, $UnitsTable, UnitRow>),
      UnitRow,
      PrefetchHooks Function()
    >;
typedef $$StatementsTableCreateCompanionBuilder = StatementsCompanion Function({
  required String unitId,
  required int n,
  required String statement,
  Value<int> rowid,
});
typedef $$StatementsTableUpdateCompanionBuilder = StatementsCompanion Function({
  Value<String> unitId,
  Value<int> n,
  Value<String> statement,
  Value<int> rowid,
});

class $$StatementsTableFilterComposer
    extends Composer<_$CourseDatabase, $StatementsTable> {
  $$StatementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statement => $composableBuilder(
    column: $table.statement,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StatementsTableOrderingComposer
    extends Composer<_$CourseDatabase, $StatementsTable> {
  $$StatementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statement => $composableBuilder(
    column: $table.statement,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StatementsTableAnnotationComposer
    extends Composer<_$CourseDatabase, $StatementsTable> {
  $$StatementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<String> get statement =>
      $composableBuilder(column: $table.statement, builder: (column) => column);
}

class $$StatementsTableTableManager
    extends
        RootTableManager<
          _$CourseDatabase,
          $StatementsTable,
          StatementRow,
          $$StatementsTableFilterComposer,
          $$StatementsTableOrderingComposer,
          $$StatementsTableAnnotationComposer,
          $$StatementsTableCreateCompanionBuilder,
          $$StatementsTableUpdateCompanionBuilder,
          (
            StatementRow,
            BaseReferences<_$CourseDatabase, $StatementsTable, StatementRow>,
          ),
          StatementRow,
          PrefetchHooks Function()
        > {
  $$StatementsTableTableManager(_$CourseDatabase db, $StatementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StatementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StatementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StatementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> unitId = const Value.absent(),
                Value<int> n = const Value.absent(),
                Value<String> statement = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StatementsCompanion(
                unitId: unitId,
                n: n,
                statement: statement,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String unitId,
                required int n,
                required String statement,
                Value<int> rowid = const Value.absent(),
              }) => StatementsCompanion.insert(
                unitId: unitId,
                n: n,
                statement: statement,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StatementsTable, StatementRow>(table),
                  BaseReferences<
                    _$CourseDatabase,
                    $StatementsTable,
                    StatementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StatementsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourseDatabase,
      $StatementsTable,
      StatementRow,
      $$StatementsTableFilterComposer,
      $$StatementsTableOrderingComposer,
      $$StatementsTableAnnotationComposer,
      $$StatementsTableCreateCompanionBuilder,
      $$StatementsTableUpdateCompanionBuilder,
      (
        StatementRow,
        BaseReferences<_$CourseDatabase, $StatementsTable, StatementRow>,
      ),
      StatementRow,
      PrefetchHooks Function()
    >;
typedef $$UnitItemsTableCreateCompanionBuilder = UnitItemsCompanion Function({
  required String unitId,
  required String role,
  required int n,
  required int itemId,
  Value<int> rowid,
});
typedef $$UnitItemsTableUpdateCompanionBuilder = UnitItemsCompanion Function({
  Value<String> unitId,
  Value<String> role,
  Value<int> n,
  Value<int> itemId,
  Value<int> rowid,
});

class $$UnitItemsTableFilterComposer
    extends Composer<_$CourseDatabase, $UnitItemsTable> {
  $$UnitItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnitItemsTableOrderingComposer
    extends Composer<_$CourseDatabase, $UnitItemsTable> {
  $$UnitItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnitItemsTableAnnotationComposer
    extends Composer<_$CourseDatabase, $UnitItemsTable> {
  $$UnitItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);
}

class $$UnitItemsTableTableManager
    extends
        RootTableManager<
          _$CourseDatabase,
          $UnitItemsTable,
          UnitItemRow,
          $$UnitItemsTableFilterComposer,
          $$UnitItemsTableOrderingComposer,
          $$UnitItemsTableAnnotationComposer,
          $$UnitItemsTableCreateCompanionBuilder,
          $$UnitItemsTableUpdateCompanionBuilder,
          (
            UnitItemRow,
            BaseReferences<_$CourseDatabase, $UnitItemsTable, UnitItemRow>,
          ),
          UnitItemRow,
          PrefetchHooks Function()
        > {
  $$UnitItemsTableTableManager(_$CourseDatabase db, $UnitItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnitItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnitItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnitItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> unitId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> n = const Value.absent(),
                Value<int> itemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitItemsCompanion(
                unitId: unitId,
                role: role,
                n: n,
                itemId: itemId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String unitId,
                required String role,
                required int n,
                required int itemId,
                Value<int> rowid = const Value.absent(),
              }) => UnitItemsCompanion.insert(
                unitId: unitId,
                role: role,
                n: n,
                itemId: itemId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UnitItemsTable, UnitItemRow>(table),
                  BaseReferences<
                    _$CourseDatabase,
                    $UnitItemsTable,
                    UnitItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnitItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourseDatabase,
      $UnitItemsTable,
      UnitItemRow,
      $$UnitItemsTableFilterComposer,
      $$UnitItemsTableOrderingComposer,
      $$UnitItemsTableAnnotationComposer,
      $$UnitItemsTableCreateCompanionBuilder,
      $$UnitItemsTableUpdateCompanionBuilder,
      (
        UnitItemRow,
        BaseReferences<_$CourseDatabase, $UnitItemsTable, UnitItemRow>,
      ),
      UnitItemRow,
      PrefetchHooks Function()
    >;
typedef $$ShelvesTableCreateCompanionBuilder = ShelvesCompanion Function({
  required String id,
  required int n,
  required String title,
  Value<int> rowid,
});
typedef $$ShelvesTableUpdateCompanionBuilder = ShelvesCompanion Function({
  Value<String> id,
  Value<int> n,
  Value<String> title,
  Value<int> rowid,
});

class $$ShelvesTableFilterComposer
    extends Composer<_$CourseDatabase, $ShelvesTable> {
  $$ShelvesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShelvesTableOrderingComposer
    extends Composer<_$CourseDatabase, $ShelvesTable> {
  $$ShelvesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShelvesTableAnnotationComposer
    extends Composer<_$CourseDatabase, $ShelvesTable> {
  $$ShelvesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);
}

class $$ShelvesTableTableManager
    extends
        RootTableManager<
          _$CourseDatabase,
          $ShelvesTable,
          ShelfRow,
          $$ShelvesTableFilterComposer,
          $$ShelvesTableOrderingComposer,
          $$ShelvesTableAnnotationComposer,
          $$ShelvesTableCreateCompanionBuilder,
          $$ShelvesTableUpdateCompanionBuilder,
          (ShelfRow, BaseReferences<_$CourseDatabase, $ShelvesTable, ShelfRow>),
          ShelfRow,
          PrefetchHooks Function()
        > {
  $$ShelvesTableTableManager(_$CourseDatabase db, $ShelvesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShelvesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShelvesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShelvesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> n = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ShelvesCompanion(id: id, n: n, title: title, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required int n,
                required String title,
                Value<int> rowid = const Value.absent(),
              }) => ShelvesCompanion.insert(
                id: id,
                n: n,
                title: title,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShelvesTable, ShelfRow>(table),
                  BaseReferences<_$CourseDatabase, $ShelvesTable, ShelfRow>(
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

typedef $$ShelvesTableProcessedTableManager =
    ProcessedTableManager<
      _$CourseDatabase,
      $ShelvesTable,
      ShelfRow,
      $$ShelvesTableFilterComposer,
      $$ShelvesTableOrderingComposer,
      $$ShelvesTableAnnotationComposer,
      $$ShelvesTableCreateCompanionBuilder,
      $$ShelvesTableUpdateCompanionBuilder,
      (ShelfRow, BaseReferences<_$CourseDatabase, $ShelvesTable, ShelfRow>),
      ShelfRow,
      PrefetchHooks Function()
    >;
typedef $$ShelfItemsTableCreateCompanionBuilder = ShelfItemsCompanion Function({
  required String shelfId,
  required int n,
  required int itemId,
  Value<int> rowid,
});
typedef $$ShelfItemsTableUpdateCompanionBuilder = ShelfItemsCompanion Function({
  Value<String> shelfId,
  Value<int> n,
  Value<int> itemId,
  Value<int> rowid,
});

class $$ShelfItemsTableFilterComposer
    extends Composer<_$CourseDatabase, $ShelfItemsTable> {
  $$ShelfItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shelfId => $composableBuilder(
    column: $table.shelfId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShelfItemsTableOrderingComposer
    extends Composer<_$CourseDatabase, $ShelfItemsTable> {
  $$ShelfItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shelfId => $composableBuilder(
    column: $table.shelfId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShelfItemsTableAnnotationComposer
    extends Composer<_$CourseDatabase, $ShelfItemsTable> {
  $$ShelfItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shelfId =>
      $composableBuilder(column: $table.shelfId, builder: (column) => column);

  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);
}

class $$ShelfItemsTableTableManager
    extends
        RootTableManager<
          _$CourseDatabase,
          $ShelfItemsTable,
          ShelfItemRow,
          $$ShelfItemsTableFilterComposer,
          $$ShelfItemsTableOrderingComposer,
          $$ShelfItemsTableAnnotationComposer,
          $$ShelfItemsTableCreateCompanionBuilder,
          $$ShelfItemsTableUpdateCompanionBuilder,
          (
            ShelfItemRow,
            BaseReferences<_$CourseDatabase, $ShelfItemsTable, ShelfItemRow>,
          ),
          ShelfItemRow,
          PrefetchHooks Function()
        > {
  $$ShelfItemsTableTableManager(_$CourseDatabase db, $ShelfItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShelfItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShelfItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShelfItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shelfId = const Value.absent(),
                Value<int> n = const Value.absent(),
                Value<int> itemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShelfItemsCompanion(
                shelfId: shelfId,
                n: n,
                itemId: itemId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shelfId,
                required int n,
                required int itemId,
                Value<int> rowid = const Value.absent(),
              }) => ShelfItemsCompanion.insert(
                shelfId: shelfId,
                n: n,
                itemId: itemId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShelfItemsTable, ShelfItemRow>(table),
                  BaseReferences<
                    _$CourseDatabase,
                    $ShelfItemsTable,
                    ShelfItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShelfItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourseDatabase,
      $ShelfItemsTable,
      ShelfItemRow,
      $$ShelfItemsTableFilterComposer,
      $$ShelfItemsTableOrderingComposer,
      $$ShelfItemsTableAnnotationComposer,
      $$ShelfItemsTableCreateCompanionBuilder,
      $$ShelfItemsTableUpdateCompanionBuilder,
      (
        ShelfItemRow,
        BaseReferences<_$CourseDatabase, $ShelfItemsTable, ShelfItemRow>,
      ),
      ShelfItemRow,
      PrefetchHooks Function()
    >;
typedef $$AliasesTableCreateCompanionBuilder = AliasesCompanion Function({
  Value<int> oldId,
  required int itemId,
});
typedef $$AliasesTableUpdateCompanionBuilder = AliasesCompanion Function({
  Value<int> oldId,
  Value<int> itemId,
});

class $$AliasesTableFilterComposer
    extends Composer<_$CourseDatabase, $AliasesTable> {
  $$AliasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get oldId => $composableBuilder(
    column: $table.oldId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AliasesTableOrderingComposer
    extends Composer<_$CourseDatabase, $AliasesTable> {
  $$AliasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get oldId => $composableBuilder(
    column: $table.oldId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AliasesTableAnnotationComposer
    extends Composer<_$CourseDatabase, $AliasesTable> {
  $$AliasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get oldId =>
      $composableBuilder(column: $table.oldId, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);
}

class $$AliasesTableTableManager
    extends
        RootTableManager<
          _$CourseDatabase,
          $AliasesTable,
          AliasRow,
          $$AliasesTableFilterComposer,
          $$AliasesTableOrderingComposer,
          $$AliasesTableAnnotationComposer,
          $$AliasesTableCreateCompanionBuilder,
          $$AliasesTableUpdateCompanionBuilder,
          (AliasRow, BaseReferences<_$CourseDatabase, $AliasesTable, AliasRow>),
          AliasRow,
          PrefetchHooks Function()
        > {
  $$AliasesTableTableManager(_$CourseDatabase db, $AliasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AliasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AliasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AliasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> oldId = const Value.absent(),
            Value<int> itemId = const Value.absent(),
          }) => AliasesCompanion(oldId: oldId, itemId: itemId),
          createCompanionCallback: ({
            Value<int> oldId = const Value.absent(),
            required int itemId,
          }) => AliasesCompanion.insert(oldId: oldId, itemId: itemId),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AliasesTable, AliasRow>(table),
                  BaseReferences<_$CourseDatabase, $AliasesTable, AliasRow>(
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

typedef $$AliasesTableProcessedTableManager =
    ProcessedTableManager<
      _$CourseDatabase,
      $AliasesTable,
      AliasRow,
      $$AliasesTableFilterComposer,
      $$AliasesTableOrderingComposer,
      $$AliasesTableAnnotationComposer,
      $$AliasesTableCreateCompanionBuilder,
      $$AliasesTableUpdateCompanionBuilder,
      (AliasRow, BaseReferences<_$CourseDatabase, $AliasesTable, AliasRow>),
      AliasRow,
      PrefetchHooks Function()
    >;

class $CourseDatabaseManager {
  final _$CourseDatabase _db;
  $CourseDatabaseManager(this._db);
  $$CourseMetaTableTableManager get courseMeta =>
      $$CourseMetaTableTableManager(_db, _db.courseMeta);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$TokensTableTableManager get tokens =>
      $$TokensTableTableManager(_db, _db.tokens);
  $$UnitsTableTableManager get units =>
      $$UnitsTableTableManager(_db, _db.units);
  $$StatementsTableTableManager get statements =>
      $$StatementsTableTableManager(_db, _db.statements);
  $$UnitItemsTableTableManager get unitItems =>
      $$UnitItemsTableTableManager(_db, _db.unitItems);
  $$ShelvesTableTableManager get shelves =>
      $$ShelvesTableTableManager(_db, _db.shelves);
  $$ShelfItemsTableTableManager get shelfItems =>
      $$ShelfItemsTableTableManager(_db, _db.shelfItems);
  $$AliasesTableTableManager get aliases =>
      $$AliasesTableTableManager(_db, _db.aliases);
}
