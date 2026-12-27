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
        medicationScheduleMode:
            MedicationScheduleMode.floatingFromLastConsumption,
        scheduledAt: scheduled,
      );

  Future<void> seedSubject(
          JsonFileTimelineRepository repository, DateTime createdAt) =>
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
    expect(restored!.scheduledAt, taken.add(const Duration(hours: 6)).toUtc());
    expect(restored.actualTakenAt, taken.toUtc());
    expect(restored.reminderAt, taken.add(const Duration(hours: 6)).toUtc());
    expect(restored.medicationName, 'نمونه');
    expect(restored.medicationAmount, 1);
    expect(restored.medicationUnit, 'قرص');
    expect(restored.medicationInterval, const Duration(hours: 6));
    final doseEvent = await reopened.findById(
        'medication-dose-subject-dose-${taken.toUtc().microsecondsSinceEpoch}');
    expect(doseEvent, isNotNull);
    expect(doseEvent!.actualTakenAt, taken.toUtc());
    expect(doseEvent.medicationScheduleSourceId, reminder.id);
  });

  test('preserves actual consumption state through validated snapshot restore',
      () async {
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
    expect(restored!.scheduledAt, taken.add(const Duration(hours: 8)).toUtc());
    expect(restored.actualTakenAt, taken.toUtc());
    expect(restored.reminderAt, taken.add(const Duration(hours: 8)).toUtc());
    expect(restored.medicationName, 'نمونه');
    expect(restored.medicationAmount, 2);
    expect(restored.medicationUnit, 'کپسول');
    expect(restored.medicationInterval, const Duration(hours: 8));
    final doseEvent = (await target.listNewestFirst())
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(doseEvent.actualTakenAt, taken.toUtc());
    expect(doseEvent.medicationScheduleSourceId, reminder.id);
  });

  test(
      'repeated consumption keeps one reminder and persists both Timeline events',
      () async {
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
    final active =
        items.singleWhere((item) => item.isMedicationConsumptionReminder);
    final events =
        items.where((item) => item.isMedicationConsumptionEvent).toList();
    expect(items, hasLength(4));
    expect(active.id, reminder.id);
    expect(active.actualTakenAt, secondTaken.toUtc());
    expect(events.map((event) => event.actualTakenAt).toSet(),
        <DateTime>{firstTaken.toUtc(), secondTaken.toUtc()});
    expect(
        events
            .every((event) => event.medicationScheduleSourceId == reminder.id),
        isTrue);
    expect(
        active.reminderAt, secondTaken.add(const Duration(hours: 6)).toUtc());
  });
  test('preserves fixed-first anchor through normal snapshot restore',
      () async {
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
        medicationScheduleMode:
            MedicationScheduleMode.fixedFromFirstConsumption,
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
    expect(restored.medicationScheduleMode,
        MedicationScheduleMode.fixedFromFirstConsumption);
    expect(restored.medicationNextDueAt, DateTime.utc(2026, 12, 7, 0, 37));
  });

  test(
      'deleting one dose atomically recalculates latest consumption and preserves siblings',
      () async {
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
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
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
        .deleteConsumptionRecord(
            event: latestEvent, now: DateTime(2026, 12, 20, 17));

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
    expect(
        (await repository.listNewestFirst())
            .where((item) => item.isMedicationConsumptionEvent),
        hasLength(1));
  });

  test(
      'deleting the last fixed-interval dose clears first/latest anchors but retains notification preference',
      () async {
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
    expect(firstMedicationConsumptionAt(await repository.listNewestFirst()),
        isNull);

    final reopened = JsonFileTimelineRepository(file);
    final restored = await reopened.findById(active.id);
    expect(restored?.isMedicationNotificationEnabled, isTrue);
    expect(restored?.actualTakenAt, isNull);
    expect(
        (await reopened.findById('delete-last-subject'))
            ?.isMedicationNotificationEnabled,
        isTrue);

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

  test(
      'deleting the last daily-times dose advances to the next explicit clock time',
      () async {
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

  test(
      'failed atomic dose deletion leaves event, reminder and subject snapshot unchanged',
      () async {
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

  test(
      'deleting the first fixed-from-first dose moves the anchor to the earliest remaining event',
      () async {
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
        .deleteConsumptionRecord(
            event: firstEvent, now: DateTime(2026, 12, 20, 17));

    expect(await repository.findById(firstEvent.id), isNull);
    expect(await repository.findById(remainingEvent.id), isNotNull);
    expect(updated.medicationScheduleAnchorAt, remainingTaken);
    expect(updated.actualTakenAt, remainingTaken);
    expect(updated.scheduledAt, nextDue);
    final root = await repository.findById('delete-fixed-subject');
    expect(root?.medicationScheduleAnchorAt, remainingTaken);
    expect(root?.actualTakenAt, remainingTaken);
  });

  test(
      'D-054 edits atomically recalculate first/latest anchors for every schedule mode and event position',
      () async {
    const modes = <MedicationScheduleMode>[
      MedicationScheduleMode.floatingFromLastConsumption,
      MedicationScheduleMode.fixedFromFirstConsumption,
      MedicationScheduleMode.dailyTimes,
    ];
    const targets = <String>['first', 'middle', 'latest'];
    final originalTimes = <String, DateTime>{
      'first': DateTime(2026, 12, 20, 8),
      'middle': DateTime(2026, 12, 20, 12),
      'latest': DateTime(2026, 12, 20, 16),
    };
    final editedTimes = <String, DateTime>{
      'first': DateTime(2026, 12, 20, 13, 30),
      'middle': DateTime(2026, 12, 20, 18, 30),
      'latest': DateTime(2026, 12, 20, 10, 30),
    };

    for (final mode in modes) {
      for (final target in targets) {
        for (final notificationsEnabled in <bool>[true, false]) {
          final caseId = '${mode.name}-$target-$notificationsEnabled';
          final caseFile = File('${directory.path}/$caseId.json');
          final repository = JsonFileTimelineRepository(caseFile);
          final original = originalTimes;
          final editedAt = editedTimes[target]!;
          final initialFirst =
              original.values.reduce((a, b) => a.isBefore(b) ? a : b);
          final initialLatest =
              original.values.reduce((a, b) => a.isAfter(b) ? a : b);
          final interval = const Duration(hours: 4);
          final dailyTimes = mode == MedicationScheduleMode.dailyTimes
              ? const <int>[8 * 60, 12 * 60, 16 * 60, 20 * 60]
              : const <int>[];

          final subject = TimelineItem(
            id: 'subject-$caseId',
            type: TimelineItemType.activity,
            text: 'داروی آزمون',
            createdAt: DateTime(2026, 12, 1),
            subjectType: TrackedSubjectType.medicationReminder,
            reminderKind: TimelineReminderKind.medicationConsumption,
            medicationName: 'نمونه',
            medicationAmount: 1,
            medicationUnit: 'قرص',
            medicationInterval:
                mode == MedicationScheduleMode.dailyTimes ? null : interval,
            medicationScheduleMode: mode,
            medicationScheduleAnchorAt:
                mode == MedicationScheduleMode.fixedFromFirstConsumption
                    ? initialFirst
                    : null,
            medicationNotificationsEnabled: notificationsEnabled,
            medicationDailyTimesMinutes: dailyTimes,
          );
          var active = TimelineItem(
            id: 'active-$caseId',
            parentId: subject.id,
            type: TimelineItemType.activity,
            text: 'یادآور دارو',
            createdAt: DateTime(2026, 12, 1),
            reminderKind: TimelineReminderKind.medicationConsumption,
            medicationName: 'نمونه',
            medicationAmount: 1,
            medicationUnit: 'قرص',
            medicationInterval:
                mode == MedicationScheduleMode.dailyTimes ? null : interval,
            medicationScheduleMode: mode,
            medicationScheduleAnchorAt:
                mode == MedicationScheduleMode.fixedFromFirstConsumption
                    ? initialFirst
                    : null,
            medicationNotificationsEnabled: notificationsEnabled,
            medicationDailyTimesMinutes: dailyTimes,
            actualTakenAt: initialLatest,
          );
          final initialDue = active.medicationDueAfter(
            initialLatest,
            scheduleAnchorAt: active.medicationScheduleAnchorAt,
          );
          active = TimelineItem(
            id: active.id,
            parentId: active.parentId,
            type: active.type,
            text: active.text,
            createdAt: active.createdAt,
            reminderKind: active.reminderKind,
            medicationName: active.medicationName,
            medicationAmount: active.medicationAmount,
            medicationUnit: active.medicationUnit,
            medicationInterval: active.medicationInterval,
            medicationScheduleMode: active.medicationScheduleMode,
            medicationScheduleAnchorAt: active.medicationScheduleAnchorAt,
            medicationNotificationsEnabled: notificationsEnabled,
            medicationDailyTimesMinutes: dailyTimes,
            actualTakenAt: initialLatest,
            scheduledAt: initialDue,
            reminderAt: notificationsEnabled ? initialDue : null,
          );
          final events = <String, TimelineItem>{
            for (final entry in original.entries)
              entry.key: TimelineItem(
                id: 'event-$caseId-${entry.key}',
                parentId: subject.id,
                type: TimelineItemType.activity,
                text: 'مصرف دارو',
                createdAt: entry.value,
                occurredAt: entry.value,
                reminderKind: TimelineReminderKind.medicationConsumptionEvent,
                medicationName: 'نمونه',
                medicationAmount: 1,
                medicationUnit: 'قرص',
                scheduledAt: entry.value,
                actualTakenAt: entry.value,
                medicationScheduleSourceId: active.id,
              ),
          };

          await repository.upsert(subject);
          await repository.upsert(active);
          for (final event in events.values) {
            await repository.upsert(event);
          }

          final selected = events[target]!;
          final editedScheduledAt =
              target == 'first' ? null : DateTime(2026, 12, 20, 7, 45);
          final updated = await RecordMedicationConsumption(repository)
              .updateConsumptionRecord(
            event: selected,
            scheduledAt: editedScheduledAt,
            actualTakenAt: editedAt,
            medicationAmount: 2.5,
            medicationUnit: 'میلی‌لیتر',
          );

          final persistedEvents = (await repository.listNewestFirst())
              .where((item) => item.isMedicationConsumptionEvent)
              .toList(growable: false);
          final actualTimes = persistedEvents
              .map((item) => item.actualTakenAt!)
              .toList(growable: false);
          final earliest = actualTimes.reduce((a, b) => a.isBefore(b) ? a : b);
          final latest = actualTimes.reduce((a, b) => a.isAfter(b) ? a : b);
          final expectedAnchor =
              mode == MedicationScheduleMode.fixedFromFirstConsumption
                  ? earliest
                  : null;
          final expectedDue = active.medicationDueAfter(
            latest,
            scheduleAnchorAt: expectedAnchor,
          );
          final persistedEvent = await repository.findById(selected.id);
          final persistedActive = await repository.findById(active.id);
          final persistedSubject = await repository.findById(subject.id);

          expect(updated.id, selected.id, reason: caseId);
          expect(persistedEvents, hasLength(3), reason: caseId);
          expect(persistedEvent!.actualTakenAt, editedAt.toUtc(),
              reason: caseId);
          expect(persistedEvent.occurredAt, editedAt.toUtc(), reason: caseId);
          expect(persistedEvent.scheduledAt, editedScheduledAt, reason: caseId);
          expect(persistedEvent.medicationAmount, 2.5, reason: caseId);
          expect(persistedEvent.medicationUnit, 'میلی‌لیتر', reason: caseId);
          expect(persistedEvent.parentId, subject.id, reason: caseId);
          expect(persistedEvent.medicationScheduleSourceId, active.id,
              reason: caseId);
          expect(persistedActive!.actualTakenAt, latest.toUtc(),
              reason: caseId);
          expect(persistedActive.medicationScheduleAnchorAt, expectedAnchor,
              reason: caseId);
          expect(persistedActive.scheduledAt, expectedDue, reason: caseId);
          expect(persistedActive.reminderAt,
              notificationsEnabled ? expectedDue : null,
              reason: caseId);
          expect(persistedActive.medicationNotificationsEnabled,
              notificationsEnabled,
              reason: caseId);
          expect(persistedSubject!.actualTakenAt, latest.toUtc(),
              reason: caseId);
          expect(persistedSubject.medicationScheduleAnchorAt, expectedAnchor,
              reason: caseId);
          expect(persistedSubject.scheduledAt, expectedDue, reason: caseId);
          expect(persistedSubject.reminderAt,
              notificationsEnabled ? expectedDue : null,
              reason: caseId);

          for (final entry
              in events.entries.where((entry) => entry.key != target)) {
            final sibling = await repository.findById(entry.value.id);
            expect(sibling!.actualTakenAt, entry.value.actualTakenAt,
                reason: caseId);
            expect(sibling.scheduledAt, entry.value.scheduledAt,
                reason: caseId);
            expect(sibling.medicationAmount, entry.value.medicationAmount,
                reason: caseId);
            expect(sibling.medicationUnit, entry.value.medicationUnit,
                reason: caseId);
            expect(sibling.parentId, entry.value.parentId, reason: caseId);
            expect(sibling.medicationScheduleSourceId,
                entry.value.medicationScheduleSourceId,
                reason: caseId);
          }

          final reopened = JsonFileTimelineRepository(caseFile);
          final reopenedEvent = await reopened.findById(selected.id);
          final reopenedActive = await reopened.findById(active.id);
          expect(reopenedEvent?.actualTakenAt, editedAt.toUtc(),
              reason: caseId);
          expect(reopenedActive?.actualTakenAt, latest.toUtc(), reason: caseId);
          expect(reopenedActive?.scheduledAt, expectedDue, reason: caseId);

          final snapshot = await reopened.readValidatedSnapshotBytes();
          final restored = JsonFileTimelineRepository(
            File('${directory.path}/restore-$caseId/timeline.json'),
          );
          await restored.restoreValidatedSnapshotBytes(snapshot);
          expect((await restored.findById(selected.id))?.actualTakenAt,
              editedAt.toUtc(),
              reason: caseId);
          expect(
              (await restored.findById(active.id))?.medicationScheduleAnchorAt,
              expectedAnchor,
              reason: caseId);
          expect(
              (await restored.findById(subject.id))?.scheduledAt, expectedDue,
              reason: caseId);
        }
      }
    }
  });

  test(
      'D-054 failed atomic edit leaves event, active reminder and subject byte-for-byte unchanged',
      () async {
    final planned = DateTime(2026, 12, 20, 8);
    final firstTaken = DateTime(2026, 12, 20, 8, 5);
    final latestTaken = DateTime(2026, 12, 20, 16, 10);
    final repository = JsonFileTimelineRepository(file);
    final subject = TimelineItem(
      id: 'edit-rollback-subject',
      type: TimelineItemType.activity,
      text: 'داروی آزمایشی',
      createdAt: planned,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
    );
    final active = TimelineItem(
      id: 'edit-rollback-active',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: planned,
      reminderAt: latestTaken.add(const Duration(hours: 8)),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      medicationNotificationsEnabled: true,
      scheduledAt: latestTaken.add(const Duration(hours: 8)),
      actualTakenAt: latestTaken,
    );
    final event = TimelineItem(
      id: 'edit-rollback-event',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: firstTaken,
      occurredAt: firstTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      scheduledAt: planned,
      actualTakenAt: firstTaken,
      medicationScheduleSourceId: active.id,
    );
    await repository.upsert(subject);
    await repository.upsert(active);
    await repository.upsert(event);
    final before = await repository.readValidatedSnapshotBytes();
    final failingRepository = JsonFileTimelineRepository(
      file,
      temporarySnapshotWriter: (temporaryFile, contents) async {
        throw StateError('simulated medication edit snapshot failure');
      },
    );

    await expectLater(
      RecordMedicationConsumption(failingRepository).updateConsumptionRecord(
        event: event,
        scheduledAt: DateTime(2026, 12, 20, 9),
        actualTakenAt: DateTime(2026, 12, 20, 9, 5),
        medicationAmount: 2,
        medicationUnit: 'قرص',
      ),
      throwsStateError,
    );

    expect(await repository.readValidatedSnapshotBytes(), before);
    expect(await repository.findById(event.id), isNotNull);
    expect((await repository.findById(active.id))?.actualTakenAt, latestTaken);
    expect((await repository.findById(subject.id))?.actualTakenAt, isNull);
  });
}
