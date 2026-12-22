import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';

void main() {
  const formatter = PersianDateTimeFormatter();

  test('converts project date to Jalali with Persian digits', () {
    expect(formatter.formatDate(DateTime(2026, 8, 28)), '۶ شهریور ۱۴۰۵');
  });

  test('handles Nowruz and leap Esfand boundaries', () {
    expect(formatter.formatDate(DateTime(2026, 3, 21)), '۱ فروردین ۱۴۰۵');
    expect(formatter.formatDate(DateTime(2025, 3, 20)), '۳۰ اسفند ۱۴۰۳');
    expect(formatter.formatDate(DateTime(2025, 3, 21)), '۱ فروردین ۱۴۰۴');
  });

  test('keeps local clock while presenting Persian date-time digits', () {
    expect(
      formatter.formatDateTime(DateTime(2026, 8, 28, 9, 7)),
      '۶ شهریور ۱۴۰۵ - ۰۹:۰۷',
    );
  });

  test('matches the approved product example exactly', () {
    expect(
      formatter.formatFullDateTime(DateTime(2026, 10, 27, 12, 20)),
      '۵ آبان ۱۴۰۵ - ۱۲:۲۰',
    );
  });

  test('formats named Jalali date and time using the canonical product format', () {
    expect(
      formatter.formatFullDateTime(DateTime(2026, 12, 21, 15, 23)),
      '۳۰ آذر ۱۴۰۵ - ۱۵:۲۳',
    );
    expect(
      formatter.formatFullDateTime(DateTime(2026, 8, 28, 9, 7)),
      '۶ شهریور ۱۴۰۵ - ۰۹:۰۷',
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
    expect(formatter.formatDateTime(value), '۹ شهریور ۱۴۰۵ - ۱۰:۲۵');
  });

  test('reports Esfand day count across leap boundary', () {
    expect(formatter.daysInJalaliMonth(1403, 12), 30);
    expect(formatter.daysInJalaliMonth(1404, 12), 29);
  });
}
