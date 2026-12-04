import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/reconcile_timeline_reminders.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  test('reports success when persisted reminders are reconciled', () async {
    final scheduler = _FakeReminderScheduler();

    final result = await reconcileTimelineReminders(
      scheduler: scheduler,
      loadItems: () async => <TimelineItem>[],
    );

    expect(result, isTrue);
    expect(scheduler.reconcileCalls, 1);
  });

  test('reports failure when reminder reconciliation throws', () async {
    final scheduler = _FakeReminderScheduler()..shouldFail = true;

    final result = await reconcileTimelineReminders(
      scheduler: scheduler,
      loadItems: () async => <TimelineItem>[],
    );

    expect(result, isFalse);
    expect(scheduler.reconcileCalls, 1);
  });

  test('reports failure when loading persisted reminders throws', () async {
    final scheduler = _FakeReminderScheduler();

    final result = await reconcileTimelineReminders(
      scheduler: scheduler,
      loadItems: () async => throw StateError('storage unavailable'),
    );

    expect(result, isFalse);
    expect(scheduler.reconcileCalls, 0);
  });
}

class _FakeReminderScheduler implements TimelineReminderScheduler {
  bool shouldFail = false;
  int reconcileCalls = 0;

  @override
  Future<void> reconcile(Iterable<TimelineItem> items) async {
    reconcileCalls++;
    if (shouldFail) throw StateError('notification scheduling failed');
  }

  @override
  Future<TimelineReminderScheduleResult> schedule(TimelineItem item) async =>
      TimelineReminderScheduleResult.scheduled;

  @override
  Future<void> cancel(String timelineItemId) async {}
}
