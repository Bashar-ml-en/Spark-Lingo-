// The web keeps the log for this page only.
import 'error_log.dart';

var _log = '';

Future<void> appendError(String entry, {String? directory}) async => _log = cappedLog(_log + entry);
