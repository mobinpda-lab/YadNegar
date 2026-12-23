import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

class TimelineTemporalPreferences extends ChangeNotifier {
  TimelineTemporalPreferences({
    required this.file,
    int weekStartWeekday = DateTime.saturday,
    TimeOfDay? dateOnlyReminderExecutionTime,
  })  : _weekStartWeekday = _validWeekday(weekStartWeekday),
        _dateOnlyReminderExecutionTime = dateOnlyReminderExecutionTime;

  final File file;
  int _weekStartWeekday;
  TimeOfDay? _dateOnlyReminderExecutionTime;

  int get weekStartWeekday => _weekStartWeekday;
  TimeOfDay? get dateOnlyReminderExecutionTime =>
      _dateOnlyReminderExecutionTime;

  static int _validWeekday(int value) =>
      value >= DateTime.monday && value <= DateTime.sunday
          ? value
          : DateTime.saturday;

  static Future<TimelineTemporalPreferences> load(File file) async {
    var weekStartWeekday = DateTime.saturday;
    TimeOfDay? executionTime;
    try {
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, dynamic>) {
          final rawWeekStart = decoded['weekStartWeekday'];
          if (rawWeekStart is int) {
            weekStartWeekday = _validWeekday(rawWeekStart);
          }
          final rawTime = decoded['dateOnlyReminderExecutionTime'];
          if (rawTime is String) {
            final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(rawTime);
            if (match != null) {
              final hour = int.parse(match.group(1)!);
              final minute = int.parse(match.group(2)!);
              if (hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59) {
                executionTime = TimeOfDay(hour: hour, minute: minute);
              }
            }
          }
        }
      }
    } catch (_) {
      // Invalid preferences must not prevent the app from starting.
    }
    return TimelineTemporalPreferences(
      file: file,
      weekStartWeekday: weekStartWeekday,
      dateOnlyReminderExecutionTime: executionTime,
    );
  }

  Future<void> setWeekStartWeekday(int value) async {
    final valid = _validWeekday(value);
    if (_weekStartWeekday == valid) return;
    _weekStartWeekday = valid;
    await _persist();
    notifyListeners();
  }

  Future<void> setDateOnlyReminderExecutionTime(TimeOfDay? value) async {
    if (_dateOnlyReminderExecutionTime == value) return;
    _dateOnlyReminderExecutionTime = value;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await file.parent.create(recursive: true);
    final time = _dateOnlyReminderExecutionTime;
    await file.writeAsString(
      jsonEncode(<String, Object?>{
        'schemaVersion': 1,
        'weekStartWeekday': _weekStartWeekday,
        'dateOnlyReminderExecutionTime': time == null
            ? null
            : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      }),
      flush: true,
    );
  }
}

class TimelineTemporalPreferencesScope
    extends InheritedNotifier<TimelineTemporalPreferences> {
  const TimelineTemporalPreferencesScope({
    required TimelineTemporalPreferences preferences,
    required super.child,
    super.key,
  }) : super(notifier: preferences);

  static TimelineTemporalPreferences? maybeOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<
              TimelineTemporalPreferencesScope>()
          ?.notifier;

  static TimelineTemporalPreferences of(BuildContext context) {
    final preferences = maybeOf(context);
    assert(preferences != null, 'TimelineTemporalPreferencesScope is missing.');
    return preferences!;
  }
}
).firstMatch(rawTime);
            if (match != null) {
              final hour = int.parse(match.group(1)!);
              final minute = int.parse(match.group(2)!);
              if (hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59) {
                executionTime = TimeOfDay(hour: hour, minute: minute);
              }
            }
          }
        }
      }
    } catch (_) {
      // Invalid preferences must not prevent the app from starting.
    }
    return TimelineTemporalPreferences(
      file: file,
      weekStartWeekday: weekStartWeekday,
      dateOnlyReminderExecutionTime: executionTime,
    );
  }

  Future<void> setWeekStartWeekday(int value) async {
    final valid = _validWeekday(value);
    if (_weekStartWeekday == valid) return;
    _weekStartWeekday = valid;
    await _persist();
    notifyListeners();
  }

  Future<void> setDateOnlyReminderExecutionTime(TimeOfDay? value) async {
    if (_dateOnlyReminderExecutionTime == value) return;
    _dateOnlyReminderExecutionTime = value;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await file.parent.create(recursive: true);
    final time = _dateOnlyReminderExecutionTime;
    await file.writeAsString(
      jsonEncode(<String, Object?>{
        'schemaVersion': 1,
        'weekStartWeekday': _weekStartWeekday,
        'dateOnlyReminderExecutionTime': time == null
            ? null
            : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      }),
      flush: true,
    );
  }
}

class TimelineTemporalPreferencesScope
    extends InheritedNotifier<TimelineTemporalPreferences> {
  const TimelineTemporalPreferencesScope({
    required TimelineTemporalPreferences preferences,
    required super.child,
    super.key,
  }) : super(notifier: preferences);

  static TimelineTemporalPreferences? maybeOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<
              TimelineTemporalPreferencesScope>()
          ?.notifier;

  static TimelineTemporalPreferences of(BuildContext context) {
    final preferences = maybeOf(context);
    assert(preferences != null, 'TimelineTemporalPreferencesScope is missing.');
    return preferences!;
  }
}
).firstMatch(rawTime);
            if (match != null) {
              final hour = int.parse(match.group(1)!);
              final minute = int.parse(match.group(2)!);
              if (hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59) {
                executionTime = TimeOfDay(hour: hour, minute: minute);
              }
            }
          }
        }
      }
    } catch (_) {
      // Invalid preferences must not prevent the app from starting.
    }
    return TimelineTemporalPreferences(
      file: file,
      weekStartWeekday: weekStartWeekday,
      dateOnlyReminderExecutionTime: executionTime,
    );
  }

  Future<void> setWeekStartWeekday(int value) async {
    final valid = _validWeekday(value);
    if (_weekStartWeekday == valid) return;
    _weekStartWeekday = valid;
    await _persist();
    notifyListeners();
  }

  Future<void> setDateOnlyReminderExecutionTime(TimeOfDay? value) async {
    if (_dateOnlyReminderExecutionTime == value) return;
    _dateOnlyReminderExecutionTime = value;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await file.parent.create(recursive: true);
    final time = _dateOnlyReminderExecutionTime;
    await file.writeAsString(
      jsonEncode(<String, Object?>{
        'schemaVersion': 1,
        'weekStartWeekday': _weekStartWeekday,
        'dateOnlyReminderExecutionTime': time == null
            ? null
            : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      }),
      flush: true,
    );
  }
}

class TimelineTemporalPreferencesScope
    extends InheritedNotifier<TimelineTemporalPreferences> {
  const TimelineTemporalPreferencesScope({
    required TimelineTemporalPreferences preferences,
    required super.child,
    super.key,
  }) : super(notifier: preferences);

  static TimelineTemporalPreferences? maybeOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<
              TimelineTemporalPreferencesScope>()
          ?.notifier;

  static TimelineTemporalPreferences of(BuildContext context) {
    final preferences = maybeOf(context);
    assert(preferences != null, 'TimelineTemporalPreferencesScope is missing.');
    return preferences!;
  }
}
).firstMatch(rawTime);
            if (match != null) {
              final hour = int.parse(match.group(1)!);
              final minute = int.parse(match.group(2)!);
              if (hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59) {
                executionTime = TimeOfDay(hour: hour, minute: minute);
              }
            }
          }
        }
      }
    } catch (_) {
      // Invalid preferences must not prevent the app from starting.
    }
    return TimelineTemporalPreferences(
      file: file,
      weekStartWeekday: weekStartWeekday,
      dateOnlyReminderExecutionTime: executionTime,
    );
  }

  Future<void> setWeekStartWeekday(int value) async {
    final valid = _validWeekday(value);
    if (_weekStartWeekday == valid) return;
    _weekStartWeekday = valid;
    await _persist();
    notifyListeners();
  }

  Future<void> setDateOnlyReminderExecutionTime(TimeOfDay? value) async {
    if (_dateOnlyReminderExecutionTime == value) return;
    _dateOnlyReminderExecutionTime = value;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await file.parent.create(recursive: true);
    final time = _dateOnlyReminderExecutionTime;
    await file.writeAsString(
      jsonEncode(<String, Object?>{
        'schemaVersion': 1,
        'weekStartWeekday': _weekStartWeekday,
        'dateOnlyReminderExecutionTime': time == null
            ? null
            : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      }),
      flush: true,
    );
  }
}

class TimelineTemporalPreferencesScope
    extends InheritedNotifier<TimelineTemporalPreferences> {
  const TimelineTemporalPreferencesScope({
    required TimelineTemporalPreferences preferences,
    required super.child,
    super.key,
  }) : super(notifier: preferences);

  static TimelineTemporalPreferences? maybeOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<
              TimelineTemporalPreferencesScope>()
          ?.notifier;

  static TimelineTemporalPreferences of(BuildContext context) {
    final preferences = maybeOf(context);
    assert(preferences != null, 'TimelineTemporalPreferencesScope is missing.');
    return preferences!;
  }
}
