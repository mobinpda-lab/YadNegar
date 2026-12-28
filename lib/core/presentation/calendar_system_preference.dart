import 'dart:io';

import 'package:flutter/foundation.dart';

enum YadNegarCalendarSystem { jalali, gregorian }

enum YadNegarEffectiveCalendar { jalali, gregorian }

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

/// Persists the display preference separately from canonical SQLite content.
class CalendarSystemPreference extends ChangeNotifier {
  CalendarSystemPreference._(this._file, this._selection);

  final File _file;
  YadNegarCalendarSystem _selection;

  YadNegarCalendarSystem get selection => _selection;

  YadNegarEffectiveCalendar get effectiveCalendar =>
      _selection == YadNegarCalendarSystem.gregorian
          ? YadNegarEffectiveCalendar.gregorian
          : YadNegarEffectiveCalendar.jalali;

  /// Legacy "system" and malformed values migrate to the Jalali default.
  static YadNegarCalendarSystem _parseSelection(String? value) =>
      value?.trim().toLowerCase() == 'gregorian'
          ? YadNegarCalendarSystem.gregorian
          : YadNegarCalendarSystem.jalali;

  static Future<CalendarSystemPreference> load(File file) async {
    var selection = YadNegarCalendarSystem.jalali;
    try {
      if (await file.exists()) {
        selection = _parseSelection(await file.readAsString());
      }
    } on FileSystemException {
      // Unavailable settings use the approved Jalali default.
    }
    return CalendarSystemPreference._(file, selection);
  }

  Future<void> setSelection(YadNegarCalendarSystem selection) async {
    if (_selection == selection) return;
    await _file.parent.create(recursive: true);
    await _file.writeAsString(selection.name, flush: true);
    _selection = selection;
    notifyListeners();
  }
}
