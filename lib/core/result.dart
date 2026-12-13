// The outcome of an action that can fail, from Flutter's architecture guide:
// callers must handle both cases instead of catching whatever is thrown.

sealed class Result<T> {
  const Result();
  const factory Result.ok(T value) = Ok<T>;
  const factory Result.error(Object error, [StackTrace? stack]) = Err<T>;

  /// Runs [action] and turns a throw into an [Err].
  static Future<Result<T>> guard<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } catch (e, s) {
      return Err(e, s);
    }
  }
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
  @override
  String toString() => 'Ok($value)';
}

final class Err<T> extends Result<T> {
  const Err(this.error, [this.stack]);
  final Object error;
  final StackTrace? stack;
  @override
  String toString() => 'Err($error)';
}
