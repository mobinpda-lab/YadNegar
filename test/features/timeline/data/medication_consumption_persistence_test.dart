import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory directory;
  late SqliteTimelineRepository repository;

  setUp(() async {
    directory =
        await Directory.systemTemp.createTemp('yadnegar-medication-sqlite-');
    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/timeline.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
  });

  tearDown(() async {
    await repository.close();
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
    MedicationScheduleMode mode =
        MedicationScheduleMode.floatingFromLastConsumption,
    DateTime? anchor,
    DateTime? actualTakenAt,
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
        medicationScheduleMode: mode,
        medicationScheduleAnchorAt: anchor,
        scheduledAt: scheduled,
        actualTakenAt: actualTakenAt,
      );

  Future<void> seedSubject(DateTime createdAt) => repository.upsert(
        TimelineItem(
          id: 'subject',
          type: TimelineItemType.activity,
          text: 'داروی نمونه',
          createdAt: createdAt,
          subjectType: TrackedSubjectType.medicationReminder,
        ),
      );

  test(
    'failed first-dose SQLite event insert rolls back the active reminder and event',
    () async {
      final now = DateTime(2026, 12, 30, 8);
      final subject = TimelineItem(
        id: 'subject',
        type: TimelineItemType.activity,
        text: 'داروی نمونه',
        createdAt: now,
        subjectType: TrackedSubjectType.medicationReminder,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
      );
      await repository.upsert(subject);

      final database = await databaseFactoryFfi.openDatabase(
        '${directory.path}/timeline.sqlite3',
        options: OpenDatabaseOptions(singleInstance: false),
      );
      try {
        await database.execute('''
          CREATE TRIGGER reject_first_dose_event
          BEFORE INSERT ON timeline_items
          WHEN NEW.medication_schedule_source_id IS NOT NULL
          BEGIN
            SELECT RAISE(ABORT, 'injected first-dose event failure');
          END
        ''');
      } finally {
        await database.close();
      }

      final recorder = RecordMedicationConsumption(
        repository,
        clock: () => now,
      );
      final addFollowUp = AddTimelineFollowUp(
        repository: repository,
        clock: () => now,
        idGenerator: () => 'first-dose-active-reminder',
      );
      await expectLater(
        recorder.recordFirstDose(
          addFollowUp: addFollowUp,
          subject: subject,
          actualTakenAt: now,
        ),
        throwsA(isA<DatabaseException>()),
      );

      expect(await repository.findById(subject.id), isNotNull);
      expect(await repository.findById('first-dose-active-reminder'), isNull);
      final persisted = await repository.listNewestFirst();
      expect(persisted, hasLength(1));
      expect(persisted.single.id, subject.id);
      expect(persisted.where((item) => item.isMedicationConsumptionEvent),
          isEmpty);
    },
  );

  test('keeps actual consumption state after SQLite repository re-open',
      () async {
    final scheduled = DateTime(2026, 9, 27, 8);
    final taken = DateTime(2026, 9, 27, 8, 42);
    final reminder = buildReminder(
      id: 'med-persist-1',
      scheduled: scheduled,
      interval: const Duration(hours: 6),
    );
    await seedSubject(scheduled);
    await repository.upsert(reminder);
    await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    await repository.close();
    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/timeline.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    final restored = await repository.findById(reminder.id);
    expect(restored, isNotNull);
    expect(restored!.scheduledAt, taken.add(const Duration(hours: 6)).toUtc());
    expect(restored.actualTakenAt, taken.toUtc());
    expect(restored.reminderAt, taken.add(const Duration(hours: 6)).toUtc());
    expect(restored.medicationName, 'نمونه');
    expect(restored.medicationAmount, 1);
    expect(restored.medicationUnit, 'قرص');
    final doseEvent = (await repository.listNewestFirst())
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(doseEvent.actualTakenAt, taken.toUtc());
    expect(doseEvent.medicationScheduleSourceId, reminder.id);
  });

  test(
      'preserves actual consumption and event identity through SQLite backup restore',
      () async {
    final scheduled = DateTime(2026, 9, 27, 8);
    final taken = DateTime(2026, 9, 27, 8, 42);
    final reminder = buildReminder(
      id: 'med-backup-1',
      scheduled: scheduled,
      interval: const Duration(hours: 8),
      amount: 2,
      unit: 'کپسول',
    );
    await seedSubject(scheduled);
    await repository.upsert(reminder);
    await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    final snapshot = await repository.readValidatedSnapshotBytes();
    final target = SqliteTimelineRepository(
      databasePath: '${directory.path}/restored.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    addTearDown(target.close);
    await target.initialize();
    await target.restoreValidatedSnapshotBytes(snapshot);

    final restored = await target.findById(reminder.id);
    expect(restored, isNotNull);
    expect(restored!.scheduledAt, taken.add(const Duration(hours: 8)).toUtc());
    expect(restored.actualTakenAt, taken.toUtc());
    expect(restored.reminderAt, taken.add(const Duration(hours: 8)).toUtc());
    expect(restored.medicationAmount, 2);
    expect(restored.medicationUnit, 'کپسول');
    final doseEvent = (await target.listNewestFirst())
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(doseEvent.actualTakenAt, taken.toUtc());
    expect(doseEvent.medicationScheduleSourceId, reminder.id);
  });

  test('repeated consumption keeps one reminder and persists both events',
      () async {
    final scheduled = DateTime(2026, 9, 27, 8);
    final reminder = buildReminder(
      id: 'med-single-1',
      scheduled: scheduled,
      interval: const Duration(hours: 6),
    );
    await seedSubject(scheduled);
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
      events.every((event) => event.medicationScheduleSourceId == reminder.id),
      isTrue,
    );
    expect(
        active.reminderAt, secondTaken.add(const Duration(hours: 6)).toUtc());
  });

  test(
      'deleting one dose recalculates latest consumption and preserves siblings',
      () async {
    final planned = DateTime(2026, 12, 20, 8);
    final firstTaken = DateTime.utc(2026, 12, 20, 8, 5);
    final latestTaken = DateTime.utc(2026, 12, 20, 16, 10);
    final active = buildReminder(
      id: 'delete-dose-active',
      scheduled: latestTaken.add(const Duration(hours: 8)),
      interval: const Duration(hours: 8),
      actualTakenAt: latestTaken,
    );
    final firstEvent = TimelineItem(
      id: 'delete-dose-first',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: firstTaken,
      occurredAt: firstTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      actualTakenAt: firstTaken,
      medicationScheduleSourceId: active.id,
    );
    final latestEvent = TimelineItem(
      id: 'delete-dose-latest',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: latestTaken,
      occurredAt: latestTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      actualTakenAt: latestTaken,
      medicationScheduleSourceId: active.id,
    );
    await seedSubject(planned);
    await repository.upsert(active);
    await repository.upsert(firstEvent);
    await repository.upsert(latestEvent);

    final updated =
        await RecordMedicationConsumption(repository).deleteConsumptionRecord(
      event: latestEvent,
      now: DateTime.utc(2026, 12, 20, 17),
    );
    expect(updated.id, active.id);
    expect(await repository.findById(latestEvent.id), isNull);
    expect(await repository.findById(firstEvent.id), isNotNull);
    expect(updated.actualTakenAt, firstTaken);
    expect(
        updated.scheduledAt, firstTaken.add(const Duration(hours: 8)).toUtc());
    expect(
        updated.reminderAt, firstTaken.add(const Duration(hours: 8)).toUtc());
    final events = (await repository.listNewestFirst())
        .where((item) => item.isMedicationConsumptionEvent);
    expect(events, hasLength(1));
  });

  test('preserves fixed-first schedule anchor through SQLite backup restore',
      () async {
    final planned = DateTime.utc(2026, 12, 6, 8);
    final firstTaken = DateTime.utc(2026, 12, 6, 8, 37);
    final latestTaken = DateTime.utc(2026, 12, 6, 17);
    await repository.upsert(
      TimelineItem(
        id: 'fixed-anchor-subject',
        type: TimelineItemType.note,
        text: 'موضوع دارو',
        createdAt: planned,
        subjectType: TrackedSubjectType.medicationReminder,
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
    await repository.upsert(active);
    await repository.upsert(
      TimelineItem(
        id: 'fixed-anchor-dose',
        parentId: 'fixed-anchor-subject',
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: firstTaken,
        occurredAt: firstTaken,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        scheduledAt: planned,
        actualTakenAt: firstTaken,
        medicationScheduleSourceId: active.id,
      ),
    );

    final snapshot = await repository.readValidatedSnapshotBytes();
    final target = SqliteTimelineRepository(
      databasePath: '${directory.path}/fixed-anchor-restored.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    addTearDown(target.close);
    await target.initialize();
    await target.restoreValidatedSnapshotBytes(snapshot);

    final restored = await target.findById(active.id);
    expect(restored, isNotNull);
    expect(restored!.medicationScheduleAnchorAt, firstTaken);
    expect(restored.medicationScheduleMode,
        MedicationScheduleMode.fixedFromFirstConsumption);
    expect(restored.medicationNextDueAt, DateTime.utc(2026, 12, 7, 0, 37));
  });

  test(
    'deleting the last fixed-interval dose clears anchors and preserves notification preference',
    () async {
      final planned = DateTime(2026, 12, 20, 8);
      final taken = DateTime(2026, 12, 20, 8, 15);
      final nextDue = taken.add(const Duration(hours: 8));
      await seedSubject(planned);
      final active = TimelineItem(
        id: 'delete-last-active',
        parentId: 'subject',
        type: TimelineItemType.activity,
        text: 'یادآور دارو',
        createdAt: planned,
        reminderAt: nextDue,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.fixedFromFirstConsumption,
        medicationScheduleAnchorAt: taken,
        medicationNotificationsEnabled: true,
        scheduledAt: nextDue,
        actualTakenAt: taken,
      );
      final event = TimelineItem(
        id: 'delete-last-event',
        parentId: 'subject',
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: taken,
        occurredAt: taken,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        actualTakenAt: taken,
        medicationScheduleSourceId: active.id,
      );
      await repository.upsert(active);
      await repository.upsert(event);

      final updated =
          await RecordMedicationConsumption(repository).deleteConsumptionRecord(
        event: event,
        now: DateTime.utc(2026, 12, 20, 9),
      );
      expect(await repository.findById(event.id), isNull);
      expect(updated.actualTakenAt, isNull);
      expect(updated.medicationScheduleAnchorAt, isNull);
      expect(updated.scheduledAt, isNull);
      expect(updated.reminderAt, isNull);
      expect(updated.isMedicationNotificationEnabled, isTrue);

      await repository.close();
      repository = SqliteTimelineRepository(
        databasePath: '${directory.path}/timeline.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      final reopened = await repository.findById(active.id);
      expect(reopened?.actualTakenAt, isNull);
      expect(reopened?.medicationScheduleAnchorAt, isNull);
      expect(reopened?.isMedicationNotificationEnabled, isTrue);
      final snapshot = await repository.readValidatedSnapshotBytes();
      final restored = SqliteTimelineRepository(
        databasePath: '${directory.path}/delete-last-restored.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      addTearDown(restored.close);
      await restored.initialize();
      await restored.restoreValidatedSnapshotBytes(snapshot);
      final backupRestored = await restored.findById(active.id);
      expect(backupRestored?.actualTakenAt, isNull);
      expect(backupRestored?.medicationScheduleAnchorAt, isNull);
      expect(backupRestored?.isMedicationNotificationEnabled, isTrue);
    },
  );

  test(
    'deleting the last daily-times dose advances to the next explicit clock time',
    () async {
      final planned = DateTime(2026, 12, 20, 8);
      final taken = DateTime(2026, 12, 20, 8);
      await seedSubject(planned);
      final active = TimelineItem(
        id: 'delete-daily-active',
        parentId: 'subject',
        type: TimelineItemType.activity,
        text: 'یادآور دارو',
        createdAt: planned,
        reminderAt: DateTime(2026, 12, 20, 12),
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const <int>[480, 720, 1200],
        medicationNotificationsEnabled: true,
        scheduledAt: DateTime(2026, 12, 20, 12),
        actualTakenAt: taken,
      );
      final event = TimelineItem(
        id: 'delete-daily-event',
        parentId: 'subject',
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: taken,
        occurredAt: taken,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        scheduledAt: taken,
        actualTakenAt: taken,
        medicationScheduleSourceId: active.id,
      );
      await repository.upsert(active);
      await repository.upsert(event);

      final updated =
          await RecordMedicationConsumption(repository).deleteConsumptionRecord(
        event: event,
        now: DateTime.utc(2026, 12, 20, 9),
      );
      expect(updated.actualTakenAt, isNull);
      expect(updated.medicationScheduleAnchorAt, isNull);
      expect(updated.scheduledAt, DateTime(2026, 12, 20, 12));
      expect(updated.reminderAt, DateTime(2026, 12, 20, 12));
      expect(updated.isMedicationNotificationEnabled, isTrue);
    },
  );

  test(
    'deleting the first fixed-from-first dose moves the anchor to the earliest remaining event',
    () async {
      final planned = DateTime(2026, 12, 20, 8);
      final firstTaken = DateTime(2026, 12, 20, 8, 10);
      final remainingTaken = DateTime(2026, 12, 20, 16, 20);
      final nextDue = remainingTaken.add(const Duration(hours: 8));
      await seedSubject(planned);
      final active = buildReminder(
        id: 'delete-fixed-active',
        scheduled: nextDue,
        interval: const Duration(hours: 8),
        mode: MedicationScheduleMode.fixedFromFirstConsumption,
        anchor: firstTaken,
        actualTakenAt: remainingTaken,
      );
      final firstEvent = TimelineItem(
        id: 'delete-fixed-first',
        parentId: 'subject',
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
        parentId: 'subject',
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

      final updated =
          await RecordMedicationConsumption(repository).deleteConsumptionRecord(
        event: firstEvent,
        now: DateTime.utc(2026, 12, 20, 17),
      );
      expect(await repository.findById(firstEvent.id), isNull);
      expect(await repository.findById(remainingEvent.id), isNotNull);
      expect(updated.medicationScheduleAnchorAt, remainingTaken);
      expect(updated.actualTakenAt, remainingTaken);
      expect(updated.scheduledAt, nextDue);
    },
  );

  test(
    'failed atomic dose deletion leaves event, reminder and subject unchanged in SQLite',
    () async {
      final planned = DateTime(2026, 12, 20, 8);
      final taken = DateTime.utc(2026, 12, 20, 8, 5);
      await seedSubject(planned);
      final active = buildReminder(
        id: 'delete-rollback-active',
        scheduled: taken.add(const Duration(hours: 8)),
        interval: const Duration(hours: 8),
        actualTakenAt: taken,
      );
      final event = TimelineItem(
        id: 'delete-rollback-event',
        parentId: 'subject',
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: taken,
        occurredAt: taken,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        actualTakenAt: taken,
        medicationScheduleSourceId: active.id,
      );
      await repository.upsert(active);
      await repository.upsert(event);
      final database = await databaseFactoryFfi.openDatabase(
        '${directory.path}/timeline.sqlite3',
        options: OpenDatabaseOptions(singleInstance: false),
      );
      try {
        await database.execute('''
          CREATE TRIGGER reject_dose_delete
          BEFORE DELETE ON timeline_items
          WHEN OLD.id = 'delete-rollback-event'
          BEGIN SELECT RAISE(ABORT, 'simulated dose delete failure'); END
        ''');
      } finally {
        await database.close();
      }

      await expectLater(
        RecordMedicationConsumption(repository).deleteConsumptionRecord(
          event: event,
          now: DateTime.utc(2026, 12, 20, 9),
        ),
        throwsA(isA<DatabaseException>()),
      );
      expect(await repository.findById(event.id), isNotNull);
      expect(
          (await repository.findById(active.id))?.actualTakenAt, taken.toUtc());
      expect((await repository.findById('subject'))?.actualTakenAt, isNull);
    },
  );

  test(
    'failed atomic medication edit leaves event, reminder and subject unchanged in SQLite',
    () async {
      final planned = DateTime(2026, 12, 20, 8);
      final firstTaken = DateTime.utc(2026, 12, 20, 8, 5);
      final latestTaken = DateTime.utc(2026, 12, 20, 16, 10);
      await seedSubject(planned);
      final active = buildReminder(
        id: 'edit-rollback-active',
        scheduled: latestTaken.add(const Duration(hours: 8)),
        interval: const Duration(hours: 8),
        actualTakenAt: latestTaken,
      );
      final event = TimelineItem(
        id: 'edit-rollback-event',
        parentId: 'subject',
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
      await repository.upsert(active);
      await repository.upsert(event);
      final database = await databaseFactoryFfi.openDatabase(
        '${directory.path}/timeline.sqlite3',
        options: OpenDatabaseOptions(singleInstance: false),
      );
      try {
        await database.execute('''
          CREATE TRIGGER reject_dose_edit
          BEFORE UPDATE ON timeline_items
          WHEN OLD.id = 'edit-rollback-event'
          BEGIN SELECT RAISE(ABORT, 'simulated dose edit failure'); END
        ''');
      } finally {
        await database.close();
      }

      await expectLater(
        RecordMedicationConsumption(repository).updateConsumptionRecord(
          event: event,
          scheduledAt: DateTime(2026, 12, 20, 9),
          actualTakenAt: DateTime(2026, 12, 20, 9, 5),
          medicationAmount: 2,
          medicationUnit: 'قرص',
        ),
        throwsA(isA<DatabaseException>()),
      );
      final unchanged = await repository.findById(event.id);
      expect(unchanged?.actualTakenAt, firstTaken.toUtc());
      expect(unchanged?.scheduledAt, planned);
      expect(unchanged?.medicationAmount, 1);
      expect((await repository.findById(active.id))?.actualTakenAt,
          latestTaken.toUtc());
      expect((await repository.findById('subject'))?.actualTakenAt, isNull);
    },
  );

  test(
      'D-054 edits recalculate first/latest anchors across SQLite schedule modes and event positions',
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
          final casePath = '${directory.path}/$caseId.sqlite3';
          final caseRepository = SqliteTimelineRepository(
            databasePath: casePath,
            databaseFactory: databaseFactoryFfi,
          );
          await caseRepository.initialize();
          addTearDown(caseRepository.close);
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

          await caseRepository.upsert(subject);
          await caseRepository.upsert(active);
          for (final event in events.values) {
            await caseRepository.upsert(event);
          }

          final selected = events[target]!;
          final editedScheduledAt =
              target == 'first' ? null : DateTime(2026, 12, 20, 7, 45);
          final updated = await RecordMedicationConsumption(caseRepository)
              .updateConsumptionRecord(
            event: selected,
            scheduledAt: editedScheduledAt,
            actualTakenAt: editedAt,
            medicationAmount: 2.5,
            medicationUnit: 'میلی‌لیتر',
          );

          final persistedEvents = (await caseRepository.listNewestFirst())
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
          final persistedEvent = await caseRepository.findById(selected.id);
          final persistedActive = await caseRepository.findById(active.id);
          final persistedSubject = await caseRepository.findById(subject.id);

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
          expect(persistedActive!.actualTakenAt, latest, reason: caseId);
          expect(persistedActive.medicationScheduleAnchorAt, expectedAnchor,
              reason: caseId);
          expect(persistedActive.scheduledAt, expectedDue, reason: caseId);
          expect(persistedActive.reminderAt,
              notificationsEnabled ? expectedDue : null,
              reason: caseId);
          expect(persistedActive.medicationNotificationsEnabled,
              notificationsEnabled,
              reason: caseId);
          expect(persistedSubject!.actualTakenAt, latest, reason: caseId);
          expect(persistedSubject.medicationScheduleAnchorAt, expectedAnchor,
              reason: caseId);
          expect(persistedSubject.scheduledAt, expectedDue, reason: caseId);
          expect(persistedSubject.reminderAt,
              notificationsEnabled ? expectedDue : null,
              reason: caseId);

          for (final entry
              in events.entries.where((entry) => entry.key != target)) {
            final sibling = await caseRepository.findById(entry.value.id);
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

          await caseRepository.close();
          final reopened = SqliteTimelineRepository(
            databasePath: casePath,
            databaseFactory: databaseFactoryFfi,
          );
          await reopened.initialize();
          addTearDown(reopened.close);
          final reopenedEvent = await reopened.findById(selected.id);
          final reopenedActive = await reopened.findById(active.id);
          expect(reopenedEvent?.actualTakenAt, editedAt.toUtc(),
              reason: caseId);
          expect(reopenedActive?.actualTakenAt, latest, reason: caseId);
          expect(reopenedActive?.scheduledAt, expectedDue, reason: caseId);

          final snapshot = await reopened.readValidatedSnapshotBytes();
          final restored = SqliteTimelineRepository(
            databasePath: '${directory.path}/restore-$caseId.sqlite3',
            databaseFactory: databaseFactoryFfi,
          );
          await restored.initialize();
          addTearDown(restored.close);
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
}
