// One user action (a button that does async work), from Flutter's architecture
// guide. It runs once at a time, so a double tap does nothing, and it tells its
// listeners when it starts and how it ended, so a view can show busy and
// error states without its own flags.

import 'package:flutter/foundation.dart' show ChangeNotifier;

import 'result.dart';

class Command<T> extends ChangeNotifier {
  Command(this._action);

  final Future<Result<T>> Function() _action;

  bool _running = false;
  Result<T>? _result;
  bool _disposed = false;

  /// True while the action runs.
  bool get running => _running;

  /// How the last run ended; null before the first run, while running, and after [clearResult].
  Result<T>? get result => _result;
  bool get failed => _result is Err<T>;
  bool get completed => _result is Ok<T>;

  /// Runs the action unless it is already running.
  Future<void> execute() async {
    if (_running) return;
    _running = true;
    _result = null;
    _notify();
    try {
      _result = await _action();
    } catch (e, s) {
      _result = Err(e, s);
    } finally {
      _running = false;
      _notify();
    }
  }

  /// Forgets the last result, once the view has shown it.
  void clearResult() {
    _result = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
