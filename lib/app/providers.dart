import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/app_environment.dart';
import 'locales.dart';

export '../platform/app_environment.dart' show AppEnvironment;

/// What this build can do (haptics, reminders, web). Tests override it.
final appEnvironmentProvider = Provider<AppEnvironment>((ref) => AppEnvironment.current);

/// The interface language: the device language when it is one of the
/// interface languages, otherwise English.
final uiLanguageProvider = Provider<String>((ref) {
  final device = PlatformDispatcher.instance.locale.languageCode;
  return interfaceLanguages.contains(device) ? device : 'en';
});
