import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_item_type_presentation.dart';

void main() {
  group('YadNegarTopicVisualConfig', () {
    const types = TrackedSubjectType.values;

    test('every subject type has a stable outline icon and pastel light tile',
        () {
      final expectedIcons = <TrackedSubjectType, IconData>{
        TrackedSubjectType.followUp: Icons.assignment_outlined,
        TrackedSubjectType.medicationReminder: Icons.medication_outlined,
        TrackedSubjectType.note: Icons.sticky_note_2_outlined,
        TrackedSubjectType.reminder: Icons.notifications_active_outlined,
        TrackedSubjectType.contact: Icons.call_outlined,
        TrackedSubjectType.eventMeeting: Icons.event_outlined,
        TrackedSubjectType.idea: Icons.lightbulb_outline,
      };

      for (final type in types) {
        final visual = YadNegarTopicVisualConfig.forType(
          type,
          brightness: Brightness.light,
        );
        expect(visual.icon, expectedIcons[type]);
        expect(visual.background, isNot(const Color(0xFFFFFFFF)));
      }
    });

    test('dark topic tiles remain distinct from their light surfaces', () {
      for (final type in types) {
        final light = YadNegarTopicVisualConfig.forType(
          type,
          brightness: Brightness.light,
        );
        final dark = YadNegarTopicVisualConfig.forType(
          type,
          brightness: Brightness.dark,
        );
        expect(dark.icon, light.icon);
        expect(dark.background, isNot(light.background));
        expect(dark.foreground, isNot(light.foreground));
      }
    });

    test('topic visual config delegates identity colors to canonical palette',
        () {
      final medication = YadNegarTopicVisualConfig.forType(
        TrackedSubjectType.medicationReminder,
        brightness: Brightness.light,
      );
      expect(medication.foreground, const Color(0xFF137D66));
      expect(medication.background, const Color(0xFFE3F6EF));
      final canonical = YadNegarSubjectTypeColors.forType(
        TrackedSubjectType.medicationReminder,
        brightness: Brightness.light,
      );
      expect(medication.foreground, canonical.foreground);
      expect(medication.background, canonical.background);
    });
  });
}
