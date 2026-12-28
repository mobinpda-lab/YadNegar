import 'dart:io';

import 'package:flutter/material.dart';

/// Stores the user's appearance preference separately from canonical timeline data.
class ThemeModePreference extends ChangeNotifier {
  ThemeModePreference._(this._file, this._themeMode);

  final File _file;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  static Future<ThemeModePreference> load(File file) async {
    var mode = ThemeMode.system;
    try {
      if (await file.exists()) {
        mode = switch ((await file.readAsString()).trim()) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };
      }
    } on FileSystemException {
      // A missing or temporarily unavailable preference must not block startup.
    }
    return ThemeModePreference._(file, mode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    await _file.parent.create(recursive: true);
    await _file.writeAsString(switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    }, flush: true);
    _themeMode = mode;
    notifyListeners();
  }
}


/// Persisted wall-clock time used only when a reminder has a calendar date
/// without an explicit time. Null means the user has not configured it.
class DateOnlyReminderTimePreference extends ChangeNotifier {
  DateOnlyReminderTimePreference._(this._file, this._time);

  final File _file;
  TimeOfDay? _time;

  TimeOfDay? get time => _time;

  static Future<DateOnlyReminderTimePreference> load(File file) async {
    TimeOfDay? time;
    try {
      if (await file.exists()) {
        final parts = (await file.readAsString()).trim().split(':');
        if (parts.length == 2) {
          final hour = int.tryParse(parts[0]);
          final minute = int.tryParse(parts[1]);
          if (hour != null &&
              minute != null &&
              hour >= 0 &&
              hour <= 23 &&
              minute >= 0 &&
              minute <= 59) {
            time = TimeOfDay(hour: hour, minute: minute);
          }
        }
      }
    } on FileSystemException {
      // A missing preference is intentionally left unset.
    }
    return DateOnlyReminderTimePreference._(file, time);
  }

  Future<void> setTime(TimeOfDay time) async {
    if (time.hour < 0 ||
        time.hour > 23 ||
        time.minute < 0 ||
        time.minute > 59) {
      throw ArgumentError.value(time, 'time', 'Expected a valid 24-hour time.');
    }
    if (_time?.hour == time.hour && _time?.minute == time.minute) return;
    await _file.parent.create(recursive: true);
    await _file.writeAsString(
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      flush: true,
    );
    _time = time;
    notifyListeners();
  }

  Future<void> clear() async {
    if (_time == null) return;
    if (await _file.exists()) await _file.delete();
    _time = null;
    notifyListeners();
  }
}


/// User-configurable first weekday for calendar grids and relative-week shortcuts.
class CalendarWeekStartPreference extends ChangeNotifier {
  CalendarWeekStartPreference._(this._file, this._firstWeekday);

  final File _file;
  int _firstWeekday;

  int get firstWeekday => _firstWeekday;

  static const supportedWeekdays = <int>[
    DateTime.saturday,
    DateTime.sunday,
    DateTime.monday,
  ];

  static Future<CalendarWeekStartPreference> load(File file) async {
    var firstWeekday = DateTime.saturday;
    try {
      if (await file.exists()) {
        final stored = int.tryParse((await file.readAsString()).trim());
        if (stored != null && supportedWeekdays.contains(stored)) {
          firstWeekday = stored;
        }
      }
    } on FileSystemException {
      // Preserve the existing Saturday-first calendar when no preference exists.
    }
    return CalendarWeekStartPreference._(file, firstWeekday);
  }

  Future<void> setFirstWeekday(int weekday) async {
    if (!supportedWeekdays.contains(weekday)) {
      throw ArgumentError.value(
        weekday,
        'weekday',
        'Only Saturday, Sunday and Monday are supported.',
      );
    }
    if (_firstWeekday == weekday) return;
    await _file.parent.create(recursive: true);
    await _file.writeAsString('$weekday', flush: true);
    _firstWeekday = weekday;
    notifyListeners();
  }
}
