import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

class _Repository implements TimelineRepository {
  final Map<String, TimelineItem> items = <String, TimelineItem>{};

  @override
  Future<bool> deleteById(String id) async => items.remove(id) != null;

  @override
  Future<TimelineItem?> findById(String id) async => items[id];

  @override
  Future<List<TimelineItem>> listNewestFirst() async => items.values.toList();

  @override
  Future<void> upsert(TimelineItem item) async {
    items[item.id] = item;
  }
}

void main() {
  test('root create persists reminder independently from next action',
      () async {
    final repository = _Repository();
    final reminder = DateTime(2026, 8, 31, 9, 30);
    final nextAction = DateTime(2026, 8, 30, 14);

    final saved = await QuickCapture(
      repository: repository,
      clock: () => DateTime(2026, 8, 29, 11),
      idGenerator: () => 'root',
    ).capture(
      text: 'کار جدید',
      nextActionAt: nextAction,
      reminderAt: reminder,
      reminderRecurrence: TimelineReminderRecurrence.weekly,
      type: TimelineItemType.activity,
    );

    expect(saved.parentId, isNull);
    expect(saved.nextActionAt, nextAction);
    expect(saved.reminderAt, reminder);
    expect(saved.reminderRecurrence, TimelineReminderRecurrence.weekly);
    expect(repository.items['root']?.reminderAt, reminder);
  });

  test('blank follow-up becomes پیگیری and uses one injected clock instant',
      () async {
    final repository = _Repository();
    final root = TimelineItem(
        id: 'root',
        type: TimelineItemType.activity,
        text: 'تماس با علی',
        createdAt: DateTime(2026, 8, 28, 8));
    repository.items[root.id] = root;
    var clockCalls = 0;
    final now = DateTime(2026, 8, 28, 10, 25);

    final saved = await AddTimelineFollowUp(
      repository: repository,
      clock: () {
        clockCalls += 1;
        return now;
      },
      idGenerator: () => 'follow-up',
    ).add(subject: root, text: '   ');

    expect(saved.text, 'پیگیری');
    expect(saved.parentId, root.id);
    expect(saved.createdAt, now.toUtc());
    expect(saved.occurredAt, now.toUtc());
    expect(clockCalls, 1);
  });

  test('new follow-up persists its own reminder without changing root',
      () async {
    final repository = _Repository();
    final rootReminder = DateTime(2026, 8, 30, 9);
    final root = TimelineItem(
      id: 'root',
      type: TimelineItemType.activity,
      text: 'تماس با علی',
      createdAt: DateTime(2026, 8, 28, 8),
      reminderAt: rootReminder,
    );
    repository.items[root.id] = root;
    final followUpReminder = DateTime(2026, 8, 29, 18, 30);
    final nextFollowUpAt = DateTime(2026, 8, 29, 16);

    final saved = await AddTimelineFollowUp(
      repository: repository,
      clock: () => DateTime(2026, 8, 29, 10),
      idGenerator: () => 'follow-up',
    ).add(
      subject: root,
      text: 'پیگیری عصر',
      followUpStatus: TimelineFollowUpStatus.needsRevisit,
      nextFollowUpAt: nextFollowUpAt,
      reminderAt: followUpReminder,
      reminderRecurrence: TimelineReminderRecurrence.daily,
    );

    expect(saved.parentId, root.id);
    expect(saved.nextFollowUpAt, nextFollowUpAt);
    expect(saved.reminderAt, followUpReminder);
    expect(saved.reminderRecurrence, TimelineReminderRecurrence.daily);
    expect(repository.items[root.id]?.reminderAt, rootReminder);
  });

  test('editing one follow-up preserves parent and sibling history', () async {
    final repository = _Repository();
    final root = TimelineItem(
        id: 'root',
        type: TimelineItemType.activity,
        text: 'تماس با علی',
        createdAt: DateTime(2026, 8, 28, 8));
    final first = TimelineItem(
        id: 'first',
        parentId: root.id,
        type: root.type,
        text: 'اولین تماس',
        createdAt: DateTime(2026, 8, 28, 9),
        occurredAt: DateTime(2026, 8, 28, 9));
    final second = TimelineItem(
        id: 'second',
        parentId: root.id,
        type: root.type,
        text: 'منتظر پاسخ',
        createdAt: DateTime(2026, 8, 28, 10),
        occurredAt: DateTime(2026, 8, 28, 10));
    repository.items
        .addAll({root.id: root, first.id: first, second.id: second});

    final edited = await EditTimelineItem(repository: repository).update(
      id: second.id,
      text: 'هماهنگی انجام شد',
      replaceOccurredAt: true,
      occurredAt: DateTime(2026, 8, 28, 10, 45),
    );

    expect(edited.parentId, root.id);
    expect(edited.text, 'هماهنگی انجام شد');
    expect(repository.items[first.id]?.text, 'اولین تماس');
    expect(repository.items.values.where((item) => item.parentId == root.id),
        hasLength(2));
  });

  test('editing follow-up can set then clear reminder without touching sibling',
      () async {
    final repository = _Repository();
    final root = TimelineItem(
        id: 'root',
        type: TimelineItemType.activity,
        text: 'کار',
        createdAt: DateTime(2026, 8, 28, 8));
    final sibling = TimelineItem(
        id: 'first',
        parentId: root.id,
        type: root.type,
        text: 'قبلی',
        createdAt: DateTime(2026, 8, 28, 9));
    final target = TimelineItem(
        id: 'second',
        parentId: root.id,
        type: root.type,
        text: 'هدف',
        createdAt: DateTime(2026, 8, 28, 10));
    repository.items
        .addAll({root.id: root, sibling.id: sibling, target.id: target});
    final editor = EditTimelineItem(repository: repository);
    final reminder = DateTime(2026, 8, 30, 12);

    final withReminder = await editor.update(
      id: target.id,
      text: target.text,
      replaceReminderAt: true,
      reminderAt: reminder,
      replaceReminderRecurrence: true,
      reminderRecurrence: TimelineReminderRecurrence.weekly,
    );
    expect(withReminder.reminderAt, reminder);
    expect(withReminder.reminderRecurrence, TimelineReminderRecurrence.weekly);

    final cleared = await editor.update(
      id: target.id,
      text: target.text,
      replaceReminderAt: true,
      reminderAt: null,
      replaceReminderRecurrence: true,
      reminderRecurrence: TimelineReminderRecurrence.daily,
    );
    expect(cleared.reminderAt, isNull);
    expect(cleared.reminderRecurrence, TimelineReminderRecurrence.none);
    expect(repository.items[sibling.id]?.reminderAt, isNull);
  });
  test('generic event planned and actual times can be edited independently',
      () async {
    final repository = _Repository();
    final createdAt = DateTime(2026, 12, 27, 21, 15);
    final plannedAt = DateTime(2026, 12, 27, 10);
    final actualAt = DateTime(2026, 12, 27, 21);
    final root = TimelineItem(
      id: 'timed-root',
      type: TimelineItemType.activity,
      text: 'تماس با مشتری',
      createdAt: createdAt,
    );
    repository.items[root.id] = root;

    final saved = await AddTimelineFollowUp(
      repository: repository,
      clock: () => createdAt,
      idGenerator: () => 'timed-event',
    ).add(
      subject: root,
      text: 'تماس انجام شد',
      occurredAt: actualAt,
      scheduledAt: plannedAt,
    );

    expect(saved.createdAt, createdAt.toUtc());
    expect(saved.plannedAt, plannedAt);
    expect(saved.actualAt, actualAt.toUtc());

    final changedPlan = await EditTimelineItem(repository: repository).update(
      id: saved.id,
      text: saved.text,
      replaceScheduledAt: true,
      scheduledAt: plannedAt.add(const Duration(hours: 1)),
      scheduledAtHasTime: true,
    );
    expect(changedPlan.plannedAt, plannedAt.add(const Duration(hours: 1)));
    expect(changedPlan.actualAt, actualAt.toUtc());
    expect(changedPlan.createdAt, createdAt.toUtc());

    final changedActual = await EditTimelineItem(repository: repository).update(
      id: saved.id,
      text: saved.text,
      replaceOccurredAt: true,
      occurredAt: actualAt.subtract(const Duration(hours: 2)),
    );
    expect(changedActual.plannedAt, plannedAt.add(const Duration(hours: 1)));
    expect(changedActual.actualAt,
        actualAt.subtract(const Duration(hours: 2)).toUtc());
    expect(changedActual.createdAt, createdAt.toUtc());

    final clearedPlan = await EditTimelineItem(repository: repository).update(
      id: saved.id,
      text: saved.text,
      replaceScheduledAt: true,
      scheduledAt: null,
    );
    expect(clearedPlan.plannedAt, isNull);
    expect(clearedPlan.actualAt,
        actualAt.subtract(const Duration(hours: 2)).toUtc());
  });

  test('generic planned event preserves date-only precision', () async {
    final repository = _Repository();
    final now = DateTime(2026, 12, 27, 21);
    final root = TimelineItem(
      id: 'date-only-root',
      type: TimelineItemType.note,
      text: 'پیگیری سند',
      createdAt: now,
    );
    repository.items[root.id] = root;
    final dateOnly = DateTime(2026, 12, 28);

    final saved = await AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'date-only-event',
    ).add(
      subject: root,
      text: 'بررسی سند',
      occurredAt: now,
      scheduledAt: dateOnly,
      scheduledAtHasTime: false,
    );

    expect(saved.plannedAt, dateOnly);
    expect(saved.plannedAtHasTime, isFalse);
    expect(saved.actualAt, now.toUtc());
  });
}
