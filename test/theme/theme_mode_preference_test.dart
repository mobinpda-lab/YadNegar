import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/manage_projects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_tools_hub.dart';
import 'package:yadnegar/main.dart';
import 'package:yadnegar/theme/theme_mode_preference.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/manage_projects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_tools_hub.dart';
import 'package:yadnegar/main.dart';
import 'package:yadnegar/theme/theme_mode_preference.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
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

  testWidgets(
    'changing persisted theme preference updates the whole app',
    (tester) async {
      final directory = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('yadnegar-theme-widget-'),
      ))!;
      addTearDown(() async {
        await tester.runAsync(() => directory.delete(recursive: true));
      });
      final preference = (await tester.runAsync(
        () => ThemeModePreference.load(
          File('${directory.path}/theme_mode'),
        ),
      ))!;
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

      await tester.runAsync(
        () => preference.setThemeMode(ThemeMode.dark),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
      expect(
        Theme.of(tester.element(find.text('یادنگار'))).brightness,
        Brightness.dark,
      );
    },
  );

  testWidgets(
    'tools settings selector persists the selected appearance',
    (tester) async {
      final directory = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('yadnegar-theme-settings-'),
      ))!;
      addTearDown(() async {
        await tester.runAsync(() => directory.delete(recursive: true));
      });
      final preferenceFile = File(
        '${directory.path}/settings/theme_mode',
      );
      final preference = (await tester.runAsync(
        () => ThemeModePreference.load(preferenceFile),
      ))!;
      addTearDown(preference.dispose);
      final dateOnlyReminderTimePreference = (await tester.runAsync(
        () => DateOnlyReminderTimePreference.load(
          File('${directory.path}/settings/date_only_reminder_time'),
        ),
      ))!;
      final calendarWeekStartPreference = (await tester.runAsync(
        () => CalendarWeekStartPreference.load(
          File('${directory.path}/settings/calendar_week_start'),
        ),
      ))!;
      addTearDown(dateOnlyReminderTimePreference.dispose);
      addTearDown(calendarWeekStartPreference.dispose);
      final repository = SqliteTimelineRepository(
        databasePath: '${directory.path}/timeline.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      await tester.runAsync(repository.initialize);
      addTearDown(() => tester.runAsync(repository.close));
      final manageTaxonomy = ManageTaxonomy(
        taxonomyRepository: repository,
        timelineRepository: repository,
        idGenerator: () => 'unused',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TimelineToolsHub(
            manageTaxonomy: manageTaxonomy,
            manageProjects: ManageProjects(
              projectRepository: repository,
              timelineRepository: repository,
              idGenerator: () => 'unused-project',
            ),
            legacyTimeline: const Scaffold(body: Text('ابزار خط زمانی')),
            themePreference: preference,
            dateOnlyReminderTimePreference: dateOnlyReminderTimePreference,
            calendarWeekStartPreference: calendarWeekStartPreference,
          ),
        ),
      );

      await tester.tap(find.text('تاریک'));
      await tester.pump();

      // Complete the same preference write in real async time; the UI callback
      // above is intentionally fire-and-forget.
      await tester.runAsync(
        () => preference.setThemeMode(ThemeMode.dark),
      );
      await tester.pumpAndSettle();

      expect(preference.themeMode, ThemeMode.dark);
      expect(await tester.runAsync(preferenceFile.readAsString), 'dark');
      expect(
        tester.widget<SegmentedButton<ThemeMode>>(
          find.byKey(const Key('theme-mode-preference')),
        ).selected,
        {ThemeMode.dark},
      );
    },
  );
}
