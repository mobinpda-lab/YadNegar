import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  final now = DateTime.utc(2026, 12, 30, 9);

  TimelineItem child({
    required String id,
    required String parentId,
    DateTime? occurredAt,
    DateTime? scheduledAt,
    TimelineFollowUpStatus status = TimelineFollowUpStatus.open,
    TimelineReminderKind reminderKind = TimelineReminderKind.standard,
    DateTime? createdAt,
  }) =>
      TimelineItem(
        id: id,
        parentId: parentId,
        type: TimelineItemType.activity,
        text: id,
        createdAt: createdAt ?? now,
        occurredAt: occurredAt,
        scheduledAt: scheduledAt,
        followUpStatus: status,
        reminderKind: reminderKind,
      );

  test('actual events and unperformed actions occupy independent projections',
      () {
    final completed = child(
      id: 'completed',
      parentId: 'subject',
      occurredAt: now.subtract(const Duration(hours: 1)),
      scheduledAt: now.subtract(const Duration(hours: 2)),
    );
    final futureAction = child(
      id: 'future-action',
      parentId: 'subject',
      scheduledAt: now.add(const Duration(days: 1)),
    );
    final overdueAction = child(
      id: 'overdue-action',
      parentId: 'subject',
      scheduledAt: now.subtract(const Duration(days: 1)),
    );

    expect(
      completedTimelineActivities(
        [futureAction, completed, overdueAction],
        parentId: 'subject',
      ).map((item) => item.id),
      ['completed'],
    );
    expect(
      timelineNextActions(
        [futureAction, completed, overdueAction],
        parentId: 'subject',
      ).map((item) => item.id),
      ['future-action', 'overdue-action'],
    );
  });

  test('legacy record-only entries use Recorded time and stay out of actions',
      () {
    final recordedOnly = child(
      id: 'recorded-only',
      parentId: 'subject',
      createdAt: now.subtract(const Duration(hours: 1)),
      status: TimelineFollowUpStatus.resolved,
    );

    expect(completedTimelineActivities([recordedOnly]), [same(recordedOnly)]);
    expect(timelineNextActions([recordedOnly]), isEmpty);
    expect(recordedOnly.actualAt, isNull);
    expect(recordedOnly.plannedAt, isNull);
    expect(recordedOnly.timelineAt, recordedOnly.createdAt);
  });

  test('an unresolved record without a plan remains an open action', () {
    final unresolved = child(
      id: 'unresolved-without-plan',
      parentId: 'subject',
    );

    expect(timelineNextActions([unresolved]), [same(unresolved)]);
    expect(completedTimelineActivities([unresolved]), isEmpty);
  });

  test('completing an action moves the same identity into activity projection',
      () {
    final planned = child(
      id: 'stable-action-id',
      parentId: 'subject',
      scheduledAt: now.add(const Duration(hours: 2)),
    );
    expect(timelineNextActions([planned]), [same(planned)]);
    expect(completedTimelineActivities([planned]), isEmpty);

    final completed = TimelineItem(
      id: planned.id,
      parentId: planned.parentId,
      type: planned.type,
      text: planned.text,
      createdAt: planned.createdAt,
      scheduledAt: planned.scheduledAt,
      occurredAt: now,
      followUpStatus: planned.followUpStatus,
      reminderKind: planned.reminderKind,
    );

    expect(timelineNextActions([completed]), isEmpty);
    expect(completedTimelineActivities([completed]), [same(completed)]);
    expect(completed.id, planned.id);
    expect(completed.scheduledAt, planned.scheduledAt);
  });

  test('cancelled action remains action history and never becomes activity',
      () {
    final cancelled = child(
      id: 'cancelled-action',
      parentId: 'subject',
      scheduledAt: now.subtract(const Duration(hours: 1)),
      status: TimelineFollowUpStatus.cancelled,
    );

    final cancelledWithoutPlan = child(
      id: 'cancelled-without-plan',
      parentId: 'subject',
      status: TimelineFollowUpStatus.cancelled,
    );

    final actions = timelineNextActions([cancelled, cancelledWithoutPlan]);
    expect(actions.map((item) => item.id),
        ['cancelled-without-plan', 'cancelled-action']);
    expect(identical(actions[0], cancelledWithoutPlan), isTrue);
    expect(identical(actions[1], cancelled), isTrue);
    expect(
      completedTimelineActivities([cancelled, cancelledWithoutPlan]),
      isEmpty,
    );
  });

  test(
      'reminder configuration records are excluded; dose events stay real events',
      () {
    final generalReminder = child(
      id: 'general-reminder',
      parentId: 'subject',
      reminderKind: TimelineReminderKind.general,
      scheduledAt: now.add(const Duration(hours: 1)),
    );
    final medicationReminder = child(
      id: 'medication-reminder',
      parentId: 'subject',
      reminderKind: TimelineReminderKind.medicationConsumption,
      scheduledAt: now.add(const Duration(hours: 1)),
    );
    final doseEvent = child(
      id: 'dose-event',
      parentId: 'subject',
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      occurredAt: now,
    );

    expect(
      timelineNextActions([generalReminder, medicationReminder]),
      isEmpty,
    );
    expect(
      completedTimelineActivities(
          [generalReminder, medicationReminder, doseEvent]),
      [same(doseEvent)],
    );
  });

  test('projections filter by parent and sort deterministically', () {
    final earlier = child(
      id: 'earlier',
      parentId: 'subject',
      occurredAt: now.subtract(const Duration(days: 2)),
    );
    final later = child(
      id: 'later',
      parentId: 'subject',
      occurredAt: now.subtract(const Duration(days: 1)),
    );
    final other = child(
      id: 'other-subject',
      parentId: 'other',
      occurredAt: now,
    );

    expect(
      completedTimelineActivities([earlier, other, later], parentId: 'subject')
          .map((item) => item.id),
      ['later', 'earlier'],
    );
  });

  test(
      'nearest future action summary preserves exact ties and ignores farther, overdue and completed records independent of input order',
      () {
    final nearestAt = now.add(const Duration(hours: 2));
    final first = child(
        id: 'call-nearest', parentId: 'subject', scheduledAt: nearestAt);
    final tied = child(
        id: 'payment-nearest', parentId: 'subject', scheduledAt: nearestAt);
    final farther = child(
        id: 'farther',
        parentId: 'subject',
        scheduledAt: now.add(const Duration(days: 1)));
    final overdue = child(
        id: 'overdue',
        parentId: 'subject',
        scheduledAt: now.subtract(const Duration(minutes: 1)));
    final completed = child(
        id: 'completed',
        parentId: 'subject',
        scheduledAt: nearestAt,
        occurredAt: now);
    final forward = nearestFutureTimelineActions(
        [farther, tied, overdue, first, completed],
        now: now,
        parentId: 'subject');
    final reversed = nearestFutureTimelineActions(
        [completed, first, overdue, tied, farther],
        now: now,
        parentId: 'subject');
    expect(forward.map((item) => item.id), ['call-nearest', 'payment-nearest']);
    expect(reversed.map((item) => item.id), forward.map((item) => item.id));
    expect(overdue.actualAt, isNull);
    expect(completed.actualAt, now);
  });

  test(
      'overdue open action remains in Next Actions but never in nearest future summary',
      () {
    final overdue = child(
        id: 'overdue-open',
        parentId: 'subject',
        scheduledAt: now.subtract(const Duration(minutes: 1)));
    expect(
        timelineNextActions([overdue], parentId: 'subject'), [same(overdue)]);
    expect(
        nearestFutureTimelineActions([overdue], now: now, parentId: 'subject'),
        isEmpty);
    expect(
        completedTimelineActivities([overdue], parentId: 'subject'), isEmpty);
    expect(overdue.actualAt, isNull);
  });
}
