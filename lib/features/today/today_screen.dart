import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/banded_page.dart';
import '../../design/seed_packet.dart';
import '../../l10n/app_localizations.dart';

/// Today (spec 8, Stitch draft A chosen 2026-12-23): this week's rhythm, the
/// reviews due, and what comes next in the course. Every number is one the
/// learner earned; nothing else is shown.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  late final AppLifecycleListener _lifecycle;
  Timer? _next;
  GoRouterDelegate? _routes;
  bool _opening = false;
  bool _away = false;

  @override
  void initState() {
    super.initState();
    // Today stays mounted under the tabs: refresh it when the app comes back,
    // when the learner's day changes and when the next review falls due, so
    // the date, the counts and the Review button stay true.
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _scheduleRefresh(null);
  }

  void _scheduleRefresh(DateTime? nextReviewAt) {
    final now = ref.read(clockProvider)();
    var at = DateTime(now.year, now.month, now.day + 1);
    if (nextReviewAt != null && nextReviewAt.isBefore(at)) at = nextReviewAt;
    _next?.cancel();
    _next = Timer(at.difference(now) + const Duration(seconds: 1), () {
      _scheduleRefresh(null);
      _refresh();
    });
  }

  void _refresh() => ref.invalidate(todayProvider);

  @override
  void dispose() {
    _next?.cancel();
    _routes?.removeListener(_routeChanged);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final routes = GoRouter.of(context).routerDelegate;
    if (routes == _routes) return;
    _routes?.removeListener(_routeChanged);
    _routes = routes..addListener(_routeChanged);
  }

  /// Opens a lesson or the reviews once, however fast the taps.
  void _open(String path) {
    if (_opening) return;
    _opening = true;
    unawaited(context.push(path));
  }

  /// Back on Today, however the learner left it and came back: Done, the close
  /// button, another tab, or the browser's own Back and Forward, which never
  /// complete the push.
  void _routeChanged() {
    if (!mounted) return;
    if (_routes!.state.uri.path != '/') {
      _away = true;
    } else if (_away) {
      _away = _opening = false;
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final m = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    ref.listen(todayProvider, (_, next) {
      if (next case AsyncData(:final value, isLoading: false)) _scheduleRefresh(value.nextReviewAt);
    });

    return BandedPage(
      overline: today.whenOrNull(data: (v) => t.courseName(v.targetLanguage)),
      title: t.tabToday,
      subtitle: today.whenOrNull(data: (v) => m.formatFullDate(v.today)),
      children: today.when(
        // Trying again after an error shows that it is working.
        skipLoadingOnRefresh: !today.hasError,
        loading: () => [
          Center(
            child: CircularProgressIndicator(semanticsLabel: t.loading),
          ),
        ],
        error: (error, _) => [
          Semantics(
            header: true,
            child: Text(loadErrorText(t, error), style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: 24),
          Semantics(
            identifier: 'today-retry',
            child: FilledButton(
              onPressed: () {
                openAgain(ref);
                _refresh();
              },
              child: Text(t.tryAgain),
            ),
          ),
        ],
        data: (v) => [
          _WeekCard(view: v),
          const SizedBox(height: 16),
          _ReviewsCard(view: v, onReview: () => _open('/review')),
          const SizedBox(height: 16),
          _CourseCard(view: v, onLesson: () => _open('/lesson')),
        ],
      ),
    );
  }
}

/// A Today card: paper on the sage ground with a hairline edge.
class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              container: true,
              header: true,
              child: Text(title, style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.view});

  final TodayView view;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final still = view.reduceMotion || MediaQuery.disableAnimationsOf(context);
    return _Card(
      title: t.thisWeek,
      children: [
        // "Days practised this week: 2 of 4", read as one sentence.
        MergeSemantics(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 12,
            children: [
              Text(t.daysPractised, style: theme.textTheme.bodyLarge),
              Text(
                t.daysOfTarget(view.daysThisWeek, view.weeklyTarget),
                style: theme.textTheme.displaySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (final (i, day) in view.week.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _DaySquare(
                  key: ValueKey(day.date),
                  day: day,
                  still: still,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        ExcludeSemantics(
          child: Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _Legend(mark: DayMark.practised, label: t.legendPractised),
              _Legend(mark: DayMark.target, label: t.legendToDo),
              _Legend(mark: DayMark.rest, label: t.legendRest),
            ],
          ),
        ),
      ],
    );
  }
}

/// One day of the sowing calendar: filled when practised, outlined while
/// still needed this week, dashed on a rest day (spec 10). A day that fills
/// while Today is open settles once into place, unless motion is reduced.
class _DaySquare extends StatefulWidget {
  const _DaySquare({super.key, required this.day, required this.still});

  final DaySquare day;
  final bool still;

  @override
  State<_DaySquare> createState() => _DaySquareState();
}

class _DaySquareState extends State<_DaySquare>
    with SingleTickerProviderStateMixin {
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );

  @override
  void didUpdateWidget(_DaySquare old) {
    super.didUpdateWidget(old);
    final filled =
        old.day.mark != DayMark.practised &&
        widget.day.mark == DayMark.practised;
    if (filled && !widget.still) _settle.forward(from: 0);
  }

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final m = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final day = widget.day;
    final date = m.formatFullDate(day.date);
    final label = switch (day.mark) {
      DayMark.practised => t.dayPractised(date),
      DayMark.target => t.dayToDo(date),
      DayMark.rest => t.dayRest(date),
    };
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: ScaleTransition(
        scale: _settle.drive(
          Tween<double>(
            begin: 0.82,
            end: 1,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: _Mark(
            mark: day.mark,
            child: Padding(
              padding: const EdgeInsets.all(4),
              // The letter shrinks to fit at large text; the full date is
              // in the label.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  m.narrowWeekdays[day.date.weekday % 7],
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: day.mark == DayMark.practised ? onMarigold : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.mark, required this.label});

  final DayMark mark;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox.square(
        dimension: 16,
        child: _Mark(mark: mark, radius: 4),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ),
    ],
  );
}

/// The square itself: marigold fill, a solid ink outline or a dashed one.
/// The fill also carries the ink edge, so it stands out on a white card.
class _Mark extends StatelessWidget {
  const _Mark({required this.mark, this.child, this.radius = 10});

  final DayMark mark;
  final Widget? child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    final edge = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: ink, width: 1.5),
    );
    return switch (mark) {
      DayMark.practised => DecoratedBox(
        decoration: ShapeDecoration(
          color: SeedPacket.of(context).marigold,
          shape: edge,
        ),
        child: Center(child: child),
      ),
      DayMark.target => DecoratedBox(
        decoration: ShapeDecoration(shape: edge),
        child: Center(child: child),
      ),
      DayMark.rest => CustomPaint(
        painter: _DashedBorder(
          color: ink.withValues(alpha: 0.6),
          radius: radius,
        ),
        child: Center(child: child),
      ),
    };
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ).deflate(0.75),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) =>
      old.color != color || old.radius != radius;
}

class _ReviewsCard extends StatelessWidget {
  const _ReviewsCard({required this.view, required this.onReview});

  final TodayView view;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _Card(
      title: t.reviewsTitle,
      children: [
        Text(
          view.dueNow > 0 ? t.homeDue(view.dueNow) : t.homeNothingDue,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          t.dueSoon(view.dueNextThreeDays),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Semantics(
          identifier: 'today-review',
          child: FilledButton(
            onPressed: view.dueNow > 0 ? onReview : null,
            child: Text(t.homeReview),
          ),
        ),
      ],
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.view, required this.onLesson});

  final TodayView view;
  final VoidCallback onLesson;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final unit = view.unit;
    return _Card(
      title: t.nextInCourse,
      children: [
        if (unit == null)
          Text(t.courseAllStarted, style: theme.textTheme.bodyLarge)
        else ...[
          Text(unit.goal, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          // The bar repeats the "X of Y" above it; the text is what a
          // screen reader hears.
          Text(
            t.sentencesStarted(unit.started, unit.size),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: unit.size == 0 ? 0 : unit.started / unit.size,
                minHeight: 6,
                color: SeedPacket.of(context).marigold,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          view.newLeftToday > 0
              ? t.homeNewLeft(view.newLeftToday)
              : t.homeNothingNew,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Semantics(
          identifier: 'today-start-lesson',
          child: OutlinedButton(
            onPressed: view.lessonReady ? onLesson : null,
            child: Text(t.homeStartLesson),
          ),
        ),
      ],
    );
  }
}
