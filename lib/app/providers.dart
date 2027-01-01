import 'dart:async' show unawaited;
import 'dart:convert' show utf8;
import 'dart:ui' show Locale;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show WidgetsBinding, WidgetsBindingObserver;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/content/course.dart';
import '../core/content/courses.dart';
import '../core/lesson/lesson_flow.dart';
import '../core/read/read_view.dart';
import '../core/record_id.dart';
import '../core/today/today_view.dart';
import '../core/you/picked_backup.dart';
import '../core/you/you_view.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/learner_repository.dart';
import '../data/services/content_database.dart';
import '../data/services/content_files.dart';
import '../data/services/gloss_database.dart';
import '../data/services/learner_database.dart';
import '../engine/backup/backup.dart' show LearnerData;
import '../engine/backup/backup.dart' as backup show importBackup;
import '../engine/measures/known_words.dart';
import '../engine/model/enrolment.dart';
import '../engine/model/settings.dart';
import '../engine/review/review.dart';
import '../engine/rhythm/rhythm.dart';
import '../engine/time/local_date.dart';
import '../engine/session/session_builder.dart';
import '../l10n/app_localizations.dart';
import '../platform/error_log.dart';
import '../platform/app_environment.dart';
import '../platform/backup_files.dart';
import 'locales.dart';
import 'week_start.dart';

export '../core/content/courses.dart';
export '../core/lesson/lesson_flow.dart';
export '../core/read/read_view.dart';
export '../core/today/today_view.dart';
export '../core/you/picked_backup.dart';
export '../core/you/you_view.dart';
export '../platform/app_environment.dart' show AppEnvironment;
export '../platform/backup_files.dart' show FileSave;
export 'version.dart' show appVersionLabel;

/// What this build can do (haptics, reminders, web). Tests override it.
final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => AppEnvironment.current,
);

/// The time now. Tests set it to walk through a learner's days.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The phone's own language and country, now and whenever they change.
final deviceLocaleProvider = Provider<Locale>((ref) {
  final binding = WidgetsBinding.instance;
  final observer = _LocaleObserver(ref.invalidateSelf);
  binding.addObserver(observer);
  ref.onDispose(() => binding.removeObserver(observer));
  return binding.platformDispatcher.locale;
});

class _LocaleObserver with WidgetsBindingObserver {
  _LocaleObserver(this.changed);

  final void Function() changed;

  @override
  void didChangeLocales(List<Locale>? locales) => changed();
}

/// The interface language: the device language when it is one of the
/// interface languages, otherwise English.
final uiLanguageProvider = Provider<String>((ref) {
  final device = ref.watch(deviceLocaleProvider).languageCode;
  return interfaceLanguages.contains(device) ? device : 'en';
});

/// The course the learner chose last; null for a new learner (spec 3).
final chosenCourseProvider = AsyncNotifierProvider<ChosenCourse, String?>(ChosenCourse.new);

class ChosenCourse extends AsyncNotifier<String?> {
  Future<bool>? _choosing;

  @override
  Future<String?> build() async {
    final data = await _progress(ref.watch(learnerRepositoryProvider));
    bool shipped(String courseId) => shippedCourses.contains(courseId);
    return data.enrolments.map((e) => e.courseId).where(shipped).lastOrNull ??
        // Answers saved before there was a course picker.
        data.reviewLogs.map((l) => l.courseId).where(shipped).lastOrNull;
  }

  /// Saves the course. False when it could not be saved. A second tap while
  /// the first is being saved is the same choice.
  Future<bool> choose(String courseId) => _choosing ??= _choose(courseId).whenComplete(() => _choosing = null);

  Future<bool> _choose(String courseId) async {
    if (state.value == courseId) return true;
    try {
      final learner = ref.read(learnerRepositoryProvider);
      final data = await _progress(learner);
      await learner.addEnrolment(
        Enrolment(id: newRecordId(), courseId: courseId, startedAt: _nowAfter(ref, data.enrolments.lastOrNull?.startedAt)),
      );
      if (ref.mounted) state = AsyncData(courseId);
      return true;
    } on Object catch (e, stack) {
      unawaited(ref.read(errorLogProvider).record(e, stack));
      return false;
    }
  }
}

/// Whether this is a new learner, who starts at Welcome. Null until saved
/// progress has been read. Progress that cannot be read is not a new learner:
/// Today then says what is wrong.
final firstRunProvider = Provider<bool?>((ref) {
  final chosen = ref.watch(chosenCourseProvider);
  if (chosen.hasError) return false;
  return chosen.hasValue ? chosen.value == null : null;
});

/// The course being learned.
final currentCourseProvider = Provider<String>(
  (ref) => ref.watch(chosenCourseProvider.select((c) => c.value)) ?? shippedCourses.first,
);

/// Everything saved on this device, or [UnreadableProgress].
Future<LearnerData> _progress(LearnerRepository learner) async {
  try {
    return await learner.snapshot();
  } on Object catch (e, stack) {
    Error.throwWithStackTrace(UnreadableProgress(e), stack);
  }
}

/// Now, but always after [last], the newest saved record of the same kind: a
/// clock set back must not make the learner's newest choice lose to an older one.
DateTime _nowAfter(Ref ref, DateTime? last) {
  final now = DateTime.fromMillisecondsSinceEpoch(ref.read(clockProvider)().millisecondsSinceEpoch, isUtc: true);
  return last == null || now.isAfter(last) ? now : last.add(const Duration(milliseconds: 1));
}

/// The learner's data on this device. Tests override it with an in-memory one.
final learnerRepositoryProvider = Provider<LearnerRepository>((ref) {
  final db = LearnerDatabase.open();
  // Closing a database that never opened fails too; there is nothing to save.
  ref.onDispose(() => db.close().ignore());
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

/// The first day of the learner's week (DateTime.monday … DateTime.sunday),
/// from the device's country (5.4).
final firstDayOfWeekProvider = Provider<int>((ref) => firstDayOfWeek(ref.watch(deviceLocaleProvider)));

/// Opens the course and the learner's data anew, for "Try again": a database
/// connection that failed to open stays failed.
void openAgain(WidgetRef ref) {
  ref.invalidate(contentRepositoryProvider);
  ref.invalidate(learnerRepositoryProvider);
}

/// What could not be opened, in the learner's words.
String loadErrorText(AppLocalizations t, Object error) => error is UnreadableProgress ? t.progressError : t.loadError;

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
    nextReviewAt: nextReviewAt(b.replayed, courseId: b.courseId, after: b.now),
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

/// The course's reading shelves with the share of words known now (5.6).
final readProvider = FutureProvider.autoDispose<List<ShelfView>>((ref) async => [
  for (final (view, _) in await _shelves(await _buildSession(ref))) view,
]);

/// A shelf to read. Null when the course has no such shelf or it is still
/// closed: a link must not open what Read keeps shut.
final readerProvider = FutureProvider.autoDispose.family<ReaderView?, String>((ref, shelfId) async {
  final b = await _buildSession(ref);
  for (final (view, shelf) in await _shelves(b)) {
    if (view.id != shelfId || !view.isOpen) continue;
    return ReaderView(
      title: view.title,
      language: b.courseId.split('-').first,
      baseLanguage: b.courseId.split('-').last,
      items: await _items(b.content, shelf.itemIds),
    );
  }
  return null;
});

/// A tapped word, and the dictionary its meanings come from. Null when the
/// course does not list the word.
final wordProvider = FutureProvider.autoDispose.family<({CourseWord word, String source})?, String>((ref, wordId) async {
  final content = await ref.watch(contentRepositoryProvider.future);
  final word = await content.word(wordId);
  final source = (await content.glossCredits())['source'];
  return word == null || source == null ? null : (word: word, source: source);
});

Future<List<(ShelfView, CourseShelf)>> _shelves(_Built b) async {
  final known = knownWords(
    b.data.reviewLogs,
    replayed: b.replayed,
    lemmasByItem: await b.content.lemmasByItem(),
    courseId: b.courseId,
    now: b.now,
  );
  final out = <(ShelfView, CourseShelf)>[];
  for (final s in await b.content.shelves()) {
    final share = coverage(s.words, known);
    // Under 100 words a percentage says too little (5.6); the course tool
    // never builds such a shelf.
    if (!share.shown) continue;
    out.add((
      ShelfView(
        id: s.id,
        title: s.title,
        language: b.courseId.split('-').last,
        sentences: s.itemIds.length,
        knownWords: share.numerator,
        words: share.denominator,
      ),
      s,
    ));
  }
  return out;
}

/// The phone's own screens for saving and opening a file.
final backupFilesProvider = Provider<BackupFiles>((ref) => const BackupFiles());

/// The learner's choices on You, saved as they are made.
final youProvider = AsyncNotifierProvider<YouNotifier, YouView>(YouNotifier.new);

class YouNotifier extends AsyncNotifier<YouView> {
  Future<void> _saving = Future.value();
  var _waiting = 0;

  /// What is really saved, for when a choice could not be.
  late YouView _saved;

  @override
  Future<YouView> build() async => _saved = _view(await _progress(ref.watch(learnerRepositoryProvider)));

  static YouView _view(LearnerData data) => YouView(
    // The same history Today reads, so the two screens never disagree.
    weeklyTarget: data.targetChanges.isEmpty ? defaultWeeklyTarget : data.targetChanges.last.weeklyTarget,
    dailyNewLimit: data.settings?.dailyNewLimit ?? defaultDailyNewLimit,
    reduceMotion: data.settings?.reduceMotion ?? false,
    targetChosen: data.targetChanges.isNotEmpty,
  );

  Future<bool> setDailyNewLimit(int limit) => _change(
    (v) => v.copyWith(dailyNewLimit: limit),
    (learner, data) => learner.saveSettings(_settings(data, (s, at) => s.copyWith(dailyNewLimit: limit, updatedAt: at))),
  );

  Future<bool> setReduceMotion(bool on) => _change(
    (v) => v.copyWith(reduceMotion: on),
    (learner, data) => learner.saveSettings(_settings(data, (s, at) => s.copyWith(reduceMotion: on, updatedAt: at))),
  );

  Future<bool> setWeeklyTarget(int target) => _change((v) => v.copyWith(weeklyTarget: target, targetChosen: true), (learner, data) {
    final at = _nowAfter(ref, data.targetChanges.lastOrNull?.at);
    TargetChange change(int target, DateTime at) => TargetChange(
      id: newRecordId(),
      weeklyTarget: target,
      at: at,
      utcOffsetMinutes: ref.read(clockProvider)().timeZoneOffset.inMinutes,
    );
    // Without saved settings, only the target is saved: a full record of
    // defaults would be newer than a backup's real choices and win over them.
    final settings = data.settings == null
        ? null
        : _settings(data, (s, at) => s.copyWith(weeklyTarget: target, updatedAt: at));
    return learner.saveWeeklyTarget(settings, [
      // Past weeks were practised under the default: the first change writes
      // that down, or they would be judged by the new target (5.4).
      if (data.targetChanges.isEmpty && target != defaultWeeklyTarget)
        change(defaultWeeklyTarget, at.subtract(const Duration(milliseconds: 1))),
      change(target, at),
    ]);
  });

  Settings _settings(LearnerData data, Settings Function(Settings now, DateTime at) change) {
    final at = _nowAfter(ref, data.settings?.updatedAt);
    final now =
        data.settings ??
        Settings.defaults(at, interfaceLanguage: ref.read(uiLanguageProvider)).copyWith(
          weeklyTarget: _view(data).weeklyTarget,
          updatedAt: at,
        );
    return change(now, at);
  }

  /// Shows the change at once and saves it after the ones before it. False
  /// when it could not be saved; the screen then shows what is saved.
  Future<bool> _change(
    YouView Function(YouView) shown,
    Future<void> Function(LearnerRepository learner, LearnerData data) save,
  ) {
    final before = state.value;
    if (before == null) return Future.value(false);
    state = AsyncData(shown(before));
    _waiting++;
    final done = _saving.then((_) async {
      try {
        // Asked for now, not at the tap: "Try again" may have reopened it.
        final learner = ref.read(learnerRepositoryProvider);
        final data = await _progress(learner);
        await save(learner, data);
        _saved = shown(_view(data));
        return true;
      } on Object catch (e, stack) {
        ref.read(errorLogProvider).record(e, stack);
        return false;
      }
    });
    _saving = done;
    return done.then((saved) {
      _waiting--;
      if (ref.mounted) {
        if (_waiting == 0) state = AsyncData(_saved);
        if (saved) ref.invalidate(todayProvider);
      }
      return saved;
    });
  }

  /// Saves everything as one file where the learner chooses. [skipped] counts
  /// records too damaged to read.
  Future<({FileSave result, int skipped})> saveBackup() => _logged(() async {
    await _saving;
    final export = await ref.read(learnerRepositoryProvider).exportBackupFile();
    final day = ref.read(clockProvider)().toIso8601String().substring(0, 10);
    final result = await ref
        .read(backupFilesProvider)
        .save('spark-lingo-backup-$day.json', utf8.encode(export.file));
    return (result: result, skipped: export.skipped);
  });

  /// Lets the learner choose a backup and checks it. Null when they cancelled;
  /// [NotABackup] for any other file. Nothing is changed yet.
  Future<PickedBackup?> pickBackup() => _logged(() async {
    try {
      final bytes = await ref.read(backupFilesProvider).open();
      if (bytes == null) return null;
      final file = utf8.decode(bytes);
      final answers = backup.importBackup(file).reviewLogs.where((l) => !l.skipped).length;
      return PickedBackup(file: file, answers: answers);
    } on FormatException catch (e, stack) {
      Error.throwWithStackTrace(NotABackup(e), stack);
    }
  });

  /// Adds a checked backup to what is saved: all of it, or nothing.
  Future<void> restoreBackup(PickedBackup picked) => _logged(() async {
    await _saving;
    await ref.read(learnerRepositoryProvider).importBackup(picked.file);
    ref
      ..invalidateSelf()
      ..invalidate(chosenCourseProvider)
      ..invalidate(todayProvider);
  });

  Future<T> _logged<T>(Future<T> Function() work) async {
    try {
      return await work();
    } on Object catch (e, stack) {
      unawaited(ref.read(errorLogProvider).record(e, stack));
      rethrow;
    }
  }
}

/// Whether the learner asked for less motion; the phone's own setting counts
/// too (lib/main.dart).
final reduceMotionProvider = Provider<bool>((ref) => ref.watch(youProvider.select((v) => v.value?.reduceMotion ?? false)));

/// Who and what the course comes from (spec 11).
final courseCreditsProvider = FutureProvider.autoDispose<CourseCredits>((ref) async {
  final content = await ref.watch(contentRepositoryProvider.future);
  final glosses = await content.glossCredits();
  String gloss(String key) => glosses[key] ?? (throw UnreadableContent('the gloss file names no $key'));
  return CourseCredits(
    people: await content.people(),
    sentenceLicences: await content.sentenceLicences(),
    glossSource: gloss('source'),
    glossLicence: gloss('licence'),
    glossLicenceUrl: gloss('licence_url'),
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
  final peers = await _unitPeers(content, ids);
  final flow = LessonFlow(
    courseId: courseId,
    cards: lessonCards(items, peers, courseId),
    isNewLesson: true,
    clock: ref.read(clockProvider),
    save: ref.read(learnerRepositoryProvider).saveAnswer,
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
  final peers = await _unitPeers(content, [
    for (final (item, format) in due)
      if (format == AnswerFormat.tiles && needsWrongTiles(item)) item.id,
  ]);
  final flow = LessonFlow(
    courseId: courseId,
    cards: reviewCards(due, peers, courseId),
    isNewLesson: false,
    clock: ref.read(clockProvider),
    save: ref.read(learnerRepositoryProvider).saveAnswer,
    onError: ref.read(errorLogProvider).record,
  );
  ref.onDispose(flow.dispose);
  return flow;
});

/// The taught sentences of each unit that holds one of [ids], by sentence. A
/// learned sentence that a newer course moved out of its unit gets the first
/// unit's, so a one-word sentence never stands alone among its tiles.
Future<Map<String, List<CourseItem>>> _unitPeers(ContentRepository content, List<String> ids) async {
  final peers = <String, List<CourseItem>>{};
  if (ids.isEmpty) return peers;
  final units = await content.units();
  for (final unit in units) {
    if (!unit.taught.any(ids.contains)) continue;
    final unitItems = await _items(content, unit.taught);
    for (final id in unit.taught) {
      peers[id] = unitItems;
    }
  }
  final moved = ids.where((id) => !peers.containsKey(id)).toList();
  if (moved.isNotEmpty && units.isNotEmpty) {
    final others = await _items(content, units.first.taught);
    for (final id in moved) {
      peers[id] = others;
    }
  }
  return peers;
}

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
  final data = await _progress(ref.read(learnerRepositoryProvider));
  final clock = ref.read(clockProvider)();
  // Whole milliseconds, as every saved time is (spec 7).
  final now = DateTime.fromMillisecondsSinceEpoch(
    clock.millisecondsSinceEpoch,
    isUtc: true,
  );
  final offset = clock.timeZoneOffset.inMinutes;
  // A rebuilt course can drop a sentence the learner has practised. Its answers
  // stay saved, but it can no longer be shown, so it is never due.
  final known = await content.itemIds();
  final all = replay(data.reviewLogs);
  final replayed = ReplayResult(
    cards: {
      for (final e in all.cards.entries)
        if (e.key.courseId != courseId || known.contains(e.key.itemId)) e.key: e.value,
    },
    firstLog: all.firstLog,
  );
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
