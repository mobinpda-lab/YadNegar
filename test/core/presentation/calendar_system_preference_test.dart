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

    test('defaults to Jalali when no preference exists', () async {
      final preference = await CalendarSystemPreference.load(
        File('${directory.path}/calendar_system'),
      );

      expect(preference.selection, YadNegarCalendarSystem.jalali);
      expect(
        preference.effectiveCalendar,
        YadNegarEffectiveCalendar.jalali,
      );
    });

    test('migrates the former system choice to Jalali', () async {
      final file = File('${directory.path}/calendar_system');
      await file.writeAsString('system');

      final preference = await CalendarSystemPreference.load(file);

      expect(preference.selection, YadNegarCalendarSystem.jalali);
      expect(preference.effectiveCalendar, YadNegarEffectiveCalendar.jalali);
      expect(await file.readAsString(), 'jalali');
    });

    test('persists explicit Jalali and Gregorian choices', () async {
      final file = File('${directory.path}/calendar_system');
      final preference = await CalendarSystemPreference.load(file);

      await preference.setSelection(YadNegarCalendarSystem.gregorian);
      expect(await file.readAsString(), 'gregorian');
      expect(preference.effectiveCalendar, YadNegarEffectiveCalendar.gregorian);

      await preference.setSelection(YadNegarCalendarSystem.jalali);
      expect(await file.readAsString(), 'jalali');
      expect(preference.effectiveCalendar, YadNegarEffectiveCalendar.jalali);
    });

    test('unknown stored values safely default to Jalali', () async {
      final file = File('${directory.path}/calendar_system');
      await file.writeAsString('not-a-calendar');

      final preference = await CalendarSystemPreference.load(file);

      expect(preference.selection, YadNegarCalendarSystem.jalali);
      expect(preference.effectiveCalendar, YadNegarEffectiveCalendar.jalali);
    });
  });
}
