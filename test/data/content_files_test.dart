// Spec 2026-12-15 (content ships with the app) and FLUTTER_PLAN "open before
// content ships": a course file in the app's assets is copied once, checked
// against the SHA-256 the build recorded, and opened read-only. A missing or
// cut-off asset is UnreadableContent and never leaves a file behind.
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/data/repositories/content_repository.dart';
import 'package:spark_lingo/data/services/content_database.dart';
import 'package:spark_lingo/data/services/content_files.dart';
import 'package:spark_lingo/data/services/gloss_database.dart';

final _course = File('test/data/fixtures/tr-en.db').readAsBytesSync();
final _glosses = File('test/data/fixtures/tr-en-glosses.db').readAsBytesSync();

String _sha(Uint8List b) => sha256.convert(b).toString();

ShippedFile _file(String name, Uint8List bytes, {String? sha, void Function()? onLoad}) => ShippedFile(
  name: name,
  sha256: sha ?? _sha(bytes),
  load: () async {
    onLoad?.call();
    return bytes;
  },
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('spark_files'));
  tearDown(() => dir.deleteSync(recursive: true));

  List<String> names() =>
      [for (final f in dir.listSync(recursive: true).whereType<File>()) f.uri.pathSegments.last]..sort();

  test('a shipped course and its glosses open as a course the app can read', () async {
    final course = CourseDatabase(await openShippedContent(_file('tr-en', _course), directory: dir.path));
    final glosses = GlossDatabase(await openShippedContent(_file('tr-en-glosses', _glosses), directory: dir.path));
    addTearDown(course.close);
    addTearDown(glosses.close);
    final repo = await ContentRepository.open(course, glosses);
    expect(await repo.courseId(), 'tr-en');
    expect(await repo.teachingOrder(), isNotEmpty);
  });

  test('the copy is opened read-only', () async {
    final course = CourseDatabase(await openShippedContent(_file('tr-en', _course), directory: dir.path));
    addTearDown(course.close);
    expect(course.customStatement('DELETE FROM item'), throwsA(anything));
  });

  test('the asset is copied once and reused on the next start', () async {
    var loads = 0;
    for (var i = 0; i < 2; i++) {
      final db = CourseDatabase(
        await openShippedContent(_file('tr-en', _course, onLoad: () => loads++), directory: dir.path),
      );
      await db.customSelect('SELECT 1').get();
      await db.close();
    }
    expect(loads, 1);
    expect(names(), ['tr-en-${_sha(_course)}.db']);
  });

  test('a new build replaces the old copy', () async {
    // The copy an earlier build left, and another course's copy that stays.
    File('${dir.path}/content/tr-en-${'a' * 64}.db')
      ..createSync(recursive: true)
      ..writeAsBytesSync(_course);
    File('${dir.path}/content/en-tr-${'b' * 64}.db').writeAsBytesSync(_course);
    final second = CourseDatabase(await openShippedContent(_file('tr-en', _course), directory: dir.path));
    await second.customSelect('SELECT 1').get();
    await second.close();
    expect(names(), ['en-tr-${'b' * 64}.db', 'tr-en-${_sha(_course)}.db']);
  });

  test('a cut-off asset is unreadable and leaves no file', () async {
    final cut = Uint8List.sublistView(_course, 0, 2048);
    await expectLater(
      openShippedContent(_file('tr-en', cut, sha: _sha(_course)), directory: dir.path),
      throwsA(isA<UnreadableContent>()),
    );
    expect(names(), isEmpty);
  });

  test('a copy damaged on the phone is replaced from the app', () async {
    final first = CourseDatabase(await openShippedContent(_file('tr-en', _course), directory: dir.path));
    await first.select(first.courseMeta).get();
    await first.close();
    final copy = Directory('${dir.path}/content').listSync().whereType<File>().single;
    copy.writeAsBytesSync(_course.sublist(0, _course.length ~/ 2));

    final again = CourseDatabase(await openShippedContent(_file('tr-en', _course), directory: dir.path));
    addTearDown(again.close);
    expect(await again.select(again.courseMeta).get(), isNotEmpty);
    expect(copy.readAsBytesSync(), _course);
  });

  test('a missing asset is unreadable and leaves no file', () async {
    final missing = ShippedFile(
      name: 'tr-en',
      sha256: _sha(_course),
      load: () async => throw const FileSystemException('no such asset'),
    );
    await expectLater(openShippedContent(missing, directory: dir.path), throwsA(isA<UnreadableContent>()));
    expect(names(), isEmpty);
  });

  test('a file name outside the content folder is refused', () {
    expect(
      () => openShippedContent(_file('../tr-en', _course), directory: dir.path),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('the shipped course matches the hashes the build recorded', () {
    final sums = parseSha256Sums(File('assets/content/SHA256SUMS').readAsStringSync());
    for (final name in ['tr-en.db', 'tr-en-glosses.db']) {
      expect(_sha(File('assets/content/$name').readAsBytesSync()), sums[name], reason: name);
    }
  });
}
