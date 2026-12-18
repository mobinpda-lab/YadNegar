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

}
