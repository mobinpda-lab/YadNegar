import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/timeline_temporal_preferences.dart';

void main() {
  test('loads safe defaults and persists explicit temporal preferences', () async {
    final directory = await Directory.systemTemp.createTemp(
      'yadnegar-temporal-preferences-',
    );
    final file = File('${directory.path}/settings/temporal_preferences');

    try {
      final preferences = await TimelineTemporalPreferences.load(file);
      expect(preferences.weekStartWeekday, DateTime.saturday);
      expect(preferences.dateOnlyReminderExecutionTime, isNull);

      await preferences.setWeekStartWeekday(DateTime.monday);
      await preferences.setDateOnlyReminderExecutionTime(
        const TimeOfDay(hour: 8, minute: 15),
      );

      final restored = await TimelineTemporalPreferences.load(file);
      expect(restored.weekStartWeekday, DateTime.monday);
      expect(
        restored.dateOnlyReminderExecutionTime,
        const TimeOfDay(hour: 8, minute: 15),
      );
    } finally {
      await directory.delete(recursive: true);
    }
  });

  test('ignores malformed preference values without failing to load', () async {
    final directory = await Directory.systemTemp.createTemp(
      'yadnegar-temporal-preferences-invalid-',
    );
    final file = File('${directory.path}/settings/temporal_preferences');

    try {
      await file.parent.create(recursive: true);
      await file.writeAsString(
        '{"schemaVersion":1,"weekStartWeekday":99,"dateOnlyReminderExecutionTime":"25:90"}',
      );
      final preferences = await TimelineTemporalPreferences.load(file);
      expect(preferences.weekStartWeekday, DateTime.saturday);
      expect(preferences.dateOnlyReminderExecutionTime, isNull);
    } finally {
      await directory.delete(recursive: true);
    }
  });
}
