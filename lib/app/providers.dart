import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/content/course.dart';
import '../core/lesson/lesson_flow.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/learner_repository.dart';
import '../data/services/content_database.dart';
import '../data/services/content_files.dart';
import '../data/services/gloss_database.dart';
import '../data/services/learner_database.dart';
import '../engine/review/review.dart';
import '../engine/session/session_builder.dart';
import '../platform/app_environment.dart';
import 'locales.dart';

export '../core/lesson/lesson_flow.dart';
export '../platform/app_environment.dart' show AppEnvironment;

/// What this build can do (haptics, reminders, web). Tests override it.
final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => AppEnvironment.current,
);

/// The interface language: the device language when it is one of the
/// interface languages, otherwise English.
final uiLanguageProvider = Provider<String>((ref) {
  final device = PlatformDispatcher.instance.locale.languageCode;
  return interfaceLanguages.contains(device) ? device : 'en';
});

/// The course being learned. Fixed to the pilot course until the course
/// picker arrives (Phase 2); then it comes from the learner's enrolment.
final currentCourseProvider = Provider<String>((ref) => 'tr-en');

/// The learner's data on this device. Tests override it with an in-memory one.
final learnerRepositoryProvider = Provider<LearnerRepository>((ref) {
  final db = LearnerDatabase.open();
  ref.onDispose(db.close);
  return LearnerRepository(db);
});

/// The current course and its glosses, opened from the app's assets
/// (lib/data/services/content_files.dart). Tests override it.
final contentRepositoryProvider = FutureProvider<ContentRepository>((
  ref,
) async {
  final course = ref.watch(currentCourseProvider);
  final sums = parseSha256Sums(
    await rootBundle.loadString('assets/content/SHA256SUMS'),
  );
  ShippedFile shipped(String name) => ShippedFile(
    name: name,
    sha256:
        sums['$name.db'] ??
        (throw UnreadableContent('$name.db is not listed in SHA256SUMS')),
    load: () async =>
        (await rootBundle.load('assets/content/$name.db')).buffer.asUint8List(),
  );
  final courseDb = CourseDatabase(await openShippedContent(shipped(course)));
  ref.onDispose(courseDb.close);
  final glossDb = GlossDatabase(
    await openShippedContent(shipped('$course-glosses')),
  );
  ref.onDispose(glossDb.close);
  return ContentRepository.open(courseDb, glossDb);
});

/// What the learner can do now in the current course (spec 5.8): reviews
/// due, new sentences still to come today, and whether a lesson is ready
/// (a lesson may also finish sentences already met but not yet recalled).
/// Refreshed after each session.
final sessionSummaryProvider =
    FutureProvider.autoDispose<({int due, int newLeft, bool lessonReady})>((
      ref,
    ) async {
      final (:session, content: _, courseId: _) = await _buildSession(ref);
      return (
        due: session.dueCount,
        newLeft: session.newLeftToday,
        lessonReady: session.lessons.isNotEmpty,
      );
    });

/// A lesson of new sentences (the first lesson of today's session).
final lessonFlowProvider = FutureProvider.autoDispose<LessonFlow>((ref) async {
  final (:session, :content, :courseId) = await _buildSession(ref);
  final ids = session.lessons.isEmpty
      ? const <String>[]
      : [for (final n in session.lessons.first) n.itemId];
  final items = await _items(content, ids);
  final peers = <String, List<CourseItem>>{};
  for (final unit in await content.units()) {
    if (!unit.taught.any(ids.contains)) continue;
    final unitItems = await _items(content, unit.taught);
    for (final id in unit.taught) {
      peers[id] = unitItems;
    }
  }
  final flow = LessonFlow(
    courseId: courseId,
    cards: lessonCards(items, peers, courseId),
    isNewLesson: true,
    save: ref.read(learnerRepositoryProvider).addReviewLog,
  );
  ref.onDispose(flow.dispose);
  return flow;
});

/// The due reviews, each in the format the ladder gives it (5.1).
final reviewFlowProvider = FutureProvider.autoDispose<LessonFlow>((ref) async {
  final (:session, :content, :courseId) = await _buildSession(ref);
  final due = <(CourseItem, AnswerFormat)>[];
  for (final card in session.reviews) {
    final item = await content.item(card.key.itemId);
    if (item != null) due.add((item, card.nextFormat));
  }
  final flow = LessonFlow(
    courseId: courseId,
    cards: reviewCards(due, courseId),
    isNewLesson: false,
    save: ref.read(learnerRepositoryProvider).addReviewLog,
  );
  ref.onDispose(flow.dispose);
  return flow;
});

Future<({Session session, ContentRepository content, String courseId})>
_buildSession(Ref ref) async {
  final courseId = ref.watch(currentCourseProvider);
  final content = await ref.watch(contentRepositoryProvider.future);
  final data = await ref.read(learnerRepositoryProvider).loadAll();
  final now = DateTime.now().toUtc();
  final session = buildSession(
    courseId: courseId,
    replayed: replay(data.reviewLogs),
    itemOrder: await content.teachingOrder(),
    now: DateTime.fromMillisecondsSinceEpoch(
      now.millisecondsSinceEpoch,
      isUtc: true,
    ),
    utcOffsetMinutes: now.toLocal().timeZoneOffset.inMinutes,
    dailyNewLimit: data.settings?.dailyNewLimit ?? defaultDailyNewLimit,
  );
  return (session: session, content: content, courseId: courseId);
}

Future<List<CourseItem>> _items(
  ContentRepository content,
  List<String> ids,
) async => [for (final id in ids) ?await content.item(id)];
