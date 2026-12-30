// The course the app really ships (assets/content), opened the way a phone
// opens it: hash checked, copied into a folder, read-only.
import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:spark_lingo/data/repositories/content_repository.dart';
import 'package:spark_lingo/data/services/content_database.dart';
import 'package:spark_lingo/data/services/content_files.dart';
import 'package:spark_lingo/data/services/gloss_database.dart';

const shippedCourse = 'tr-en';

/// Opens the shipped course with its copies under [directory]. The caller
/// closes it through [onOpen].
Future<ContentRepository> openShippedCourse(String directory, void Function(Future<void> Function() close) onOpen) async {
  final sums = parseSha256Sums(File('assets/content/SHA256SUMS').readAsStringSync());
  Future<QueryExecutor> open(String name) => openShippedContent(
    ShippedFile(name: name, sha256: sums['$name.db']!, load: () => File('assets/content/$name.db').readAsBytes()),
    directory: directory,
  );
  final course = CourseDatabase(await open(shippedCourse));
  onOpen(course.close);
  final glosses = GlossDatabase(await open('$shippedCourse-glosses'));
  onOpen(glosses.close);
  return ContentRepository.open(course, glosses);
}
