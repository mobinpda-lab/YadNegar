import 'package:shamsi_date/shamsi_date.dart' as shamsi;

class JalaliDate {
  const JalaliDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  @override
  bool operator ==(Object other) =>
      other is JalaliDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}

class PersianDateTimeFormatter {
  const PersianDateTimeFormatter();

  static const _westernDigits = '0123456789';
  static const _persianDigits = '۰۱۲۳۴۵۶۷۸۹';

  String persianDigits(String value) {
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      final index = _westernDigits.indexOf(char);
      buffer.write(index == -1 ? char : _persianDigits[index]);
    }
    return buffer.toString();
  }

  static const _months = <String>[
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static const _weekdays = <String>[
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
    'شنبه',
    'یکشنبه',
  ];

  String formatDate(DateTime value) {
    final jalali = toJalali(value);
    final weekday = _weekdays[value.weekday - 1];
    return persianDigits(
      '$weekday ${jalali.day} ${_months[jalali.month - 1]} ${jalali.year}',
    );
  }

  String formatTime(DateTime value) {
    final local = value.isUtc ? value.toLocal() : value;
    return formatTimeParts(local.hour, local.minute);
  }

  String formatTimeParts(int hour, int minute) {
    final formattedHour = hour.toString().padLeft(2, '0');
    final formattedMinute = minute.toString().padLeft(2, '0');
    return persianDigits('$formattedHour:$formattedMinute');
  }

  String formatDateTime(DateTime value) {
    final local = value.isUtc ? value.toLocal() : value;
    return '${formatDate(local)} _ ${formatTime(local)}';
  }

  // All full date-time surfaces share the product's canonical display format.
  String formatFullDateTime(DateTime value) => formatDateTime(value);

  String formatHomeHeader(DateTime value) => formatFullDateTime(value);

  String formatDateRange(DateTime start, DateTime end) {
    return '${formatDate(start)} تا ${formatDate(end)}';
  }

  JalaliDate toJalali(DateTime value) {
    final local = value.isUtc ? value.toLocal() : value;
    final jalali = shamsi.Jalali.fromDateTime(local);
    return JalaliDate(jalali.year, jalali.month, jalali.day);
  }

  DateTime toGregorian(
    JalaliDate date, {
    int hour = 0,
    int minute = 0,
    int second = 0,
    int millisecond = 0,
  }) {
    return shamsi.Jalali(
      date.year,
      date.month,
      date.day,
      hour,
      minute,
      second,
      millisecond,
    ).toDateTime();
  }

  DateTime get minimumGregorianDate => shamsi.Jalali.min.toDateTime();

  DateTime get maximumGregorianDate => shamsi.Jalali.max.toDateTime();

  bool isJalaliLeapYear(int year) => shamsi.Jalali(year).isLeapYear();

  int daysInJalaliMonth(int year, int month) {
    return shamsi.Jalali(year, month, 1).monthLength;
  }
}
