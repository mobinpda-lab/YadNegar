import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:yadnegar/core/presentation/calendar_system_preference.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';

bool _alwaysUse24Hour() => true;
bool _alwaysUse12Hour() => false;
YadNegarEffectiveCalendar _useGregorian() =>
    YadNegarEffectiveCalendar.gregorian;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  const formatter = PersianDateTimeFormatter(
    alwaysUse24HourFormat: _alwaysUse24Hour,
  );

  test('exposes canonical Persian calendar labels to shared consumers', () {
    expect(formatter.weekdayName(DateTime.saturday), 'شنبه');
    expect(formatter.weekdayName(DateTime.monday), 'دوشنبه');
    expect(
      formatter.weekdayInitials(DateTime.saturday),
      ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'],
    );
    expect(
      formatter.weekdayInitials(DateTime.monday),
      ['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'],
    );
    expect(formatter.jalaliMonthName(1), 'فروردین');
    expect(formatter.jalaliMonthName(12), 'اسفند');
    expect(formatter.gregorianMonthName(1), 'ژانویه');
    expect(formatter.gregorianMonthName(12), 'دسامبر');
    expect(() => formatter.weekdayName(0), throwsRangeError);
    expect(() => formatter.weekdayInitials(0), throwsRangeError);
    expect(() => formatter.jalaliMonthName(13), throwsRangeError);
    expect(() => formatter.gregorianMonthName(0), throwsRangeError);
  });

  test('converts project date to Jalali with Persian digits', () {
    expect(formatter.formatDate(DateTime(2026, 8, 28)), 'جمعه ۶ شهریور ۱۴۰۵');
  });

  test('formats Gregorian dates with Persian month names and digits', () {
    const gregorianFormatter = PersianDateTimeFormatter(
      alwaysUse24HourFormat: _alwaysUse24Hour,
      calendarSystem: _useGregorian,
    );
    expect(
      gregorianFormatter.formatDate(DateTime(2026, 8, 28)),
      'جمعه ۲۸ اوت ۲۰۲۶',
    );
    expect(
      gregorianFormatter.formatFullDateTime(DateTime(2026, 8, 28, 13, 5)),
      'جمعه ۲۸ اوت ۲۰۲۶ _ ۱۳:۰۵',
    );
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


  test('formats planned wall-clock in the event zone and labels the zone', () {
    final value = formatter.formatEventDateTime(
      DateTime(2027, 6, 1, 9),
      timeZoneId: 'Europe/Berlin',
    );
    expect(value, contains('۰۹:۰۰'));
    expect(value, contains('Europe/Berlin'));
  });

  test('formats actual UTC instants in the event zone, not device zone', () {
    final value = formatter.formatEventDateTime(
      DateTime.utc(2027, 6, 1, 7, 30),
      timeZoneId: 'Europe/Berlin',
      isInstant: true,
    );
    expect(value, contains('۰۹:۳۰'));
    expect(value, contains('Europe/Berlin'));
  });

  test('date-only event display includes its zone without a synthetic time',
      () {
    final value = formatter.formatEventDateTime(
      DateTime(2027, 6, 1),
      timeZoneId: 'Asia/Tehran',
      hasTime: false,
    );
    expect(value, contains('Asia/Tehran'));
    expect(value, isNot(contains(':')));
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

  test('formats time-only values using the device 12-hour preference', () {
    const formatter12 = PersianDateTimeFormatter(
      alwaysUse24HourFormat: _alwaysUse12Hour,
    );

    expect(
      formatter12.formatTime(DateTime(2026, 8, 28, 0, 5)),
      '۱۲:۰۵ ق.ظ',
    );
    expect(
      formatter12.formatTime(DateTime(2026, 8, 28, 12, 5)),
      '۱۲:۰۵ ب.ظ',
    );
    expect(
      formatter12.formatTime(DateTime(2026, 8, 28, 13, 5)),
      '۱:۰۵ ب.ظ',
    );
    expect(formatter12.formatTime(DateTime(2026, 8, 28, 23, 59)), '۱۱:۵۹ ب.ظ');
    expect(formatter12.formatMinuteOfDay(13 * 60 + 5), '۱:۰۵ ب.ظ');
    expect(
      formatter12.formatFullDateTime(DateTime(2026, 8, 28, 13, 5)),
      'جمعه ۶ شهریور ۱۴۰۵ _ ۱:۰۵ ب.ظ',
    );
  });

  test('formats time-only values using the device 24-hour preference', () {
    const formatter24 = PersianDateTimeFormatter(
      alwaysUse24HourFormat: _alwaysUse24Hour,
    );

    expect(formatter24.formatTime(DateTime(2026, 8, 28, 0, 5)), '۰۰:۰۵');
    expect(formatter24.formatTime(DateTime(2026, 8, 28, 12, 5)), '۱۲:۰۵');
    expect(formatter24.formatTime(DateTime(2026, 8, 28, 13, 5)), '۱۳:۰۵');
    expect(formatter24.formatMinuteOfDay(13 * 60 + 5), '۱۳:۰۵');
  });

  test('reads the system clock preference at formatting time', () {
    final dispatcher =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    dispatcher.alwaysUse24HourFormatTestValue = true;
    addTearDown(() {
      // The suite-wide test default is 24-hour; do not leak the override.
      dispatcher.alwaysUse24HourFormatTestValue = true;
    });

    const systemFormatter = PersianDateTimeFormatter();
    final value = DateTime(2026, 8, 28, 13, 5);
    expect(systemFormatter.formatTime(value), '۱۳:۰۵');

    dispatcher.alwaysUse24HourFormatTestValue = false;
    expect(systemFormatter.formatTime(value), '۱:۰۵ ب.ظ');
  });

  test('reads the clock-format provider on each formatting call', () {
    var use24HourFormat = true;
    final dynamicFormatter = PersianDateTimeFormatter(
      alwaysUse24HourFormat: () => use24HourFormat,
    );
    final value = DateTime(2026, 8, 28, 13, 5);

    expect(dynamicFormatter.formatTime(value), '۱۳:۰۵');
    use24HourFormat = false;
    expect(dynamicFormatter.formatTime(value), '۱:۰۵ ب.ظ');
  });

  test('reports Esfand day count across leap boundary', () {
    expect(formatter.daysInJalaliMonth(1403, 12), 30);
    expect(formatter.daysInJalaliMonth(1404, 12), 29);
  });
}
