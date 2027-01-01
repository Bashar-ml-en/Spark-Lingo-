/// A shelf for tests, made of sentences the fixture already holds. A real one
/// has sentences of its own (tool/content/spark_content/course_db.py).
String shelfSql(List<String> itemIds, {String id = 'test', String title = 'Test shelf', int n = 1}) => [
  "INSERT INTO shelf VALUES ('$id', $n, '$title')",
  for (final (i, item) in itemIds.indexed) "INSERT INTO shelf_item VALUES ('$id', $i, $item)",
].join('; ');
