import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart' show dateTimeSymbolMap;

import '../core/content/course.dart';
import '../core/lesson/lesson_flow.dart';
import '../core/today/today_view.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/learner_repository.dart';
import '../data/services/content_database.dart';
import '../data/services/content_files.dart';
import '../data/services/gloss_database.dart';
import '../data/services/learner_database.dart';
import '../engine/backup/backup.dart' show LearnerData;
import '../engine/review/review.dart';
import '../engine/rhythm/rhythm.dart';
import '../engine/time/local_date.dart';
import '../engine/session/session_builder.dart';
import '../platform/error_log.dart';
import '../platform/app_environment.dart';
import 'locales.dart';

export '../core/lesson/lesson_flow.dart';
export '../core/today/today_view.dart';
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

/// The log of errors on this device (spec 6).
final errorLogProvider = Provider<ErrorLog>((ref) => ErrorLog());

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
/// The first day of the learner's week (DateTime.monday … DateTime.sunday),
/// from the device's region, not the interface language (5.4): English in
/// Britain starts on Monday, in the United States on Sunday.
final firstDayOfWeekProvider = Provider<int>((ref) {
  final device = WidgetsBinding.instance.platformDispatcher.locale;
  final symbols = dateTimeSymbolMap();
  final data =
      symbols['${device.languageCode}_${device.countryCode}'] ??
      symbols[device.languageCode];
  // intl counts from Monday = 0; with no data, the ISO week (Monday).
  return data == null ? DateTime.monday : data.FIRSTDAYOFWEEK + 1;
});

/// Today (spec 8).
final todayProvider = FutureProvider.autoDispose<TodayView>((ref) async {
  final firstDayOfWeek = ref.watch(firstDayOfWeekProvider);
  final b = await _buildSession(ref);
  // A day counts for the learner, whichever course they practised (5.4).
  final logs = b.data.reviewLogs;
  final rhythm = weeklyRhythm(
    logs: logs,
    targets: b.data.targetChanges,
    now: b.now,
    utcOffsetMinutes: b.offset,
    firstDayOfWeek: firstDayOfWeek,
  );
  final squares = weekSquares(
    rhythm: rhythm,
    logs: logs,
    now: b.now,
    utcOffsetMinutes: b.offset,
  );
  final units = await b.content.units();
  // A sentence counts as started once it has a card: one met only as
  // multiple choice comes back first in the next lesson (5.8).
  final started = {
    for (final k in b.replayed.cards.keys)
      if (k.courseId == b.courseId) k.itemId,
  };
  final progress = currentUnit(
    units: [for (final u in units) u.taught],
    itemOrder: b.order,
    started: started,
  );
  DateTime local(LocalDate d) => DateTime(d.year, d.month, d.day);
  return TodayView(
    courseId: b.courseId,
    targetLanguage: b.courseId.split('-').first,
    today: local(LocalDate.of(b.now, b.offset)),
    week: [for (final q in squares) (date: local(q.date), mark: q.mark)],
    daysThisWeek: rhythm.daysThisWeek,
    weeklyTarget: rhythm.target,
    dueNow: b.session.dueCount,
    dueNextThreeDays: reviewsDueBetween(
      b.replayed,
      courseId: b.courseId,
      from: b.now,
      to: b.now.add(const Duration(days: 3)),
    ),
    unit: progress == null
        ? null
        : (
            goal: units[progress.index].goal,
            started: progress.started,
            size: progress.size,
          ),
    newLeftToday: b.session.newLeftToday,
    reduceMotion: b.data.settings?.reduceMotion ?? false,
    lessonReady: b.session.lessons.isNotEmpty,
  );
});

/// A lesson of new sentences (the first lesson of today's session).
final lessonFlowProvider = FutureProvider.autoDispose<LessonFlow>((ref) async {
  final (
    :session,
    :content,
    :courseId,
    data: _,
    replayed: _,
    order: _,
    now: _,
    offset: _,
  ) = await _buildSession(
    ref,
  );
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
    onError: ref.read(errorLogProvider).record,
  );
  ref.onDispose(flow.dispose);
  return flow;
});

/// The due reviews, each in the format the ladder gives it (5.1).
final reviewFlowProvider = FutureProvider.autoDispose<LessonFlow>((ref) async {
  final (
    :session,
    :content,
    :courseId,
    data: _,
    replayed: _,
    order: _,
    now: _,
    offset: _,
  ) = await _buildSession(
    ref,
  );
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
    onError: ref.read(errorLogProvider).record,
  );
  ref.onDispose(flow.dispose);
  return flow;
});

typedef _Built = ({
  Session session,
  ContentRepository content,
  String courseId,
  LearnerData data,
  ReplayResult replayed,
  List<String> order,
  DateTime now,
  int offset,
});

Future<_Built> _buildSession(Ref ref) async {
  final courseId = ref.watch(currentCourseProvider);
  final content = await ref.watch(contentRepositoryProvider.future);
  final data = await ref.read(learnerRepositoryProvider).snapshot();
  final clock = DateTime.now();
  // Whole milliseconds, as every saved time is (spec 7).
  final now = DateTime.fromMillisecondsSinceEpoch(
    clock.millisecondsSinceEpoch,
    isUtc: true,
  );
  final offset = clock.timeZoneOffset.inMinutes;
  final replayed = replay(data.reviewLogs);
  final order = await content.teachingOrder();
  final session = buildSession(
    courseId: courseId,
    replayed: replayed,
    itemOrder: order,
    now: now,
    utcOffsetMinutes: offset,
    dailyNewLimit: data.settings?.dailyNewLimit ?? defaultDailyNewLimit,
  );
  return (
    session: session,
    content: content,
    courseId: courseId,
    data: data,
    replayed: replayed,
    order: order,
    now: now,
    offset: offset,
  );
}

Future<List<CourseItem>> _items(
  ContentRepository content,
  List<String> ids,
) async => [for (final id in ids) ?await content.item(id)];
