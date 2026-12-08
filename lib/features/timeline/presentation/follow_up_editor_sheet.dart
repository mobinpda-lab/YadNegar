import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_screen.dart';

/// Opens the canonical follow-up editor in a focused, compact dialog from
/// both Home and Subject Detail. The editor remains the single source of
/// validation, persistence and medication/reminder behavior.
Future<TimelineItem?> showFollowUpEditorSheet(
  BuildContext context, {
  required TimelineItem subject,
  required AddTimelineFollowUp addFollowUp,
  required EditTimelineItem editTimelineItem,
  TimelineItem? existing,
  TimelineItemType? initialType,
  TimelineReminderKind initialReminderKind = TimelineReminderKind.standard,
  DateTime? initialReminderAt,
  DateTime Function()? clock,
  PersianDateTimeFormatter dateTimeFormatter = const PersianDateTimeFormatter(),
}) {
  final viewport = MediaQuery.sizeOf(context);
  final dialogHeight = (viewport.height * 0.76).clamp(320.0, 680.0).toDouble();

  return showDialog<TimelineItem>(
    context: context,
    useSafeArea: true,
    builder: (dialogContext) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 520,
        height: dialogHeight,
        child: FollowUpEditorScreen(
          subject: subject,
          addFollowUp: addFollowUp,
          editTimelineItem: editTimelineItem,
          existing: existing,
          initialType: initialType,
          initialReminderKind: initialReminderKind,
          initialReminderAt: initialReminderAt,
          embeddedInSheet: true,
          clock: clock ?? DateTime.now,
          dateTimeFormatter: dateTimeFormatter,
        ),
      ),
    ),
  );
}
