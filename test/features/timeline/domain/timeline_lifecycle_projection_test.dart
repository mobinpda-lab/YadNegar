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

  test('actual events and unperformed actions occupy independent projections', () {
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

  test('completing an action moves the same identity into activity projection', () {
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

  test('cancelled action remains action history and never becomes activity', () {
    final cancelled = child(
      id: 'cancelled-action',
      parentId: 'subject',
      scheduledAt: now.subtract(const Duration(hours: 1)),
      status: TimelineFollowUpStatus.cancelled,
    );

    expect(timelineNextActions([cancelled]), [same(cancelled)]);
    expect(completedTimelineActivities([cancelled]), isEmpty);
  });

  test('reminder configuration records are excluded; dose events stay real events', () {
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
      completedTimelineActivities([generalReminder, medicationReminder, doseEvent]),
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
  test('nearest future actions include every exact-time tie and ignore overdue or terminal actions', () {
    final tiedAt = now.add(const Duration(hours: 2));
    final first = child(
      id: 'nearest-call',
      parentId: 'subject',
      scheduledAt: tiedAt,
    );
    final tied = TimelineItem(
      id: 'nearest-meeting',
      parentId: 'subject',
      type: TimelineItemType.event,
      text: 'جلسه',
      createdAt: now,
      scheduledAt: tiedAt,
    );
    final later = child(
      id: 'later-action',
      parentId: 'subject',
      scheduledAt: now.add(const Duration(days: 1)),
    );
    final overdue = child(
      id: 'overdue-action',
      parentId: 'subject',
      scheduledAt: now.subtract(const Duration(minutes: 1)),
    );
    final cancelled = child(
      id: 'cancelled-action',
      parentId: 'subject',
      scheduledAt: tiedAt,
      status: TimelineFollowUpStatus.cancelled,
    );
    final otherSubject = child(
      id: 'other-subject-action',
      parentId: 'other',
      scheduledAt: tiedAt,
    );

    expect(
      nearestFutureTimelineActions(
        [later, overdue, cancelled, tied, otherSubject, first],
        now: now,
        parentId: 'subject',
      ).map((item) => item.id),
      ['nearest-call', 'nearest-meeting'],
    );
  });

  test('nearest future action preserves date-only precision and ties by calendar day', () {
    final first = TimelineItem(
      id: 'date-only-a',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'تاریخ‌تنها الف',
      createdAt: now,
      scheduledAt: DateTime.utc(now.year, now.month, now.day + 1),
      scheduledAtHasTime: false,
    );
    final tied = TimelineItem(
      id: 'date-only-b',
      parentId: 'subject',
      type: TimelineItemType.note,
      text: 'تاریخ‌تنها ب',
      createdAt: now,
      scheduledAt: DateTime.utc(now.year, now.month, now.day + 1),
      scheduledAtHasTime: false,
    );
    final later = TimelineItem(
      id: 'date-only-later',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'فردای تاریخ‌تنها',
      createdAt: now,
      scheduledAt: DateTime.utc(now.year, now.month, now.day + 2),
      scheduledAtHasTime: false,
    );

    final selected = nearestFutureTimelineActions(
      [later, tied, first],
      now: now,
      parentId: 'subject',
    );
    expect(selected.map((item) => item.id), ['date-only-a', 'date-only-b']);
    expect(selected.every((item) => !item.scheduledAtHasTime), isTrue);
  });

}
