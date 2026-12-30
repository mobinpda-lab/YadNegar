import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory directory;
  late SqliteTimelineRepository repository;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('yadnegar-medication-sqlite-');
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

  test('preserves actual consumption and event identity through SQLite backup restore',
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
    expect(active.reminderAt, secondTaken.add(const Duration(hours: 6)).toUtc());
  });

  test('deleting one dose recalculates latest consumption and preserves siblings',
      () async {
    final planned = DateTime(2026, 12, 20, 8);
    final firstTaken = DateTime(2026, 12, 20, 8, 5);
    final latestTaken = DateTime(2026, 12, 20, 16, 10);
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

    final updated = await RecordMedicationConsumption(repository)
        .deleteConsumptionRecord(
      event: latestEvent,
      now: DateTime(2026, 12, 20, 17),
    );
    expect(updated.id, active.id);
    expect(await repository.findById(latestEvent.id), isNull);
    expect(await repository.findById(firstEvent.id), isNotNull);
    expect(updated.actualTakenAt, firstTaken.toUtc());
    expect(updated.scheduledAt, firstTaken.add(const Duration(hours: 8)).toUtc());
    expect(updated.reminderAt, firstTaken.add(const Duration(hours: 8)).toUtc());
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
}
