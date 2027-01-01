/// The app's version, as in pubspec.yaml (test/app/version_test.dart).
const appVersion = '0.1.0';

/// The trial this build was made for, such as "trial-4"; empty for any other
/// build (.github/workflows/trial-apk.yml).
const _trial = String.fromEnvironment('TRIAL');

/// What You shows, so a fault can be reported against the right build.
const appVersionLabel = _trial == '' ? appVersion : '$appVersion ($_trial)';
