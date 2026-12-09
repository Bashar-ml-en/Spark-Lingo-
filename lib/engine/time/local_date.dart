/// A calendar date in the learner's own time zone (spec 5.4, 7). Built from
/// a UTC moment plus the UTC offset saved with each answer, so it never
/// depends on the device's current time zone.
class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day);

  /// The local date of [utc] at [utcOffsetMinutes] east of UTC.
  factory LocalDate.of(DateTime utc, int utcOffsetMinutes) {
    if (!utc.isUtc) throw ArgumentError.value(utc, 'utc', 'must be UTC');
    final shifted = utc.add(Duration(minutes: utcOffsetMinutes));
    return LocalDate(shifted.year, shifted.month, shifted.day);
  }

  /// The date [dayNumber] days after 1970-01-01.
  factory LocalDate.fromDayNumber(int dayNumber) {
    final d = DateTime.fromMillisecondsSinceEpoch(dayNumber * Duration.millisecondsPerDay, isUtc: true);
    return LocalDate(d.year, d.month, d.day);
  }

  final int year;
  final int month;
  final int day;

  /// Days since 1970-01-01, so dates subtract to whole days.
  int get dayNumber => DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  /// ISO weekday: DateTime.monday (1) to DateTime.sunday (7).
  int get weekday => DateTime.utc(year, month, day).weekday;

  LocalDate addDays(int days) => LocalDate.fromDayNumber(dayNumber + days);

  @override
  int compareTo(LocalDate other) => dayNumber.compareTo(other.dayNumber);

  @override
  bool operator ==(Object other) =>
      other is LocalDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}
