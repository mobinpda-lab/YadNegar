import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

class _MemoryTimelineRepository
    implements TimelineRepository, AtomicTimelineItemRepository {
  TimelineItem? item;

  @override
  Future<bool> deleteById(String id) async {
    if (item?.id != id) return false;
    item = null;
    return true;
  }

  @override
  Future<TimelineItem?> findById(String id) async => item?.id == id ? item : null;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => item == null ? const [] : [item!];

  @override
  Future<TimelineItem?> updateById(
    String id,
    TimelineItem Function(TimelineItem current) update,
  ) async {
    final current = item;
    if (current == null || current.id != id) return null;
    final updated = update(current);
    item = updated;
    return updated;
  }

  @override
  Future<void> upsert(TimelineItem value) async => item = value;
}

void main() {
  test('editing one consumption changes only that record and preserves active schedule', () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime(2026, 12, 14, 8);
    final activeReminder = DateTime(2026, 12, 14, 16);
    final first = MedicationConsumptionRecord(
      id: 'dose-first',
      scheduledAt: planned,
      actualTakenAt: DateTime(2026, 12, 14, 8, 5),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
    );
    final second = MedicationConsumptionRecord(
      id: 'dose-second',
      scheduledAt: activeReminder,
      actualTakenAt: DateTime(2026, 12, 14, 16, 2),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
    );
    final reminder = TimelineItem(
      id: 'med-edit-history',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: planned,
      reminderAt: activeReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: activeReminder,
      actualTakenAt: second.actualTakenAt,
      medicationConsumptionHistory: [first, second],
    );
    repository.item = reminder;
    final editedAt = DateTime(2026, 12, 14, 8, 30);

    final updated = await RecordMedicationConsumption(repository)
        .updateConsumptionRecord(
      reminder: reminder,
      recordId: 'dose-first',
      actualTakenAt: editedAt,
    );

    expect(updated.medicationConsumptionHistory[0].actualTakenAt, editedAt);
    expect(updated.medicationConsumptionHistory[0].scheduledAt, planned);
    expect(updated.medicationConsumptionHistory[1].actualTakenAt, second.actualTakenAt);
    expect(updated.scheduledAt, activeReminder);
    expect(updated.reminderAt, activeReminder);
    expect(updated.actualTakenAt, second.actualTakenAt);
  });

  test('anchors next due to actual consumption and preserves the consumed dose time in history', () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final taken = DateTime(2026, 9, 7, 9, 17);
    final reminder = TimelineItem(
      id: 'med-1',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduled,
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: scheduled,
    );

    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    expect(updated.scheduledAt, DateTime(2026, 9, 7, 17, 17));
    expect(updated.actualTakenAt, taken);
    expect(updated.reminderAt, taken.add(const Duration(hours: 8)));
    expect(updated.medicationNextDueAt, taken.add(const Duration(hours: 8)));
    expect(repository.item?.id, 'med-1');
    expect(updated.medicationConsumptionHistory, hasLength(1));
    expect(updated.medicationConsumptionHistory.single.scheduledAt, scheduled);
    expect(updated.medicationConsumptionHistory.single.actualTakenAt, taken);
    expect(updated.medicationConsumptionHistory.single.medicationAmount, 1);
    expect(updated.medicationConsumptionHistory.single.medicationUnit, 'قرص');
  });


  test('dose history keeps planned schedule independent from notification time', () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final notification = DateTime(2026, 9, 7, 7, 45);
    final taken = DateTime(2026, 9, 7, 9, 17);
    final reminder = TimelineItem(
      id: 'med-distinct-times',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduled,
      reminderAt: notification,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: scheduled,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    expect(updated.medicationConsumptionHistory.single.scheduledAt, scheduled);
    expect(updated.medicationConsumptionHistory.single.actualTakenAt, taken);
    expect(updated.scheduledAt, DateTime(2026, 9, 7, 17, 17));
    expect(updated.reminderAt, DateTime(2026, 9, 7, 17, 17));
  });

  test('does not invent a planned dose time from notification or actual consumption', () async {
    final repository = _MemoryTimelineRepository();
    final notification = DateTime(2026, 9, 7, 8);
    final taken = DateTime(2026, 9, 7, 9);
    final reminder = TimelineItem(
      id: 'med-unknown-scheduled-time',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: notification,
      reminderAt: notification,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: null,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    expect(updated.medicationConsumptionHistory.single.scheduledAt, isNull);
    expect(updated.medicationConsumptionHistory.single.actualTakenAt, taken);
  });

  test('daily clock schedule selects the next configured time after actual consumption', () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final taken = DateTime(2026, 9, 7, 14, 10);
    final reminder = TimelineItem(
      id: 'med-daily',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: scheduled,
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [480, 840, 1320],
      scheduledAt: scheduled,
    );
    repository.item = reminder;
    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );
    expect(updated.reminderAt, DateTime(2026, 9, 7, 22));
    expect(updated.scheduledAt, DateTime(2026, 9, 7, 22));
    expect(updated.actualTakenAt, taken);
    expect(updated.medicationScheduleMode, MedicationScheduleMode.dailyTimes);
    expect(updated.medicationDailyTimesMinutes, [480, 840, 1320]);
    expect(updated.medicationConsumptionHistory.single.scheduledAt, scheduled);
  });

  test('scheduled dose advances even when notification reminders are disabled', () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final taken = DateTime(2026, 9, 7, 9);
    final reminder = TimelineItem(
      id: 'med-no-notification',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: scheduled,
      reminderAt: null,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      scheduledAt: scheduled,
    );
    repository.item = reminder;
    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );
    expect(updated.scheduledAt, DateTime(2026, 9, 7, 17));
    expect(updated.reminderAt, isNull);
    expect(updated.actualTakenAt, taken);
    expect(updated.medicationConsumptionHistory.single.scheduledAt, scheduled);
  });

  test('same consumption timestamp is idempotent', () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final reminder = TimelineItem(
      id: 'med-idempotent',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduled,
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 6),
      scheduledAt: scheduled,
    );
    final taken = DateTime(2026, 9, 7, 8, 30);

    final recorder = RecordMedicationConsumption(repository);
    repository.item = reminder;
    final first = await recorder(reminder: reminder, actualTakenAt: taken);
    final second = await recorder(reminder: first, actualTakenAt: taken);

    expect(second.medicationConsumptionHistory, hasLength(1));
    expect(second.reminderAt, taken.add(const Duration(hours: 6)));
  });

  test('appends to the latest stored history even when the caller holds a stale reminder', () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final reminder = TimelineItem(
      id: 'med-stale',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduled,
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationInterval: const Duration(hours: 6),
      scheduledAt: scheduled,
    );
    repository.item = reminder;
    final recorder = RecordMedicationConsumption(repository);

    final firstTaken = DateTime(2026, 9, 7, 8, 30);
    await recorder(reminder: reminder, actualTakenAt: firstTaken);
    final secondTaken = DateTime(2026, 9, 7, 9);
    final second = await recorder(reminder: reminder, actualTakenAt: secondTaken);

    expect(second.medicationConsumptionHistory, hasLength(2));
    expect(second.medicationConsumptionHistory.map((record) => record.actualTakenAt), <DateTime>[
      firstTaken,
      secondTaken,
    ]);
    expect(second.reminderAt, secondTaken.add(const Duration(hours: 6)));
  });

  test('keeps one active reminder while preserving every consumption event', () async {
    final repository = _MemoryTimelineRepository();
    final reminder = TimelineItem(
      id: 'med-1',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: DateTime(2026, 9, 7, 8),
      reminderAt: DateTime(2026, 9, 7, 8),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationInterval: const Duration(hours: 6),
    );

    repository.item = reminder;
    await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: DateTime(2026, 9, 7, 8, 30),
    );

    await RecordMedicationConsumption(repository)(
      reminder: repository.item!,
      actualTakenAt: DateTime(2026, 9, 7, 9),
    );

    expect((await repository.listNewestFirst()).length, 1);
    expect(repository.item!.actualTakenAt, DateTime(2026, 9, 7, 9));
    expect(repository.item!.medicationConsumptionHistory, hasLength(2));
    expect(repository.item!.medicationConsumptionHistory.map((record) => record.actualTakenAt), <DateTime>[
      DateTime(2026, 9, 7, 8, 30),
      DateTime(2026, 9, 7, 9),
    ]);
  });

  test('records medication details from latest stored reminder, not stale UI state', () async {
    final repository = _MemoryTimelineRepository();
    final oldScheduled = DateTime(2026, 9, 7, 8);
    final currentScheduled = DateTime(2026, 9, 7, 10);
    final staleReminder = TimelineItem(
      id: 'med-edited',
      type: TimelineItemType.activity,
      text: 'یادآور قدیمی',
      createdAt: oldScheduled,
      reminderAt: oldScheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی قدیمی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: oldScheduled,
    );
    repository.item = TimelineItem(
      id: staleReminder.id,
      type: staleReminder.type,
      text: 'یادآور ویرایش‌شده',
      createdAt: staleReminder.createdAt,
      reminderAt: currentScheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی جدید',
      medicationAmount: 2,
      medicationUnit: 'کپسول',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: currentScheduled,
    );

    final taken = DateTime(2026, 9, 7, 10, 5);
    final updated = await RecordMedicationConsumption(repository)(
      reminder: staleReminder,
      actualTakenAt: taken,
    );

    final event = updated.medicationConsumptionHistory.single;
    expect(event.scheduledAt, currentScheduled);
    expect(event.medicationName, 'داروی جدید');
    expect(event.medicationAmount, 2);
    expect(event.medicationUnit, 'کپسول');
  });

  test('concurrent medication consumption appends both events atomically', () async {
    final directory = await Directory.systemTemp.createTemp(
      'yadnegar-medication-concurrent-',
    );
    addTearDown(() async => directory.delete(recursive: true));
    final file = File('${directory.path}/timeline.json');
    final firstRepository = JsonFileTimelineRepository(file);
    final secondRepository = JsonFileTimelineRepository(file);
    final scheduled = DateTime.utc(2026, 9, 7, 8);
    final interval = const Duration(hours: 6);
    final reminder = TimelineItem(
      id: 'med-concurrent',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduled,
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: interval,
      scheduledAt: scheduled,
    );
    await firstRepository.upsert(reminder);

    final firstTaken = DateTime.utc(2026, 9, 7, 8, 30);
    final secondTaken = DateTime.utc(2026, 9, 7, 9);
    await Future.wait([
      RecordMedicationConsumption(firstRepository)(
        reminder: reminder,
        actualTakenAt: firstTaken,
      ),
      RecordMedicationConsumption(secondRepository)(
        reminder: reminder,
        actualTakenAt: secondTaken,
      ),
    ]);

    final stored = await firstRepository.findById(reminder.id);
    expect(stored, isNotNull);
    expect(stored!.medicationConsumptionHistory, hasLength(2));
    expect(
      stored.medicationConsumptionHistory
          .map((record) => record.actualTakenAt)
          .toSet(),
      <DateTime>{firstTaken, secondTaken},
    );
    expect(
      stored.reminderAt,
      stored.actualTakenAt!.add(interval),
    );
  });


  test('recording consumption does not recreate a reminder the user cleared', () async {
    final repository = _MemoryTimelineRepository();
    final createdAt = DateTime(2026, 12, 8, 8);
    final takenAt = DateTime(2026, 12, 8, 10, 15);
    final reminder = TimelineItem(
      id: 'med-reminder-disabled',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: createdAt,
      reminderAt: null,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: null,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: takenAt,
    );

    expect(updated.actualTakenAt, takenAt);
    expect(updated.reminderAt, isNull);
    expect(updated.scheduledAt, takenAt.add(const Duration(hours: 8)));
    expect(updated.medicationNextDueAt, takenAt.add(const Duration(hours: 8)));
    expect(updated.medicationConsumptionHistory, hasLength(1));
  });


  test('persists actual consumption when fixed-interval schedule is incomplete', () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime(2026, 12, 13, 8);
    final taken = DateTime(2026, 12, 13, 9, 12);
    final reminder = TimelineItem(
      id: 'med-incomplete-fixed-schedule',
      type: TimelineItemType.activity,
      text: 'داروی نمونه',
      createdAt: planned,
      reminderAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      medicationInterval: null,
      scheduledAt: planned,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    expect(updated.actualTakenAt, taken);
    expect(updated.medicationConsumptionHistory, hasLength(1));
    expect(updated.medicationConsumptionHistory.single.actualTakenAt, taken);
    expect(updated.medicationConsumptionHistory.single.scheduledAt, planned);
    expect(updated.scheduledAt, isNull);
    expect(updated.reminderAt, isNull);
    expect(updated.medicationNextDueAt, isNull);
    expect(repository.item?.medicationConsumptionHistory, hasLength(1));
  });

  test('persists actual consumption when daily schedule has no configured times', () async {
    final repository = _MemoryTimelineRepository();
    final taken = DateTime(2026, 12, 13, 9, 12);
    final reminder = TimelineItem(
      id: 'med-incomplete-daily-schedule',
      type: TimelineItemType.activity,
      text: 'داروی نمونه',
      createdAt: taken,
      reminderAt: null,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const <int>[],
      scheduledAt: null,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    expect(updated.actualTakenAt, taken);
    expect(updated.medicationConsumptionHistory, hasLength(1));
    expect(updated.medicationConsumptionHistory.single.actualTakenAt, taken);
    expect(updated.medicationConsumptionHistory.single.scheduledAt, isNull);
    expect(updated.scheduledAt, isNull);
    expect(updated.reminderAt, isNull);
    expect(updated.medicationNextDueAt, isNull);
  });

  test('fixed-from-first anchors only on first actual dose and never drifts', () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime(2026, 12, 13, 8);
    final firstTaken = DateTime(2026, 12, 13, 8, 37);
    final reminder = TimelineItem(
      id: 'fixed-first-dose',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: planned,
      reminderAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      scheduledAt: planned,
    );
    repository.item = reminder;
    final recorder = RecordMedicationConsumption(repository);

    final first = await recorder(reminder: reminder, actualTakenAt: firstTaken);
    expect(first.medicationScheduleAnchorAt, firstTaken);
    expect(first.scheduledAt, DateTime(2026, 12, 13, 16, 37));

    final lateTaken = DateTime(2026, 12, 13, 17);
    final second = await recorder(reminder: first, actualTakenAt: lateTaken);
    expect(second.medicationScheduleAnchorAt, firstTaken);
    expect(second.scheduledAt, DateTime(2026, 12, 14, 0, 37));
    expect(second.medicationConsumptionHistory, hasLength(2));
  });

  test('new floating mode advances from every latest actual dose', () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime(2026, 12, 13, 8);
    final reminder = TimelineItem(
      id: 'floating-dose',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: planned,
      reminderAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.floatingFromLastConsumption,
      scheduledAt: planned,
    );
    repository.item = reminder;
    final recorder = RecordMedicationConsumption(repository);

    final firstTaken = DateTime(2026, 12, 13, 9);
    final first = await recorder(reminder: reminder, actualTakenAt: firstTaken);
    expect(first.medicationScheduleAnchorAt, isNull);
    expect(first.scheduledAt, DateTime(2026, 12, 13, 17));

    final secondTaken = DateTime(2026, 12, 13, 18, 15);
    final second = await recorder(reminder: first, actualTakenAt: secondTaken);
    expect(second.medicationScheduleAnchorAt, isNull);
    expect(second.scheduledAt, DateTime(2026, 12, 14, 2, 15));
  });

}
