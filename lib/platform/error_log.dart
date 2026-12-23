// The error log on this device (spec 6): never sent anywhere.
import 'error_log_io.dart' if (dart.library.js_interop) 'error_log_web.dart' as store;

const errorLogName = 'error_log.txt';
const errorLogCap = 64 * 1024;

/// A line of a stack trace that names code, on phones and in browsers.
final _frame = RegExp(r'^\s*(#\d+\s|at\s|\S*@\S+:\d+)');

/// When, the error's type and where it happened. The message is left out, and
/// so is every other line: either could hold what the learner wrote.
String errorEntry(Object error, StackTrace? stack, DateTime at) => [
  '${at.toUtc().toIso8601String()} ${error.runtimeType}',
  ...(stack?.toString() ?? '').split('\n').where(_frame.hasMatch).take(20),
  '',
].join('\n');

/// The newest part of [log] that fits the cap.
String cappedLog(String log) => log.length <= errorLogCap ? log : log.substring(log.length - errorLogCap);

class ErrorLog {
  /// [directory] replaces the app's own folder in tests.
  ErrorLog({this.directory});

  final String? directory;
  Future<void> _last = Future.value();

  /// Writes one entry, after any before it. A log that cannot be written is
  /// dropped: it must never cause an error of its own.
  Future<void> record(Object error, StackTrace? stack, {DateTime? at}) {
    final entry = errorEntry(error, stack, at ?? DateTime.now());
    return _last = _last.then((_) => store.appendError(entry, directory: directory)).catchError((Object _) {});
  }
}
