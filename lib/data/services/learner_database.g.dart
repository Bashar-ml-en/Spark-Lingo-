// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'learner_database.dart';

// ignore_for_file: type=lint
class $ReviewLogsTable extends ReviewLogs
    with TableInfo<$ReviewLogsTable, ReviewLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMsMeta = const VerificationMeta('atMs');
  @override
  late final GeneratedColumn<int> atMs = GeneratedColumn<int>(
    'at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinutesMeta = const VerificationMeta(
    'utcOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMinutes = GeneratedColumn<int>(
    'utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstTryCorrectMeta = const VerificationMeta(
    'firstTryCorrect',
  );
  @override
  late final GeneratedColumn<bool> firstTryCorrect = GeneratedColumn<bool>(
    'first_try_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("first_try_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _retriedMeta = const VerificationMeta(
    'retried',
  );
  @override
  late final GeneratedColumn<bool> retried = GeneratedColumn<bool>(
    'retried',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("retried" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hintUsedMeta = const VerificationMeta(
    'hintUsed',
  );
  @override
  late final GeneratedColumn<bool> hintUsed = GeneratedColumn<bool>(
    'hint_used',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hint_used" IN (0, 1))',
    ),
  );
  static const VerificationMeta _revealedMeta = const VerificationMeta(
    'revealed',
  );
  @override
  late final GeneratedColumn<bool> revealed = GeneratedColumn<bool>(
    'revealed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("revealed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _skippedMeta = const VerificationMeta(
    'skipped',
  );
  @override
  late final GeneratedColumn<bool> skipped = GeneratedColumn<bool>(
    'skipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("skipped" IN (0, 1))',
    ),
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<String> grade = GeneratedColumn<String>(
    'grade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _responseTimeMsMeta = const VerificationMeta(
    'responseTimeMs',
  );
  @override
  late final GeneratedColumn<int> responseTimeMs = GeneratedColumn<int>(
    'response_time_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    courseId,
    itemId,
    atMs,
    utcOffsetMinutes,
    format,
    firstTryCorrect,
    retried,
    hintUsed,
    revealed,
    skipped,
    grade,
    responseTimeMs,
    pendingSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('at_ms')) {
      context.handle(
        _atMsMeta,
        atMs.isAcceptableOrUnknown(data['at_ms']!, _atMsMeta),
      );
    } else if (isInserting) {
      context.missing(_atMsMeta);
    }
    if (data.containsKey('utc_offset_minutes')) {
      context.handle(
        _utcOffsetMinutesMeta,
        utcOffsetMinutes.isAcceptableOrUnknown(
          data['utc_offset_minutes']!,
          _utcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinutesMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('first_try_correct')) {
      context.handle(
        _firstTryCorrectMeta,
        firstTryCorrect.isAcceptableOrUnknown(
          data['first_try_correct']!,
          _firstTryCorrectMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstTryCorrectMeta);
    }
    if (data.containsKey('retried')) {
      context.handle(
        _retriedMeta,
        retried.isAcceptableOrUnknown(data['retried']!, _retriedMeta),
      );
    } else if (isInserting) {
      context.missing(_retriedMeta);
    }
    if (data.containsKey('hint_used')) {
      context.handle(
        _hintUsedMeta,
        hintUsed.isAcceptableOrUnknown(data['hint_used']!, _hintUsedMeta),
      );
    } else if (isInserting) {
      context.missing(_hintUsedMeta);
    }
    if (data.containsKey('revealed')) {
      context.handle(
        _revealedMeta,
        revealed.isAcceptableOrUnknown(data['revealed']!, _revealedMeta),
      );
    } else if (isInserting) {
      context.missing(_revealedMeta);
    }
    if (data.containsKey('skipped')) {
      context.handle(
        _skippedMeta,
        skipped.isAcceptableOrUnknown(data['skipped']!, _skippedMeta),
      );
    } else if (isInserting) {
      context.missing(_skippedMeta);
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    }
    if (data.containsKey('response_time_ms')) {
      context.handle(
        _responseTimeMsMeta,
        responseTimeMs.isAcceptableOrUnknown(
          data['response_time_ms']!,
          _responseTimeMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_responseTimeMsMeta);
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      atMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_ms'],
      )!,
      utcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_minutes'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      firstTryCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}first_try_correct'],
      )!,
      retried: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}retried'],
      )!,
      hintUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hint_used'],
      )!,
      revealed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}revealed'],
      )!,
      skipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}skipped'],
      )!,
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade'],
      ),
      responseTimeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}response_time_ms'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
    );
  }

  @override
  $ReviewLogsTable createAlias(String alias) {
    return $ReviewLogsTable(attachedDatabase, alias);
  }
}

class ReviewLogRow extends DataClass implements Insertable<ReviewLogRow> {
  final String id;
  final String courseId;
  final String itemId;
  final int atMs;
  final int utcOffsetMinutes;
  final String format;
  final bool firstTryCorrect;
  final bool retried;
  final bool hintUsed;
  final bool revealed;
  final bool skipped;
  final String? grade;
  final int responseTimeMs;
  final bool pendingSync;
  const ReviewLogRow({
    required this.id,
    required this.courseId,
    required this.itemId,
    required this.atMs,
    required this.utcOffsetMinutes,
    required this.format,
    required this.firstTryCorrect,
    required this.retried,
    required this.hintUsed,
    required this.revealed,
    required this.skipped,
    this.grade,
    required this.responseTimeMs,
    required this.pendingSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['course_id'] = Variable<String>(courseId);
    map['item_id'] = Variable<String>(itemId);
    map['at_ms'] = Variable<int>(atMs);
    map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes);
    map['format'] = Variable<String>(format);
    map['first_try_correct'] = Variable<bool>(firstTryCorrect);
    map['retried'] = Variable<bool>(retried);
    map['hint_used'] = Variable<bool>(hintUsed);
    map['revealed'] = Variable<bool>(revealed);
    map['skipped'] = Variable<bool>(skipped);
    if (!nullToAbsent || grade != null) {
      map['grade'] = Variable<String>(grade);
    }
    map['response_time_ms'] = Variable<int>(responseTimeMs);
    map['pending_sync'] = Variable<bool>(pendingSync);
    return map;
  }

  ReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogsCompanion(
      id: Value(id),
      courseId: Value(courseId),
      itemId: Value(itemId),
      atMs: Value(atMs),
      utcOffsetMinutes: Value(utcOffsetMinutes),
      format: Value(format),
      firstTryCorrect: Value(firstTryCorrect),
      retried: Value(retried),
      hintUsed: Value(hintUsed),
      revealed: Value(revealed),
      skipped: Value(skipped),
      grade: grade == null && nullToAbsent
          ? const Value.absent()
          : Value(grade),
      responseTimeMs: Value(responseTimeMs),
      pendingSync: Value(pendingSync),
    );
  }

  factory ReviewLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogRow(
      id: serializer.fromJson<String>(json['id']),
      courseId: serializer.fromJson<String>(json['courseId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      atMs: serializer.fromJson<int>(json['atMs']),
      utcOffsetMinutes: serializer.fromJson<int>(json['utcOffsetMinutes']),
      format: serializer.fromJson<String>(json['format']),
      firstTryCorrect: serializer.fromJson<bool>(json['firstTryCorrect']),
      retried: serializer.fromJson<bool>(json['retried']),
      hintUsed: serializer.fromJson<bool>(json['hintUsed']),
      revealed: serializer.fromJson<bool>(json['revealed']),
      skipped: serializer.fromJson<bool>(json['skipped']),
      grade: serializer.fromJson<String?>(json['grade']),
      responseTimeMs: serializer.fromJson<int>(json['responseTimeMs']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'courseId': serializer.toJson<String>(courseId),
      'itemId': serializer.toJson<String>(itemId),
      'atMs': serializer.toJson<int>(atMs),
      'utcOffsetMinutes': serializer.toJson<int>(utcOffsetMinutes),
      'format': serializer.toJson<String>(format),
      'firstTryCorrect': serializer.toJson<bool>(firstTryCorrect),
      'retried': serializer.toJson<bool>(retried),
      'hintUsed': serializer.toJson<bool>(hintUsed),
      'revealed': serializer.toJson<bool>(revealed),
      'skipped': serializer.toJson<bool>(skipped),
      'grade': serializer.toJson<String?>(grade),
      'responseTimeMs': serializer.toJson<int>(responseTimeMs),
      'pendingSync': serializer.toJson<bool>(pendingSync),
    };
  }

  ReviewLogRow copyWith({
    String? id,
    String? courseId,
    String? itemId,
    int? atMs,
    int? utcOffsetMinutes,
    String? format,
    bool? firstTryCorrect,
    bool? retried,
    bool? hintUsed,
    bool? revealed,
    bool? skipped,
    Value<String?> grade = const Value.absent(),
    int? responseTimeMs,
    bool? pendingSync,
  }) => ReviewLogRow(
    id: id ?? this.id,
    courseId: courseId ?? this.courseId,
    itemId: itemId ?? this.itemId,
    atMs: atMs ?? this.atMs,
    utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
    format: format ?? this.format,
    firstTryCorrect: firstTryCorrect ?? this.firstTryCorrect,
    retried: retried ?? this.retried,
    hintUsed: hintUsed ?? this.hintUsed,
    revealed: revealed ?? this.revealed,
    skipped: skipped ?? this.skipped,
    grade: grade.present ? grade.value : this.grade,
    responseTimeMs: responseTimeMs ?? this.responseTimeMs,
    pendingSync: pendingSync ?? this.pendingSync,
  );
  ReviewLogRow copyWithCompanion(ReviewLogsCompanion data) {
    return ReviewLogRow(
      id: data.id.present ? data.id.value : this.id,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      atMs: data.atMs.present ? data.atMs.value : this.atMs,
      utcOffsetMinutes: data.utcOffsetMinutes.present
          ? data.utcOffsetMinutes.value
          : this.utcOffsetMinutes,
      format: data.format.present ? data.format.value : this.format,
      firstTryCorrect: data.firstTryCorrect.present
          ? data.firstTryCorrect.value
          : this.firstTryCorrect,
      retried: data.retried.present ? data.retried.value : this.retried,
      hintUsed: data.hintUsed.present ? data.hintUsed.value : this.hintUsed,
      revealed: data.revealed.present ? data.revealed.value : this.revealed,
      skipped: data.skipped.present ? data.skipped.value : this.skipped,
      grade: data.grade.present ? data.grade.value : this.grade,
      responseTimeMs: data.responseTimeMs.present
          ? data.responseTimeMs.value
          : this.responseTimeMs,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogRow(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('itemId: $itemId, ')
          ..write('atMs: $atMs, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('format: $format, ')
          ..write('firstTryCorrect: $firstTryCorrect, ')
          ..write('retried: $retried, ')
          ..write('hintUsed: $hintUsed, ')
          ..write('revealed: $revealed, ')
          ..write('skipped: $skipped, ')
          ..write('grade: $grade, ')
          ..write('responseTimeMs: $responseTimeMs, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    courseId,
    itemId,
    atMs,
    utcOffsetMinutes,
    format,
    firstTryCorrect,
    retried,
    hintUsed,
    revealed,
    skipped,
    grade,
    responseTimeMs,
    pendingSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogRow &&
          other.id == this.id &&
          other.courseId == this.courseId &&
          other.itemId == this.itemId &&
          other.atMs == this.atMs &&
          other.utcOffsetMinutes == this.utcOffsetMinutes &&
          other.format == this.format &&
          other.firstTryCorrect == this.firstTryCorrect &&
          other.retried == this.retried &&
          other.hintUsed == this.hintUsed &&
          other.revealed == this.revealed &&
          other.skipped == this.skipped &&
          other.grade == this.grade &&
          other.responseTimeMs == this.responseTimeMs &&
          other.pendingSync == this.pendingSync);
}

class ReviewLogsCompanion extends UpdateCompanion<ReviewLogRow> {
  final Value<String> id;
  final Value<String> courseId;
  final Value<String> itemId;
  final Value<int> atMs;
  final Value<int> utcOffsetMinutes;
  final Value<String> format;
  final Value<bool> firstTryCorrect;
  final Value<bool> retried;
  final Value<bool> hintUsed;
  final Value<bool> revealed;
  final Value<bool> skipped;
  final Value<String?> grade;
  final Value<int> responseTimeMs;
  final Value<bool> pendingSync;
  final Value<int> rowid;
  const ReviewLogsCompanion({
    this.id = const Value.absent(),
    this.courseId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.atMs = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.format = const Value.absent(),
    this.firstTryCorrect = const Value.absent(),
    this.retried = const Value.absent(),
    this.hintUsed = const Value.absent(),
    this.revealed = const Value.absent(),
    this.skipped = const Value.absent(),
    this.grade = const Value.absent(),
    this.responseTimeMs = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewLogsCompanion.insert({
    required String id,
    required String courseId,
    required String itemId,
    required int atMs,
    required int utcOffsetMinutes,
    required String format,
    required bool firstTryCorrect,
    required bool retried,
    required bool hintUsed,
    required bool revealed,
    required bool skipped,
    this.grade = const Value.absent(),
    required int responseTimeMs,
    this.pendingSync = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       courseId = Value(courseId),
       itemId = Value(itemId),
       atMs = Value(atMs),
       utcOffsetMinutes = Value(utcOffsetMinutes),
       format = Value(format),
       firstTryCorrect = Value(firstTryCorrect),
       retried = Value(retried),
       hintUsed = Value(hintUsed),
       revealed = Value(revealed),
       skipped = Value(skipped),
       responseTimeMs = Value(responseTimeMs);
  static Insertable<ReviewLogRow> custom({
    Expression<String>? id,
    Expression<String>? courseId,
    Expression<String>? itemId,
    Expression<int>? atMs,
    Expression<int>? utcOffsetMinutes,
    Expression<String>? format,
    Expression<bool>? firstTryCorrect,
    Expression<bool>? retried,
    Expression<bool>? hintUsed,
    Expression<bool>? revealed,
    Expression<bool>? skipped,
    Expression<String>? grade,
    Expression<int>? responseTimeMs,
    Expression<bool>? pendingSync,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (courseId != null) 'course_id': courseId,
      if (itemId != null) 'item_id': itemId,
      if (atMs != null) 'at_ms': atMs,
      if (utcOffsetMinutes != null) 'utc_offset_minutes': utcOffsetMinutes,
      if (format != null) 'format': format,
      if (firstTryCorrect != null) 'first_try_correct': firstTryCorrect,
      if (retried != null) 'retried': retried,
      if (hintUsed != null) 'hint_used': hintUsed,
      if (revealed != null) 'revealed': revealed,
      if (skipped != null) 'skipped': skipped,
      if (grade != null) 'grade': grade,
      if (responseTimeMs != null) 'response_time_ms': responseTimeMs,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? courseId,
    Value<String>? itemId,
    Value<int>? atMs,
    Value<int>? utcOffsetMinutes,
    Value<String>? format,
    Value<bool>? firstTryCorrect,
    Value<bool>? retried,
    Value<bool>? hintUsed,
    Value<bool>? revealed,
    Value<bool>? skipped,
    Value<String?>? grade,
    Value<int>? responseTimeMs,
    Value<bool>? pendingSync,
    Value<int>? rowid,
  }) {
    return ReviewLogsCompanion(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      itemId: itemId ?? this.itemId,
      atMs: atMs ?? this.atMs,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      format: format ?? this.format,
      firstTryCorrect: firstTryCorrect ?? this.firstTryCorrect,
      retried: retried ?? this.retried,
      hintUsed: hintUsed ?? this.hintUsed,
      revealed: revealed ?? this.revealed,
      skipped: skipped ?? this.skipped,
      grade: grade ?? this.grade,
      responseTimeMs: responseTimeMs ?? this.responseTimeMs,
      pendingSync: pendingSync ?? this.pendingSync,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (atMs.present) {
      map['at_ms'] = Variable<int>(atMs.value);
    }
    if (utcOffsetMinutes.present) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (firstTryCorrect.present) {
      map['first_try_correct'] = Variable<bool>(firstTryCorrect.value);
    }
    if (retried.present) {
      map['retried'] = Variable<bool>(retried.value);
    }
    if (hintUsed.present) {
      map['hint_used'] = Variable<bool>(hintUsed.value);
    }
    if (revealed.present) {
      map['revealed'] = Variable<bool>(revealed.value);
    }
    if (skipped.present) {
      map['skipped'] = Variable<bool>(skipped.value);
    }
    if (grade.present) {
      map['grade'] = Variable<String>(grade.value);
    }
    if (responseTimeMs.present) {
      map['response_time_ms'] = Variable<int>(responseTimeMs.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogsCompanion(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('itemId: $itemId, ')
          ..write('atMs: $atMs, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('format: $format, ')
          ..write('firstTryCorrect: $firstTryCorrect, ')
          ..write('retried: $retried, ')
          ..write('hintUsed: $hintUsed, ')
          ..write('revealed: $revealed, ')
          ..write('skipped: $skipped, ')
          ..write('grade: $grade, ')
          ..write('responseTimeMs: $responseTimeMs, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EnrolmentsTable extends Enrolments
    with TableInfo<$EnrolmentsTable, EnrolmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnrolmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMsMeta = const VerificationMeta(
    'startedAtMs',
  );
  @override
  late final GeneratedColumn<int> startedAtMs = GeneratedColumn<int>(
    'started_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    courseId,
    startedAtMs,
    pendingSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'enrolments';
  @override
  VerificationContext validateIntegrity(
    Insertable<EnrolmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('started_at_ms')) {
      context.handle(
        _startedAtMsMeta,
        startedAtMs.isAcceptableOrUnknown(
          data['started_at_ms']!,
          _startedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtMsMeta);
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EnrolmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnrolmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      )!,
      startedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_ms'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
    );
  }

  @override
  $EnrolmentsTable createAlias(String alias) {
    return $EnrolmentsTable(attachedDatabase, alias);
  }
}

class EnrolmentRow extends DataClass implements Insertable<EnrolmentRow> {
  final String id;
  final String courseId;
  final int startedAtMs;
  final bool pendingSync;
  const EnrolmentRow({
    required this.id,
    required this.courseId,
    required this.startedAtMs,
    required this.pendingSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['course_id'] = Variable<String>(courseId);
    map['started_at_ms'] = Variable<int>(startedAtMs);
    map['pending_sync'] = Variable<bool>(pendingSync);
    return map;
  }

  EnrolmentsCompanion toCompanion(bool nullToAbsent) {
    return EnrolmentsCompanion(
      id: Value(id),
      courseId: Value(courseId),
      startedAtMs: Value(startedAtMs),
      pendingSync: Value(pendingSync),
    );
  }

  factory EnrolmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnrolmentRow(
      id: serializer.fromJson<String>(json['id']),
      courseId: serializer.fromJson<String>(json['courseId']),
      startedAtMs: serializer.fromJson<int>(json['startedAtMs']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'courseId': serializer.toJson<String>(courseId),
      'startedAtMs': serializer.toJson<int>(startedAtMs),
      'pendingSync': serializer.toJson<bool>(pendingSync),
    };
  }

  EnrolmentRow copyWith({
    String? id,
    String? courseId,
    int? startedAtMs,
    bool? pendingSync,
  }) => EnrolmentRow(
    id: id ?? this.id,
    courseId: courseId ?? this.courseId,
    startedAtMs: startedAtMs ?? this.startedAtMs,
    pendingSync: pendingSync ?? this.pendingSync,
  );
  EnrolmentRow copyWithCompanion(EnrolmentsCompanion data) {
    return EnrolmentRow(
      id: data.id.present ? data.id.value : this.id,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      startedAtMs: data.startedAtMs.present
          ? data.startedAtMs.value
          : this.startedAtMs,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnrolmentRow(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, courseId, startedAtMs, pendingSync);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnrolmentRow &&
          other.id == this.id &&
          other.courseId == this.courseId &&
          other.startedAtMs == this.startedAtMs &&
          other.pendingSync == this.pendingSync);
}

class EnrolmentsCompanion extends UpdateCompanion<EnrolmentRow> {
  final Value<String> id;
  final Value<String> courseId;
  final Value<int> startedAtMs;
  final Value<bool> pendingSync;
  final Value<int> rowid;
  const EnrolmentsCompanion({
    this.id = const Value.absent(),
    this.courseId = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnrolmentsCompanion.insert({
    required String id,
    required String courseId,
    required int startedAtMs,
    this.pendingSync = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       courseId = Value(courseId),
       startedAtMs = Value(startedAtMs);
  static Insertable<EnrolmentRow> custom({
    Expression<String>? id,
    Expression<String>? courseId,
    Expression<int>? startedAtMs,
    Expression<bool>? pendingSync,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (courseId != null) 'course_id': courseId,
      if (startedAtMs != null) 'started_at_ms': startedAtMs,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnrolmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? courseId,
    Value<int>? startedAtMs,
    Value<bool>? pendingSync,
    Value<int>? rowid,
  }) {
    return EnrolmentsCompanion(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      pendingSync: pendingSync ?? this.pendingSync,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (startedAtMs.present) {
      map['started_at_ms'] = Variable<int>(startedAtMs.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnrolmentsCompanion(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CanDoResultsTable extends CanDoResults
    with TableInfo<$CanDoResultsTable, CanDoResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CanDoResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selfRatingMeta = const VerificationMeta(
    'selfRating',
  );
  @override
  late final GeneratedColumn<String> selfRating = GeneratedColumn<String>(
    'self_rating',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskCorrectMeta = const VerificationMeta(
    'taskCorrect',
  );
  @override
  late final GeneratedColumn<int> taskCorrect = GeneratedColumn<int>(
    'task_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskTotalMeta = const VerificationMeta(
    'taskTotal',
  );
  @override
  late final GeneratedColumn<int> taskTotal = GeneratedColumn<int>(
    'task_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMsMeta = const VerificationMeta('atMs');
  @override
  late final GeneratedColumn<int> atMs = GeneratedColumn<int>(
    'at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinutesMeta = const VerificationMeta(
    'utcOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMinutes = GeneratedColumn<int>(
    'utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    courseId,
    unitId,
    selfRating,
    taskCorrect,
    taskTotal,
    atMs,
    utcOffsetMinutes,
    pendingSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'can_do_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<CanDoResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('self_rating')) {
      context.handle(
        _selfRatingMeta,
        selfRating.isAcceptableOrUnknown(data['self_rating']!, _selfRatingMeta),
      );
    } else if (isInserting) {
      context.missing(_selfRatingMeta);
    }
    if (data.containsKey('task_correct')) {
      context.handle(
        _taskCorrectMeta,
        taskCorrect.isAcceptableOrUnknown(
          data['task_correct']!,
          _taskCorrectMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_taskCorrectMeta);
    }
    if (data.containsKey('task_total')) {
      context.handle(
        _taskTotalMeta,
        taskTotal.isAcceptableOrUnknown(data['task_total']!, _taskTotalMeta),
      );
    } else if (isInserting) {
      context.missing(_taskTotalMeta);
    }
    if (data.containsKey('at_ms')) {
      context.handle(
        _atMsMeta,
        atMs.isAcceptableOrUnknown(data['at_ms']!, _atMsMeta),
      );
    } else if (isInserting) {
      context.missing(_atMsMeta);
    }
    if (data.containsKey('utc_offset_minutes')) {
      context.handle(
        _utcOffsetMinutesMeta,
        utcOffsetMinutes.isAcceptableOrUnknown(
          data['utc_offset_minutes']!,
          _utcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinutesMeta);
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CanDoResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CanDoResultRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      selfRating: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}self_rating'],
      )!,
      taskCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}task_correct'],
      )!,
      taskTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}task_total'],
      )!,
      atMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_ms'],
      )!,
      utcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_minutes'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
    );
  }

  @override
  $CanDoResultsTable createAlias(String alias) {
    return $CanDoResultsTable(attachedDatabase, alias);
  }
}

class CanDoResultRow extends DataClass implements Insertable<CanDoResultRow> {
  final String id;
  final String courseId;
  final String unitId;
  final String selfRating;
  final int taskCorrect;
  final int taskTotal;
  final int atMs;
  final int utcOffsetMinutes;
  final bool pendingSync;
  const CanDoResultRow({
    required this.id,
    required this.courseId,
    required this.unitId,
    required this.selfRating,
    required this.taskCorrect,
    required this.taskTotal,
    required this.atMs,
    required this.utcOffsetMinutes,
    required this.pendingSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['course_id'] = Variable<String>(courseId);
    map['unit_id'] = Variable<String>(unitId);
    map['self_rating'] = Variable<String>(selfRating);
    map['task_correct'] = Variable<int>(taskCorrect);
    map['task_total'] = Variable<int>(taskTotal);
    map['at_ms'] = Variable<int>(atMs);
    map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes);
    map['pending_sync'] = Variable<bool>(pendingSync);
    return map;
  }

  CanDoResultsCompanion toCompanion(bool nullToAbsent) {
    return CanDoResultsCompanion(
      id: Value(id),
      courseId: Value(courseId),
      unitId: Value(unitId),
      selfRating: Value(selfRating),
      taskCorrect: Value(taskCorrect),
      taskTotal: Value(taskTotal),
      atMs: Value(atMs),
      utcOffsetMinutes: Value(utcOffsetMinutes),
      pendingSync: Value(pendingSync),
    );
  }

  factory CanDoResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CanDoResultRow(
      id: serializer.fromJson<String>(json['id']),
      courseId: serializer.fromJson<String>(json['courseId']),
      unitId: serializer.fromJson<String>(json['unitId']),
      selfRating: serializer.fromJson<String>(json['selfRating']),
      taskCorrect: serializer.fromJson<int>(json['taskCorrect']),
      taskTotal: serializer.fromJson<int>(json['taskTotal']),
      atMs: serializer.fromJson<int>(json['atMs']),
      utcOffsetMinutes: serializer.fromJson<int>(json['utcOffsetMinutes']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'courseId': serializer.toJson<String>(courseId),
      'unitId': serializer.toJson<String>(unitId),
      'selfRating': serializer.toJson<String>(selfRating),
      'taskCorrect': serializer.toJson<int>(taskCorrect),
      'taskTotal': serializer.toJson<int>(taskTotal),
      'atMs': serializer.toJson<int>(atMs),
      'utcOffsetMinutes': serializer.toJson<int>(utcOffsetMinutes),
      'pendingSync': serializer.toJson<bool>(pendingSync),
    };
  }

  CanDoResultRow copyWith({
    String? id,
    String? courseId,
    String? unitId,
    String? selfRating,
    int? taskCorrect,
    int? taskTotal,
    int? atMs,
    int? utcOffsetMinutes,
    bool? pendingSync,
  }) => CanDoResultRow(
    id: id ?? this.id,
    courseId: courseId ?? this.courseId,
    unitId: unitId ?? this.unitId,
    selfRating: selfRating ?? this.selfRating,
    taskCorrect: taskCorrect ?? this.taskCorrect,
    taskTotal: taskTotal ?? this.taskTotal,
    atMs: atMs ?? this.atMs,
    utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
    pendingSync: pendingSync ?? this.pendingSync,
  );
  CanDoResultRow copyWithCompanion(CanDoResultsCompanion data) {
    return CanDoResultRow(
      id: data.id.present ? data.id.value : this.id,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      selfRating: data.selfRating.present
          ? data.selfRating.value
          : this.selfRating,
      taskCorrect: data.taskCorrect.present
          ? data.taskCorrect.value
          : this.taskCorrect,
      taskTotal: data.taskTotal.present ? data.taskTotal.value : this.taskTotal,
      atMs: data.atMs.present ? data.atMs.value : this.atMs,
      utcOffsetMinutes: data.utcOffsetMinutes.present
          ? data.utcOffsetMinutes.value
          : this.utcOffsetMinutes,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CanDoResultRow(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('unitId: $unitId, ')
          ..write('selfRating: $selfRating, ')
          ..write('taskCorrect: $taskCorrect, ')
          ..write('taskTotal: $taskTotal, ')
          ..write('atMs: $atMs, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    courseId,
    unitId,
    selfRating,
    taskCorrect,
    taskTotal,
    atMs,
    utcOffsetMinutes,
    pendingSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CanDoResultRow &&
          other.id == this.id &&
          other.courseId == this.courseId &&
          other.unitId == this.unitId &&
          other.selfRating == this.selfRating &&
          other.taskCorrect == this.taskCorrect &&
          other.taskTotal == this.taskTotal &&
          other.atMs == this.atMs &&
          other.utcOffsetMinutes == this.utcOffsetMinutes &&
          other.pendingSync == this.pendingSync);
}

class CanDoResultsCompanion extends UpdateCompanion<CanDoResultRow> {
  final Value<String> id;
  final Value<String> courseId;
  final Value<String> unitId;
  final Value<String> selfRating;
  final Value<int> taskCorrect;
  final Value<int> taskTotal;
  final Value<int> atMs;
  final Value<int> utcOffsetMinutes;
  final Value<bool> pendingSync;
  final Value<int> rowid;
  const CanDoResultsCompanion({
    this.id = const Value.absent(),
    this.courseId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.selfRating = const Value.absent(),
    this.taskCorrect = const Value.absent(),
    this.taskTotal = const Value.absent(),
    this.atMs = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CanDoResultsCompanion.insert({
    required String id,
    required String courseId,
    required String unitId,
    required String selfRating,
    required int taskCorrect,
    required int taskTotal,
    required int atMs,
    required int utcOffsetMinutes,
    this.pendingSync = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       courseId = Value(courseId),
       unitId = Value(unitId),
       selfRating = Value(selfRating),
       taskCorrect = Value(taskCorrect),
       taskTotal = Value(taskTotal),
       atMs = Value(atMs),
       utcOffsetMinutes = Value(utcOffsetMinutes);
  static Insertable<CanDoResultRow> custom({
    Expression<String>? id,
    Expression<String>? courseId,
    Expression<String>? unitId,
    Expression<String>? selfRating,
    Expression<int>? taskCorrect,
    Expression<int>? taskTotal,
    Expression<int>? atMs,
    Expression<int>? utcOffsetMinutes,
    Expression<bool>? pendingSync,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (courseId != null) 'course_id': courseId,
      if (unitId != null) 'unit_id': unitId,
      if (selfRating != null) 'self_rating': selfRating,
      if (taskCorrect != null) 'task_correct': taskCorrect,
      if (taskTotal != null) 'task_total': taskTotal,
      if (atMs != null) 'at_ms': atMs,
      if (utcOffsetMinutes != null) 'utc_offset_minutes': utcOffsetMinutes,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CanDoResultsCompanion copyWith({
    Value<String>? id,
    Value<String>? courseId,
    Value<String>? unitId,
    Value<String>? selfRating,
    Value<int>? taskCorrect,
    Value<int>? taskTotal,
    Value<int>? atMs,
    Value<int>? utcOffsetMinutes,
    Value<bool>? pendingSync,
    Value<int>? rowid,
  }) {
    return CanDoResultsCompanion(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      unitId: unitId ?? this.unitId,
      selfRating: selfRating ?? this.selfRating,
      taskCorrect: taskCorrect ?? this.taskCorrect,
      taskTotal: taskTotal ?? this.taskTotal,
      atMs: atMs ?? this.atMs,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      pendingSync: pendingSync ?? this.pendingSync,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (selfRating.present) {
      map['self_rating'] = Variable<String>(selfRating.value);
    }
    if (taskCorrect.present) {
      map['task_correct'] = Variable<int>(taskCorrect.value);
    }
    if (taskTotal.present) {
      map['task_total'] = Variable<int>(taskTotal.value);
    }
    if (atMs.present) {
      map['at_ms'] = Variable<int>(atMs.value);
    }
    if (utcOffsetMinutes.present) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CanDoResultsCompanion(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('unitId: $unitId, ')
          ..write('selfRating: $selfRating, ')
          ..write('taskCorrect: $taskCorrect, ')
          ..write('taskTotal: $taskTotal, ')
          ..write('atMs: $atMs, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DrillResultsTable extends DrillResults
    with TableInfo<$DrillResultsTable, DrillResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DrillResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contrastMeta = const VerificationMeta(
    'contrast',
  );
  @override
  late final GeneratedColumn<String> contrast = GeneratedColumn<String>(
    'contrast',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemPlayedMeta = const VerificationMeta(
    'itemPlayed',
  );
  @override
  late final GeneratedColumn<String> itemPlayed = GeneratedColumn<String>(
    'item_played',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemChosenMeta = const VerificationMeta(
    'itemChosen',
  );
  @override
  late final GeneratedColumn<String> itemChosen = GeneratedColumn<String>(
    'item_chosen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMsMeta = const VerificationMeta('atMs');
  @override
  late final GeneratedColumn<int> atMs = GeneratedColumn<int>(
    'at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinutesMeta = const VerificationMeta(
    'utcOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMinutes = GeneratedColumn<int>(
    'utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    courseId,
    contrast,
    itemPlayed,
    itemChosen,
    atMs,
    utcOffsetMinutes,
    pendingSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drill_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<DrillResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('contrast')) {
      context.handle(
        _contrastMeta,
        contrast.isAcceptableOrUnknown(data['contrast']!, _contrastMeta),
      );
    } else if (isInserting) {
      context.missing(_contrastMeta);
    }
    if (data.containsKey('item_played')) {
      context.handle(
        _itemPlayedMeta,
        itemPlayed.isAcceptableOrUnknown(data['item_played']!, _itemPlayedMeta),
      );
    } else if (isInserting) {
      context.missing(_itemPlayedMeta);
    }
    if (data.containsKey('item_chosen')) {
      context.handle(
        _itemChosenMeta,
        itemChosen.isAcceptableOrUnknown(data['item_chosen']!, _itemChosenMeta),
      );
    } else if (isInserting) {
      context.missing(_itemChosenMeta);
    }
    if (data.containsKey('at_ms')) {
      context.handle(
        _atMsMeta,
        atMs.isAcceptableOrUnknown(data['at_ms']!, _atMsMeta),
      );
    } else if (isInserting) {
      context.missing(_atMsMeta);
    }
    if (data.containsKey('utc_offset_minutes')) {
      context.handle(
        _utcOffsetMinutesMeta,
        utcOffsetMinutes.isAcceptableOrUnknown(
          data['utc_offset_minutes']!,
          _utcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinutesMeta);
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DrillResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DrillResultRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      )!,
      contrast: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contrast'],
      )!,
      itemPlayed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_played'],
      )!,
      itemChosen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_chosen'],
      )!,
      atMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_ms'],
      )!,
      utcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_minutes'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
    );
  }

  @override
  $DrillResultsTable createAlias(String alias) {
    return $DrillResultsTable(attachedDatabase, alias);
  }
}

class DrillResultRow extends DataClass implements Insertable<DrillResultRow> {
  final String id;
  final String courseId;
  final String contrast;
  final String itemPlayed;
  final String itemChosen;
  final int atMs;
  final int utcOffsetMinutes;
  final bool pendingSync;
  const DrillResultRow({
    required this.id,
    required this.courseId,
    required this.contrast,
    required this.itemPlayed,
    required this.itemChosen,
    required this.atMs,
    required this.utcOffsetMinutes,
    required this.pendingSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['course_id'] = Variable<String>(courseId);
    map['contrast'] = Variable<String>(contrast);
    map['item_played'] = Variable<String>(itemPlayed);
    map['item_chosen'] = Variable<String>(itemChosen);
    map['at_ms'] = Variable<int>(atMs);
    map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes);
    map['pending_sync'] = Variable<bool>(pendingSync);
    return map;
  }

  DrillResultsCompanion toCompanion(bool nullToAbsent) {
    return DrillResultsCompanion(
      id: Value(id),
      courseId: Value(courseId),
      contrast: Value(contrast),
      itemPlayed: Value(itemPlayed),
      itemChosen: Value(itemChosen),
      atMs: Value(atMs),
      utcOffsetMinutes: Value(utcOffsetMinutes),
      pendingSync: Value(pendingSync),
    );
  }

  factory DrillResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DrillResultRow(
      id: serializer.fromJson<String>(json['id']),
      courseId: serializer.fromJson<String>(json['courseId']),
      contrast: serializer.fromJson<String>(json['contrast']),
      itemPlayed: serializer.fromJson<String>(json['itemPlayed']),
      itemChosen: serializer.fromJson<String>(json['itemChosen']),
      atMs: serializer.fromJson<int>(json['atMs']),
      utcOffsetMinutes: serializer.fromJson<int>(json['utcOffsetMinutes']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'courseId': serializer.toJson<String>(courseId),
      'contrast': serializer.toJson<String>(contrast),
      'itemPlayed': serializer.toJson<String>(itemPlayed),
      'itemChosen': serializer.toJson<String>(itemChosen),
      'atMs': serializer.toJson<int>(atMs),
      'utcOffsetMinutes': serializer.toJson<int>(utcOffsetMinutes),
      'pendingSync': serializer.toJson<bool>(pendingSync),
    };
  }

  DrillResultRow copyWith({
    String? id,
    String? courseId,
    String? contrast,
    String? itemPlayed,
    String? itemChosen,
    int? atMs,
    int? utcOffsetMinutes,
    bool? pendingSync,
  }) => DrillResultRow(
    id: id ?? this.id,
    courseId: courseId ?? this.courseId,
    contrast: contrast ?? this.contrast,
    itemPlayed: itemPlayed ?? this.itemPlayed,
    itemChosen: itemChosen ?? this.itemChosen,
    atMs: atMs ?? this.atMs,
    utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
    pendingSync: pendingSync ?? this.pendingSync,
  );
  DrillResultRow copyWithCompanion(DrillResultsCompanion data) {
    return DrillResultRow(
      id: data.id.present ? data.id.value : this.id,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      contrast: data.contrast.present ? data.contrast.value : this.contrast,
      itemPlayed: data.itemPlayed.present
          ? data.itemPlayed.value
          : this.itemPlayed,
      itemChosen: data.itemChosen.present
          ? data.itemChosen.value
          : this.itemChosen,
      atMs: data.atMs.present ? data.atMs.value : this.atMs,
      utcOffsetMinutes: data.utcOffsetMinutes.present
          ? data.utcOffsetMinutes.value
          : this.utcOffsetMinutes,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DrillResultRow(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('contrast: $contrast, ')
          ..write('itemPlayed: $itemPlayed, ')
          ..write('itemChosen: $itemChosen, ')
          ..write('atMs: $atMs, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    courseId,
    contrast,
    itemPlayed,
    itemChosen,
    atMs,
    utcOffsetMinutes,
    pendingSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DrillResultRow &&
          other.id == this.id &&
          other.courseId == this.courseId &&
          other.contrast == this.contrast &&
          other.itemPlayed == this.itemPlayed &&
          other.itemChosen == this.itemChosen &&
          other.atMs == this.atMs &&
          other.utcOffsetMinutes == this.utcOffsetMinutes &&
          other.pendingSync == this.pendingSync);
}

class DrillResultsCompanion extends UpdateCompanion<DrillResultRow> {
  final Value<String> id;
  final Value<String> courseId;
  final Value<String> contrast;
  final Value<String> itemPlayed;
  final Value<String> itemChosen;
  final Value<int> atMs;
  final Value<int> utcOffsetMinutes;
  final Value<bool> pendingSync;
  final Value<int> rowid;
  const DrillResultsCompanion({
    this.id = const Value.absent(),
    this.courseId = const Value.absent(),
    this.contrast = const Value.absent(),
    this.itemPlayed = const Value.absent(),
    this.itemChosen = const Value.absent(),
    this.atMs = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DrillResultsCompanion.insert({
    required String id,
    required String courseId,
    required String contrast,
    required String itemPlayed,
    required String itemChosen,
    required int atMs,
    required int utcOffsetMinutes,
    this.pendingSync = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       courseId = Value(courseId),
       contrast = Value(contrast),
       itemPlayed = Value(itemPlayed),
       itemChosen = Value(itemChosen),
       atMs = Value(atMs),
       utcOffsetMinutes = Value(utcOffsetMinutes);
  static Insertable<DrillResultRow> custom({
    Expression<String>? id,
    Expression<String>? courseId,
    Expression<String>? contrast,
    Expression<String>? itemPlayed,
    Expression<String>? itemChosen,
    Expression<int>? atMs,
    Expression<int>? utcOffsetMinutes,
    Expression<bool>? pendingSync,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (courseId != null) 'course_id': courseId,
      if (contrast != null) 'contrast': contrast,
      if (itemPlayed != null) 'item_played': itemPlayed,
      if (itemChosen != null) 'item_chosen': itemChosen,
      if (atMs != null) 'at_ms': atMs,
      if (utcOffsetMinutes != null) 'utc_offset_minutes': utcOffsetMinutes,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DrillResultsCompanion copyWith({
    Value<String>? id,
    Value<String>? courseId,
    Value<String>? contrast,
    Value<String>? itemPlayed,
    Value<String>? itemChosen,
    Value<int>? atMs,
    Value<int>? utcOffsetMinutes,
    Value<bool>? pendingSync,
    Value<int>? rowid,
  }) {
    return DrillResultsCompanion(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      contrast: contrast ?? this.contrast,
      itemPlayed: itemPlayed ?? this.itemPlayed,
      itemChosen: itemChosen ?? this.itemChosen,
      atMs: atMs ?? this.atMs,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      pendingSync: pendingSync ?? this.pendingSync,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (contrast.present) {
      map['contrast'] = Variable<String>(contrast.value);
    }
    if (itemPlayed.present) {
      map['item_played'] = Variable<String>(itemPlayed.value);
    }
    if (itemChosen.present) {
      map['item_chosen'] = Variable<String>(itemChosen.value);
    }
    if (atMs.present) {
      map['at_ms'] = Variable<int>(atMs.value);
    }
    if (utcOffsetMinutes.present) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DrillResultsCompanion(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('contrast: $contrast, ')
          ..write('itemPlayed: $itemPlayed, ')
          ..write('itemChosen: $itemChosen, ')
          ..write('atMs: $atMs, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TargetChangesTable extends TargetChanges
    with TableInfo<$TargetChangesTable, TargetChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TargetChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weeklyTargetMeta = const VerificationMeta(
    'weeklyTarget',
  );
  @override
  late final GeneratedColumn<int> weeklyTarget = GeneratedColumn<int>(
    'weekly_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMsMeta = const VerificationMeta('atMs');
  @override
  late final GeneratedColumn<int> atMs = GeneratedColumn<int>(
    'at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinutesMeta = const VerificationMeta(
    'utcOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMinutes = GeneratedColumn<int>(
    'utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    weeklyTarget,
    atMs,
    utcOffsetMinutes,
    pendingSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'target_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<TargetChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('weekly_target')) {
      context.handle(
        _weeklyTargetMeta,
        weeklyTarget.isAcceptableOrUnknown(
          data['weekly_target']!,
          _weeklyTargetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weeklyTargetMeta);
    }
    if (data.containsKey('at_ms')) {
      context.handle(
        _atMsMeta,
        atMs.isAcceptableOrUnknown(data['at_ms']!, _atMsMeta),
      );
    } else if (isInserting) {
      context.missing(_atMsMeta);
    }
    if (data.containsKey('utc_offset_minutes')) {
      context.handle(
        _utcOffsetMinutesMeta,
        utcOffsetMinutes.isAcceptableOrUnknown(
          data['utc_offset_minutes']!,
          _utcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinutesMeta);
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TargetChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TargetChangeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      weeklyTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_target'],
      )!,
      atMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_ms'],
      )!,
      utcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_minutes'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
    );
  }

  @override
  $TargetChangesTable createAlias(String alias) {
    return $TargetChangesTable(attachedDatabase, alias);
  }
}

class TargetChangeRow extends DataClass implements Insertable<TargetChangeRow> {
  final String id;
  final int weeklyTarget;
  final int atMs;
  final int utcOffsetMinutes;
  final bool pendingSync;
  const TargetChangeRow({
    required this.id,
    required this.weeklyTarget,
    required this.atMs,
    required this.utcOffsetMinutes,
    required this.pendingSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['weekly_target'] = Variable<int>(weeklyTarget);
    map['at_ms'] = Variable<int>(atMs);
    map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes);
    map['pending_sync'] = Variable<bool>(pendingSync);
    return map;
  }

  TargetChangesCompanion toCompanion(bool nullToAbsent) {
    return TargetChangesCompanion(
      id: Value(id),
      weeklyTarget: Value(weeklyTarget),
      atMs: Value(atMs),
      utcOffsetMinutes: Value(utcOffsetMinutes),
      pendingSync: Value(pendingSync),
    );
  }

  factory TargetChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TargetChangeRow(
      id: serializer.fromJson<String>(json['id']),
      weeklyTarget: serializer.fromJson<int>(json['weeklyTarget']),
      atMs: serializer.fromJson<int>(json['atMs']),
      utcOffsetMinutes: serializer.fromJson<int>(json['utcOffsetMinutes']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'weeklyTarget': serializer.toJson<int>(weeklyTarget),
      'atMs': serializer.toJson<int>(atMs),
      'utcOffsetMinutes': serializer.toJson<int>(utcOffsetMinutes),
      'pendingSync': serializer.toJson<bool>(pendingSync),
    };
  }

  TargetChangeRow copyWith({
    String? id,
    int? weeklyTarget,
    int? atMs,
    int? utcOffsetMinutes,
    bool? pendingSync,
  }) => TargetChangeRow(
    id: id ?? this.id,
    weeklyTarget: weeklyTarget ?? this.weeklyTarget,
    atMs: atMs ?? this.atMs,
    utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
    pendingSync: pendingSync ?? this.pendingSync,
  );
  TargetChangeRow copyWithCompanion(TargetChangesCompanion data) {
    return TargetChangeRow(
      id: data.id.present ? data.id.value : this.id,
      weeklyTarget: data.weeklyTarget.present
          ? data.weeklyTarget.value
          : this.weeklyTarget,
      atMs: data.atMs.present ? data.atMs.value : this.atMs,
      utcOffsetMinutes: data.utcOffsetMinutes.present
          ? data.utcOffsetMinutes.value
          : this.utcOffsetMinutes,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TargetChangeRow(')
          ..write('id: $id, ')
          ..write('weeklyTarget: $weeklyTarget, ')
          ..write('atMs: $atMs, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, weeklyTarget, atMs, utcOffsetMinutes, pendingSync);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TargetChangeRow &&
          other.id == this.id &&
          other.weeklyTarget == this.weeklyTarget &&
          other.atMs == this.atMs &&
          other.utcOffsetMinutes == this.utcOffsetMinutes &&
          other.pendingSync == this.pendingSync);
}

class TargetChangesCompanion extends UpdateCompanion<TargetChangeRow> {
  final Value<String> id;
  final Value<int> weeklyTarget;
  final Value<int> atMs;
  final Value<int> utcOffsetMinutes;
  final Value<bool> pendingSync;
  final Value<int> rowid;
  const TargetChangesCompanion({
    this.id = const Value.absent(),
    this.weeklyTarget = const Value.absent(),
    this.atMs = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TargetChangesCompanion.insert({
    required String id,
    required int weeklyTarget,
    required int atMs,
    required int utcOffsetMinutes,
    this.pendingSync = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       weeklyTarget = Value(weeklyTarget),
       atMs = Value(atMs),
       utcOffsetMinutes = Value(utcOffsetMinutes);
  static Insertable<TargetChangeRow> custom({
    Expression<String>? id,
    Expression<int>? weeklyTarget,
    Expression<int>? atMs,
    Expression<int>? utcOffsetMinutes,
    Expression<bool>? pendingSync,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (weeklyTarget != null) 'weekly_target': weeklyTarget,
      if (atMs != null) 'at_ms': atMs,
      if (utcOffsetMinutes != null) 'utc_offset_minutes': utcOffsetMinutes,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TargetChangesCompanion copyWith({
    Value<String>? id,
    Value<int>? weeklyTarget,
    Value<int>? atMs,
    Value<int>? utcOffsetMinutes,
    Value<bool>? pendingSync,
    Value<int>? rowid,
  }) {
    return TargetChangesCompanion(
      id: id ?? this.id,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      atMs: atMs ?? this.atMs,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      pendingSync: pendingSync ?? this.pendingSync,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (weeklyTarget.present) {
      map['weekly_target'] = Variable<int>(weeklyTarget.value);
    }
    if (atMs.present) {
      map['at_ms'] = Variable<int>(atMs.value);
    }
    if (utcOffsetMinutes.present) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TargetChangesCompanion(')
          ..write('id: $id, ')
          ..write('weeklyTarget: $weeklyTarget, ')
          ..write('atMs: $atMs, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LearnerSettingsTable extends LearnerSettings
    with TableInfo<$LearnerSettingsTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearnerSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    check: () => slot.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _interfaceLanguageMeta = const VerificationMeta(
    'interfaceLanguage',
  );
  @override
  late final GeneratedColumn<String> interfaceLanguage =
      GeneratedColumn<String>(
        'interface_language',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _dailyNewLimitMeta = const VerificationMeta(
    'dailyNewLimit',
  );
  @override
  late final GeneratedColumn<int> dailyNewLimit = GeneratedColumn<int>(
    'daily_new_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderOnMeta = const VerificationMeta(
    'reminderOn',
  );
  @override
  late final GeneratedColumn<bool> reminderOn = GeneratedColumn<bool>(
    'reminder_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_on" IN (0, 1))',
    ),
  );
  static const VerificationMeta _reminderMinuteOfDayMeta =
      const VerificationMeta('reminderMinuteOfDay');
  @override
  late final GeneratedColumn<int> reminderMinuteOfDay = GeneratedColumn<int>(
    'reminder_minute_of_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weeklyTargetMeta = const VerificationMeta(
    'weeklyTarget',
  );
  @override
  late final GeneratedColumn<int> weeklyTarget = GeneratedColumn<int>(
    'weekly_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _soundOnMeta = const VerificationMeta(
    'soundOn',
  );
  @override
  late final GeneratedColumn<bool> soundOn = GeneratedColumn<bool>(
    'sound_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sound_on" IN (0, 1))',
    ),
  );
  static const VerificationMeta _reduceMotionMeta = const VerificationMeta(
    'reduceMotion',
  );
  @override
  late final GeneratedColumn<bool> reduceMotion = GeneratedColumn<bool>(
    'reduce_motion',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reduce_motion" IN (0, 1))',
    ),
  );
  static const VerificationMeta _analyticsConsentMeta = const VerificationMeta(
    'analyticsConsent',
  );
  @override
  late final GeneratedColumn<bool> analyticsConsent = GeneratedColumn<bool>(
    'analytics_consent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("analytics_consent" IN (0, 1))',
    ),
  );
  static const VerificationMeta _crashReportConsentMeta =
      const VerificationMeta('crashReportConsent');
  @override
  late final GeneratedColumn<bool> crashReportConsent = GeneratedColumn<bool>(
    'crash_report_consent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("crash_report_consent" IN (0, 1))',
    ),
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    slot,
    interfaceLanguage,
    dailyNewLimit,
    reminderOn,
    reminderMinuteOfDay,
    weeklyTarget,
    soundOn,
    reduceMotion,
    analyticsConsent,
    crashReportConsent,
    updatedAtMs,
    pendingSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learner_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('interface_language')) {
      context.handle(
        _interfaceLanguageMeta,
        interfaceLanguage.isAcceptableOrUnknown(
          data['interface_language']!,
          _interfaceLanguageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interfaceLanguageMeta);
    }
    if (data.containsKey('daily_new_limit')) {
      context.handle(
        _dailyNewLimitMeta,
        dailyNewLimit.isAcceptableOrUnknown(
          data['daily_new_limit']!,
          _dailyNewLimitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyNewLimitMeta);
    }
    if (data.containsKey('reminder_on')) {
      context.handle(
        _reminderOnMeta,
        reminderOn.isAcceptableOrUnknown(data['reminder_on']!, _reminderOnMeta),
      );
    } else if (isInserting) {
      context.missing(_reminderOnMeta);
    }
    if (data.containsKey('reminder_minute_of_day')) {
      context.handle(
        _reminderMinuteOfDayMeta,
        reminderMinuteOfDay.isAcceptableOrUnknown(
          data['reminder_minute_of_day']!,
          _reminderMinuteOfDayMeta,
        ),
      );
    }
    if (data.containsKey('weekly_target')) {
      context.handle(
        _weeklyTargetMeta,
        weeklyTarget.isAcceptableOrUnknown(
          data['weekly_target']!,
          _weeklyTargetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weeklyTargetMeta);
    }
    if (data.containsKey('sound_on')) {
      context.handle(
        _soundOnMeta,
        soundOn.isAcceptableOrUnknown(data['sound_on']!, _soundOnMeta),
      );
    } else if (isInserting) {
      context.missing(_soundOnMeta);
    }
    if (data.containsKey('reduce_motion')) {
      context.handle(
        _reduceMotionMeta,
        reduceMotion.isAcceptableOrUnknown(
          data['reduce_motion']!,
          _reduceMotionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reduceMotionMeta);
    }
    if (data.containsKey('analytics_consent')) {
      context.handle(
        _analyticsConsentMeta,
        analyticsConsent.isAcceptableOrUnknown(
          data['analytics_consent']!,
          _analyticsConsentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_analyticsConsentMeta);
    }
    if (data.containsKey('crash_report_consent')) {
      context.handle(
        _crashReportConsentMeta,
        crashReportConsent.isAcceptableOrUnknown(
          data['crash_report_consent']!,
          _crashReportConsentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_crashReportConsentMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slot};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      interfaceLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interface_language'],
      )!,
      dailyNewLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_new_limit'],
      )!,
      reminderOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_on'],
      )!,
      reminderMinuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute_of_day'],
      ),
      weeklyTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_target'],
      )!,
      soundOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sound_on'],
      )!,
      reduceMotion: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reduce_motion'],
      )!,
      analyticsConsent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}analytics_consent'],
      )!,
      crashReportConsent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}crash_report_consent'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
    );
  }

  @override
  $LearnerSettingsTable createAlias(String alias) {
    return $LearnerSettingsTable(attachedDatabase, alias);
  }
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int slot;
  final String interfaceLanguage;
  final int dailyNewLimit;
  final bool reminderOn;
  final int? reminderMinuteOfDay;
  final int weeklyTarget;
  final bool soundOn;
  final bool reduceMotion;
  final bool analyticsConsent;
  final bool crashReportConsent;
  final int updatedAtMs;
  final bool pendingSync;
  const SettingsRow({
    required this.slot,
    required this.interfaceLanguage,
    required this.dailyNewLimit,
    required this.reminderOn,
    this.reminderMinuteOfDay,
    required this.weeklyTarget,
    required this.soundOn,
    required this.reduceMotion,
    required this.analyticsConsent,
    required this.crashReportConsent,
    required this.updatedAtMs,
    required this.pendingSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot'] = Variable<int>(slot);
    map['interface_language'] = Variable<String>(interfaceLanguage);
    map['daily_new_limit'] = Variable<int>(dailyNewLimit);
    map['reminder_on'] = Variable<bool>(reminderOn);
    if (!nullToAbsent || reminderMinuteOfDay != null) {
      map['reminder_minute_of_day'] = Variable<int>(reminderMinuteOfDay);
    }
    map['weekly_target'] = Variable<int>(weeklyTarget);
    map['sound_on'] = Variable<bool>(soundOn);
    map['reduce_motion'] = Variable<bool>(reduceMotion);
    map['analytics_consent'] = Variable<bool>(analyticsConsent);
    map['crash_report_consent'] = Variable<bool>(crashReportConsent);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['pending_sync'] = Variable<bool>(pendingSync);
    return map;
  }

  LearnerSettingsCompanion toCompanion(bool nullToAbsent) {
    return LearnerSettingsCompanion(
      slot: Value(slot),
      interfaceLanguage: Value(interfaceLanguage),
      dailyNewLimit: Value(dailyNewLimit),
      reminderOn: Value(reminderOn),
      reminderMinuteOfDay: reminderMinuteOfDay == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinuteOfDay),
      weeklyTarget: Value(weeklyTarget),
      soundOn: Value(soundOn),
      reduceMotion: Value(reduceMotion),
      analyticsConsent: Value(analyticsConsent),
      crashReportConsent: Value(crashReportConsent),
      updatedAtMs: Value(updatedAtMs),
      pendingSync: Value(pendingSync),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      slot: serializer.fromJson<int>(json['slot']),
      interfaceLanguage: serializer.fromJson<String>(json['interfaceLanguage']),
      dailyNewLimit: serializer.fromJson<int>(json['dailyNewLimit']),
      reminderOn: serializer.fromJson<bool>(json['reminderOn']),
      reminderMinuteOfDay: serializer.fromJson<int?>(
        json['reminderMinuteOfDay'],
      ),
      weeklyTarget: serializer.fromJson<int>(json['weeklyTarget']),
      soundOn: serializer.fromJson<bool>(json['soundOn']),
      reduceMotion: serializer.fromJson<bool>(json['reduceMotion']),
      analyticsConsent: serializer.fromJson<bool>(json['analyticsConsent']),
      crashReportConsent: serializer.fromJson<bool>(json['crashReportConsent']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slot': serializer.toJson<int>(slot),
      'interfaceLanguage': serializer.toJson<String>(interfaceLanguage),
      'dailyNewLimit': serializer.toJson<int>(dailyNewLimit),
      'reminderOn': serializer.toJson<bool>(reminderOn),
      'reminderMinuteOfDay': serializer.toJson<int?>(reminderMinuteOfDay),
      'weeklyTarget': serializer.toJson<int>(weeklyTarget),
      'soundOn': serializer.toJson<bool>(soundOn),
      'reduceMotion': serializer.toJson<bool>(reduceMotion),
      'analyticsConsent': serializer.toJson<bool>(analyticsConsent),
      'crashReportConsent': serializer.toJson<bool>(crashReportConsent),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'pendingSync': serializer.toJson<bool>(pendingSync),
    };
  }

  SettingsRow copyWith({
    int? slot,
    String? interfaceLanguage,
    int? dailyNewLimit,
    bool? reminderOn,
    Value<int?> reminderMinuteOfDay = const Value.absent(),
    int? weeklyTarget,
    bool? soundOn,
    bool? reduceMotion,
    bool? analyticsConsent,
    bool? crashReportConsent,
    int? updatedAtMs,
    bool? pendingSync,
  }) => SettingsRow(
    slot: slot ?? this.slot,
    interfaceLanguage: interfaceLanguage ?? this.interfaceLanguage,
    dailyNewLimit: dailyNewLimit ?? this.dailyNewLimit,
    reminderOn: reminderOn ?? this.reminderOn,
    reminderMinuteOfDay: reminderMinuteOfDay.present
        ? reminderMinuteOfDay.value
        : this.reminderMinuteOfDay,
    weeklyTarget: weeklyTarget ?? this.weeklyTarget,
    soundOn: soundOn ?? this.soundOn,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    analyticsConsent: analyticsConsent ?? this.analyticsConsent,
    crashReportConsent: crashReportConsent ?? this.crashReportConsent,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    pendingSync: pendingSync ?? this.pendingSync,
  );
  SettingsRow copyWithCompanion(LearnerSettingsCompanion data) {
    return SettingsRow(
      slot: data.slot.present ? data.slot.value : this.slot,
      interfaceLanguage: data.interfaceLanguage.present
          ? data.interfaceLanguage.value
          : this.interfaceLanguage,
      dailyNewLimit: data.dailyNewLimit.present
          ? data.dailyNewLimit.value
          : this.dailyNewLimit,
      reminderOn: data.reminderOn.present
          ? data.reminderOn.value
          : this.reminderOn,
      reminderMinuteOfDay: data.reminderMinuteOfDay.present
          ? data.reminderMinuteOfDay.value
          : this.reminderMinuteOfDay,
      weeklyTarget: data.weeklyTarget.present
          ? data.weeklyTarget.value
          : this.weeklyTarget,
      soundOn: data.soundOn.present ? data.soundOn.value : this.soundOn,
      reduceMotion: data.reduceMotion.present
          ? data.reduceMotion.value
          : this.reduceMotion,
      analyticsConsent: data.analyticsConsent.present
          ? data.analyticsConsent.value
          : this.analyticsConsent,
      crashReportConsent: data.crashReportConsent.present
          ? data.crashReportConsent.value
          : this.crashReportConsent,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('slot: $slot, ')
          ..write('interfaceLanguage: $interfaceLanguage, ')
          ..write('dailyNewLimit: $dailyNewLimit, ')
          ..write('reminderOn: $reminderOn, ')
          ..write('reminderMinuteOfDay: $reminderMinuteOfDay, ')
          ..write('weeklyTarget: $weeklyTarget, ')
          ..write('soundOn: $soundOn, ')
          ..write('reduceMotion: $reduceMotion, ')
          ..write('analyticsConsent: $analyticsConsent, ')
          ..write('crashReportConsent: $crashReportConsent, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    slot,
    interfaceLanguage,
    dailyNewLimit,
    reminderOn,
    reminderMinuteOfDay,
    weeklyTarget,
    soundOn,
    reduceMotion,
    analyticsConsent,
    crashReportConsent,
    updatedAtMs,
    pendingSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.slot == this.slot &&
          other.interfaceLanguage == this.interfaceLanguage &&
          other.dailyNewLimit == this.dailyNewLimit &&
          other.reminderOn == this.reminderOn &&
          other.reminderMinuteOfDay == this.reminderMinuteOfDay &&
          other.weeklyTarget == this.weeklyTarget &&
          other.soundOn == this.soundOn &&
          other.reduceMotion == this.reduceMotion &&
          other.analyticsConsent == this.analyticsConsent &&
          other.crashReportConsent == this.crashReportConsent &&
          other.updatedAtMs == this.updatedAtMs &&
          other.pendingSync == this.pendingSync);
}

class LearnerSettingsCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> slot;
  final Value<String> interfaceLanguage;
  final Value<int> dailyNewLimit;
  final Value<bool> reminderOn;
  final Value<int?> reminderMinuteOfDay;
  final Value<int> weeklyTarget;
  final Value<bool> soundOn;
  final Value<bool> reduceMotion;
  final Value<bool> analyticsConsent;
  final Value<bool> crashReportConsent;
  final Value<int> updatedAtMs;
  final Value<bool> pendingSync;
  const LearnerSettingsCompanion({
    this.slot = const Value.absent(),
    this.interfaceLanguage = const Value.absent(),
    this.dailyNewLimit = const Value.absent(),
    this.reminderOn = const Value.absent(),
    this.reminderMinuteOfDay = const Value.absent(),
    this.weeklyTarget = const Value.absent(),
    this.soundOn = const Value.absent(),
    this.reduceMotion = const Value.absent(),
    this.analyticsConsent = const Value.absent(),
    this.crashReportConsent = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.pendingSync = const Value.absent(),
  });
  LearnerSettingsCompanion.insert({
    this.slot = const Value.absent(),
    required String interfaceLanguage,
    required int dailyNewLimit,
    required bool reminderOn,
    this.reminderMinuteOfDay = const Value.absent(),
    required int weeklyTarget,
    required bool soundOn,
    required bool reduceMotion,
    required bool analyticsConsent,
    required bool crashReportConsent,
    required int updatedAtMs,
    this.pendingSync = const Value.absent(),
  }) : interfaceLanguage = Value(interfaceLanguage),
       dailyNewLimit = Value(dailyNewLimit),
       reminderOn = Value(reminderOn),
       weeklyTarget = Value(weeklyTarget),
       soundOn = Value(soundOn),
       reduceMotion = Value(reduceMotion),
       analyticsConsent = Value(analyticsConsent),
       crashReportConsent = Value(crashReportConsent),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<SettingsRow> custom({
    Expression<int>? slot,
    Expression<String>? interfaceLanguage,
    Expression<int>? dailyNewLimit,
    Expression<bool>? reminderOn,
    Expression<int>? reminderMinuteOfDay,
    Expression<int>? weeklyTarget,
    Expression<bool>? soundOn,
    Expression<bool>? reduceMotion,
    Expression<bool>? analyticsConsent,
    Expression<bool>? crashReportConsent,
    Expression<int>? updatedAtMs,
    Expression<bool>? pendingSync,
  }) {
    return RawValuesInsertable({
      if (slot != null) 'slot': slot,
      if (interfaceLanguage != null) 'interface_language': interfaceLanguage,
      if (dailyNewLimit != null) 'daily_new_limit': dailyNewLimit,
      if (reminderOn != null) 'reminder_on': reminderOn,
      if (reminderMinuteOfDay != null)
        'reminder_minute_of_day': reminderMinuteOfDay,
      if (weeklyTarget != null) 'weekly_target': weeklyTarget,
      if (soundOn != null) 'sound_on': soundOn,
      if (reduceMotion != null) 'reduce_motion': reduceMotion,
      if (analyticsConsent != null) 'analytics_consent': analyticsConsent,
      if (crashReportConsent != null)
        'crash_report_consent': crashReportConsent,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (pendingSync != null) 'pending_sync': pendingSync,
    });
  }

  LearnerSettingsCompanion copyWith({
    Value<int>? slot,
    Value<String>? interfaceLanguage,
    Value<int>? dailyNewLimit,
    Value<bool>? reminderOn,
    Value<int?>? reminderMinuteOfDay,
    Value<int>? weeklyTarget,
    Value<bool>? soundOn,
    Value<bool>? reduceMotion,
    Value<bool>? analyticsConsent,
    Value<bool>? crashReportConsent,
    Value<int>? updatedAtMs,
    Value<bool>? pendingSync,
  }) {
    return LearnerSettingsCompanion(
      slot: slot ?? this.slot,
      interfaceLanguage: interfaceLanguage ?? this.interfaceLanguage,
      dailyNewLimit: dailyNewLimit ?? this.dailyNewLimit,
      reminderOn: reminderOn ?? this.reminderOn,
      reminderMinuteOfDay: reminderMinuteOfDay ?? this.reminderMinuteOfDay,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      soundOn: soundOn ?? this.soundOn,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      analyticsConsent: analyticsConsent ?? this.analyticsConsent,
      crashReportConsent: crashReportConsent ?? this.crashReportConsent,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      pendingSync: pendingSync ?? this.pendingSync,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (interfaceLanguage.present) {
      map['interface_language'] = Variable<String>(interfaceLanguage.value);
    }
    if (dailyNewLimit.present) {
      map['daily_new_limit'] = Variable<int>(dailyNewLimit.value);
    }
    if (reminderOn.present) {
      map['reminder_on'] = Variable<bool>(reminderOn.value);
    }
    if (reminderMinuteOfDay.present) {
      map['reminder_minute_of_day'] = Variable<int>(reminderMinuteOfDay.value);
    }
    if (weeklyTarget.present) {
      map['weekly_target'] = Variable<int>(weeklyTarget.value);
    }
    if (soundOn.present) {
      map['sound_on'] = Variable<bool>(soundOn.value);
    }
    if (reduceMotion.present) {
      map['reduce_motion'] = Variable<bool>(reduceMotion.value);
    }
    if (analyticsConsent.present) {
      map['analytics_consent'] = Variable<bool>(analyticsConsent.value);
    }
    if (crashReportConsent.present) {
      map['crash_report_consent'] = Variable<bool>(crashReportConsent.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearnerSettingsCompanion(')
          ..write('slot: $slot, ')
          ..write('interfaceLanguage: $interfaceLanguage, ')
          ..write('dailyNewLimit: $dailyNewLimit, ')
          ..write('reminderOn: $reminderOn, ')
          ..write('reminderMinuteOfDay: $reminderMinuteOfDay, ')
          ..write('weeklyTarget: $weeklyTarget, ')
          ..write('soundOn: $soundOn, ')
          ..write('reduceMotion: $reduceMotion, ')
          ..write('analyticsConsent: $analyticsConsent, ')
          ..write('crashReportConsent: $crashReportConsent, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('pendingSync: $pendingSync')
          ..write(')'))
        .toString();
  }
}

abstract class _$LearnerDatabase extends GeneratedDatabase {
  _$LearnerDatabase(QueryExecutor e) : super(e);
  $LearnerDatabaseManager get managers => $LearnerDatabaseManager(this);
  late final $ReviewLogsTable reviewLogs = $ReviewLogsTable(this);
  late final $EnrolmentsTable enrolments = $EnrolmentsTable(this);
  late final $CanDoResultsTable canDoResults = $CanDoResultsTable(this);
  late final $DrillResultsTable drillResults = $DrillResultsTable(this);
  late final $TargetChangesTable targetChanges = $TargetChangesTable(this);
  late final $LearnerSettingsTable learnerSettings = $LearnerSettingsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    reviewLogs,
    enrolments,
    canDoResults,
    drillResults,
    targetChanges,
    learnerSettings,
  ];
}

typedef $$ReviewLogsTableCreateCompanionBuilder = ReviewLogsCompanion Function({
  required String id,
  required String courseId,
  required String itemId,
  required int atMs,
  required int utcOffsetMinutes,
  required String format,
  required bool firstTryCorrect,
  required bool retried,
  required bool hintUsed,
  required bool revealed,
  required bool skipped,
  Value<String?> grade,
  required int responseTimeMs,
  Value<bool> pendingSync,
  Value<int> rowid,
});
typedef $$ReviewLogsTableUpdateCompanionBuilder = ReviewLogsCompanion Function({
  Value<String> id,
  Value<String> courseId,
  Value<String> itemId,
  Value<int> atMs,
  Value<int> utcOffsetMinutes,
  Value<String> format,
  Value<bool> firstTryCorrect,
  Value<bool> retried,
  Value<bool> hintUsed,
  Value<bool> revealed,
  Value<bool> skipped,
  Value<String?> grade,
  Value<int> responseTimeMs,
  Value<bool> pendingSync,
  Value<int> rowid,
});

class $$ReviewLogsTableFilterComposer
    extends Composer<_$LearnerDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableFilterComposer({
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

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atMs => $composableBuilder(
    column: $table.atMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get firstTryCorrect => $composableBuilder(
    column: $table.firstTryCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get retried => $composableBuilder(
    column: $table.retried,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hintUsed => $composableBuilder(
    column: $table.hintUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get revealed => $composableBuilder(
    column: $table.revealed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewLogsTableOrderingComposer
    extends Composer<_$LearnerDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableOrderingComposer({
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

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atMs => $composableBuilder(
    column: $table.atMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get firstTryCorrect => $composableBuilder(
    column: $table.firstTryCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get retried => $composableBuilder(
    column: $table.retried,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hintUsed => $composableBuilder(
    column: $table.hintUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get revealed => $composableBuilder(
    column: $table.revealed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewLogsTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get atMs =>
      $composableBuilder(column: $table.atMs, builder: (column) => column);

  GeneratedColumn<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<bool> get firstTryCorrect => $composableBuilder(
    column: $table.firstTryCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get retried =>
      $composableBuilder(column: $table.retried, builder: (column) => column);

  GeneratedColumn<bool> get hintUsed =>
      $composableBuilder(column: $table.hintUsed, builder: (column) => column);

  GeneratedColumn<bool> get revealed =>
      $composableBuilder(column: $table.revealed, builder: (column) => column);

  GeneratedColumn<bool> get skipped =>
      $composableBuilder(column: $table.skipped, builder: (column) => column);

  GeneratedColumn<String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );
}

class $$ReviewLogsTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $ReviewLogsTable,
          ReviewLogRow,
          $$ReviewLogsTableFilterComposer,
          $$ReviewLogsTableOrderingComposer,
          $$ReviewLogsTableAnnotationComposer,
          $$ReviewLogsTableCreateCompanionBuilder,
          $$ReviewLogsTableUpdateCompanionBuilder,
          (
            ReviewLogRow,
            BaseReferences<_$LearnerDatabase, $ReviewLogsTable, ReviewLogRow>,
          ),
          ReviewLogRow,
          PrefetchHooks Function()
        > {
  $$ReviewLogsTableTableManager(_$LearnerDatabase db, $ReviewLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> courseId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int> atMs = const Value.absent(),
                Value<int> utcOffsetMinutes = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<bool> firstTryCorrect = const Value.absent(),
                Value<bool> retried = const Value.absent(),
                Value<bool> hintUsed = const Value.absent(),
                Value<bool> revealed = const Value.absent(),
                Value<bool> skipped = const Value.absent(),
                Value<String?> grade = const Value.absent(),
                Value<int> responseTimeMs = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion(
                id: id,
                courseId: courseId,
                itemId: itemId,
                atMs: atMs,
                utcOffsetMinutes: utcOffsetMinutes,
                format: format,
                firstTryCorrect: firstTryCorrect,
                retried: retried,
                hintUsed: hintUsed,
                revealed: revealed,
                skipped: skipped,
                grade: grade,
                responseTimeMs: responseTimeMs,
                pendingSync: pendingSync,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String courseId,
                required String itemId,
                required int atMs,
                required int utcOffsetMinutes,
                required String format,
                required bool firstTryCorrect,
                required bool retried,
                required bool hintUsed,
                required bool revealed,
                required bool skipped,
                Value<String?> grade = const Value.absent(),
                required int responseTimeMs,
                Value<bool> pendingSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion.insert(
                id: id,
                courseId: courseId,
                itemId: itemId,
                atMs: atMs,
                utcOffsetMinutes: utcOffsetMinutes,
                format: format,
                firstTryCorrect: firstTryCorrect,
                retried: retried,
                hintUsed: hintUsed,
                revealed: revealed,
                skipped: skipped,
                grade: grade,
                responseTimeMs: responseTimeMs,
                pendingSync: pendingSync,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogsTable, ReviewLogRow>(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $ReviewLogsTable,
                    ReviewLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $ReviewLogsTable,
      ReviewLogRow,
      $$ReviewLogsTableFilterComposer,
      $$ReviewLogsTableOrderingComposer,
      $$ReviewLogsTableAnnotationComposer,
      $$ReviewLogsTableCreateCompanionBuilder,
      $$ReviewLogsTableUpdateCompanionBuilder,
      (
        ReviewLogRow,
        BaseReferences<_$LearnerDatabase, $ReviewLogsTable, ReviewLogRow>,
      ),
      ReviewLogRow,
      PrefetchHooks Function()
    >;
typedef $$EnrolmentsTableCreateCompanionBuilder = EnrolmentsCompanion Function({
  required String id,
  required String courseId,
  required int startedAtMs,
  Value<bool> pendingSync,
  Value<int> rowid,
});
typedef $$EnrolmentsTableUpdateCompanionBuilder = EnrolmentsCompanion Function({
  Value<String> id,
  Value<String> courseId,
  Value<int> startedAtMs,
  Value<bool> pendingSync,
  Value<int> rowid,
});

class $$EnrolmentsTableFilterComposer
    extends Composer<_$LearnerDatabase, $EnrolmentsTable> {
  $$EnrolmentsTableFilterComposer({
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

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EnrolmentsTableOrderingComposer
    extends Composer<_$LearnerDatabase, $EnrolmentsTable> {
  $$EnrolmentsTableOrderingComposer({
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

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EnrolmentsTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $EnrolmentsTable> {
  $$EnrolmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );
}

class $$EnrolmentsTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $EnrolmentsTable,
          EnrolmentRow,
          $$EnrolmentsTableFilterComposer,
          $$EnrolmentsTableOrderingComposer,
          $$EnrolmentsTableAnnotationComposer,
          $$EnrolmentsTableCreateCompanionBuilder,
          $$EnrolmentsTableUpdateCompanionBuilder,
          (
            EnrolmentRow,
            BaseReferences<_$LearnerDatabase, $EnrolmentsTable, EnrolmentRow>,
          ),
          EnrolmentRow,
          PrefetchHooks Function()
        > {
  $$EnrolmentsTableTableManager(_$LearnerDatabase db, $EnrolmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EnrolmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EnrolmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EnrolmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> courseId = const Value.absent(),
                Value<int> startedAtMs = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnrolmentsCompanion(
                id: id,
                courseId: courseId,
                startedAtMs: startedAtMs,
                pendingSync: pendingSync,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String courseId,
                required int startedAtMs,
                Value<bool> pendingSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnrolmentsCompanion.insert(
                id: id,
                courseId: courseId,
                startedAtMs: startedAtMs,
                pendingSync: pendingSync,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EnrolmentsTable, EnrolmentRow>(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $EnrolmentsTable,
                    EnrolmentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EnrolmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $EnrolmentsTable,
      EnrolmentRow,
      $$EnrolmentsTableFilterComposer,
      $$EnrolmentsTableOrderingComposer,
      $$EnrolmentsTableAnnotationComposer,
      $$EnrolmentsTableCreateCompanionBuilder,
      $$EnrolmentsTableUpdateCompanionBuilder,
      (
        EnrolmentRow,
        BaseReferences<_$LearnerDatabase, $EnrolmentsTable, EnrolmentRow>,
      ),
      EnrolmentRow,
      PrefetchHooks Function()
    >;
typedef $$CanDoResultsTableCreateCompanionBuilder =
    CanDoResultsCompanion Function({
      required String id,
      required String courseId,
      required String unitId,
      required String selfRating,
      required int taskCorrect,
      required int taskTotal,
      required int atMs,
      required int utcOffsetMinutes,
      Value<bool> pendingSync,
      Value<int> rowid,
    });
typedef $$CanDoResultsTableUpdateCompanionBuilder =
    CanDoResultsCompanion Function({
      Value<String> id,
      Value<String> courseId,
      Value<String> unitId,
      Value<String> selfRating,
      Value<int> taskCorrect,
      Value<int> taskTotal,
      Value<int> atMs,
      Value<int> utcOffsetMinutes,
      Value<bool> pendingSync,
      Value<int> rowid,
    });

class $$CanDoResultsTableFilterComposer
    extends Composer<_$LearnerDatabase, $CanDoResultsTable> {
  $$CanDoResultsTableFilterComposer({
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

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selfRating => $composableBuilder(
    column: $table.selfRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taskCorrect => $composableBuilder(
    column: $table.taskCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taskTotal => $composableBuilder(
    column: $table.taskTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atMs => $composableBuilder(
    column: $table.atMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CanDoResultsTableOrderingComposer
    extends Composer<_$LearnerDatabase, $CanDoResultsTable> {
  $$CanDoResultsTableOrderingComposer({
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

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selfRating => $composableBuilder(
    column: $table.selfRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taskCorrect => $composableBuilder(
    column: $table.taskCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taskTotal => $composableBuilder(
    column: $table.taskTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atMs => $composableBuilder(
    column: $table.atMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CanDoResultsTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $CanDoResultsTable> {
  $$CanDoResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get selfRating => $composableBuilder(
    column: $table.selfRating,
    builder: (column) => column,
  );

  GeneratedColumn<int> get taskCorrect => $composableBuilder(
    column: $table.taskCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get taskTotal =>
      $composableBuilder(column: $table.taskTotal, builder: (column) => column);

  GeneratedColumn<int> get atMs =>
      $composableBuilder(column: $table.atMs, builder: (column) => column);

  GeneratedColumn<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );
}

class $$CanDoResultsTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $CanDoResultsTable,
          CanDoResultRow,
          $$CanDoResultsTableFilterComposer,
          $$CanDoResultsTableOrderingComposer,
          $$CanDoResultsTableAnnotationComposer,
          $$CanDoResultsTableCreateCompanionBuilder,
          $$CanDoResultsTableUpdateCompanionBuilder,
          (
            CanDoResultRow,
            BaseReferences<
              _$LearnerDatabase,
              $CanDoResultsTable,
              CanDoResultRow
            >,
          ),
          CanDoResultRow,
          PrefetchHooks Function()
        > {
  $$CanDoResultsTableTableManager(
    _$LearnerDatabase db,
    $CanDoResultsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CanDoResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CanDoResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CanDoResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> courseId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> selfRating = const Value.absent(),
                Value<int> taskCorrect = const Value.absent(),
                Value<int> taskTotal = const Value.absent(),
                Value<int> atMs = const Value.absent(),
                Value<int> utcOffsetMinutes = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CanDoResultsCompanion(
                id: id,
                courseId: courseId,
                unitId: unitId,
                selfRating: selfRating,
                taskCorrect: taskCorrect,
                taskTotal: taskTotal,
                atMs: atMs,
                utcOffsetMinutes: utcOffsetMinutes,
                pendingSync: pendingSync,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String courseId,
                required String unitId,
                required String selfRating,
                required int taskCorrect,
                required int taskTotal,
                required int atMs,
                required int utcOffsetMinutes,
                Value<bool> pendingSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CanDoResultsCompanion.insert(
                id: id,
                courseId: courseId,
                unitId: unitId,
                selfRating: selfRating,
                taskCorrect: taskCorrect,
                taskTotal: taskTotal,
                atMs: atMs,
                utcOffsetMinutes: utcOffsetMinutes,
                pendingSync: pendingSync,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CanDoResultsTable, CanDoResultRow>(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $CanDoResultsTable,
                    CanDoResultRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CanDoResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $CanDoResultsTable,
      CanDoResultRow,
      $$CanDoResultsTableFilterComposer,
      $$CanDoResultsTableOrderingComposer,
      $$CanDoResultsTableAnnotationComposer,
      $$CanDoResultsTableCreateCompanionBuilder,
      $$CanDoResultsTableUpdateCompanionBuilder,
      (
        CanDoResultRow,
        BaseReferences<_$LearnerDatabase, $CanDoResultsTable, CanDoResultRow>,
      ),
      CanDoResultRow,
      PrefetchHooks Function()
    >;
typedef $$DrillResultsTableCreateCompanionBuilder =
    DrillResultsCompanion Function({
      required String id,
      required String courseId,
      required String contrast,
      required String itemPlayed,
      required String itemChosen,
      required int atMs,
      required int utcOffsetMinutes,
      Value<bool> pendingSync,
      Value<int> rowid,
    });
typedef $$DrillResultsTableUpdateCompanionBuilder =
    DrillResultsCompanion Function({
      Value<String> id,
      Value<String> courseId,
      Value<String> contrast,
      Value<String> itemPlayed,
      Value<String> itemChosen,
      Value<int> atMs,
      Value<int> utcOffsetMinutes,
      Value<bool> pendingSync,
      Value<int> rowid,
    });

class $$DrillResultsTableFilterComposer
    extends Composer<_$LearnerDatabase, $DrillResultsTable> {
  $$DrillResultsTableFilterComposer({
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

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contrast => $composableBuilder(
    column: $table.contrast,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemPlayed => $composableBuilder(
    column: $table.itemPlayed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemChosen => $composableBuilder(
    column: $table.itemChosen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atMs => $composableBuilder(
    column: $table.atMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DrillResultsTableOrderingComposer
    extends Composer<_$LearnerDatabase, $DrillResultsTable> {
  $$DrillResultsTableOrderingComposer({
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

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contrast => $composableBuilder(
    column: $table.contrast,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemPlayed => $composableBuilder(
    column: $table.itemPlayed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemChosen => $composableBuilder(
    column: $table.itemChosen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atMs => $composableBuilder(
    column: $table.atMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DrillResultsTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $DrillResultsTable> {
  $$DrillResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<String> get contrast =>
      $composableBuilder(column: $table.contrast, builder: (column) => column);

  GeneratedColumn<String> get itemPlayed => $composableBuilder(
    column: $table.itemPlayed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get itemChosen => $composableBuilder(
    column: $table.itemChosen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get atMs =>
      $composableBuilder(column: $table.atMs, builder: (column) => column);

  GeneratedColumn<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );
}

class $$DrillResultsTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $DrillResultsTable,
          DrillResultRow,
          $$DrillResultsTableFilterComposer,
          $$DrillResultsTableOrderingComposer,
          $$DrillResultsTableAnnotationComposer,
          $$DrillResultsTableCreateCompanionBuilder,
          $$DrillResultsTableUpdateCompanionBuilder,
          (
            DrillResultRow,
            BaseReferences<
              _$LearnerDatabase,
              $DrillResultsTable,
              DrillResultRow
            >,
          ),
          DrillResultRow,
          PrefetchHooks Function()
        > {
  $$DrillResultsTableTableManager(
    _$LearnerDatabase db,
    $DrillResultsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DrillResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DrillResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DrillResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> courseId = const Value.absent(),
                Value<String> contrast = const Value.absent(),
                Value<String> itemPlayed = const Value.absent(),
                Value<String> itemChosen = const Value.absent(),
                Value<int> atMs = const Value.absent(),
                Value<int> utcOffsetMinutes = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrillResultsCompanion(
                id: id,
                courseId: courseId,
                contrast: contrast,
                itemPlayed: itemPlayed,
                itemChosen: itemChosen,
                atMs: atMs,
                utcOffsetMinutes: utcOffsetMinutes,
                pendingSync: pendingSync,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String courseId,
                required String contrast,
                required String itemPlayed,
                required String itemChosen,
                required int atMs,
                required int utcOffsetMinutes,
                Value<bool> pendingSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrillResultsCompanion.insert(
                id: id,
                courseId: courseId,
                contrast: contrast,
                itemPlayed: itemPlayed,
                itemChosen: itemChosen,
                atMs: atMs,
                utcOffsetMinutes: utcOffsetMinutes,
                pendingSync: pendingSync,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DrillResultsTable, DrillResultRow>(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $DrillResultsTable,
                    DrillResultRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DrillResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $DrillResultsTable,
      DrillResultRow,
      $$DrillResultsTableFilterComposer,
      $$DrillResultsTableOrderingComposer,
      $$DrillResultsTableAnnotationComposer,
      $$DrillResultsTableCreateCompanionBuilder,
      $$DrillResultsTableUpdateCompanionBuilder,
      (
        DrillResultRow,
        BaseReferences<_$LearnerDatabase, $DrillResultsTable, DrillResultRow>,
      ),
      DrillResultRow,
      PrefetchHooks Function()
    >;
typedef $$TargetChangesTableCreateCompanionBuilder =
    TargetChangesCompanion Function({
      required String id,
      required int weeklyTarget,
      required int atMs,
      required int utcOffsetMinutes,
      Value<bool> pendingSync,
      Value<int> rowid,
    });
typedef $$TargetChangesTableUpdateCompanionBuilder =
    TargetChangesCompanion Function({
      Value<String> id,
      Value<int> weeklyTarget,
      Value<int> atMs,
      Value<int> utcOffsetMinutes,
      Value<bool> pendingSync,
      Value<int> rowid,
    });

class $$TargetChangesTableFilterComposer
    extends Composer<_$LearnerDatabase, $TargetChangesTable> {
  $$TargetChangesTableFilterComposer({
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

  ColumnFilters<int> get weeklyTarget => $composableBuilder(
    column: $table.weeklyTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atMs => $composableBuilder(
    column: $table.atMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TargetChangesTableOrderingComposer
    extends Composer<_$LearnerDatabase, $TargetChangesTable> {
  $$TargetChangesTableOrderingComposer({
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

  ColumnOrderings<int> get weeklyTarget => $composableBuilder(
    column: $table.weeklyTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atMs => $composableBuilder(
    column: $table.atMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TargetChangesTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $TargetChangesTable> {
  $$TargetChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get weeklyTarget => $composableBuilder(
    column: $table.weeklyTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get atMs =>
      $composableBuilder(column: $table.atMs, builder: (column) => column);

  GeneratedColumn<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );
}

class $$TargetChangesTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $TargetChangesTable,
          TargetChangeRow,
          $$TargetChangesTableFilterComposer,
          $$TargetChangesTableOrderingComposer,
          $$TargetChangesTableAnnotationComposer,
          $$TargetChangesTableCreateCompanionBuilder,
          $$TargetChangesTableUpdateCompanionBuilder,
          (
            TargetChangeRow,
            BaseReferences<
              _$LearnerDatabase,
              $TargetChangesTable,
              TargetChangeRow
            >,
          ),
          TargetChangeRow,
          PrefetchHooks Function()
        > {
  $$TargetChangesTableTableManager(
    _$LearnerDatabase db,
    $TargetChangesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TargetChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TargetChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TargetChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> weeklyTarget = const Value.absent(),
                Value<int> atMs = const Value.absent(),
                Value<int> utcOffsetMinutes = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TargetChangesCompanion(
                id: id,
                weeklyTarget: weeklyTarget,
                atMs: atMs,
                utcOffsetMinutes: utcOffsetMinutes,
                pendingSync: pendingSync,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int weeklyTarget,
                required int atMs,
                required int utcOffsetMinutes,
                Value<bool> pendingSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TargetChangesCompanion.insert(
                id: id,
                weeklyTarget: weeklyTarget,
                atMs: atMs,
                utcOffsetMinutes: utcOffsetMinutes,
                pendingSync: pendingSync,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TargetChangesTable, TargetChangeRow>(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $TargetChangesTable,
                    TargetChangeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TargetChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $TargetChangesTable,
      TargetChangeRow,
      $$TargetChangesTableFilterComposer,
      $$TargetChangesTableOrderingComposer,
      $$TargetChangesTableAnnotationComposer,
      $$TargetChangesTableCreateCompanionBuilder,
      $$TargetChangesTableUpdateCompanionBuilder,
      (
        TargetChangeRow,
        BaseReferences<_$LearnerDatabase, $TargetChangesTable, TargetChangeRow>,
      ),
      TargetChangeRow,
      PrefetchHooks Function()
    >;
typedef $$LearnerSettingsTableCreateCompanionBuilder =
    LearnerSettingsCompanion Function({
      Value<int> slot,
      required String interfaceLanguage,
      required int dailyNewLimit,
      required bool reminderOn,
      Value<int?> reminderMinuteOfDay,
      required int weeklyTarget,
      required bool soundOn,
      required bool reduceMotion,
      required bool analyticsConsent,
      required bool crashReportConsent,
      required int updatedAtMs,
      Value<bool> pendingSync,
    });
typedef $$LearnerSettingsTableUpdateCompanionBuilder =
    LearnerSettingsCompanion Function({
      Value<int> slot,
      Value<String> interfaceLanguage,
      Value<int> dailyNewLimit,
      Value<bool> reminderOn,
      Value<int?> reminderMinuteOfDay,
      Value<int> weeklyTarget,
      Value<bool> soundOn,
      Value<bool> reduceMotion,
      Value<bool> analyticsConsent,
      Value<bool> crashReportConsent,
      Value<int> updatedAtMs,
      Value<bool> pendingSync,
    });

class $$LearnerSettingsTableFilterComposer
    extends Composer<_$LearnerDatabase, $LearnerSettingsTable> {
  $$LearnerSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get interfaceLanguage => $composableBuilder(
    column: $table.interfaceLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyNewLimit => $composableBuilder(
    column: $table.dailyNewLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderOn => $composableBuilder(
    column: $table.reminderOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinuteOfDay => $composableBuilder(
    column: $table.reminderMinuteOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyTarget => $composableBuilder(
    column: $table.weeklyTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get soundOn => $composableBuilder(
    column: $table.soundOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get analyticsConsent => $composableBuilder(
    column: $table.analyticsConsent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get crashReportConsent => $composableBuilder(
    column: $table.crashReportConsent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LearnerSettingsTableOrderingComposer
    extends Composer<_$LearnerDatabase, $LearnerSettingsTable> {
  $$LearnerSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get interfaceLanguage => $composableBuilder(
    column: $table.interfaceLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyNewLimit => $composableBuilder(
    column: $table.dailyNewLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderOn => $composableBuilder(
    column: $table.reminderOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinuteOfDay => $composableBuilder(
    column: $table.reminderMinuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyTarget => $composableBuilder(
    column: $table.weeklyTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get soundOn => $composableBuilder(
    column: $table.soundOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get analyticsConsent => $composableBuilder(
    column: $table.analyticsConsent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get crashReportConsent => $composableBuilder(
    column: $table.crashReportConsent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearnerSettingsTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $LearnerSettingsTable> {
  $$LearnerSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get interfaceLanguage => $composableBuilder(
    column: $table.interfaceLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyNewLimit => $composableBuilder(
    column: $table.dailyNewLimit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminderOn => $composableBuilder(
    column: $table.reminderOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinuteOfDay => $composableBuilder(
    column: $table.reminderMinuteOfDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklyTarget => $composableBuilder(
    column: $table.weeklyTarget,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get soundOn =>
      $composableBuilder(column: $table.soundOn, builder: (column) => column);

  GeneratedColumn<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get analyticsConsent => $composableBuilder(
    column: $table.analyticsConsent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get crashReportConsent => $composableBuilder(
    column: $table.crashReportConsent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );
}

class $$LearnerSettingsTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $LearnerSettingsTable,
          SettingsRow,
          $$LearnerSettingsTableFilterComposer,
          $$LearnerSettingsTableOrderingComposer,
          $$LearnerSettingsTableAnnotationComposer,
          $$LearnerSettingsTableCreateCompanionBuilder,
          $$LearnerSettingsTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<
              _$LearnerDatabase,
              $LearnerSettingsTable,
              SettingsRow
            >,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$LearnerSettingsTableTableManager(
    _$LearnerDatabase db,
    $LearnerSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearnerSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearnerSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearnerSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                Value<String> interfaceLanguage = const Value.absent(),
                Value<int> dailyNewLimit = const Value.absent(),
                Value<bool> reminderOn = const Value.absent(),
                Value<int?> reminderMinuteOfDay = const Value.absent(),
                Value<int> weeklyTarget = const Value.absent(),
                Value<bool> soundOn = const Value.absent(),
                Value<bool> reduceMotion = const Value.absent(),
                Value<bool> analyticsConsent = const Value.absent(),
                Value<bool> crashReportConsent = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
              }) => LearnerSettingsCompanion(
                slot: slot,
                interfaceLanguage: interfaceLanguage,
                dailyNewLimit: dailyNewLimit,
                reminderOn: reminderOn,
                reminderMinuteOfDay: reminderMinuteOfDay,
                weeklyTarget: weeklyTarget,
                soundOn: soundOn,
                reduceMotion: reduceMotion,
                analyticsConsent: analyticsConsent,
                crashReportConsent: crashReportConsent,
                updatedAtMs: updatedAtMs,
                pendingSync: pendingSync,
              ),
          createCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                required String interfaceLanguage,
                required int dailyNewLimit,
                required bool reminderOn,
                Value<int?> reminderMinuteOfDay = const Value.absent(),
                required int weeklyTarget,
                required bool soundOn,
                required bool reduceMotion,
                required bool analyticsConsent,
                required bool crashReportConsent,
                required int updatedAtMs,
                Value<bool> pendingSync = const Value.absent(),
              }) => LearnerSettingsCompanion.insert(
                slot: slot,
                interfaceLanguage: interfaceLanguage,
                dailyNewLimit: dailyNewLimit,
                reminderOn: reminderOn,
                reminderMinuteOfDay: reminderMinuteOfDay,
                weeklyTarget: weeklyTarget,
                soundOn: soundOn,
                reduceMotion: reduceMotion,
                analyticsConsent: analyticsConsent,
                crashReportConsent: crashReportConsent,
                updatedAtMs: updatedAtMs,
                pendingSync: pendingSync,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearnerSettingsTable, SettingsRow>(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $LearnerSettingsTable,
                    SettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LearnerSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $LearnerSettingsTable,
      SettingsRow,
      $$LearnerSettingsTableFilterComposer,
      $$LearnerSettingsTableOrderingComposer,
      $$LearnerSettingsTableAnnotationComposer,
      $$LearnerSettingsTableCreateCompanionBuilder,
      $$LearnerSettingsTableUpdateCompanionBuilder,
      (
        SettingsRow,
        BaseReferences<_$LearnerDatabase, $LearnerSettingsTable, SettingsRow>,
      ),
      SettingsRow,
      PrefetchHooks Function()
    >;

class $LearnerDatabaseManager {
  final _$LearnerDatabase _db;
  $LearnerDatabaseManager(this._db);
  $$ReviewLogsTableTableManager get reviewLogs =>
      $$ReviewLogsTableTableManager(_db, _db.reviewLogs);
  $$EnrolmentsTableTableManager get enrolments =>
      $$EnrolmentsTableTableManager(_db, _db.enrolments);
  $$CanDoResultsTableTableManager get canDoResults =>
      $$CanDoResultsTableTableManager(_db, _db.canDoResults);
  $$DrillResultsTableTableManager get drillResults =>
      $$DrillResultsTableTableManager(_db, _db.drillResults);
  $$TargetChangesTableTableManager get targetChanges =>
      $$TargetChangesTableTableManager(_db, _db.targetChanges);
  $$LearnerSettingsTableTableManager get learnerSettings =>
      $$LearnerSettingsTableTableManager(_db, _db.learnerSettings);
}
