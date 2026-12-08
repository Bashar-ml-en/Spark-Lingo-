// What the app can do where it runs. Screens ask these capabilities instead
// of checking the platform themselves; the right values are picked at compile
// time by a conditional import (dart:io on Android and iOS, the browser on web).

import 'environment_io.dart' if (dart.library.js_interop) 'environment_web.dart' as host;

final class AppEnvironment {
  const AppEnvironment({
    required this.isWeb,
    required this.hasHaptics,
    required this.hasReminders,
    required this.usesSystemFonts,
  });

  /// Running in a browser.
  final bool isWeb;

  /// The device can vibrate for feedback (Android and iOS phones).
  final bool hasHaptics;

  /// Local reminders can be scheduled (not in a browser).
  final bool hasReminders;

  /// Scripts the bundled fonts lack fall back to the system's fonts. On the web
  /// they come from our own site instead (web/flutter_bootstrap.js).
  final bool usesSystemFonts;

  /// This build's environment.
  static final AppEnvironment current = host.environment;
}
