import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/main.dart';
import 'package:yadnegar/theme/theme_mode_preference.dart';

void main() {
  test('theme preference defaults to system and survives a fresh load', () async {
    final directory = await Directory.systemTemp.createTemp('yadnegar-theme-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/settings/theme_mode');

    final preference = await ThemeModePreference.load(file);
    expect(preference.themeMode, ThemeMode.system);

    await preference.setThemeMode(ThemeMode.dark);
    final reopened = await ThemeModePreference.load(file);
    expect(reopened.themeMode, ThemeMode.dark);

    await reopened.setThemeMode(ThemeMode.light);
    expect((await ThemeModePreference.load(file)).themeMode, ThemeMode.light);
    preference.dispose();
    reopened.dispose();
  });

  testWidgets('changing persisted theme preference updates the whole app', (tester) async {
    final directory = await Directory.systemTemp.createTemp('yadnegar-theme-widget-');
    addTearDown(() => directory.delete(recursive: true));
    final preference = await ThemeModePreference.load(
      File('${directory.path}/theme_mode'),
    );
    addTearDown(preference.dispose);

    await tester.pumpWidget(
      YadNegarApp(
        home: const Scaffold(body: Text('یادنگار')),
        themePreference: preference,
      ),
    );
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );

    await preference.setThemeMode(ThemeMode.dark);
    await tester.pump();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(Theme.of(tester.element(find.text('یادنگار'))).brightness, Brightness.dark);
  });
}
