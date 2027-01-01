import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  final now = DateTime.utc(2026, 12, 30, 9);

  TimelineItem reminder({
    required String id,
    String? parentId,
    required TimelineItemType type,
    required DateTime reminderAt,
    TimelineReminderKind kind = TimelineReminderKind.standard,
    TimelineFollowUpStatus status = TimelineFollowUpStatus.open,
    TimelineReminderRecurrence recurrence = TimelineReminderRecurrence.none,
    bool hasTime = true,
    bool enabled = true,
    TrackedSubjectType? subjectType,
  }) =>
      TimelineItem(
        id: id,
        parentId: parentId,
        type: type,
        subjectType: subjectType,
        text: id,
        createdAt: now.subtract(const Duration(days: 3)),
        reminderAt: reminderAt,
        reminderAtHasTime: hasTime,
        reminderEnabled: enabled,
        reminderKind: kind,
        reminderRecurrence: recurrence,
        followUpStatus: status,
      );

  test('selects every globally nearest reminder tie across entry types', () {
    final nearestAt = now.add(const Duration(hours: 2));
    final call = reminder(
      id: 'call-reminder',
      parentId: 'subject',
      type: TimelineItemType.call,
      reminderAt: nearestAt,
    );
    final payment = reminder(
      id: 'payment-reminder',
      parentId: 'subject',
      type: TimelineItemType.activity,
      reminderAt: nearestAt,
    );
    final later = reminder(
      id: 'later-reminder',
      parentId: 'subject',
      type: TimelineItemType.event,
      reminderAt: now.add(const Duration(days: 1)),
    );
    final cancelledReminder = TimelineItem(
      id: 'cancelled-reminder',
      parentId: 'subject',
      type: TimelineItemType.note,
      text: 'لغوشده',
      createdAt: now,
      reminderAt: null,
    );

    final selected = nearestActiveTimelineReminders(
      [later, payment, cancelledReminder, call],
      now: now,
      parentId: 'subject',
      nextOccurrence: (item) => item.reminderAt == null
          ? null
          : TimelineReminderOccurrence(
              scheduledAt: item.reminderAt!,
              hasTime: item.reminderAtHasTime,
            ),
    );

    expect(
        selected.map((item) => item.id), ['call-reminder', 'payment-reminder']);
  });

  test('terminal action status does not deactivate its independent reminder',
      () {
    final reminderOnCancelledAction = reminder(
      id: 'reminder-on-cancelled-action',
      parentId: 'subject',
      type: TimelineItemType.call,
      reminderAt: now.add(const Duration(hours: 1)),
      status: TimelineFollowUpStatus.cancelled,
    );

    final selected = nearestActiveTimelineReminders(
      [reminderOnCancelledAction],
      now: now,
      parentId: 'subject',
      nextOccurrence: (item) => TimelineReminderOccurrence(
        scheduledAt: item.reminderAt!,
        hasTime: item.reminderAtHasTime,
      ),
    );

    expect(selected, [same(reminderOnCancelledAction)]);
  });

  test('disabled reminders are excluded without losing their stored time', () {
    final disabled = reminder(
      id: 'disabled-reminder',
      parentId: 'subject',
      type: TimelineItemType.call,
      reminderAt: now.add(const Duration(hours: 1)),
      enabled: false,
    );

    final selected = nearestActiveTimelineReminders(
      [disabled],
      now: now,
      parentId: 'subject',
      nextOccurrence: (item) => TimelineReminderOccurrence(
        scheduledAt: item.reminderAt!,
        hasTime: item.reminderAtHasTime,
      ),
    );

    expect(disabled.reminderAt, now.add(const Duration(hours: 1)));
    expect(disabled.reminderEnabled, isFalse);
    expect(selected, isEmpty);
  });

  test('uses the scheduler preview for recurring reminders with past anchors',
      () {
    final recurring = reminder(
      id: 'daily-reminder',
      parentId: 'subject',
      type: TimelineItemType.activity,
      reminderAt: now.subtract(const Duration(days: 2)),
      recurrence: TimelineReminderRecurrence.daily,
    );
    final nextOccurrence = now.add(const Duration(hours: 3));

    final selected = nearestActiveTimelineReminders(
      [recurring],
      now: now,
      parentId: 'subject',
      nextOccurrence: (item) => TimelineReminderOccurrence(
        scheduledAt: nextOccurrence,
        hasTime: true,
        isResolved: true,
      ),
    );

    expect(selected, [same(recurring)]);
  });

  test('excludes medication reminder lifecycle from generic reminders', () {
    final medicationReminder = reminder(
      id: 'medication-reminder',
      parentId: 'subject',
      type: TimelineItemType.activity,
      reminderAt: now.add(const Duration(minutes: 1)),
      kind: TimelineReminderKind.medicationConsumption,
    );

    final selected = nearestActiveTimelineReminders(
      [medicationReminder],
      now: now,
      parentId: 'subject',
      nextOccurrence: (item) => TimelineReminderOccurrence(
        scheduledAt: item.reminderAt!,
        hasTime: true,
      ),
    );

    expect(selected, isEmpty);
  });

  test('root reminder participates with child reminders in the same projection',
      () {
    final root = reminder(
      id: 'subject',
      type: TimelineItemType.activity,
      reminderAt: now.add(const Duration(hours: 2)),
    );
    final child = reminder(
      id: 'child-reminder',
      parentId: root.id,
      type: TimelineItemType.event,
      reminderAt: now.add(const Duration(hours: 2)),
    );

    final selected = nearestActiveTimelineReminders(
      [child],
      now: now,
      parentId: root.id,
      rootSubject: root,
      nextOccurrence: (item) => TimelineReminderOccurrence(
        scheduledAt: item.reminderAt!,
        hasTime: true,
      ),
    );

    expect(selected.map((item) => item.id), ['child-reminder', 'subject']);
  });

  test(
      'nearest reminder summary preserves all exact ties and is input-order independent',
      () {
    final nearestAt = now.add(const Duration(hours: 1));
    final first = reminder(
        id: 'call-nearest',
        parentId: 'subject',
        type: TimelineItemType.call,
        reminderAt: nearestAt);
    final tied = reminder(
        id: 'payment-nearest',
        parentId: 'subject',
        type: TimelineItemType.activity,
        reminderAt: nearestAt);
    final farther = reminder(
        id: 'farther',
        parentId: 'subject',
        type: TimelineItemType.event,
        reminderAt: now.add(const Duration(days: 1)));
    final disabled = reminder(
        id: 'disabled-nearest',
        parentId: 'subject',
        type: TimelineItemType.note,
        reminderAt: now.add(const Duration(minutes: 5)),
        enabled: false);
    TimelineReminderOccurrence? preview(TimelineItem item) =>
        TimelineReminderOccurrence(
            scheduledAt: item.reminderAt!, hasTime: item.reminderAtHasTime);
    final forward = nearestActiveTimelineReminders(
        [farther, tied, disabled, first],
        now: now,
        parentId: 'subject',
        nextOccurrence: preview);
    final reversed = nearestActiveTimelineReminders(
        [first, disabled, tied, farther],
        now: now,
        parentId: 'subject',
        nextOccurrence: preview);
    expect(forward.map((item) => item.id), ['call-nearest', 'payment-nearest']);
    expect(reversed.map((item) => item.id), forward.map((item) => item.id));
    expect(disabled.reminderAt, now.add(const Duration(minutes: 5)));
    expect(disabled.reminderEnabled, isFalse);
  });
}
