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

enum LocalDateTimeStatus { valid, nonexistent, ambiguous }

class LocalDateTimeResolution {
  const LocalDateTimeResolution._(this.status, this.value);

  const LocalDateTimeResolution.valid(DateTime value)
      : this._(LocalDateTimeStatus.valid, value);
  const LocalDateTimeResolution.nonexistent()
      : this._(LocalDateTimeStatus.nonexistent, null);
  const LocalDateTimeResolution.ambiguous()
      : this._(LocalDateTimeStatus.ambiguous, null);

  final LocalDateTimeStatus status;
  final DateTime? value;

  bool get isValid => status == LocalDateTimeStatus.valid;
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

  LocalDateTimeResolution resolveLocalDateAndTime(
    DateTime date, {
    required int hour,
    required int minute,
  }) {
    final candidate = DateTime(
      date.year,
      date.month,
      date.day,
      hour,
      minute,
    );
    if (candidate.year != date.year ||
        candidate.month != date.month ||
        candidate.day != date.day ||
        candidate.hour != hour ||
        candidate.minute != minute) {
      return const LocalDateTimeResolution.nonexistent();
    }

    final candidateUtc = candidate.toUtc();
    for (var deltaMinutes = -180; deltaMinutes <= 180; deltaMinutes++) {
      if (deltaMinutes == 0) continue;
      final alternative = DateTime.fromMillisecondsSinceEpoch(
        candidateUtc.millisecondsSinceEpoch + deltaMinutes * 60000,
        isUtc: true,
      ).toLocal();
      final sameWallClock = alternative.year == date.year &&
          alternative.month == date.month &&
          alternative.day == date.day &&
          alternative.hour == hour &&
          alternative.minute == minute;
      if (sameWallClock &&
          alternative.timeZoneOffset != candidate.timeZoneOffset) {
        return const LocalDateTimeResolution.ambiguous();
      }
    }
    return LocalDateTimeResolution.valid(candidate);
  }

  DateTime get minimumGregorianDate => shamsi.Jalali.min.toDateTime();

  DateTime get maximumGregorianDate => shamsi.Jalali.max.toDateTime();

  bool isJalaliLeapYear(int year) => shamsi.Jalali(year).isLeapYear();

  int daysInJalaliMonth(int year, int month) {
    return shamsi.Jalali(year, month, 1).monthLength;
  }
}
