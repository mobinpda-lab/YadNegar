import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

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

  String _label(TimelineReminderRecurrence recurrence) => switch (recurrence) {
        TimelineReminderRecurrence.none => 'بدون تکرار',
        TimelineReminderRecurrence.daily => 'روزانه',
        TimelineReminderRecurrence.weekly => 'هفتگی',
      };

  @override
  Widget build(BuildContext context) {
    return YadNegarGroupedActionList(
      groups: [
        YadNegarActionGroup(
          title: 'تکرار یادآور',
          icon: Icons.repeat_rounded,
          rows: [
            YadNegarActionRow<TimelineReminderRecurrence>(
              id: 'timeline-reminder-recurrence',
              menuKey: menuKey,
              valueKey: valueKey,
              title: 'تکرار یادآور',
              icon: Icons.repeat_rounded,
              emptyLabel: 'بدون تکرار',
              value: _label(value),
              presets: const [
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
              ],
              onPresetSelected: onChanged,
              includeCustomAction: false,
            ),
          ],
        ),
      ],
    );
  }
}
