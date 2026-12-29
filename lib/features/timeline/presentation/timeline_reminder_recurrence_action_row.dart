import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

String _timelineReminderRecurrenceLabel(
  TimelineReminderRecurrence recurrence,
) =>
    switch (recurrence) {
      TimelineReminderRecurrence.none => 'بدون تکرار',
      TimelineReminderRecurrence.daily => 'روزانه',
      TimelineReminderRecurrence.weekly => 'هفتگی',
    };

const _timelineReminderRecurrencePresets =
    <YadNegarActionPreset<TimelineReminderRecurrence>>[
  YadNegarActionPreset(
    id: 'none',
    label: 'بدون تکرار',
    value: TimelineReminderRecurrence.none,
  ),
  YadNegarActionPreset(
    id: 'daily',
    label: 'روزانه',
    value: TimelineReminderRecurrence.daily,
  ),
  YadNegarActionPreset(
    id: 'weekly',
    label: 'هفتگی',
    value: TimelineReminderRecurrence.weekly,
  ),
];

/// Canonical State-Morphing row for the currently persisted reminder
/// recurrence choices. Custom intervals are intentionally not offered until
/// the domain model, SQLite/JSON persistence and scheduler support them.
class TimelineReminderRecurrenceActionRow extends StatelessWidget {
  const TimelineReminderRecurrenceActionRow({
    super.key,
    required this.value,
    required this.onChanged,
    this.menuKey,
    this.valueKey,
  });

  final TimelineReminderRecurrence value;
  final ValueChanged<TimelineReminderRecurrence> onChanged;
  final Key? menuKey;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return YadNegarActionRow<TimelineReminderRecurrence>(
      id: 'timeline-reminder-recurrence',
      menuKey: menuKey,
      valueKey: valueKey,
      title: 'تکرار یادآور',
      icon: Icons.repeat_rounded,
      emptyLabel: 'بدون تکرار',
      value: _timelineReminderRecurrenceLabel(value),
      presets: _timelineReminderRecurrencePresets,
      onPresetSelected: onChanged,
      includeCustomAction: false,
    );
  }
}

/// Standalone grouped presentation for screens that do not already own a
/// Grouped Action List container (for example Quick Capture and Timeline edit).
class TimelineReminderRecurrenceActionList extends StatelessWidget {
  const TimelineReminderRecurrenceActionList({
    super.key,
    required this.value,
    required this.onChanged,
    this.menuKey,
    this.valueKey,
  });

  final TimelineReminderRecurrence value;
  final ValueChanged<TimelineReminderRecurrence> onChanged;
  final Key? menuKey;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return YadNegarGroupedActionList(
      groups: [
        YadNegarActionGroup(
          title: 'تکرار یادآور',
          icon: Icons.repeat_rounded,
          rows: [
            TimelineReminderRecurrenceActionRow(
              value: value,
              onChanged: onChanged,
              menuKey: menuKey,
              valueKey: valueKey,
            ),
          ],
        ),
      ],
    );
  }
}
