import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

enum TimelineReminderScheduleResult {
  scheduled,
  permissionDenied,
  skippedPast,
  skippedUnconfigured,
  skippedDisabled,
  skippedByStatus,
}

/// Optional preview capability implemented by production schedulers so UI
/// projections reuse the exact recurrence/timezone resolver used for delivery.
abstract interface class TimelineReminderOccurrencePreview {
  TimelineReminderOccurrence? nextOccurrenceFor(TimelineItem item);
}

abstract interface class TimelineReminderScheduler {
  Future<TimelineReminderScheduleResult> schedule(TimelineItem item);

  Future<void> cancel(String timelineItemId);

  Future<void> reconcile(Iterable<TimelineItem> items);
}

/// Uses the production scheduler's recurrence resolver when available. Test
/// doubles and non-platform schedulers safely fall back to the stored value.
extension TimelineReminderSchedulerPreview on TimelineReminderScheduler {
  TimelineReminderOccurrence? previewNextOccurrence(TimelineItem item) {
    if (!item.reminderEnabled && !item.isMedicationConsumptionReminder) {
      return null;
    }
    final scheduler = this;
    if (scheduler is TimelineReminderOccurrencePreview) {
      return (scheduler as TimelineReminderOccurrencePreview)
          .nextOccurrenceFor(item);
    }
    final reminderAt = item.reminderAt;
    if (reminderAt == null) return null;
    return TimelineReminderOccurrence(
      scheduledAt: reminderAt,
      hasTime: item.reminderAtHasTime,
    );
  }
}
