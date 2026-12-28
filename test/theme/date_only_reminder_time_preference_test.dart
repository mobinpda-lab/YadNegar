import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/theme/theme_mode_preference.dart';

void main() {
  late Directory directory;
  late File file;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('yadnegar-reminder-time-');
    file = File('${directory.path}/settings/date_only_reminder_time');
  });

  tearDown(() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test('remains unset until the user explicitly chooses an execution time', () async {
    final preference = await DateOnlyReminderTimePreference.load(file);
    expect(preference.time, isNull);
    expect(await file.exists(), isFalse);
  });

  test('persists and reloads a valid 24-hour execution time', () async {
    final preference = await DateOnlyReminderTimePreference.load(file);
    await preference.setTime(const TimeOfDay(hour: 21, minute: 5));

    expect(await file.readAsString(), '21:05');
    final reloaded = await DateOnlyReminderTimePreference.load(file);
    expect(reloaded.time, const TimeOfDay(hour: 21, minute: 5));
  });

  test('rejects invalid time and preserves the previous preference', () async {
    final preference = await DateOnlyReminderTimePreference.load(file);
    await preference.setTime(const TimeOfDay(hour: 8, minute: 15));

    await expectLater(
      preference.setTime(const TimeOfDay(hour: 24, minute: 0)),
      throwsA(isA<ArgumentError>()),
    );

    expect(preference.time, const TimeOfDay(hour: 8, minute: 15));
    expect(await file.readAsString(), '08:15');
  });

  test('clearing removes the persisted preference', () async {
    final preference = await DateOnlyReminderTimePreference.load(file);
    await preference.setTime(const TimeOfDay(hour: 8, minute: 15));
    await preference.clear();

    expect(preference.time, isNull);
    expect(await file.exists(), isFalse);
  });
}
