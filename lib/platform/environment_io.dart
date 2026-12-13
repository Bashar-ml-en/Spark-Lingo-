// Android, iOS and desktop builds.
import 'dart:io' show Platform;

import 'app_environment.dart';

final AppEnvironment environment = AppEnvironment(
  isWeb: false,
  hasHaptics: Platform.isAndroid || Platform.isIOS,
  hasReminders: Platform.isAndroid || Platform.isIOS,
  usesSystemFonts: true,
);
