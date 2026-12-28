import 'dart:io';

import 'package:flutter/foundation.dart';

/// The only supported user-facing calendar choices.
enum YadNegarCalendarSystem { jalali, gregorian }

/// The effective calendar used by formatters and date-entry components.
enum YadNegarEffectiveCalendar { jalali, gregorian }

/// One shared runtime source for calendar presentation across the app.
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
/// New installs default to Jalali. The former "system" setting is migrated to
/// Jalali so an Android locale can never silently switch the product calendar.
class CalendarSystemPreference extends ChangeNotifier {
  CalendarSystemPreference._(this._file, this._selection);

  final File _file;
  YadNegarCalendarSystem _selection;

  YadNegarCalendarSystem get selection => _selection;

  YadNegarEffectiveCalendar get effectiveCalendar =>
      _selection == YadNegarCalendarSystem.gregorian
          ? YadNegarEffectiveCalendar.gregorian
          : YadNegarEffectiveCalendar.jalali;

  static YadNegarCalendarSystem _parseSelection(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'gregorian':
        return YadNegarCalendarSystem.gregorian;
      case 'jalali':
      case 'system':
      default:
        return YadNegarCalendarSystem.jalali;
    }
  }

  static Future<CalendarSystemPreference> load(File file) async {
    var selection = YadNegarCalendarSystem.jalali;
    var migrateLegacySystem = false;
    try {
      if (await file.exists()) {
        final stored = (await file.readAsString()).trim().toLowerCase();
        selection = _parseSelection(stored);
        migrateLegacySystem = stored == 'system';
      }
    } on FileSystemException {
      // An unavailable or missing preference safely uses Jalali.
    }

    final preference = CalendarSystemPreference._(file, selection);
    if (migrateLegacySystem) {
      try {
        await file.writeAsString('jalali', flush: true);
      } on FileSystemException {
        // Keep the in-memory Jalali default even if settings migration fails.
      }
    }
    return preference;
  }

  /// Kept as a lifecycle-compatible no-op: calendar selection no longer
  /// follows device locale or system calendar changes.
  Future<void> refreshSystemCalendar() async {}

  Future<void> setSelection(YadNegarCalendarSystem selection) async {
    if (_selection == selection) return;
    await _file.parent.create(recursive: true);
    await _file.writeAsString(selection.name, flush: true);
    _selection = selection;
    notifyListeners();
  }
}
