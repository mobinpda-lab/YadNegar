import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/calendar_system_preference.dart';

void main() {
  group('CalendarSystemPreference', () {
    late Directory directory;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('yadnegar-calendar-');
    });

    tearDown(() async {
      await directory.delete(recursive: true);
      YadNegarCalendarRuntime.reset();
    });

    test('defaults to system and falls back to Jalali for unsupported values',
        () async {
      final preference = await CalendarSystemPreference.load(
        File('${directory.path}/calendar_system'),
        loadSystemCalendar: () async => 'buddhist',
      );

      expect(preference.selection, YadNegarCalendarSystem.system);
      expect(
        preference.effectiveCalendar,
        YadNegarEffectiveCalendar.jalali,
      );
    });

    test('maps supported Android calendar identifiers', () {
      expect(
        CalendarSystemPreference.effectiveFromSystemType('persian'),
        YadNegarEffectiveCalendar.jalali,
      );
      expect(
        CalendarSystemPreference.effectiveFromSystemType('gregorian'),
        YadNegarEffectiveCalendar.gregorian,
      );
      expect(
        CalendarSystemPreference.effectiveFromSystemType('gregory'),
        YadNegarEffectiveCalendar.gregorian,
      );
      expect(
        CalendarSystemPreference.effectiveFromSystemType(null),
        YadNegarEffectiveCalendar.jalali,
      );
    });

    test('persists explicit Jalali and Gregorian overrides', () async {
      final file = File('${directory.path}/calendar_system');
      final preference = await CalendarSystemPreference.load(
        file,
        loadSystemCalendar: () async => 'gregorian',
      );

      await preference.setSelection(YadNegarCalendarSystem.jalali);
      expect(await file.readAsString(), 'jalali');
      expect(preference.effectiveCalendar, YadNegarEffectiveCalendar.jalali);

      await preference.setSelection(YadNegarCalendarSystem.gregorian);
      expect(await file.readAsString(), 'gregorian');
      expect(
        preference.effectiveCalendar,
        YadNegarEffectiveCalendar.gregorian,
      );
    });

    test('refreshes the system calendar without changing stored selection',
        () async {
      var systemType = 'gregorian';
      final preference = await CalendarSystemPreference.load(
        File('${directory.path}/calendar_system'),
        loadSystemCalendar: () async => systemType,
      );
      expect(
        preference.effectiveCalendar,
        YadNegarEffectiveCalendar.gregorian,
      );

      systemType = 'persian';
      await preference.refreshSystemCalendar();

      expect(preference.selection, YadNegarCalendarSystem.system);
      expect(
        preference.effectiveCalendar,
        YadNegarEffectiveCalendar.jalali,
      );
    });

    test('invalid stored value safely defaults to system', () async {
      final file = File('${directory.path}/calendar_system');
      await file.writeAsString('not-a-calendar');
      final preference = await CalendarSystemPreference.load(
        file,
        loadSystemCalendar: () async => 'gregorian',
      );

      expect(preference.selection, YadNegarCalendarSystem.system);
      expect(
        preference.effectiveCalendar,
        YadNegarEffectiveCalendar.gregorian,
      );
    });
  });
}
