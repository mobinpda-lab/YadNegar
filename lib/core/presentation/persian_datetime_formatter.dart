import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:timezone/timezone.dart' as tz;
import 'package:yadnegar/core/presentation/calendar_system_preference.dart';

class JalaliDate {
  const JalaliDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;
}

bool _systemUses24HourFormat() =>
    WidgetsBinding.instance.platformDispatcher.alwaysUse24HourFormat;

class PersianDateTimeFormatter {
  const PersianDateTimeFormatter({
    this.alwaysUse24HourFormat = _systemUses24HourFormat,
    this.calendarSystem = YadNegarCalendarRuntime.resolve,
  });

  /// Reads the OS clock-format preference at formatting time, not at startup.
  /// This keeps Home, Timeline, PDF, exports and Android widgets consistent
  /// when the user changes the device's 12/24-hour setting.
  final bool Function() alwaysUse24HourFormat;
  final YadNegarEffectiveCalendar Function() calendarSystem;

  /// Converts persisted UTC instants to device-local time for display.
  /// Local planned/date-only values are returned unchanged.
  DateTime toDeviceLocal(DateTime value) =>
      value.isUtc ? value.toLocal() : value;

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

  static const _gregorianMonths = <String>[
    'ژانویه',
    'فوریه',
    'مارس',
    'آوریل',
    'مه',
    'ژوئن',
    'ژوئیه',
    'اوت',
    'سپتامبر',
    'اکتبر',
    'نوامبر',
    'دسامبر',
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

  /// Canonical Persian weekday name used by all calendar surfaces.
  String weekdayName(int weekday) {
    if (weekday < 1 || weekday > _weekdays.length) {
      throw RangeError.range(weekday, 1, _weekdays.length, 'weekday');
    }
    return _weekdays[weekday - 1];
  }

  /// Canonical short weekday labels ordered from the configured week start.
  List<String> weekdayInitials(int firstWeekday) {
    if (firstWeekday < DateTime.monday || firstWeekday > DateTime.sunday) {
      throw RangeError.range(
        firstWeekday,
        DateTime.monday,
        DateTime.sunday,
        'firstWeekday',
      );
    }
    const initials = <String>['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'];
    return List<String>.generate(
      DateTime.daysPerWeek,
      (index) {
        final weekday = (firstWeekday - 1 + index) % DateTime.daysPerWeek + 1;
        return initials[weekday - 1];
      },
      growable: false,
    );
  }

  /// Canonical Jalali month name used by the shared date pickers.
  String jalaliMonthName(int month) {
    if (month < 1 || month > _months.length) {
      throw RangeError.range(month, 1, _months.length, 'month');
    }
    return _months[month - 1];
  }

  /// Canonical Gregorian month name used by the shared date pickers.
  String gregorianMonthName(int month) {
    if (month < 1 || month > _gregorianMonths.length) {
      throw RangeError.range(month, 1, _gregorianMonths.length, 'month');
    }
    return _gregorianMonths[month - 1];
  }

  String formatDate(DateTime value) {
    final local = toDeviceLocal(value);
    final weekday = weekdayName(local.weekday);
    if (calendarSystem() == YadNegarEffectiveCalendar.gregorian) {
      return persianDigits(
        '$weekday ${local.day} '
        '${gregorianMonthName(local.month)} ${local.year}',
      );
    }
    final jalali = toJalali(local);
    return persianDigits(
      '$weekday ${jalali.day} ${jalaliMonthName(jalali.month)} ${jalali.year}',
    );
  }

  String formatTime(
    DateTime value, {
    bool? alwaysUse24HourFormat,
  }) {
    final use24HourFormat =
        alwaysUse24HourFormat ?? this.alwaysUse24HourFormat();
    final local = toDeviceLocal(value);
    final minute = local.minute.toString().padLeft(2, '0');
    if (use24HourFormat) {
      final hour = local.hour.toString().padLeft(2, '0');
      return persianDigits('$hour:$minute');
    }
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final period = local.hour < 12 ? 'ق.ظ' : 'ب.ظ';
    return persianDigits('$hour:$minute $period');
  }

  /// Formats a stored wall-clock minute (0..1439) using Persian digits.
  /// The value is deliberately time-only and carries no calendar date.
  String formatMinuteOfDay(
    int minuteOfDay, {
    bool? alwaysUse24HourFormat,
  }) {
    if (minuteOfDay < 0 || minuteOfDay >= 24 * 60) {
      throw RangeError.range(minuteOfDay, 0, 1439, 'minuteOfDay');
    }
    final hour = minuteOfDay ~/ 60;
    final minute = minuteOfDay % 60;
    return formatTime(
      DateTime(2000, 1, 1, hour, minute),
      alwaysUse24HourFormat: alwaysUse24HourFormat,
    );
  }

  String formatDateTime(
    DateTime value, {
    bool? alwaysUse24HourFormat,
  }) {
    return '${formatDate(value)} _ ${formatTime(
      value,
      alwaysUse24HourFormat: alwaysUse24HourFormat,
    )}';
  }

  // All full date-time surfaces share the product's canonical display format.
  String formatFullDateTime(
    DateTime value, {
    bool? alwaysUse24HourFormat,
  }) =>
      formatDateTime(
        value,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
      );

  /// Formats a planned wall-clock or an actual instant in the event's
  /// persisted IANA zone. Planned values retain their wall-clock components;
  /// actual instants are converted from UTC into the event zone. The zone ID
  /// is always shown so cross-zone dates cannot look deceptively identical.
  String formatEventDateTime(
    DateTime value, {
    required String? timeZoneId,
    bool hasTime = true,
    bool isInstant = false,
    bool? alwaysUse24HourFormat,
  }) {
    if (timeZoneId == null) {
      return hasTime
          ? formatFullDateTime(
              value,
              alwaysUse24HourFormat: alwaysUse24HourFormat,
            )
          : formatDate(value);
    }

    late final DateTime displayValue;
    var zoneSuffix = ' • $timeZoneId';
    try {
      final location = tz.getLocation(timeZoneId);
      displayValue = isInstant && hasTime
          ? tz.TZDateTime.from(value.toUtc(), location)
          : DateTime(
              value.year,
              value.month,
              value.day,
              hasTime ? value.hour : 0,
              hasTime ? value.minute : 0,
              hasTime ? value.second : 0,
              hasTime ? value.millisecond : 0,
              hasTime ? value.microsecond : 0,
            );
    } catch (_) {
      zoneSuffix = ' • $timeZoneId (نامعتبر)';
      displayValue = isInstant && hasTime
          ? toDeviceLocal(value)
          : DateTime(
              value.year,
              value.month,
              value.day,
              hasTime ? value.hour : 0,
              hasTime ? value.minute : 0,
              hasTime ? value.second : 0,
              hasTime ? value.millisecond : 0,
              hasTime ? value.microsecond : 0,
            );
    }

    final formatted = hasTime
        ? formatFullDateTime(
            displayValue,
            alwaysUse24HourFormat: alwaysUse24HourFormat,
          )
        : formatDate(displayValue);
    return '$formatted$zoneSuffix';
  }

  String formatHomeHeader(
    DateTime value, {
    bool? alwaysUse24HourFormat,
  }) =>
      formatFullDateTime(
        value,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
      );

  String formatDateRange(DateTime start, DateTime end) {
    return '${formatDate(start)} تا ${formatDate(end)}';
  }

  JalaliDate toJalali(DateTime value) {
    final local = toDeviceLocal(value);
    var gy = local.year;
    final gm = local.month;
    final gd = local.day;
    const gregorianMonthDays = <int>[
      0,
      31,
      59,
      90,
      120,
      151,
      181,
      212,
      243,
      273,
      304,
      334,
    ];

    late int jy;
    if (gy > 1600) {
      jy = 979;
      gy -= 1600;
    } else {
      jy = 0;
      gy -= 621;
    }

    final gy2 = gm > 2 ? gy + 1 : gy;
    var days = 365 * gy +
        ((gy2 + 3) ~/ 4) -
        ((gy2 + 99) ~/ 100) +
        ((gy2 + 399) ~/ 400) -
        80 +
        gd +
        gregorianMonthDays[gm - 1];

    jy += 33 * (days ~/ 12053);
    days %= 12053;
    jy += 4 * (days ~/ 1461);
    days %= 1461;

    if (days > 365) {
      jy += (days - 1) ~/ 365;
      days = (days - 1) % 365;
    }

    if (days < 186) {
      return JalaliDate(jy, 1 + (days ~/ 31), 1 + (days % 31));
    }

    return JalaliDate(
      jy,
      7 + ((days - 186) ~/ 30),
      1 + ((days - 186) % 30),
    );
  }

  DateTime toGregorian(
    JalaliDate date, {
    int hour = 0,
    int minute = 0,
    int second = 0,
    int millisecond = 0,
  }) {
    var jy = date.year + 1595;
    var days = -355668 +
        (365 * jy) +
        ((jy ~/ 33) * 8) +
        (((jy % 33) + 3) ~/ 4) +
        date.day +
        (date.month < 7
            ? (date.month - 1) * 31
            : ((date.month - 7) * 30) + 186);

    var gy = 400 * (days ~/ 146097);
    days %= 146097;

    if (days > 36524) {
      days -= 1;
      gy += 100 * (days ~/ 36524);
      days %= 36524;
      if (days >= 365) {
        days += 1;
      }
    }

    gy += 4 * (days ~/ 1461);
    days %= 1461;

    if (days > 365) {
      gy += (days - 1) ~/ 365;
      days = (days - 1) % 365;
    }

    var gd = days + 1;
    final leap = (gy % 4 == 0 && gy % 100 != 0) || gy % 400 == 0;
    final monthDays = <int>[
      0,
      31,
      leap ? 29 : 28,
      31,
      30,
      31,
      30,
      31,
      31,
      30,
      31,
      30,
      31,
    ];
    var gm = 1;
    while (gm <= 12 && gd > monthDays[gm]) {
      gd -= monthDays[gm];
      gm += 1;
    }

    return DateTime(
      gy,
      gm,
      gd,
      hour,
      minute,
      second,
      millisecond,
    );
  }

  int daysInJalaliMonth(int year, int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'must be between 1 and 12');
    }
    if (month <= 6) {
      return 31;
    }
    if (month <= 11) {
      return 30;
    }
    final lastDayOfYear = toJalali(
      toGregorian(JalaliDate(year + 1, 1, 1)).subtract(
        const Duration(days: 1),
      ),
    );
    return lastDayOfYear.day;
  }
}
