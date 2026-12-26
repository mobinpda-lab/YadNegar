import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';

void main() {
  const formatter = PersianDateTimeFormatter();

  test('converts project date to Jalali with Persian digits', () {
    expect(formatter.formatDate(DateTime(2026, 8, 28)), 'جمعه ۶ شهریور ۱۴۰۵');
  });

  test('handles Nowruz and leap Esfand boundaries', () {
    expect(formatter.formatDate(DateTime(2026, 3, 21)), 'شنبه ۱ فروردین ۱۴۰۵');
    expect(
        formatter.formatDate(DateTime(2025, 3, 20)), 'پنجشنبه ۳۰ اسفند ۱۴۰۳');
    expect(formatter.formatDate(DateTime(2025, 3, 21)), 'جمعه ۱ فروردین ۱۴۰۴');
  });

  test('formats date-only values with Persian weekday and no synthetic time',
      () {
    expect(formatter.formatDate(DateTime(2026, 12, 21)), 'دوشنبه ۳۰ آذر ۱۴۰۵');
  });

  test('keeps local clock while presenting Persian date-time digits', () {
    expect(
      formatter.formatDateTime(DateTime(2026, 8, 28, 9, 7)),
      'جمعه ۶ شهریور ۱۴۰۵ _ ۰۹:۰۷',
    );
  });

  test('matches the approved product example exactly', () {
    expect(
      formatter.formatFullDateTime(DateTime(2026, 10, 27, 12, 20)),
      'سه‌شنبه ۵ آبان ۱۴۰۵ _ ۱۲:۲۰',
    );
  });

  test('formats named Jalali date and time using the canonical product format',
      () {
    expect(
      formatter.formatFullDateTime(DateTime(2026, 12, 21, 15, 23)),
      'دوشنبه ۳۰ آذر ۱۴۰۵ _ ۱۵:۲۳',
    );
    expect(
      formatter.formatFullDateTime(DateTime(2026, 8, 28, 9, 7)),
      'جمعه ۶ شهریور ۱۴۰۵ _ ۰۹:۰۷',
    );
  });

  test('converts Jalali input back to the intended Gregorian local date', () {
    final gregorian = formatter.toGregorian(const JalaliDate(1405, 6, 6));
    expect(gregorian, DateTime(2026, 8, 28));
    expect(formatter.toJalali(gregorian).year, 1405);
    expect(formatter.toJalali(gregorian).month, 6);
    expect(formatter.toJalali(gregorian).day, 6);
  });

  test('preserves clock values when converting selected Jalali date', () {
    final value = formatter.toGregorian(
      const JalaliDate(1405, 6, 9),
      hour: 10,
      minute: 25,
    );
    expect(value, DateTime(2026, 8, 31, 10, 25));
    expect(formatter.formatDateTime(value), 'دوشنبه ۹ شهریور ۱۴۰۵ _ ۱۰:۲۵');
  });

  test('formats time-only minute values in Persian digits', () {
    expect(formatter.formatMinuteOfDay(0), '۰۰:۰۰');
    expect(formatter.formatMinuteOfDay(9 * 60 + 7), '۰۹:۰۷');
    expect(formatter.formatMinuteOfDay(1439), '۲۳:۵۹');
    expect(() => formatter.formatMinuteOfDay(-1), throwsRangeError);
    expect(() => formatter.formatMinuteOfDay(1440), throwsRangeError);
  });

  test('reports Esfand day count across leap boundary', () {
    expect(formatter.daysInJalaliMonth(1403, 12), 30);
    expect(formatter.daysInJalaliMonth(1404, 12), 29);
  });
}
