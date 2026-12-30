// Sends every uncaught error to the local log (spec 6).

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/services/learner_database.dart' show UnreadableProgress;
import '../platform/error_log.dart';

/// Framework and async errors. Each is still reported as before.
void installErrorHandlers(ErrorLog log) {
  final report = FlutterError.onError;
  FlutterError.onError = (details) {
    report?.call(details);
    log.record(details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    log.record(error, stack);
    return false; // not handled: the engine still prints it
  };
}

/// Errors inside providers, which a screen shows with "Try again".
final class ErrorLogObserver extends ProviderObserver {
  const ErrorLogObserver(this.log);

  final ErrorLog log;

  @override
  void providerDidFail(ProviderObserverContext context, Object error, StackTrace stackTrace) =>
      log.record(error is UnreadableProgress ? error.cause : error, stackTrace);
}
