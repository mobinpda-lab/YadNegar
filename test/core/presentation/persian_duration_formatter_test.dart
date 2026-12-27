import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_duration_formatter.dart';

void main() {
  const formatter = PersianDurationFormatter();

  test('formats minute, hour, day, week and month examples in Persian digits', () {
    expect(formatter.format(const Duration(minutes: 15)), '۱۵ دقیقه');
    expect(formatter.format(const Duration(hours: 2, minutes: 15)), '۲ ساعت و ۱۵ دقیقه');
    expect(formatter.format(const Duration(days: 3)), '۳ روز');
    expect(formatter.format(const Duration(days: 3, hours: 4)), '۳ روز و ۴ ساعت');
    expect(formatter.format(const Duration(days: 14)), '۲ هفته');
    expect(formatter.format(const Duration(days: 35)), '۱ ماه و ۵ روز');
  });

  test('builds elapsed-since-last-follow-up text without persisted fields', () {
    final latest = DateTime(2026, 8, 25, 10, 45);
    final now = DateTime(2026, 8, 28, 10, 45);
    expect(
      formatter.elapsedSince(now: now, latest: latest),
      '۳ روز از آخرین ثبت گذشته',
    );
  });

  test('builds interval-between-follow-ups text', () {
    final older = DateTime(2026, 8, 23, 7, 45);
    final newer = DateTime(2026, 8, 28, 10, 45);
    expect(
      formatter.intervalBetween(newer: newer, older: older),
      'فاصله از ثبت قبلی: ۵ روز و ۳ ساعت',
    );
  });

  test('relative home helper uses the same computed formatter', () {
    final value = DateTime(2026, 8, 25, 10);
    final now = DateTime(2026, 8, 28, 10);
    expect(formatter.relativeAgo(now: now, value: value), '۳ روز پیش');
  });

  test(
      'uses compact relative labels for timed events by elapsed 24-hour days',
      () {
    final now = DateTime(2026, 8, 28, 10);
    expect(
      formatter.relativeCalendarAge(
        now: now,
        value: DateTime(2026, 8, 27, 10),
        hasTime: true,
      ),
      'دیروز',
    );
    expect(
      formatter.relativeCalendarAge(
        now: now,
        value: DateTime(2026, 8, 29, 10),
        hasTime: true,
      ),
      'آینده',
    );
  });

  test(
      'uses calendar-day labels for date-only values across spring DST',
      () {
    expect(
      formatter.relativeCalendarAge(
        now: DateTime(2026, 3, 29, 12),
        value: DateTime(2026, 3, 28, 12),
        hasTime: false,
      ),
      'دیروز',
    );
  });

  test(
      'uses calendar-day labels for date-only values across autumn DST',
      () {
    expect(
      formatter.relativeCalendarAge(
        now: DateTime(2026, 10, 25, 12),
        value: DateTime(2026, 10, 24, 12),
        hasTime: false,
      ),
      'دیروز',
    );
  });

  test(
      'date-only values on the same local day are today, not elapsed 24h',
      () {
    expect(
      formatter.relativeCalendarAge(
        now: DateTime(2026, 12, 21, 23, 50),
        value: DateTime(2026, 12, 21, 0, 0),
        hasTime: false,
      ),
      'امروز',
    );
  });

  test('future timestamps fail closed to zero elapsed time', () {
    final now = DateTime(2026, 8, 28, 10);
    final future = DateTime(2026, 8, 28, 11);
    expect(formatter.elapsedSince(now: now, latest: future), '۰ دقیقه از آخرین ثبت گذشته');
  });
}
