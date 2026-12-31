import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_screen.dart';

/// Opens the canonical follow-up editor in a focused bottom sheet from
/// both Home and Subject Detail. The editor remains the single source of
/// validation, persistence and medication/reminder behavior.
Future<TimelineItem?> showFollowUpEditorSheet(
  BuildContext context, {
  required TimelineItem subject,
  required AddTimelineFollowUp addFollowUp,
  required EditTimelineItem editTimelineItem,
  TimelineItem? existing,
  TimelineItemType? initialType,
  TimelineEntryKind? initialEntryKind,
  TimelineEntryLifecycle? initialLifecycle,
  TimelineReminderKind initialReminderKind = TimelineReminderKind.standard,
  DateTime? initialReminderAt,
  bool? initialReminderEnabled,
  DateTime? initialScheduledAt,
  bool medicationConsumptionConfirmation = false,
  DateTime Function()? clock,
  PersianDateTimeFormatter dateTimeFormatter = const PersianDateTimeFormatter(),
}) {
  final viewport = MediaQuery.sizeOf(context);
  final sheetHeight = (viewport.height * 0.82).clamp(280.0, 680.0).toDouble();

  return showModalBottomSheet<TimelineItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: sheetHeight,
        ),
        child: SizedBox(
          height: sheetHeight,
          child: FollowUpEditorScreen(
            subject: subject,
            addFollowUp: addFollowUp,
            editTimelineItem: editTimelineItem,
            existing: existing,
            initialType: initialType,
            initialEntryKind: initialEntryKind,
            initialLifecycle: initialLifecycle,
            initialReminderKind: initialReminderKind,
            initialReminderAt: initialReminderAt,
            initialReminderEnabled: initialReminderEnabled,
            initialScheduledAt: initialScheduledAt,
            medicationConsumptionConfirmation:
                medicationConsumptionConfirmation,
            embeddedInSheet: true,
            clock: clock ?? DateTime.now,
            dateTimeFormatter: dateTimeFormatter,
          ),
        ),
      ),
    ),
  );
}

/// The one shared ordinary-entry form used by Home-card swipes and the
/// Subject Detail action. The root subject is already selected; users choose
/// lifecycle and entry kind inside the same editor.
Future<TimelineItem?> showSharedTimelineEntrySheet(
  BuildContext context, {
  required TimelineItem subject,
  required AddTimelineFollowUp addFollowUp,
  required EditTimelineItem editTimelineItem,
  TimelineEntryKind initialEntryKind = TimelineEntryKind.followUp,
  TimelineEntryLifecycle? initialLifecycle,
  DateTime Function()? clock,
  PersianDateTimeFormatter dateTimeFormatter = const PersianDateTimeFormatter(),
}) {
  return showFollowUpEditorSheet(
    context,
    subject: subject,
    addFollowUp: addFollowUp,
    editTimelineItem: editTimelineItem,
    initialType: initialEntryKind.timelineItemType,
    initialEntryKind: initialEntryKind,
    initialLifecycle: initialLifecycle,
    initialReminderKind: TimelineReminderKind.standard,
    clock: clock,
    dateTimeFormatter: dateTimeFormatter,
  );
}
