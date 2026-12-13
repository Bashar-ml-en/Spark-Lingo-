/// Union by id (spec 6). Two different records under one id should never
/// exist; if they do, the one whose canonical form sorts first wins on every
/// device, whatever the input order.
Map<String, T> unionById<T>(Iterable<T> records, String Function(T) id, String Function(T) canonical) {
  final byId = <String, T>{};
  for (final r in records) {
    final kept = byId[id(r)];
    if (kept == null || canonical(r).compareTo(canonical(kept)) < 0) byId[id(r)] = r;
  }
  return byId;
}
