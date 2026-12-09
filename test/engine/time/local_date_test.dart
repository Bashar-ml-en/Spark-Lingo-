// Spec 5.4 and 7: days use the learner's local date at the time of each
// answer, from the UTC timestamp plus the offset saved with it.
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/time/local_date.dart';

void main() {
  test('the local date comes from UTC time plus the saved offset', () {
    final at = DateTime.utc(2026, 12, 9, 22, 30);
    expect(LocalDate.of(at, 0), const LocalDate(2026, 12, 9));
    expect(LocalDate.of(at, 120), const LocalDate(2026, 12, 10)); // UTC+2, 00:30 next day
    expect(LocalDate.of(DateTime.utc(2026, 12, 9, 3), -300), const LocalDate(2026, 12, 8)); // UTC-5
    expect(LocalDate.of(DateTime.utc(2026, 12, 31, 23), 840), const LocalDate(2027, 1, 1));
  });

  test('day numbers count whole days, across months and leap years', () {
    expect(const LocalDate(2028, 3, 1).dayNumber - const LocalDate(2028, 2, 28).dayNumber, 2);
    expect(const LocalDate(1970, 1, 1).dayNumber, 0);
    expect(LocalDate.fromDayNumber(const LocalDate(2026, 12, 9).dayNumber), const LocalDate(2026, 12, 9));
    expect(const LocalDate(2026, 12, 9).addDays(-9), const LocalDate(2026, 11, 30));
  });

  test('weekday is ISO: Monday 1 to Sunday 7', () {
    expect(const LocalDate(2026, 12, 7).weekday, DateTime.monday);
    expect(const LocalDate(2026, 12, 13).weekday, DateTime.sunday);
  });

  test('dates compare and print as yyyy-mm-dd', () {
    expect(const LocalDate(2026, 1, 2).compareTo(const LocalDate(2026, 1, 3)), lessThan(0));
    expect(const LocalDate(2026, 1, 2).toString(), '2026-01-02');
    expect(() => LocalDate.of(DateTime(2026), 0), throwsArgumentError);
  });
}
