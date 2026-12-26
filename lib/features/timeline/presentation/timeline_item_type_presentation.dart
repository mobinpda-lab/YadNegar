import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

/// Shared pastel palette for subject categories across Home, Detail and editors.
/// Foreground colors remain saturated enough for readable text and icons.
class YadNegarSubjectTypeColors {
  const YadNegarSubjectTypeColors({
    required this.foreground,
    required this.background,
    required this.border,
  });

  final Color foreground;
  final Color background;
  final Color border;

  static YadNegarSubjectTypeColors forType(TrackedSubjectType type) {
    return switch (type) {
      TrackedSubjectType.followUp => const YadNegarSubjectTypeColors(
          foreground: Color(0xFF2563EB),
          background: Color(0xFFEAF2FF),
          border: Color(0xFFBBD2FF),
        ),
      TrackedSubjectType.medicationReminder => const YadNegarSubjectTypeColors(
          foreground: Color(0xFF137D66),
          background: Color(0xFFE3F6EF),
          border: Color(0xFFAFE2CF),
        ),
      TrackedSubjectType.note => const YadNegarSubjectTypeColors(
          foreground: Color(0xFF6958DE),
          background: Color(0xFFF0EDFF),
          border: Color(0xFFD0C8FF),
        ),
      TrackedSubjectType.reminder => const YadNegarSubjectTypeColors(
          foreground: Color(0xFF996713),
          background: Color(0xFFFFF5DF),
          border: Color(0xFFF0D79F),
        ),
      TrackedSubjectType.contact => const YadNegarSubjectTypeColors(
          foreground: Color(0xFF0E7A7D),
          background: Color(0xFFE1F5F4),
          border: Color(0xFFA9DEDA),
        ),
      TrackedSubjectType.eventMeeting => const YadNegarSubjectTypeColors(
          foreground: Color(0xFFAD5141),
          background: Color(0xFFFCEDE9),
          border: Color(0xFFF1C4BA),
        ),
      TrackedSubjectType.idea => const YadNegarSubjectTypeColors(
          foreground: Color(0xFF8552C4),
          background: Color(0xFFF3EAFE),
          border: Color(0xFFDCC7F4),
        ),
    };
  }
}

/// Stable, independent visual identity for each root subject type.
/// These colors identify the subject category only; status colors remain semantic.
@immutable
class YadNegarTopicVisualConfig {
  const YadNegarTopicVisualConfig({
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final Color foreground;
  final Color background;

  static YadNegarTopicVisualConfig forType(
    TrackedSubjectType type, {
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    return switch (type) {
      TrackedSubjectType.followUp => YadNegarTopicVisualConfig(
          icon: Icons.assignment_outlined,
          foreground: isDark
              ? YadNegarBrandColors.darkPrimaryForeground
              : YadNegarBrandColors.primary,
          background:
              isDark ? const Color(0xFF30445B) : const Color(0xFFEAF0F8),
        ),
      TrackedSubjectType.medicationReminder => YadNegarTopicVisualConfig(
          icon: Icons.medication_outlined,
          foreground:
              isDark ? const Color(0xFFA7D3CA) : const Color(0xFF568B87),
          background:
              isDark ? const Color(0xFF294541) : const Color(0xFFE5F1EF),
        ),
      TrackedSubjectType.note => YadNegarTopicVisualConfig(
          icon: Icons.sticky_note_2_outlined,
          foreground:
              isDark ? const Color(0xFFB8CDDF) : const Color(0xFF6485A6),
          background:
              isDark ? const Color(0xFF304353) : const Color(0xFFEAF0F5),
        ),
      TrackedSubjectType.reminder => YadNegarTopicVisualConfig(
          icon: Icons.notifications_active_outlined,
          foreground:
              isDark ? const Color(0xFFE1C18A) : const Color(0xFFA77B35),
          background:
              isDark ? const Color(0xFF4B3F2D) : const Color(0xFFF7F0E3),
        ),
      TrackedSubjectType.contact => YadNegarTopicVisualConfig(
          icon: Icons.call_outlined,
          foreground:
              isDark ? const Color(0xFFB5D0E5) : const Color(0xFF527D9F),
          background:
              isDark ? const Color(0xFF304353) : const Color(0xFFEAF0F5),
        ),
      TrackedSubjectType.eventMeeting => YadNegarTopicVisualConfig(
          icon: Icons.event_outlined,
          foreground: isDark
              ? YadNegarBrandColors.darkPrimaryForeground
              : YadNegarBrandColors.primary,
          background:
              isDark ? const Color(0xFF30445B) : const Color(0xFFEAF0F8),
        ),
      TrackedSubjectType.idea => YadNegarTopicVisualConfig(
          icon: Icons.lightbulb_outline,
          foreground:
              isDark ? const Color(0xFFC2CBD4) : const Color(0xFF7A8796),
          background:
              isDark ? const Color(0xFF39434D) : const Color(0xFFEDF0F3),
        ),
    };
  }
}

IconData trackedSubjectTypeIcon(TrackedSubjectType type) {
  return switch (type) {
    TrackedSubjectType.followUp => Icons.assignment_outlined,
    TrackedSubjectType.medicationReminder => Icons.medication_outlined,
    TrackedSubjectType.note => Icons.sticky_note_2_outlined,
    TrackedSubjectType.reminder => Icons.notifications_active_outlined,
    TrackedSubjectType.contact => Icons.call_outlined,
    TrackedSubjectType.eventMeeting => Icons.event_outlined,
    TrackedSubjectType.idea => Icons.lightbulb_outline,
  };
}

String timelineItemTypeLabel(TimelineItemType type) =>
    trackedSubjectTypeLabel(trackedSubjectTypeForTimelineItemType(type));

IconData timelineItemTypeIcon(TimelineItemType type) {
  return switch (type) {
    TimelineItemType.note => Icons.note_outlined,
    TimelineItemType.event => Icons.event_outlined,
    TimelineItemType.call => Icons.call_outlined,
    TimelineItemType.idea => Icons.lightbulb_outline,
    TimelineItemType.activity => Icons.check_circle_outline,
  };
}

class TrackedSubjectTypeOption extends StatelessWidget {
  const TrackedSubjectTypeOption({super.key, required this.type});

  final TrackedSubjectType type;

  @override
  Widget build(BuildContext context) {
    final palette = YadNegarTopicVisualConfig.forType(
      type,
      brightness: Theme.of(context).brightness,
    );
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: palette.background,
          child: Icon(
            key: Key('tracked-subject-type-option-${type.name}-icon'),
            palette.icon,
            size: 16,
            color: palette.foreground,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            trackedSubjectTypeLabel(type),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

String trackedSubjectTypeLabel(TrackedSubjectType type) {
  return switch (type) {
    TrackedSubjectType.followUp => 'پیگیری',
    TrackedSubjectType.medicationReminder => 'یادآور دارو',
    TrackedSubjectType.note => 'یادداشت',
    TrackedSubjectType.reminder => 'یادآور',
    TrackedSubjectType.contact => 'تماس',
    TrackedSubjectType.eventMeeting => 'رویداد/جلسه',
    TrackedSubjectType.idea => 'ایده',
  };
}

class TimelineItemTypeOption extends StatelessWidget {
  const TimelineItemTypeOption({
    super.key,
    required this.type,
  });

  final TimelineItemType type;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          timelineItemTypeIcon(type),
          color: switch (type) {
            TimelineItemType.note =>
              YadNegarSubjectTypeColors.forType(TrackedSubjectType.note)
                  .foreground,
            TimelineItemType.event =>
              YadNegarSubjectTypeColors.forType(TrackedSubjectType.eventMeeting)
                  .foreground,
            TimelineItemType.call =>
              YadNegarSubjectTypeColors.forType(TrackedSubjectType.contact)
                  .foreground,
            TimelineItemType.idea =>
              YadNegarSubjectTypeColors.forType(TrackedSubjectType.idea)
                  .foreground,
            TimelineItemType.activity =>
              YadNegarSubjectTypeColors.forType(TrackedSubjectType.followUp)
                  .foreground,
          },
          size: 20,
          key: Key('timeline-type-option-${type.name}-icon'),
        ),
        const SizedBox(width: 8),
        Text(timelineItemTypeLabel(type)),
      ],
    );
  }
}
