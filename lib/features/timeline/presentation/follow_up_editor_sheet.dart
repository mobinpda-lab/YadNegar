import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_screen.dart';

/// Opens the canonical follow-up editor in the same focused surface from
/// both Home and Subject Detail. The editor itself remains the single source
/// of validation, persistence and medication/reminder behavior.
Future<TimelineItem?> showFollowUpEditorSheet(
  BuildContext context, {
  required TimelineItem subject,
  required AddTimelineFollowUp addFollowUp,
  required EditTimelineItem editTimelineItem,
  TimelineItem? existing,
  DateTime Function()? clock,
  PersianDateTimeFormatter dateTimeFormatter = const PersianDateTimeFormatter(),
}) {
  return showModalBottomSheet<TimelineItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (sheetContext) => SizedBox(
      height: MediaQuery.sizeOf(sheetContext).height * 0.9,
      child: FollowUpEditorScreen(
        subject: subject,
        addFollowUp: addFollowUp,
        editTimelineItem: editTimelineItem,
        existing: existing,
        embeddedInSheet: true,
        clock: clock ?? DateTime.now,
        dateTimeFormatter: dateTimeFormatter,
      ),
    ),
  );
}
