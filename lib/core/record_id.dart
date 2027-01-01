import 'dart:math';

final _random = Random.secure();

/// A new id for something the learner does: 128 random bits, so two devices
/// never make the same one (spec 6).
String newRecordId() => [for (var i = 0; i < 16; i++) _random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
