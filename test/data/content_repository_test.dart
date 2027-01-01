// Spec 4, 11: the app reads the course file that tool/content builds. The
// fixture is a built file: two units of real Tatoeba sentences with their real
// ids, authors and licences, and placeholder goals ("Test goal: ...").
import 'dart:io';

import 'package:drift/drift.dart'
    show GenerationContext, QueryExecutor, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/data/repositories/content_repository.dart';
import 'package:spark_lingo/data/services/content_database.dart';
import 'package:spark_lingo/data/services/gloss_database.dart';

import '../support/shelf_sql.dart';

const _course = 'test/data/fixtures/tr-en.db';
const _glosses = 'test/data/fixtures/tr-en-glosses.db';

/// A copy of the file, so no test can change the fixture. [change] is SQL run first.
QueryExecutor _open(String path, {String? change}) {
  final dir = Directory.systemTemp.createTempSync('spark_content');
  addTearDown(() => dir.deleteSync(recursive: true));
  final copy = File(path).copySync('${dir.path}/copy.db');
  return NativeDatabase(
    copy,
    setup: (db) => change == null ? null : db.execute(change),
  );
}

Future<ContentRepository> _repo({
  String? change,
  String? glossChange,
  String coursePath = _course,
}) {
  final course = CourseDatabase(_open(coursePath, change: change));
  final glosses = GlossDatabase(_open(_glosses, change: glossChange));
  addTearDown(course.close);
  addTearDown(glosses.close);
  return ContentRepository.open(course, glosses);
}

String _type(String sql) =>
    sql.contains('INT') || sql == 'BOOLEAN' ? 'INTEGER' : sql;

void main() {
  // Each test opens its own copy of the file.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('the app describes exactly the tables the build writes', () async {
    for (final (path, db, unread) in [
      (_course, CourseDatabase(_open(_course)), <String>{}),
      // The gloss file's word list is for people checking coverage.
      (_glosses, GlossDatabase(_open(_glosses)), {'word'}),
    ]) {
      addTearDown(db.close);
      final built = await db
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .get();
      expect(
        {for (final r in built) r.read<String>('name')},
        {for (final t in db.allTables) t.actualTableName, ...unread},
        reason: path,
      );
      for (final table in db.allTables) {
        final built =
            (await db
                    .customSelect(
                      'PRAGMA table_info("${table.actualTableName}")',
                    )
                    .get())
                .map(
                  (r) =>
                      '${r.read<String>('name')}:${_type(r.read<String>('type'))}:${r.read<int>('notnull') == 1 || r.read<int>('pk') > 0}',
                );
        expect(
          [
            for (final c in table.$columns)
              '${c.name}:${_type(c.type.sqlTypeName(GenerationContext.fromDb(db)))}:${!c.$nullable}',
          ],
          built.toList(),
          reason: '$path ${table.actualTableName}',
        );
      }
    }
  });

  test(
    'units come in course order with goal, statements and sentences',
    () async {
      final repo = await _repo();
      expect(await repo.courseId(), 'tr-en');
      final units = await repo.units();
      expect(units.map((u) => u.id), ['greetings', 'family']);
      for (final u in units) {
        expect(u.taught, hasLength(20));
        expect(u.tasks.length, inInclusiveRange(3, 5));
        expect(u.statements, isNotEmpty);
      }
    },
  );

  test(
    'the teaching order holds every taught sentence once and no task sentence',
    () async {
      final repo = await _repo();
      final units = await repo.units();
      final order = await repo.teachingOrder();
      expect(order, [for (final u in units) ...u.taught]);
      expect(
        order.toSet().intersection({for (final u in units) ...u.tasks}),
        isEmpty,
      );
    },
  );

  test(
    'every sentence carries both authors, both ids and accepted licences',
    () async {
      final repo = await _repo();
      for (final u in await repo.units()) {
        for (final id in [...u.taught, ...u.tasks]) {
          final item = (await repo.item(id))!;
          expect(item.id, id);
          for (final side in [item.sentence, item.translation]) {
            expect(side.author, isNotEmpty);
            expect(side.sentenceId, greaterThan(0));
            expect(['CC BY 2.0 FR', 'CC0 1.0'], contains(side.licence));
          }
        }
      }
    },
  );

  test(
    'words are cut from the sentence itself and leave only marks and spaces',
    () async {
      final repo = await _repo();
      final letters = RegExp(r'[\p{L}\p{N}]', unicode: true);
      for (final id in await repo.teachingOrder()) {
        final item = (await repo.item(id))!;
        var at = 0;
        for (final t in item.tokens) {
          expect(
            letters.hasMatch(item.sentence.text.substring(at, t.start)),
            isFalse,
            reason: item.sentence.text,
          );
          expect(item.surface(t).trim(), item.surface(t));
          at = t.end;
        }
        expect(
          letters.hasMatch(item.sentence.text.substring(at)),
          isFalse,
          reason: item.sentence.text,
        );
      }
    },
  );

  test('a Turkish word needs its stem and its A1 affixes', () async {
    final needs = await (await _repo()).lemmasByItem();
    expect(
      needs.values.expand((s) => s).where((s) => s.startsWith('affix:')),
      isNotEmpty,
    );
    expect(
      needs.values.every((s) => s.any((w) => !w.startsWith('affix:'))),
      isTrue,
    );
  });

  test('a merged sentence leads to the one that replaced it', () async {
    final id = (await (await _repo()).teachingOrder()).first;
    final repo = await _repo(change: 'INSERT INTO alias VALUES (1, $id)');
    expect((await repo.item('1'))!.id, id);
    expect(await repo.item('2'), isNull);
    expect(await repo.item('not a number'), isNull);
  });

  test('an old answer to a merged sentence still counts for the words of the new one', () async {
    final id = (await (await _repo()).teachingOrder()).first;
    final needs = await (await _repo(change: 'INSERT INTO alias VALUES (1, $id)')).lemmasByItem();
    expect(needs['1'], needs[id]);
  });

  test(
    'a retired sentence is not taught but old answers still find it',
    () async {
      final id = (await (await _repo()).teachingOrder()).first;
      final repo = await _repo(
        change: 'UPDATE item SET retired = 1 WHERE id = $id',
      );
      expect(await repo.teachingOrder(), isNot(contains(id)));
      expect((await repo.item(id))!.id, id);
    },
  );

  test(
    'glosses belong to words of the course and name their licence',
    () async {
      final repo = await _repo();
      final words = {
        for (final s in (await repo.lemmasByItem()).values)
          ...s.where((w) => !w.startsWith('affix:')),
      };
      final found = [for (final w in words) await repo.glosses(w)];
      expect(found.where((g) => g.isNotEmpty), isNotEmpty);
      expect(found.every((g) => g.length <= 3), isTrue);
      expect((await repo.glossCredits())['licence'], 'CC BY-SA 4.0');
    },
  );

  test('an empty, damaged or other-version file is an error, never an empty course', () async {
    final empty = CourseDatabase(NativeDatabase.memory());
    final glosses = GlossDatabase(_open(_glosses));
    addTearDown(empty.close);
    addTearDown(glosses.close);
    await expectLater(
      ContentRepository.open(empty, glosses),
      throwsA(isA<UnreadableContent>()),
    );
    await expectLater(
      _repo(change: 'PRAGMA user_version = 1'),
      throwsA(isA<UnreadableContent>()),
    );
    final dir = Directory.systemTemp.createTempSync('spark_content');
    addTearDown(() => dir.deleteSync(recursive: true));
    final damaged = File('${dir.path}/damaged.db')
      ..writeAsBytesSync(File(_course).readAsBytesSync().sublist(0, 2048));
    await expectLater(
      _repo(coursePath: damaged.path),
      throwsA(isA<UnreadableContent>()),
    );
    final garbage = File('${dir.path}/garbage.db')
      ..writeAsStringSync('not a database ' * 300);
    await expectLater(
      _repo(coursePath: garbage.path),
      throwsA(isA<UnreadableContent>()),
    );
  });

  test('a word shows at most three meanings', () async {
    const word =
        '(SELECT word_id FROM gloss GROUP BY word_id '
        'ORDER BY count(*) DESC, word_id LIMIT 1)';
    final repo = await _repo(
      glossChange:
          'INSERT INTO gloss SELECT word_id, n + 10, text FROM gloss '
          'WHERE word_id = $word UNION ALL SELECT word_id, n + 20, text '
          'FROM gloss WHERE word_id = $word',
    );
    final id = (await (await _repo()).lemmasByItem()).values
        .expand((s) => s)
        .toSet()
        .toList();
    final most = [for (final w in id) (await repo.glosses(w)).length];
    // The word now has at least four meanings in the file.
    expect(most.reduce((a, b) => a > b ? a : b), 3);
  });

  test('shelves come in order, each word with the endings that must be known', () async {
    expect(await (await _repo()).shelves(), isEmpty, reason: 'the fixture has none');
    final order = await (await _repo()).teachingOrder();
    final repo = await _repo(change: shelfSql(order.take(3).toList()));
    final shelf = (await repo.shelves()).single;
    expect((shelf.id, shelf.title), ('test', 'Test shelf'));
    expect(shelf.itemIds, order.take(3));
    final item = (await repo.item(order.first))!;
    final counted = [for (final t in item.tokens) if (t.wordId != null) t];
    expect(shelf.words.take(counted.length), [
      for (final t in counted) {t.wordId, for (final a in t.affixes) 'affix:$a'},
    ]);
  });

  test('a retired sentence leaves its shelf', () async {
    final ids = (await (await _repo()).teachingOrder()).take(2).toList();
    final repo = await _repo(change: '${shelfSql(ids)}; UPDATE item SET retired = 1 WHERE id = ${ids.first}');
    expect((await repo.shelves()).single.itemIds, [ids.last]);
  });

  test('a word is shown as the dictionary lists it', () async {
    final repo = await _repo();
    final item = (await repo.item((await repo.teachingOrder()).first))!;
    final id = item.tokens.firstWhere((t) => t.wordId != null).wordId!;
    final word = (await repo.word(id))!;
    expect(word.lemma, isNotEmpty);
    expect(word.meanings, await repo.glosses(id));
    expect(await repo.word('none'), isNull);
  });

  test('a gloss file of another course is an error', () async {
    await expectLater(
      _repo(glossChange: "UPDATE meta SET value = 'es' WHERE key = 'lang'"),
      throwsA(isA<UnreadableContent>()),
    );
  });

  test('a retired sentence leaves its unit as well', () async {
    final id = (await (await _repo()).teachingOrder()).first;
    final repo = await _repo(
      change: 'UPDATE item SET retired = 1 WHERE id = $id',
    );
    final units = await repo.units();
    expect([for (final u in units) ...u.taught], await repo.teachingOrder());
  });

  test('the fixture is a file a browser can open', () {
    for (final path in [_course, _glosses]) {
      // Bytes 18 and 19 of an SQLite header are 1 for a rollback journal, 2 for WAL.
      expect(File(path).readAsBytesSync().sublist(18, 20), [
        1,
        1,
      ], reason: path);
    }
  });
}
