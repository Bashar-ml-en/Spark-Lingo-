// What You shows (spec 8): the learner's own choices, and the credits the
// course files carry.
import '../../engine/rhythm/rhythm.dart' show maxWeeklyTarget, minWeeklyTarget;

export '../../engine/rhythm/rhythm.dart' show defaultWeeklyTarget, maxWeeklyTarget, minWeeklyTarget;
export '../../engine/session/session_builder.dart' show maxDailyNewLimit, minDailyNewLimit;

/// The weekly targets a learner can choose (5.4).
final List<int> weeklyTargetChoices = List.unmodifiable([for (var n = minWeeklyTarget; n <= maxWeeklyTarget; n++) n]);

class YouView {
  const YouView({
    required this.weeklyTarget,
    required this.dailyNewLimit,
    required this.reduceMotion,
    this.targetChosen = false,
  });

  final int weeklyTarget;
  final int dailyNewLimit;
  final bool reduceMotion;

  /// Whether the learner ever chose [weeklyTarget]; until then it is the default.
  final bool targetChosen;

  YouView copyWith({int? weeklyTarget, int? dailyNewLimit, bool? reduceMotion, bool? targetChosen}) => YouView(
    weeklyTarget: weeklyTarget ?? this.weeklyTarget,
    dailyNewLimit: dailyNewLimit ?? this.dailyNewLimit,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    targetChosen: targetChosen ?? this.targetChosen,
  );

  @override
  bool operator ==(Object other) =>
      other is YouView &&
      other.weeklyTarget == weeklyTarget &&
      other.dailyNewLimit == dailyNewLimit &&
      other.reduceMotion == reduceMotion &&
      other.targetChosen == targetChosen;

  @override
  int get hashCode => Object.hash(weeklyTarget, dailyNewLimit, reduceMotion, targetChosen);
}

/// The credits a course needs on screen (spec 11), read from its own files so
/// they are always the ones that shipped.
class CourseCredits {
  const CourseCredits({
    required this.people,
    required this.sentenceLicences,
    required this.glossSource,
    required this.glossLicence,
    required this.glossLicenceUrl,
  });

  /// Everyone who wrote or translated a sentence, in alphabetical order.
  final List<String> people;
  final List<String> sentenceLicences;
  final String glossSource;
  final String glossLicence;
  final String glossLicenceUrl;
}
