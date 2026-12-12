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
