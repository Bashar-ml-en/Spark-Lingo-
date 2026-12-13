/// Length limits shared with the server (supabase/migrations/*_learner_data_v1.sql):
/// a record the device accepts must never be one the server refuses, or it
/// would wait to sync for ever. Counted in characters (code points), as
/// Postgres `length()` counts them.
const int maxIdLength = 100;
const int maxCourseIdLength = 40;

/// Throws unless [value] has 1 to [max] characters.
void checkText(String value, String name, {int max = maxIdLength}) {
  final length = value.runes.length;
  if (length == 0) throw ArgumentError('$name must not be empty');
  if (length > max) throw ArgumentError.value(value, name, 'must be at most $max characters');
}
