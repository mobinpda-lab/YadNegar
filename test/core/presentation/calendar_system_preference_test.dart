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

    test(
      'supports exactly Jalali and Gregorian, defaulting to Jalali',
      () async {
        final preference = await CalendarSystemPreference.load(
          File('${directory.path}/calendar_system'),
        );
        expect(YadNegarCalendarSystem.values, hasLength(2));
        expect(
          YadNegarCalendarSystem.values,
          containsAll([
            YadNegarCalendarSystem.jalali,
            YadNegarCalendarSystem.gregorian,
          ]),
        );
        expect(preference.selection, YadNegarCalendarSystem.jalali);
        expect(
          preference.effectiveCalendar,
          YadNegarEffectiveCalendar.jalali,
        );
      },
    );

    test('persists explicit Jalali and Gregorian selections', () async {
      final file = File('${directory.path}/calendar_system');
      final preference = await CalendarSystemPreference.load(file);
      await preference.setSelection(YadNegarCalendarSystem.gregorian);
      expect(await file.readAsString(), 'gregorian');
      expect(
        preference.effectiveCalendar,
        YadNegarEffectiveCalendar.gregorian,
      );
      await preference.setSelection(YadNegarCalendarSystem.jalali);
      expect(await file.readAsString(), 'jalali');
      expect(
        preference.effectiveCalendar,
        YadNegarEffectiveCalendar.jalali,
      );
    });

    test('migrates legacy system selection to Jalali default', () async {
      final file = File('${directory.path}/calendar_system');
      await file.writeAsString('system');
      final preference = await CalendarSystemPreference.load(file);
      expect(preference.selection, YadNegarCalendarSystem.jalali);
      expect(preference.effectiveCalendar, YadNegarEffectiveCalendar.jalali);
    });

    test('invalid stored value safely defaults to Jalali', () async {
      final file = File('${directory.path}/calendar_system');
      await file.writeAsString('not-a-calendar');
      final preference = await CalendarSystemPreference.load(file);
      expect(preference.selection, YadNegarCalendarSystem.jalali);
      expect(preference.effectiveCalendar, YadNegarEffectiveCalendar.jalali);
    });
  });
}
