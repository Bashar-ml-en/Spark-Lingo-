// The test runner is dart:io, so it sees the app build's environment.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/providers.dart';

void main() {
  test('outside a browser the app is not web and uses the system fonts', () {
    final env = AppEnvironment.current;
    expect(env.isWeb, isFalse);
    expect(env.usesSystemFonts, isTrue);
  });

  test('screens read the environment through a provider tests can replace', () {
    const web = AppEnvironment(isWeb: true, hasHaptics: false, hasReminders: false, usesSystemFonts: false);
    final c = ProviderContainer(overrides: [appEnvironmentProvider.overrideWithValue(web)]);
    addTearDown(c.dispose);
    expect(c.read(appEnvironmentProvider).hasReminders, isFalse);
  });
}
