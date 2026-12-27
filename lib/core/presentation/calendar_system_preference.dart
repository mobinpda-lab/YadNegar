import 'dart:io';

import 'package:flutter/foundation.dart';

/// User-facing calendar selection. [system] follows the device calendar only
/// when the platform reports a supported calendar type.
enum YadNegarCalendarSystem { system, jalali, gregorian }

/// The effective calendar used by formatters and date-entry components.
enum YadNegarEffectiveCalendar { jalali, gregorian }

/// One shared runtime source for calendar presentation across the app.
///
/// The provider is configured once during bootstrap. Existing formatter
/// instances therefore follow preference changes without parallel formatters.
abstract final class YadNegarCalendarRuntime {
  static YadNegarEffectiveCalendar Function() _provider =
      () => YadNegarEffectiveCalendar.jalali;

  static YadNegarEffectiveCalendar get active => _provider();

  static YadNegarEffectiveCalendar resolve() => _provider();

  static void configure(
    YadNegarEffectiveCalendar Function() provider,
  ) {
    _provider = provider;
  }

  @visibleForTesting
  static void reset() {
    _provider = () => YadNegarEffectiveCalendar.jalali;
  }
}

/// Persists the calendar display preference independently of Timeline data.
///
/// SQLite remains the sole operational store for user content. This file is
/// an app setting, like the existing theme and week-start preferences.
class CalendarSystemPreference extends ChangeNotifier {
  CalendarSystemPreference._(
    this._file,
    this._loadSystemCalendar,
    this._selection,
  );

  final File _file;
  final Future<String?> Function() _loadSystemCalendar;
  YadNegarCalendarSystem _selection;
  String? _systemCalendarType;

  YadNegarCalendarSystem get selection => _selection;

  YadNegarEffectiveCalendar get effectiveCalendar {
    switch (_selection) {
      case YadNegarCalendarSystem.jalali:
        return YadNegarEffectiveCalendar.jalali;
      case YadNegarCalendarSystem.gregorian:
        return YadNegarEffectiveCalendar.gregorian;
      case YadNegarCalendarSystem.system:
        return effectiveFromSystemType(_systemCalendarType);
    }
  }

  static YadNegarEffectiveCalendar effectiveFromSystemType(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'persian':
      case 'jalali':
        return YadNegarEffectiveCalendar.jalali;
      case 'gregorian':
      case 'gregory':
        return YadNegarEffectiveCalendar.gregorian;
      default:
        // Unsupported, absent or malformed platform values fail closed to
        // the approved Persian/Jalali default.
        return YadNegarEffectiveCalendar.jalali;
    }
  }

  static YadNegarCalendarSystem _parseSelection(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'jalali':
        return YadNegarCalendarSystem.jalali;
      case 'gregorian':
        return YadNegarCalendarSystem.gregorian;
      case 'system':
      default:
        return YadNegarCalendarSystem.system;
    }
  }

  static Future<CalendarSystemPreference> load(
    File file, {
    required Future<String?> Function() loadSystemCalendar,
  }) async {
    var selection = YadNegarCalendarSystem.system;
    try {
      if (await file.exists()) {
        selection = _parseSelection(await file.readAsString());
      }
    } on FileSystemException {
      // A missing/unavailable setting uses the approved system-first policy.
    }
    final preference = CalendarSystemPreference._(
      file,
      loadSystemCalendar,
      selection,
    );
    await preference.refreshSystemCalendar();
    return preference;
  }

  Future<void> refreshSystemCalendar() async {
    final previous = effectiveCalendar;
    try {
      final value = await _loadSystemCalendar();
      final normalized = value?.trim().toLowerCase();
      _systemCalendarType =
          normalized == null || normalized.isEmpty ? null : normalized;
    } catch (_) {
      _systemCalendarType = null;
    }
    if (previous != effectiveCalendar) notifyListeners();
  }

  Future<void> setSelection(YadNegarCalendarSystem selection) async {
    if (_selection == selection) return;
    await _file.parent.create(recursive: true);
    await _file.writeAsString(selection.name, flush: true);
    _selection = selection;
    notifyListeners();
  }
}
