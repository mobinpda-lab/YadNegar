import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

class _AtomicMemoryRepository implements AtomicTimelinePairRepository {
  final Map<String, TimelineItem> items = <String, TimelineItem>{};

  @override
  Future<bool> deleteById(String id) async => items.remove(id) != null;

  @override
  Future<TimelineItem?> findById(String id) async => items[id];

  @override
  Future<List<TimelineItem>> listNewestFirst() async =>
      items.values.toList(growable: false);

  @override
  Future<void> upsert(TimelineItem item) async {
    items[item.id] = item;
  }

  @override
  Future<void> upsertPair(TimelineItem first, TimelineItem second) async {
    items[first.id] = first;
    items[second.id] = second;
  }
}

void main() {
  final now = DateTime.utc(2027, 1, 2, 10);

  TimelineItem activity({DateTime? reminderAt, DateTime? plannedAt}) =>
      TimelineItem(
        id: 'activity',
        parentId: 'subject',
        type: TimelineItemType.activity,
        text: 'فعالیت انجام‌شده',
        createdAt: now,
        occurredAt: now,
        scheduledAt: plannedAt,
        scheduledAtHasTime: plannedAt != null,
        reminderAt: reminderAt,
        reminderEnabled: reminderAt != null,
        reminderRecurrence: reminderAt == null
            ? TimelineReminderRecurrence.none
            : TimelineReminderRecurrence.daily,
      );

  TimelineItem nextAction({
    String title = 'اقدام بعدی',
    bool withPlannedAt = true,
  }) =>
      TimelineItem(
        id: 'next-action',
        parentId: 'subject',
        type: TimelineItemType.activity,
        text: title,
        createdAt: now,
        scheduledAt: withPlannedAt ? now.add(const Duration(days: 1)) : null,
      );

  test('persists a completed activity and independent planned next action',
      () async {
    final repository = _AtomicMemoryRepository();
    final service = AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'unused',
    );

    await service.addCompletedActivityWithNextAction(
      activity: activity(),
      nextAction: nextAction(),
    );

    expect(repository.items.keys,
        containsAll(<String>['activity', 'next-action']));
    expect(repository.items['activity']!.actualAt, now);
    expect(repository.items['activity']!.reminderAt, isNull);
    expect(repository.items['next-action']!.actualAt, isNull);
    expect(
      repository.items['next-action']!.plannedAt,
      now.add(const Duration(days: 1)),
    );
  });

  test('rejects a completed activity carrying a planned time', () async {
    final repository = _AtomicMemoryRepository();
    final service = AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'unused',
    );

    await expectLater(
      service.addCompletedActivityWithNextAction(
        activity: activity(plannedAt: now.add(const Duration(hours: 1))),
        nextAction: nextAction(),
      ),
      throwsArgumentError,
    );
    expect(repository.items, isEmpty);
  });

  test('rejects a completed activity carrying a reminder', () async {
    final repository = _AtomicMemoryRepository();
    final service = AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'unused',
    );

    await expectLater(
      service.addCompletedActivityWithNextAction(
        activity: activity(reminderAt: now.add(const Duration(hours: 2))),
        nextAction: nextAction(),
      ),
      throwsArgumentError,
    );
    expect(repository.items, isEmpty);
  });

  test('rejects a next action without a title or planned time', () async {
    final repository = _AtomicMemoryRepository();
    final service = AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'unused',
    );

    await expectLater(
      service.addCompletedActivityWithNextAction(
        activity: activity(),
        nextAction: nextAction(title: '   '),
      ),
      throwsArgumentError,
    );
    await expectLater(
      service.addCompletedActivityWithNextAction(
        activity: activity(),
        nextAction: nextAction(withPlannedAt: false),
      ),
      throwsArgumentError,
    );
    expect(repository.items, isEmpty);
  });
}
