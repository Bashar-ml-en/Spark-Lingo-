// The app as installed: its own database, its own copy of the course.
//   flutter test integration_test -d <device>
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/screen_journey.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('a lesson, the app closed and opened, then the reviews', screenJourney, timeout: const Timeout(Duration(minutes: 8)));
}
