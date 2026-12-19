import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  late Directory directory;
  late File file;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('yadnegar-medication-');
    file = File('${directory.path}/timeline.json');
  });

  tearDown(() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  TimelineItem buildReminder({
    required String id,
    required DateTime scheduled,
    required Duration interval,
    double amount = 1,
    String unit = 'قرص',
  }) =>
      TimelineItem(
        id: id,
        parentId: 'subject',
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: scheduled,
        reminderAt: scheduled,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: amount,
        medicationUnit: unit,
        medicationInterval: interval,
        scheduledAt: scheduled,
      );

  Future<void> seedSubject(JsonFileTimelineRepository repository, DateTime createdAt) =>
      repository.upsert(TimelineItem(
        id: 'subject',
        type: TimelineItemType.activity,
        text: 'داروی نمونه',
        createdAt: createdAt,
        subjectType: TrackedSubjectType.medicationReminder,
      ));

  test('keeps actual consumption state after repository re-open', () async {
    final scheduled = DateTime(2026, 9, 27, 8);
    final taken = DateTime(2026, 9, 27, 8, 42);
    final repository = JsonFileTimelineRepository(file);
    final reminder = buildReminder(
      id: 'med-persist-1',
      scheduled: scheduled,
      interval: const Duration(hours: 6),
    );

    await seedSubject(repository, scheduled);
    await repository.upsert(reminder);
    await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    final reopened = JsonFileTimelineRepository(file);
    final restored = await reopened.findById(reminder.id);

    expect(restored, isNotNull);
    expect(restored!.scheduledAt, taken.add(const Duration(hours: 6)));
    expect(restored.actualTakenAt, taken);
    expect(restored.reminderAt, taken.add(const Duration(hours: 6)));
    expect(restored.medicationName, 'نمونه');
    expect(restored.medicationAmount, 1);
    expect(restored.medicationUnit, 'قرص');
    expect(restored.medicationInterval, const Duration(hours: 6));
    final doseEvent = await reopened.findById('medication-dose-subject-dose-${taken.toUtc().microsecondsSinceEpoch}');
    expect(doseEvent, isNotNull);
    expect(doseEvent!.actualTakenAt, taken);
    expect(doseEvent.medicationScheduleSourceId, reminder.id);
  });

  test('preserves actual consumption state through validated snapshot restore', () async {
    final scheduled = DateTime(2026, 9, 27, 8);
    final taken = DateTime(2026, 9, 27, 8, 42);
    final source = JsonFileTimelineRepository(file);
    final reminder = buildReminder(
      id: 'med-backup-1',
      scheduled: scheduled,
      interval: const Duration(hours: 8),
      amount: 2,
      unit: 'کپسول',
    );

    await seedSubject(source, scheduled);
    await source.upsert(reminder);
    await RecordMedicationConsumption(source)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    final snapshot = await source.readValidatedSnapshotBytes();
    final targetFile = File('${directory.path}/restored/timeline.json');
    final target = JsonFileTimelineRepository(targetFile);
    await target.restoreValidatedSnapshotBytes(snapshot);

    final restored = await target.findById(reminder.id);
    expect(restored, isNotNull);
    expect(restored!.scheduledAt, taken.add(const Duration(hours: 8)));
    expect(restored.actualTakenAt, taken);
    expect(restored.reminderAt, taken.add(const Duration(hours: 8)));
    expect(restored.medicationName, 'نمونه');
    expect(restored.medicationAmount, 2);
    expect(restored.medicationUnit, 'کپسول');
    expect(restored.medicationInterval, const Duration(hours: 8));
    final doseEvent = (await target.listNewestFirst()).singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(doseEvent.actualTakenAt, taken);
    expect(doseEvent.medicationScheduleSourceId, reminder.id);
  });

  test('repeated consumption keeps one reminder and persists both Timeline events', () async {
    final scheduled = DateTime(2026, 9, 27, 8);
    final repository = JsonFileTimelineRepository(file);
    final reminder = buildReminder(
      id: 'med-single-1',
      scheduled: scheduled,
      interval: const Duration(hours: 6),
    );

    await seedSubject(repository, scheduled);
    await repository.upsert(reminder);
    final firstTaken = DateTime(2026, 9, 27, 8, 30);
    final first = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: firstTaken,
    );
    final secondTaken = DateTime(2026, 9, 27, 9);
    await RecordMedicationConsumption(repository)(
      reminder: first,
      actualTakenAt: secondTaken,
    );

    final items = await repository.listNewestFirst();
    final active = items.singleWhere((item) => item.isMedicationConsumptionReminder);
    final events = items.where((item) => item.isMedicationConsumptionEvent).toList();
    expect(items, hasLength(4));
    expect(active.id, reminder.id);
    expect(active.actualTakenAt, secondTaken);
    expect(events.map((event) => event.actualTakenAt).toSet(), <DateTime>{firstTaken, secondTaken});
    expect(events.every((event) => event.medicationScheduleSourceId == reminder.id), isTrue);
    expect(active.reminderAt, secondTaken.add(const Duration(hours: 6)));
  });
  test('preserves fixed-first anchor through normal snapshot restore', () async {
    final planned = DateTime.utc(2026, 12, 6, 8);
    final firstTaken = DateTime.utc(2026, 12, 6, 8, 37);
    final latestTaken = DateTime.utc(2026, 12, 6, 17);
    final source = JsonFileTimelineRepository(file);
    await source.upsert(
      TimelineItem(
        id: 'fixed-anchor-subject',
        type: TimelineItemType.note,
        text: 'موضوع دارو',
        createdAt: planned,
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      ),
    );
    final active = TimelineItem(
      id: 'fixed-anchor-medication',
      parentId: 'fixed-anchor-subject',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: firstTaken,
      scheduledAt: DateTime.utc(2026, 12, 7, 0, 37),
      actualTakenAt: latestTaken,
    );
    await source.upsert(active);
    await source.upsert(TimelineItem(
      id: 'medication-dose-fixed-anchor-subject-fixed-anchor-dose-1',
      parentId: 'fixed-anchor-subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: firstTaken,
      occurredAt: firstTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'نمونه',
      scheduledAt: planned,
      actualTakenAt: firstTaken,
      medicationScheduleSourceId: active.id,
    ));
    await source.upsert(TimelineItem(
      id: 'medication-dose-fixed-anchor-subject-fixed-anchor-dose-2',
      parentId: 'fixed-anchor-subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: latestTaken,
      occurredAt: latestTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'نمونه',
      scheduledAt: DateTime.utc(2026, 12, 6, 16, 37),
      actualTakenAt: latestTaken,
      medicationScheduleSourceId: active.id,
    ));

    final snapshot = await source.readValidatedSnapshotBytes();
    final target = JsonFileTimelineRepository(
      File('${directory.path}/fixed-anchor-restored/timeline.json'),
    );
    await target.restoreValidatedSnapshotBytes(snapshot);

    final restored = await target.findById(active.id);
    expect(restored, isNotNull);
    expect(restored!.medicationScheduleAnchorAt, firstTaken);
    expect(restored.medicationScheduleMode, MedicationScheduleMode.fixedFromFirstConsumption);
    expect(restored.medicationNextDueAt, DateTime.utc(2026, 12, 7, 0, 37));
  });


  test('deleting one dose atomically recalculates latest consumption and preserves siblings', () async {
    final planned = DateTime(2026, 12, 20, 8);
    final firstTaken = DateTime(2026, 12, 20, 8, 5);
    final latestTaken = DateTime(2026, 12, 20, 16, 10);
    final nextDue = latestTaken.add(const Duration(hours: 8));
    final repository = JsonFileTimelineRepository(file);
    await repository.upsert(TimelineItem(
      id: 'delete-dose-subject',
      type: TimelineItemType.activity,
      text: 'داروی حذف نوبت',
      createdAt: DateTime(2026, 12, 1),
      subjectType: TrackedSubjectType.medicationReminder,
    ));
    final active = TimelineItem(
      id: 'delete-dose-active',
      parentId: 'delete-dose-subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: planned,
      reminderAt: nextDue,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.floatingFromLastConsumption,
      medicationNotificationsEnabled: true,
      scheduledAt: nextDue,
      actualTakenAt: latestTaken,
    );
    final firstEvent = TimelineItem(
      id: 'delete-dose-first',
      parentId: 'delete-dose-subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: firstTaken,
      occurredAt: firstTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'نمونه',
      scheduledAt: planned,
      actualTakenAt: firstTaken,
      medicationScheduleSourceId: active.id,
    );
    final latestEvent = TimelineItem(
      id: 'delete-dose-latest',
      parentId: 'delete-dose-subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: latestTaken,
      occurredAt: latestTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'نمونه',
      scheduledAt: nextDue.subtract(const Duration(hours: 8)),
      actualTakenAt: latestTaken,
      medicationScheduleSourceId: active.id,
    );
    await repository.upsert(active);
    await repository.upsert(firstEvent);
    await repository.upsert(latestEvent);

    final updated = await RecordMedicationConsumption(repository)
        .deleteConsumptionRecord(event: latestEvent, now: DateTime(2026, 12, 20, 17));

    expect(updated.id, active.id);
    expect(await repository.findById(latestEvent.id), isNull);
    final preservedFirstEvent = await repository.findById(firstEvent.id);
    expect(preservedFirstEvent, isNotNull);
    expect(preservedFirstEvent!.actualTakenAt, firstTaken);
    expect(updated.actualTakenAt, firstTaken);
    expect(updated.scheduledAt, firstTaken.add(const Duration(hours: 8)));
    expect(updated.reminderAt, firstTaken.add(const Duration(hours: 8)));
    expect(updated.medicationNotificationsEnabled, isTrue);
    final root = await repository.findById('delete-dose-subject');
    expect(root?.actualTakenAt, firstTaken);
    expect(root?.scheduledAt, firstTaken.add(const Duration(hours: 8)));
    expect(root?.reminderAt, firstTaken.add(const Duration(hours: 8)));
    expect((await repository.listNewestFirst()).where((item) => item.isMedicationConsumptionEvent), hasLength(1));
  });

  test('deleting the last fixed-interval dose clears first/latest anchors but retains notification preference', () async {
    final createdAt = DateTime(2026, 12, 1, 7);
    final takenAt = DateTime(2026, 12, 20, 8, 15);
    final nextDue = takenAt.add(const Duration(hours: 8));
    final repository = JsonFileTimelineRepository(file);
    await repository.upsert(TimelineItem(
      id: 'delete-last-subject',
      type: TimelineItemType.activity,
      text: 'داروی بدون سابقه پس از حذف',
      createdAt: createdAt,
      subjectType: TrackedSubjectType.medicationReminder,
    ));
    final active = TimelineItem(
      id: 'delete-last-active',
      parentId: 'delete-last-subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: createdAt,
      reminderAt: nextDue,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: takenAt,
      medicationNotificationsEnabled: true,
      scheduledAt: nextDue,
      actualTakenAt: takenAt,
    );
    final event = TimelineItem(
      id: 'delete-last-event',
      parentId: 'delete-last-subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: takenAt,
      occurredAt: takenAt,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'نمونه',
      scheduledAt: takenAt.subtract(const Duration(hours: 8)),
      actualTakenAt: takenAt,
      medicationScheduleSourceId: active.id,
    );
    await repository.upsert(active);
    await repository.upsert(event);

    final updated = await RecordMedicationConsumption(repository)
        .deleteConsumptionRecord(event: event, now: DateTime(2026, 12, 20, 9));

    expect(await repository.findById(event.id), isNull);
    expect(updated.actualTakenAt, isNull);
    expect(updated.medicationScheduleAnchorAt, isNull);
    expect(updated.scheduledAt, isNull);
    expect(updated.reminderAt, isNull);
    expect(updated.isMedicationNotificationEnabled, isTrue);
    final root = await repository.findById('delete-last-subject');
    expect(root?.actualTakenAt, isNull);
    expect(root?.medicationScheduleAnchorAt, isNull);
    expect(root?.scheduledAt, isNull);
    expect(root?.reminderAt, isNull);
    expect(firstMedicationConsumptionAt(await repository.listNewestFirst()), isNull);

    final reopened = JsonFileTimelineRepository(file);
    final restored = await reopened.findById(active.id);
    expect(restored?.isMedicationNotificationEnabled, isTrue);
    expect(restored?.actualTakenAt, isNull);
    expect((await reopened.findById('delete-last-subject'))
        ?.isMedicationNotificationEnabled, isTrue);

    final backup = await reopened.readValidatedSnapshotBytes();
    final backupRestore = JsonFileTimelineRepository(
      File('${file.parent.path}/delete-last-dose-backup-restore.json'),
    );
    await backupRestore.restoreValidatedSnapshotBytes(backup);
    final backupRestoredReminder = await backupRestore.findById(active.id);
    final backupRestoredSubject =
        await backupRestore.findById('delete-last-subject');
    expect(backupRestoredReminder?.isMedicationNotificationEnabled, isTrue);
    expect(backupRestoredReminder?.actualTakenAt, isNull);
    expect(backupRestoredReminder?.medicationScheduleAnchorAt, isNull);
    expect(backupRestoredReminder?.scheduledAt, isNull);
    expect(backupRestoredReminder?.reminderAt, isNull);
    expect(backupRestoredSubject?.isMedicationNotificationEnabled, isTrue);
    expect(backupRestoredSubject?.actualTakenAt, isNull);
    expect(backupRestoredSubject?.medicationScheduleAnchorAt, isNull);
    expect(backupRestoredSubject?.scheduledAt, isNull);
    expect(backupRestoredSubject?.reminderAt, isNull);
  });

  test('deleting the last daily-times dose advances to the next explicit clock time', () async {
    final now = DateTime(2026, 12, 20, 9);
    final takenAt = DateTime(2026, 12, 20, 8);
    final repository = JsonFileTimelineRepository(file);
    await repository.upsert(TimelineItem(
      id: 'delete-daily-subject',
      type: TimelineItemType.activity,
      text: 'داروی ساعت‌دار',
      createdAt: DateTime(2026, 12, 1),
      subjectType: TrackedSubjectType.medicationReminder,
    ));
    final active = TimelineItem(
      id: 'delete-daily-active',
      parentId: 'delete-daily-subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: takenAt,
      reminderAt: DateTime(2026, 12, 20, 12),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [8 * 60, 12 * 60, 20 * 60],
      medicationNotificationsEnabled: true,
      scheduledAt: DateTime(2026, 12, 20, 12),
      actualTakenAt: takenAt,
    );
    final event = TimelineItem(
      id: 'delete-daily-event',
      parentId: 'delete-daily-subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: takenAt,
      occurredAt: takenAt,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      scheduledAt: takenAt,
      actualTakenAt: takenAt,
      medicationScheduleSourceId: active.id,
    );
    await repository.upsert(active);
    await repository.upsert(event);

    final updated = await RecordMedicationConsumption(repository)
        .deleteConsumptionRecord(event: event, now: now);

    expect(updated.actualTakenAt, isNull);
    expect(updated.medicationScheduleAnchorAt, isNull);
    expect(updated.scheduledAt, DateTime(2026, 12, 20, 12));
    expect(updated.reminderAt, DateTime(2026, 12, 20, 12));
    expect(updated.isMedicationNotificationEnabled, isTrue);
  });

  test('failed atomic dose deletion leaves event, reminder and subject snapshot unchanged', () async {
    final planned = DateTime(2026, 12, 20, 8);
    final takenAt = DateTime(2026, 12, 20, 8, 5);
    final repository = JsonFileTimelineRepository(file);
    await repository.upsert(TimelineItem(
      id: 'delete-rollback-subject',
      type: TimelineItemType.activity,
      text: 'داروی آزمایشی',
      createdAt: planned,
      subjectType: TrackedSubjectType.medicationReminder,
    ));
    final active = TimelineItem(
      id: 'delete-rollback-active',
      parentId: 'delete-rollback-subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: planned,
      reminderAt: takenAt.add(const Duration(hours: 8)),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationNotificationsEnabled: true,
      scheduledAt: takenAt.add(const Duration(hours: 8)),
      actualTakenAt: takenAt,
    );
    final event = TimelineItem(
      id: 'delete-rollback-event',
      parentId: 'delete-rollback-subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: takenAt,
      occurredAt: takenAt,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      actualTakenAt: takenAt,
      medicationScheduleSourceId: active.id,
    );
    await repository.upsert(active);
    await repository.upsert(event);
    final before = await repository.readValidatedSnapshotBytes();
    final failingRepository = JsonFileTimelineRepository(
      file,
      temporarySnapshotWriter: (temporaryFile, contents) async {
        throw StateError('simulated snapshot write failure');
      },
    );

    await expectLater(
      RecordMedicationConsumption(failingRepository).deleteConsumptionRecord(
        event: event,
        now: DateTime(2026, 12, 20, 9),
      ),
      throwsStateError,
    );

    final after = await repository.readValidatedSnapshotBytes();
    expect(after, before);
    expect(await repository.findById(event.id), isNotNull);
    expect((await repository.findById(active.id))?.actualTakenAt, takenAt);
  });


  test('deleting the first fixed-from-first dose moves the anchor to the earliest remaining event', () async {
    final firstTaken = DateTime(2026, 12, 20, 8, 10);
    final remainingTaken = DateTime(2026, 12, 20, 16, 20);
    final nextDue = remainingTaken.add(const Duration(hours: 8));
    final repository = JsonFileTimelineRepository(file);
    await repository.upsert(TimelineItem(
      id: 'delete-fixed-subject',
      type: TimelineItemType.activity,
      text: 'داروی زمان ثابت',
      createdAt: DateTime(2026, 12, 1),
      subjectType: TrackedSubjectType.medicationReminder,
    ));
    final active = TimelineItem(
      id: 'delete-fixed-active',
      parentId: 'delete-fixed-subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: firstTaken,
      reminderAt: nextDue,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: firstTaken,
      medicationNotificationsEnabled: true,
      scheduledAt: nextDue,
      actualTakenAt: remainingTaken,
    );
    final firstEvent = TimelineItem(
      id: 'delete-fixed-first',
      parentId: 'delete-fixed-subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: firstTaken,
      occurredAt: firstTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      actualTakenAt: firstTaken,
      medicationScheduleSourceId: active.id,
    );
    final remainingEvent = TimelineItem(
      id: 'delete-fixed-remaining',
      parentId: 'delete-fixed-subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: remainingTaken,
      occurredAt: remainingTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      actualTakenAt: remainingTaken,
      medicationScheduleSourceId: active.id,
    );
    await repository.upsert(active);
    await repository.upsert(firstEvent);
    await repository.upsert(remainingEvent);

    final updated = await RecordMedicationConsumption(repository)
        .deleteConsumptionRecord(event: firstEvent, now: DateTime(2026, 12, 20, 17));

    expect(await repository.findById(firstEvent.id), isNull);
    expect(await repository.findById(remainingEvent.id), isNotNull);
    expect(updated.medicationScheduleAnchorAt, remainingTaken);
    expect(updated.actualTakenAt, remainingTaken);
    expect(updated.scheduledAt, nextDue);
    final root = await repository.findById('delete-fixed-subject');
    expect(root?.medicationScheduleAnchorAt, remainingTaken);
    expect(root?.actualTakenAt, remainingTaken);
  });

}
