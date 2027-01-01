import 'package:drift/drift.dart';

import '../../core/content/course.dart';
import '../services/content_database.dart';
import '../services/gloss_database.dart';

/// Reads one course and its glosses (spec 4, 11). It never writes.
class ContentRepository {
  ContentRepository._(this._course, this._glosses);

  /// Checks both files before anything is read: a damaged file, a file of
  /// another version or a gloss file of another course is [UnreadableContent],
  /// never a course that quietly shows nothing.
  static Future<ContentRepository> open(
    CourseDatabase course,
    GlossDatabase glosses,
  ) async {
    final repo = ContentRepository._(course, glosses);
    final Map<String, String> credits;
    final String id;
    try {
      id = await repo.courseId();
      credits = await repo.glossCredits();
    } on UnreadableContent {
      rethrow;
    } on Object catch (e) {
      throw UnreadableContent('content file cannot be read: $e');
    }
    final glossCourse = '${credits['lang']}-${credits['gloss_lang']}';
    if (glossCourse != id) {
      throw UnreadableContent(
        'glosses are for $glossCourse, the course is $id',
      );
    }
    return repo;
  }

  final CourseDatabase _course;
  final GlossDatabase _glosses;

  Future<String> courseId() async =>
      (await _meta())['course_id'] ??
      (throw const UnreadableContent('no course_id'));

  Future<Map<String, String>> _meta() async => {
    for (final r in await _course.select(_course.courseMeta).get())
      r.key: r.value,
  };

  /// Licence and source of the glosses, for the licences screen.
  Future<Map<String, String>> glossCredits() async => {
    for (final r in await _glosses.select(_glosses.glossMeta).get())
      r.key: r.value,
  };

  /// Everyone who wrote or translated a sentence of the course, each once, in
  /// alphabetical order (spec 11).
  Future<List<String>> people() async => {
    for (final i in await _course.select(_course.items).get()) ...[i.author, i.translationAuthor],
  }.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  /// The licences the course's sentences and translations carry.
  Future<List<String>> sentenceLicences() async => {
    for (final i in await _course.select(_course.items).get()) ...[i.licence, i.translationLicence],
  }.toList()..sort();

  /// The units in course order.
  Future<List<CourseUnit>> units() async {
    final units = await (_course.select(
      _course.units,
    )..orderBy([(t) => OrderingTerm(expression: t.n)])).get();
    final statements = await (_course.select(
      _course.statements,
    )..orderBy([(t) => OrderingTerm(expression: t.n)])).get();
    final items = await (_course.select(
      _course.unitItems,
    )..orderBy([(t) => OrderingTerm(expression: t.n)])).get();
    final retired = {
      for (final r in await (_course.select(
        _course.items,
      )..where((t) => t.retired.equals(true))).get())
        r.id,
    };
    // Retired sentences are never taught or checked; old answers still find
    // them through [item].
    List<String> ids(String unit, String role) => List.unmodifiable([
      for (final i in items)
        if (i.unitId == unit && i.role == role && !retired.contains(i.itemId))
          '${i.itemId}',
    ]);
    return List.unmodifiable([
      for (final u in units)
        CourseUnit(
          id: u.id,
          level: u.level,
          goal: u.goal,
          statements: List.unmodifiable([
            for (final s in statements)
              if (s.unitId == u.id) s.statement,
          ]),
          taught: ids(u.id, 'teach'),
          tasks: ids(u.id, 'task'),
        ),
    ]);
  }

  /// Every taught sentence in order, without the reserved task sentences and
  /// retired ones: the `itemOrder` of the session builder (spec 5.8).
  Future<List<String>> teachingOrder() async {
    final q =
        _course.select(_course.unitItems).join([
            innerJoin(
              _course.units,
              _course.units.id.equalsExp(_course.unitItems.unitId),
            ),
            innerJoin(
              _course.items,
              _course.items.id.equalsExp(_course.unitItems.itemId),
            ),
          ])
          ..where(
            _course.unitItems.role.equals('teach') &
                _course.items.retired.equals(false),
          )
          ..orderBy([
            OrderingTerm(expression: _course.units.n),
            OrderingTerm(expression: _course.unitItems.n),
          ]);
    return [
      for (final r in await q.get()) '${r.readTable(_course.unitItems).itemId}',
    ];
  }

  /// Every sentence id [item] can answer for, merged ones included.
  Future<Set<String>> itemIds() async => {
    for (final i in await _course.select(_course.items).get()) '${i.id}',
    for (final a in await _course.select(_course.aliases).get()) '${a.oldId}',
  };

  /// The sentence a learner's record points to, or null when this course has
  /// none. A merged sentence resolves to the one that replaced it, so old
  /// answers keep working and are never rewritten (owner, 2026-12-15).
  Future<CourseItem?> item(String itemId) async {
    final asked = int.tryParse(itemId);
    if (asked == null) return null;
    final alias = await (_course.select(
      _course.aliases,
    )..where((t) => t.oldId.equals(asked))).getSingleOrNull();
    final id = alias?.itemId ?? asked;
    final row = await (_course.select(
      _course.items,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final tokens =
        await (_course.select(_course.tokens)
              ..where((t) => t.itemId.equals(id))
              ..orderBy([(t) => OrderingTerm(expression: t.n)]))
            .get();
    return CourseItem(
      id: '$id',
      sentence: CreditedText(
        sentenceId: id,
        text: row.sentence,
        author: row.author,
        licence: row.licence,
      ),
      translation: CreditedText(
        sentenceId: row.translationId,
        text: row.translation,
        author: row.translationAuthor,
        licence: row.translationLicence,
      ),
      tokens: List.unmodifiable([
        for (final t in tokens)
          SentenceToken(
            start: t.start,
            end: t.start + t.length,
            wordId: t.wordId,
            affixes: _tags(t.affixes),
          ),
      ]),
    );
  }

  static List<String> _tags(String joined) =>
      joined.isEmpty ? const [] : List.unmodifiable(joined.split(' '));

  /// What each sentence needs the learner to know, for `knownWords`: its
  /// words, and its A1 affixes as `affix:<tag>` (spec 4: a Turkish word
  /// counts as known only with its affixes).
  Future<Map<String, Set<String>>> lemmasByItem() async {
    final out = <String, Set<String>>{};
    for (final t in await _course.select(_course.tokens).get()) {
      final id = t.wordId;
      if (id == null) continue;
      (out['${t.itemId}'] ??= {}).addAll([
        id,
        for (final a in _tags(t.affixes)) 'affix:$a',
      ]);
    }
    return out;
  }

  /// Up to three meanings of a word, in dictionary order; empty when the
  /// dictionary has none.
  Future<List<String>> glosses(String wordId) async => [
    for (final g
        in await (_glosses.select(_glosses.glosses)
              ..where((t) => t.wordId.equals(wordId))
              ..orderBy([(t) => OrderingTerm(expression: t.n)])
              ..limit(3))
            .get())
      g.gloss,
  ];
}
