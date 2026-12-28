import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/theme/theme_mode_preference.dart';

void main() {
  late Directory directory;
  late File file;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('yadnegar-week-start-');
    file = File('${directory.path}/settings/calendar_week_start');
  });

  tearDown(() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test('preserves the existing Saturday-first behavior when unset', () async {
    final preference = await CalendarWeekStartPreference.load(file);
    expect(preference.firstWeekday, DateTime.saturday);
    expect(await file.exists(), isFalse);
  });

  test('persists and reloads the selected supported weekday', () async {
    final preference = await CalendarWeekStartPreference.load(file);
    await preference.setFirstWeekday(DateTime.monday);

    expect(await file.readAsString(), '${DateTime.monday}');
    final reloaded = await CalendarWeekStartPreference.load(file);
    expect(reloaded.firstWeekday, DateTime.monday);
  });

  test('rejects unsupported weekday values without changing the preference', () async {
    final preference = await CalendarWeekStartPreference.load(file);
    await preference.setFirstWeekday(DateTime.sunday);

    await expectLater(
      preference.setFirstWeekday(DateTime.tuesday),
      throwsA(isA<ArgumentError>()),
    );

    expect(preference.firstWeekday, DateTime.sunday);
    expect(await file.readAsString(), '${DateTime.sunday}');
  });
}
