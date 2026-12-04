import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

/// Reconciles persisted reminders without allowing startup to fail.
///
/// Returns false when loading or scheduling fails so the application can
/// surface the problem to the user instead of silently claiming success.
Future<bool> reconcileTimelineReminders({
  required TimelineReminderScheduler scheduler,
  required Future<Iterable<TimelineItem>> Function() loadItems,
}) async {
  try {
    await scheduler.reconcile(await loadItems());
    return true;
  } catch (_) {
    return false;
  }
}
