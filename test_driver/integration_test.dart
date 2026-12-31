// Runs integration_test/ in a profile build, compiled ahead of time as the
// APK on a phone is (.github/workflows/flutter.yml).
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(timeout: const Duration(minutes: 10));
