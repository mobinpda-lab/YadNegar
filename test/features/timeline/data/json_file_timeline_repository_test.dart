import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/medication_consumption_timing.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';

void main() {
  late Directory tempDirectory;
  late File storageFile;
  late File temporaryFile;
  late File backupFile;
  late JsonFileTimelineRepository repository;

  TimelineItem buildItem({String text = 'اولین یادداشت'}) => TimelineItem(
        id: 'note-1',
        type: TimelineItemType.note,
        text: text,
        createdAt: DateTime.utc(2026, 8, 26, 10),
      );

  setUp(() async {
    tempDirectory =
        await Directory.systemTemp.createTemp('yadnegar_timeline_test_');
    storageFile = File('${tempDirectory.path}/timeline.json');
    temporaryFile = File('${storageFile.path}.tmp');
    backupFile = File('${storageFile.path}.bak');
    repository = JsonFileTimelineRepository(storageFile);
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test(
      'D-054 edits the same consumption event and atomically reconciles active reminder and subject',
      () async {
    final now = DateTime.utc(2026, 12, 14, 8);
    final root = TimelineItem(
      id: 'd054-root',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      text: 'داروی آزمایشی',
      createdAt: now,
      medicationName: 'داروی آزمایشی',
      reminderAt: DateTime.utc(2026, 12, 14, 16),
      reminderKind: TimelineReminderKind.medicationConsumption,
    );
    final active = TimelineItem(
      id: 'd054-active',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: now,
      reminderAt: DateTime.utc(2026, 12, 14, 20, 5),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی آزمایشی',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      scheduledAt: DateTime.utc(2026, 12, 14, 20, 5),
      actualTakenAt: DateTime.utc(2026, 12, 14, 12, 5),
    );
    final event = TimelineItem(
      id: 'd054-event',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: now,
      occurredAt: DateTime.utc(2026, 12, 14, 8, 5),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'داروی آزمایشی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      scheduledAt: DateTime.utc(2026, 12, 14, 8),
      actualTakenAt: DateTime.utc(2026, 12, 14, 8, 5),
      medicationScheduleSourceId: active.id,
    );
    final sibling = TimelineItem(
      id: 'd054-sibling-event',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: DateTime.utc(2026, 12, 14, 12, 5),
      occurredAt: DateTime.utc(2026, 12, 14, 12, 5),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'داروی آزمایشی',
      scheduledAt: DateTime.utc(2026, 12, 14, 12),
      actualTakenAt: DateTime.utc(2026, 12, 14, 12, 5),
      medicationScheduleSourceId: active.id,
    );
    await repository.upsert(root);
    await repository.upsert(active);
    await repository.upsert(event);
    await repository.upsert(sibling);

    final editedAt = DateTime.utc(2026, 12, 14, 8, 30);
    final updated =
        await RecordMedicationConsumption(repository).updateConsumptionRecord(
      event: event,
      scheduledAt: DateTime.utc(2026, 12, 14, 8, 15),
      actualTakenAt: editedAt,
      medicationAmount: 2,
      medicationUnit: 'قرص',
    );

    expect(updated.id, event.id);
    expect(updated.parentId, root.id);
    expect(updated.medicationScheduleSourceId, active.id);
    expect(updated.scheduledAt, DateTime.utc(2026, 12, 14, 8, 15));
    expect(updated.actualTakenAt, editedAt);
    expect(updated.medicationAmount, 2);
    expect(updated.medicationUnit, 'قرص');
    final reopened = JsonFileTimelineRepository(storageFile);
    final storedEvents = (await reopened.listNewestFirst())
        .where((item) => item.isMedicationConsumptionEvent)
        .toList();
    expect(storedEvents, hasLength(2));
    expect(storedEvents.map((item) => item.id).toSet(), {event.id, sibling.id});
    final storedSibling = await reopened.findById(sibling.id);
    expect(storedSibling!.actualTakenAt, sibling.actualTakenAt);
    final storedActive = await reopened.findById(active.id);
    expect(storedActive!.actualTakenAt, sibling.actualTakenAt);
    expect(storedActive.scheduledAt, DateTime.utc(2026, 12, 14, 20, 5));
    expect(storedActive.reminderAt, DateTime.utc(2026, 12, 14, 20, 5));
    final storedRoot = await reopened.findById(root.id);
    expect(storedRoot!.reminderAt, storedActive.reminderAt);
  });

  test(
      'D-054 recalculates fixed-from-first anchor when the earliest event is edited and preserves siblings',
      () async {
    final now = DateTime.utc(2026, 12, 14, 8);
    final firstTaken = now;
    final latestTaken = DateTime.utc(2026, 12, 14, 16, 10);
    final root = TimelineItem(
      id: 'd054-fixed-root',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      text: 'داروی ثابت',
      createdAt: now,
      reminderAt: DateTime.utc(2026, 12, 15),
      reminderKind: TimelineReminderKind.medicationConsumption,
    );
    final active = TimelineItem(
      id: 'd054-fixed-active',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: now,
      reminderAt: DateTime.utc(2026, 12, 15),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی ثابت',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: firstTaken,
      scheduledAt: DateTime.utc(2026, 12, 15),
      actualTakenAt: latestTaken,
    );
    TimelineItem event({
      required String id,
      required DateTime takenAt,
      required DateTime plannedAt,
    }) =>
        TimelineItem(
          id: id,
          parentId: root.id,
          type: TimelineItemType.activity,
          text: 'مصرف دارو',
          createdAt: takenAt,
          occurredAt: takenAt,
          reminderKind: TimelineReminderKind.medicationConsumptionEvent,
          medicationName: 'داروی ثابت',
          scheduledAt: plannedAt,
          actualTakenAt: takenAt,
          medicationScheduleSourceId: active.id,
        );
    final firstEvent = event(
      id: 'd054-fixed-first',
      takenAt: firstTaken,
      plannedAt: firstTaken,
    );
    final latestEvent = event(
      id: 'd054-fixed-latest',
      takenAt: latestTaken,
      plannedAt: DateTime.utc(2026, 12, 14, 16),
    );
    final ordinaryFollowUp = TimelineItem(
      id: 'd054-fixed-follow-up',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'تماس با پزشک',
      createdAt: now,
      occurredAt: DateTime.utc(2026, 12, 14, 12),
    );
    await repository.upsert(root);
    await repository.upsert(active);
    await repository.upsert(firstEvent);
    await repository.upsert(latestEvent);
    await repository.upsert(ordinaryFollowUp);

    final updated =
        await RecordMedicationConsumption(repository).updateConsumptionRecord(
      event: firstEvent,
      scheduledAt: DateTime.utc(2026, 12, 14, 8, 30),
      actualTakenAt: DateTime.utc(2026, 12, 14, 9),
      medicationAmount: null,
      medicationUnit: null,
    );

    expect(updated.id, firstEvent.id);
    expect(updated.parentId, root.id);
    expect(updated.medicationScheduleSourceId, active.id);
    expect(updated.actualTakenAt, DateTime.utc(2026, 12, 14, 9));
    final storedActive = (await repository.findById(active.id))!;
    expect(
        storedActive.medicationScheduleAnchorAt, DateTime.utc(2026, 12, 14, 9));
    expect(storedActive.actualTakenAt, latestTaken);
    expect(storedActive.scheduledAt, DateTime.utc(2026, 12, 14, 17));
    expect(storedActive.reminderAt, DateTime.utc(2026, 12, 14, 17));
    expect((await repository.findById(root.id))!.reminderAt,
        storedActive.reminderAt);
    expect((await repository.findById(latestEvent.id))!.actualTakenAt,
        latestTaken);
    expect((await repository.findById(ordinaryFollowUp.id))!.text,
        ordinaryFollowUp.text);
    final allEvents = (await repository.listNewestFirst())
        .where((item) => item.isMedicationConsumptionEvent)
        .toList();
    expect(allEvents, hasLength(2));
    expect(allEvents.map((item) => item.id).toSet(),
        {firstEvent.id, latestEvent.id});
  });

  test(
      'D-054 recalculates daily-times next dose when the latest event is edited',
      () async {
    final now = DateTime.utc(2026, 12, 14, 8);
    final root = TimelineItem(
      id: 'd054-daily-root',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      text: 'داروی روزانه',
      createdAt: now,
      reminderAt: DateTime.utc(2026, 12, 14, 22),
      reminderKind: TimelineReminderKind.medicationConsumption,
    );
    final active = TimelineItem(
      id: 'd054-daily-active',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'یادآور روزانه',
      createdAt: now,
      reminderAt: DateTime.utc(2026, 12, 14, 22),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی روزانه',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [480, 840, 1320],
      scheduledAt: DateTime.utc(2026, 12, 14, 22),
      actualTakenAt: DateTime.utc(2026, 12, 14, 18),
    );
    TimelineItem event(String id, DateTime takenAt, DateTime plannedAt) =>
        TimelineItem(
          id: id,
          parentId: root.id,
          type: TimelineItemType.activity,
          text: 'مصرف دارو',
          createdAt: takenAt,
          occurredAt: takenAt,
          reminderKind: TimelineReminderKind.medicationConsumptionEvent,
          medicationName: 'داروی روزانه',
          scheduledAt: plannedAt,
          actualTakenAt: takenAt,
          medicationScheduleSourceId: active.id,
        );
    final earlier = event(
      'd054-daily-earlier',
      DateTime.utc(2026, 12, 14, 14, 5),
      DateTime.utc(2026, 12, 14, 14),
    );
    final latest = event(
      'd054-daily-latest',
      DateTime.utc(2026, 12, 14, 18),
      DateTime.utc(2026, 12, 14, 17),
    );
    await repository.upsert(root);
    await repository.upsert(active);
    await repository.upsert(earlier);
    await repository.upsert(latest);

    await RecordMedicationConsumption(repository).updateConsumptionRecord(
      event: latest,
      scheduledAt: DateTime.utc(2026, 12, 14, 22),
      actualTakenAt: DateTime.utc(2026, 12, 14, 23),
      medicationAmount: 1,
      medicationUnit: 'قرص',
    );

    final storedActive = (await repository.findById(active.id))!;
    expect(
        storedActive.medicationScheduleMode, MedicationScheduleMode.dailyTimes);
    expect(storedActive.medicationDailyTimesMinutes, [480, 840, 1320]);
    expect(storedActive.actualTakenAt, DateTime.utc(2026, 12, 14, 23));
    expect(storedActive.scheduledAt, DateTime(2026, 12, 15, 8));
    expect(storedActive.reminderAt, DateTime(2026, 12, 15, 8));
    expect((await repository.findById(root.id))!.reminderAt,
        storedActive.reminderAt);
    expect((await repository.findById(earlier.id))!.actualTakenAt,
        earlier.actualTakenAt);
    expect(
      (await repository.listNewestFirst())
          .where((item) => item.isMedicationConsumptionEvent),
      hasLength(2),
    );
  });

  test(
      'D-054 failed edit snapshot write leaves event, active reminder and subject unchanged',
      () async {
    final now = DateTime.utc(2026, 12, 14, 8);
    final root = TimelineItem(
      id: 'd054-rollback-root',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      text: 'داروی بازگشت امن',
      createdAt: now,
      reminderAt: DateTime.utc(2026, 12, 14, 16),
      reminderKind: TimelineReminderKind.medicationConsumption,
    );
    final active = TimelineItem(
      id: 'd054-rollback-active',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: now,
      reminderAt: DateTime.utc(2026, 12, 14, 16),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی بازگشت امن',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: DateTime.utc(2026, 12, 14, 16),
      actualTakenAt: DateTime.utc(2026, 12, 14, 8, 5),
    );
    final event = TimelineItem(
      id: 'd054-rollback-event',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: now,
      occurredAt: DateTime.utc(2026, 12, 14, 8, 5),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'داروی بازگشت امن',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      scheduledAt: now,
      actualTakenAt: DateTime.utc(2026, 12, 14, 8, 5),
      medicationScheduleSourceId: active.id,
    );
    await repository.upsert(root);
    await repository.upsert(active);
    await repository.upsert(event);
    final failingRepository = JsonFileTimelineRepository(
      storageFile,
      temporarySnapshotWriter: (file, contents) async {
        throw FileSystemException(
            'Injected D-054 edit write failure', file.path);
      },
    );

    await expectLater(
      RecordMedicationConsumption(failingRepository).updateConsumptionRecord(
        event: event,
        scheduledAt: DateTime.utc(2026, 12, 14, 9),
        actualTakenAt: DateTime.utc(2026, 12, 14, 9, 5),
        medicationAmount: 2,
        medicationUnit: 'قرص',
      ),
      throwsA(isA<FileSystemException>()),
    );

    final reopened = JsonFileTimelineRepository(storageFile);
    final storedEvent = (await reopened.findById(event.id))!;
    final storedActive = (await reopened.findById(active.id))!;
    final storedRoot = (await reopened.findById(root.id))!;
    expect(storedEvent.actualTakenAt, event.actualTakenAt);
    expect(storedEvent.scheduledAt, event.scheduledAt);
    expect(storedEvent.medicationAmount, event.medicationAmount);
    expect(storedActive.actualTakenAt, active.actualTakenAt);
    expect(storedActive.scheduledAt, active.scheduledAt);
    expect(storedActive.reminderAt, active.reminderAt);
    expect(storedRoot.reminderAt, root.reminderAt);
    expect(
      (await reopened.listNewestFirst())
          .where((item) => item.isMedicationConsumptionEvent),
      hasLength(1),
    );
  });

  test(
      'first-dose insert is atomic and idempotent under concurrent confirmation',
      () async {
    final now = DateTime.utc(2026, 12, 13, 8);
    final root = TimelineItem(
      id: 'med-root-atomic',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      text: 'داروی آزمایشی',
      createdAt: now,
      medicationName: 'داروی آزمایشی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      reminderAt: now,
      reminderKind: TimelineReminderKind.medicationConsumption,
    );
    await repository.upsert(root);
    final actual = now.add(const Duration(minutes: 5));
    TimelineItem draft(String id) => TimelineItem(
          id: id,
          parentId: root.id,
          type: TimelineItemType.activity,
          text: 'مصرف کردم',
          createdAt: now,
          occurredAt: actual,
          reminderAt: root.reminderAt,
          reminderKind: TimelineReminderKind.medicationConsumption,
          medicationName: root.medicationName,
          medicationAmount: root.medicationAmount,
          medicationUnit: root.medicationUnit,
          medicationInterval: root.medicationInterval,
          scheduledAt: null,
        );
    Future<TimelineItem> commit(String id) =>
        repository.createAndRecordFirstMedicationConsumption(
          item: draft(id),
          actualTakenAt: actual,
          finalize: RecordMedicationConsumption.updatedAfterConsumption,
          createEvent: (reminder, takenAt) => TimelineItem(
            id: 'medication-dose-${reminder.parentId}-dose-${takenAt.toUtc().microsecondsSinceEpoch}',
            parentId: reminder.parentId,
            type: TimelineItemType.activity,
            text: 'مصرف دارو',
            createdAt: takenAt,
            occurredAt: takenAt,
            reminderKind: TimelineReminderKind.medicationConsumptionEvent,
            medicationName: reminder.medicationName ?? reminder.text,
            medicationAmount: reminder.medicationAmount,
            medicationUnit: reminder.medicationUnit,
            scheduledAt: reminder.scheduledAt,
            actualTakenAt: takenAt,
            medicationScheduleSourceId: reminder.id,
          ),
        );

    final results = await Future.wait(<Future<TimelineItem>>[
      commit('med-dose-a'),
      commit('med-dose-b'),
    ]);
    expect(results[0].id, results[1].id);
    expect(results.first.actualTakenAt, actual);
    expect(results.first.scheduledAt,
        now.add(const Duration(hours: 8, minutes: 5)));
    final storedEvents = (await repository.listNewestFirst())
        .where((entry) => entry.isMedicationConsumptionEvent)
        .toList();
    expect(storedEvents, hasLength(1));
    expect(storedEvents.single.scheduledAt, isNull);
    final children = (await repository.listNewestFirst())
        .where((item) => item.parentId == root.id)
        .toList();
    expect(children, hasLength(2));
  });

  test('failed first-dose snapshot write leaves no partial medication child',
      () async {
    final now = DateTime.utc(2026, 12, 13, 8);
    final root = TimelineItem(
      id: 'med-root-failure',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      text: 'داروی آزمایشی',
      createdAt: now,
      medicationName: 'داروی آزمایشی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      reminderAt: now,
      reminderKind: TimelineReminderKind.medicationConsumption,
    );
    await repository.upsert(root);
    final failingRepository = JsonFileTimelineRepository(
      storageFile,
      temporarySnapshotWriter: (file, contents) async {
        throw FileSystemException('Injected snapshot write failure', file.path);
      },
    );
    final actual = now.add(const Duration(minutes: 5));
    final draft = TimelineItem(
      id: 'med-dose-failure',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: now,
      occurredAt: actual,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: root.medicationName,
      medicationAmount: root.medicationAmount,
      medicationUnit: root.medicationUnit,
      medicationInterval: root.medicationInterval,
    );

    await expectLater(
      failingRepository.createAndRecordFirstMedicationConsumption(
        item: draft,
        actualTakenAt: actual,
        finalize: RecordMedicationConsumption.updatedAfterConsumption,
        createEvent: (reminder, takenAt) => TimelineItem(
          id: 'medication-dose-${reminder.parentId}-dose-${takenAt.toUtc().microsecondsSinceEpoch}',
          parentId: reminder.parentId,
          type: TimelineItemType.activity,
          text: 'مصرف دارو',
          createdAt: takenAt,
          occurredAt: takenAt,
          reminderKind: TimelineReminderKind.medicationConsumptionEvent,
          medicationName: reminder.medicationName ?? reminder.text,
          medicationAmount: reminder.medicationAmount,
          medicationUnit: reminder.medicationUnit,
          scheduledAt: reminder.scheduledAt,
          actualTakenAt: takenAt,
          medicationScheduleSourceId: reminder.id,
        ),
      ),
      throwsA(isA<FileSystemException>()),
    );
    final reopened = JsonFileTimelineRepository(storageFile);
    expect(await reopened.findById(draft.id), isNull);
    expect(
      (await reopened.listNewestFirst())
          .where((item) => item.parentId == root.id),
      isEmpty,
    );
  });

  test(
      'migrates every supported schema version through canonical v19 and survives reopen',
      () async {
    for (var version = 1;
        version <= JsonFileTimelineRepository.schemaVersion;
        version++) {
      final legacyFile = File('${tempDirectory.path}/schema-v$version.json');
      final item = <String, Object?>{
        'id': 'legacy-note-$version',
        'type': 'note',
        'text': 'یادداشت نسخه $version',
        'createdAt': DateTime.utc(2026, 8, 26, 10).toIso8601String(),
        'occurredAt': null,
      };
      if (version >= 2) item['reminderAt'] = null;
      if (version >= 3) item['reminderRecurrence'] = 'none';
      if (version >= 4) item['parentId'] = null;
      if (version >= 5) item['description'] = null;
      if (version >= 6) item['projectId'] = null;
      if (version >= 7) item['nextActionAt'] = null;
      if (version >= 8) {
        item['categoryId'] = null;
        item['tagIds'] = <String>[];
      }
      if (version >= 9) {
        item['reminderKind'] = 'standard';
        item['medicationName'] = null;
        item['medicationAmount'] = null;
        item['medicationUnit'] = null;
        item['medicationIntervalMs'] = null;
        item['scheduledAt'] = null;
        item['actualTakenAt'] = null;
      }
      if (version >= 10) item['followUpStatus'] = 'open';
      if (version >= 11) item['medicationConsumptionHistory'] = <Object>[];
      if (version >= 13) item['subjectType'] = 'note';
      if (version >= 14) {
        item['medicationScheduleMode'] = null;
        item['medicationDailyTimesMinutes'] = <int>[];
      }
      if (version >= 16) item['priority'] = 'p3';

      final snapshot = <String, Object?>{
        'schemaVersion': version,
        'items': <Object?>[item],
        if (version >= 6) 'projects': <Object>[],
        if (version >= 8) 'categories': <Object>[],
        if (version >= 8) 'tags': <Object>[],
      };
      await legacyFile.writeAsString(jsonEncode(snapshot), flush: true);

      final legacyRepository = JsonFileTimelineRepository(legacyFile);
      final migrated = await legacyRepository.findById('legacy-note-$version');
      expect(migrated, isNotNull,
          reason: 'schema v$version must remain readable');
      expect(migrated!.text, 'یادداشت نسخه $version');
      expect(migrated.medicationConsumptionHistory, isEmpty);
      expect(migrated.rootSubjectType, TrackedSubjectType.note);

      // The next successful write upgrades the snapshot to the current schema.
      await legacyRepository.upsert(migrated);
      final upgraded =
          jsonDecode(await legacyFile.readAsString()) as Map<String, dynamic>;
      expect(
        upgraded['schemaVersion'],
        JsonFileTimelineRepository.schemaVersion,
        reason: 'schema v$version must upgrade to the canonical schema',
      );

      final reopened = JsonFileTimelineRepository(legacyFile);
      final reloaded = await reopened.findById('legacy-note-$version');
      expect(reloaded, isNotNull,
          reason: 'upgraded schema v$version must survive reopen');
      expect(reloaded!.text, 'یادداشت نسخه $version');
      expect(reloaded.rootSubjectType, TrackedSubjectType.note);
      expect(reloaded.medicationConsumptionHistory, isEmpty);
    }
  });

  test('persists an item and reloads it from disk', () async {
    final item = buildItem();

    await repository.upsert(item);

    final reloadedRepository = JsonFileTimelineRepository(storageFile);
    final stored = await reloadedRepository.findById('note-1');

    expect(stored, isNotNull);
    expect(stored!.id, item.id);
    expect(stored.type, TimelineItemType.note);
    expect(stored.text, 'اولین یادداشت');
    expect(stored.createdAt, item.createdAt);
    expect(stored.occurredAt, isNull);
    expect(stored.rootSubjectType, TrackedSubjectType.note);
  });

  test('legacy priority is ignored on save/reopen/backup and restore',
      () async {
    final root = TimelineItem(
      id: 'legacy-priority-root',
      type: TimelineItemType.activity,
      text: 'موضوع قدیمی',
      createdAt: DateTime.utc(2026, 12, 16, 8),
      subjectType: TrackedSubjectType.followUp,
    );
    await repository.upsert(root);
    final reopened = JsonFileTimelineRepository(storageFile);

    final bytes = await reopened.readValidatedSnapshotBytes();
    final payload = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    final items =
        (payload['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    final rootJson = items.singleWhere((item) => item['id'] == root.id);
    expect(rootJson.containsKey('priority'), isFalse);
    rootJson['priority'] = 'unknown-retired-value';

    final restored = JsonFileTimelineRepository(
      File('${tempDirectory.path}/priority-restored.json'),
    );
    await restored
        .restoreValidatedSnapshotBytes(utf8.encode(jsonEncode(payload)));
    final restoredPayload = jsonDecode(
      utf8.decode(await restored.readValidatedSnapshotBytes()),
    ) as Map<String, dynamic>;
    final restoredItems = (restoredPayload['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(
      restoredItems
          .singleWhere((item) => item['id'] == root.id)
          .containsKey('priority'),
      isFalse,
    );
  });

  test(
      'round-trips daily medication schedule through JSON storage and backup restore',
      () async {
    final root = TimelineItem(
      id: 'medication-root',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: DateTime.utc(2026, 12, 11, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قاشق چای‌خوری',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [480, 840, 1320],
      actualTakenAt: DateTime.utc(2026, 12, 11, 8),
    );
    await repository.upsert(root);
    final reopened =
        await JsonFileTimelineRepository(storageFile).findById(root.id);
    expect(reopened!.rootSubjectType, TrackedSubjectType.medicationReminder);
    expect(reopened.medicationScheduleMode, MedicationScheduleMode.dailyTimes);
    expect(reopened.medicationDailyTimesMinutes, [480, 840, 1320]);
    expect(reopened.medicationUnit, 'قاشق چای‌خوری');

    final bytes = await repository.readValidatedSnapshotBytes();
    final restoredFile = File('${tempDirectory.path}/restored.json');
    final restoredRepository = JsonFileTimelineRepository(restoredFile);
    await restoredRepository.restoreValidatedSnapshotBytes(bytes);
    final restored = await restoredRepository.findById(root.id);
    expect(restored!.medicationDailyTimesMinutes, [480, 840, 1320]);
    expect(restored.medicationUnit, 'قاشق چای‌خوری');
    expect(restored.actualTakenAt, root.actualTakenAt);
  });

  test('successful writes leave no staging files behind', () async {
    await repository.upsert(buildItem());

    expect(await storageFile.exists(), isTrue);
    expect(await temporaryFile.exists(), isFalse);
    expect(await backupFile.exists(), isFalse);
  });

  test('delete persists removal through the crash-safe write path', () async {
    await repository.upsert(buildItem());
    await repository.upsert(
      TimelineItem(
        id: 'idea-2',
        type: TimelineItemType.idea,
        text: 'باقی بماند',
        createdAt: DateTime.utc(2026, 8, 26, 11),
      ),
    );

    final deleted = await repository.deleteById('note-1');

    expect(deleted, isTrue);
    expect(await temporaryFile.exists(), isFalse);
    expect(await backupFile.exists(), isFalse);

    final reloadedRepository = JsonFileTimelineRepository(storageFile);
    final reloaded = await reloadedRepository.listNewestFirst();
    expect(reloaded.map((item) => item.id), <String>['idea-2']);
    expect(await reloadedRepository.findById('note-1'), isNull);
  });

  test('deletes a subject and every linked follow-up in one atomic write',
      () async {
    final actualTakenAt = DateTime.utc(2026, 8, 26, 12);
    await repository.upsert(
      TimelineItem(
        id: 'subject-1',
        type: TimelineItemType.note,
        text: 'موضوع اصلی',
        createdAt: DateTime.utc(2026, 8, 26, 10),
      ),
    );
    await repository.upsert(
      TimelineItem(
        id: 'follow-up-1',
        parentId: 'subject-1',
        type: TimelineItemType.activity,
        text: 'پیگیری وابسته',
        createdAt: DateTime.utc(2026, 8, 26, 11),
      ),
    );
    await repository.upsert(
      TimelineItem(
        id: 'medication-entry-1',
        parentId: 'subject-1',
        type: TimelineItemType.activity,
        text: 'مصرف کردم',
        createdAt: actualTakenAt,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'داروی آزمایشی',
        scheduledAt: DateTime.utc(2026, 8, 26, 11, 30),
        actualTakenAt: actualTakenAt,
      ),
    );
    await repository.upsert(
      TimelineItem(
        id: 'medication-dose-subject-1-dose-history-1',
        parentId: 'subject-1',
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: actualTakenAt,
        occurredAt: actualTakenAt,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        medicationName: 'داروی آزمایشی',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        scheduledAt: DateTime.utc(2026, 8, 26, 11, 30),
        actualTakenAt: actualTakenAt,
        medicationScheduleSourceId: 'medication-entry-1',
      ),
    );
    await repository.upsert(
      TimelineItem(
        id: 'unrelated-subject',
        type: TimelineItemType.note,
        text: 'باقی بماند',
        createdAt: DateTime.utc(2026, 8, 26, 13),
      ),
    );

    final deleted = await repository.deleteById('subject-1');

    expect(deleted, isTrue);
    final reopened = JsonFileTimelineRepository(storageFile);
    expect(await reopened.findById('subject-1'), isNull);
    expect(await reopened.findById('follow-up-1'), isNull);
    expect(await reopened.findById('medication-entry-1'), isNull);
    expect(await reopened.findById('medication-dose-subject-1-dose-history-1'),
        isNull);
    expect((await reopened.listNewestFirst()).map((item) => item.id),
        <String>['unrelated-subject']);
    expect(await temporaryFile.exists(), isFalse);
    expect(await backupFile.exists(), isFalse);
  });

  test(
      'failed subject cascade delete preserves all records and removes partial staging file',
      () async {
    final now = DateTime.utc(2026, 8, 26, 10);
    final subject = TimelineItem(
      id: 'cascade-rollback-subject',
      type: TimelineItemType.note,
      text: 'موضوع برای حفظ',
      createdAt: now,
    );
    final followUp = TimelineItem(
      id: 'cascade-rollback-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری وابسته',
      createdAt: now.add(const Duration(minutes: 1)),
    );
    final medicationReminder = TimelineItem(
      id: 'cascade-rollback-medication',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: now,
      reminderAt: now.add(const Duration(hours: 8)),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی آزمایشی',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: now.add(const Duration(hours: 8)),
    );
    final consumptionEvent = TimelineItem(
      id: 'cascade-rollback-consumption',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: now,
      occurredAt: now,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'داروی آزمایشی',
      scheduledAt: now,
      actualTakenAt: now,
      medicationScheduleSourceId: medicationReminder.id,
    );
    final unrelated = TimelineItem(
      id: 'cascade-rollback-unrelated',
      type: TimelineItemType.note,
      text: 'موضوع مستقل',
      createdAt: now.add(const Duration(days: 1)),
    );
    await repository.upsert(subject);
    await repository.upsert(followUp);
    await repository.upsert(medicationReminder);
    await repository.upsert(consumptionEvent);
    await repository.upsert(unrelated);

    final failingRepository = JsonFileTimelineRepository(
      storageFile,
      temporarySnapshotWriter: (file, contents) async {
        await file.writeAsString('{"partial":', flush: true);
        throw FileSystemException(
            'Injected partial cascade snapshot failure', file.path);
      },
    );

    await expectLater(
      failingRepository.deleteById(subject.id),
      throwsA(isA<FileSystemException>()),
    );

    final reopened = JsonFileTimelineRepository(storageFile);
    expect(await reopened.findById(subject.id), isNotNull);
    expect(await reopened.findById(followUp.id), isNotNull);
    expect(await reopened.findById(medicationReminder.id), isNotNull);
    expect(await reopened.findById(consumptionEvent.id), isNotNull);
    expect(await reopened.findById(unrelated.id), isNotNull);
    expect(await temporaryFile.exists(), isFalse);
    expect(await backupFile.exists(), isFalse);
  });

  test('delete returns false when id does not exist without staging a write',
      () async {
    await repository.upsert(buildItem());

    final deleted = await repository.deleteById('missing');

    expect(deleted, isFalse);
    expect(await storageFile.exists(), isTrue);
    expect(await temporaryFile.exists(), isFalse);
    expect(await backupFile.exists(), isFalse);
    final items = await repository.listNewestFirst();
    expect(items.single.id, 'note-1');
  });

  test('recovers previous primary when interruption leaves only backup',
      () async {
    await repository.upsert(buildItem(text: 'نسخه امن'));
    await storageFile.rename(backupFile.path);

    final recovered =
        await JsonFileTimelineRepository(storageFile).listNewestFirst();

    expect(recovered.single.text, 'نسخه امن');
    expect(await storageFile.exists(), isTrue);
    expect(await backupFile.exists(), isFalse);
    expect(await temporaryFile.exists(), isFalse);
  });

  test('falls back to valid backup when primary JSON is corrupted', () async {
    await repository.upsert(buildItem(text: 'نسخه پشتیبان'));
    await storageFile.copy(backupFile.path);
    await storageFile.writeAsString('{broken', flush: true);

    final recovered =
        await JsonFileTimelineRepository(storageFile).listNewestFirst();

    expect(recovered.single.text, 'نسخه پشتیبان');
    expect(await backupFile.exists(), isFalse);
    expect(await temporaryFile.exists(), isFalse);
  });

  test('recovers valid backup when primary storage is empty', () async {
    await repository.upsert(buildItem(text: 'نسخه پشتیبان سالم'));
    await storageFile.copy(backupFile.path);
    await storageFile.writeAsString('', flush: true);

    final recovered =
        await JsonFileTimelineRepository(storageFile).listNewestFirst();

    expect(recovered.single.id, 'note-1');
    expect(recovered.single.text, 'نسخه پشتیبان سالم');
    expect(await storageFile.exists(), isTrue);
    expect(await backupFile.exists(), isFalse);
  });

  test(
      'prefers a valid staged snapshot over a corrupt backup when primary is missing',
      () async {
    await repository.upsert(buildItem(text: 'نسخه قبلی'));
    await repository.upsert(buildItem(text: 'نسخه جدید'));

    await storageFile.delete();
    await backupFile.writeAsString('{broken backup', flush: true);
    await temporaryFile.writeAsString(
      '{"schemaVersion":1,"items":[{"id":"note-staged","type":"note","text":"نسخه مرحله‌ای سالم","createdAt":"2026-08-26T10:00:00.000Z","occurredAt":null}]}',
      flush: true,
    );

    final recovered =
        await JsonFileTimelineRepository(storageFile).listNewestFirst();

    expect(recovered.single.id, 'note-staged');
    expect(recovered.single.text, 'نسخه مرحله‌ای سالم');
    expect(await storageFile.exists(), isTrue);
    expect(await temporaryFile.exists(), isFalse);
  });

  test('recovers a valid backup when primary has dangling follow-up reference',
      () async {
    await repository.upsert(buildItem(text: 'نسخه پشتیبان سالم'));
    final validSnapshot = await storageFile.readAsString();

    await storageFile.writeAsString(
      jsonEncode(<String, Object?>{
        'schemaVersion': JsonFileTimelineRepository.schemaVersion,
        'projects': <Object?>[],
        'categories': <Object?>[],
        'tags': <Object?>[],
        'items': <Object?>[
          <String, Object?>{
            'id': 'orphan-follow-up',
            'type': 'activity',
            'text': 'پیگیری بدون والد',
            'description': null,
            'projectId': null,
            'categoryId': null,
            'tagIds': <String>[],
            'nextActionAt': null,
            'createdAt': '2026-08-26T11:00:00.000Z',
            'parentId': 'missing-subject',
            'occurredAt': null,
            'reminderAt': null,
            'reminderRecurrence': 'none',
            'reminderKind': 'standard',
            'medicationName': null,
            'medicationAmount': null,
            'medicationUnit': null,
            'medicationIntervalMs': null,
            'scheduledAt': null,
            'actualTakenAt': null,
            'medicationConsumptionHistory': <Object?>[],
            'followUpStatus': 'open',
          },
        ],
      }),
      flush: true,
    );
    await backupFile.writeAsString(validSnapshot, flush: true);

    final recovered =
        await JsonFileTimelineRepository(storageFile).listNewestFirst();

    expect(recovered, hasLength(1));
    expect(recovered.single.id, 'note-1');
    expect(recovered.single.text, 'نسخه پشتیبان سالم');
    expect(await storageFile.exists(), isTrue);
    expect(await backupFile.exists(), isFalse);
  });

  test('does not promote a corrupt backup when no valid staged snapshot exists',
      () async {
    await repository.upsert(buildItem(text: 'نسخه قبلی'));
    await storageFile.delete();
    await backupFile.writeAsString('{broken backup', flush: true);

    await expectLater(
      JsonFileTimelineRepository(storageFile).listNewestFirst(),
      throwsFormatException,
    );

    expect(await storageFile.exists(), isFalse);
    expect(await backupFile.exists(), isTrue);
  });

  test('promotes a valid staged first-write when primary is missing', () async {
    await temporaryFile.writeAsString(
      '{"schemaVersion":1,"items":[{"id":"note-1","type":"note","text":"staged","createdAt":"2026-08-26T10:00:00.000Z","occurredAt":null}]}',
      flush: true,
    );

    final recovered =
        await JsonFileTimelineRepository(storageFile).listNewestFirst();

    expect(recovered.single.text, 'staged');
    expect(await storageFile.exists(), isTrue);
    expect(await temporaryFile.exists(), isFalse);
  });

  test('discards invalid staged first-write instead of promoting it', () async {
    await temporaryFile.writeAsString('{broken', flush: true);

    final recovered =
        await JsonFileTimelineRepository(storageFile).listNewestFirst();

    expect(recovered, isEmpty);
    expect(await storageFile.exists(), isFalse);
    expect(await temporaryFile.exists(), isFalse);
  });

  test('upsert replaces an existing id without creating a duplicate', () async {
    final createdAt = DateTime.utc(2026, 8, 26, 10);

    await repository.upsert(
      TimelineItem(
        id: 'note-1',
        type: TimelineItemType.note,
        text: 'نسخه اول',
        createdAt: createdAt,
      ),
    );
    await repository.upsert(
      TimelineItem(
        id: 'note-1',
        type: TimelineItemType.note,
        text: 'نسخه ویرایش‌شده',
        createdAt: createdAt,
      ),
    );

    final items = await repository.listNewestFirst();

    expect(items, hasLength(1));
    expect(items.single.text, 'نسخه ویرایش‌شده');
  });

  test('lists items by effective timeline time newest first', () async {
    await repository.upsert(
      TimelineItem(
        id: 'created-later',
        type: TimelineItemType.activity,
        text: 'بر اساس زمان ایجاد',
        createdAt: DateTime.utc(2026, 8, 26, 12),
      ),
    );
    await repository.upsert(
      TimelineItem(
        id: 'occurred-later',
        type: TimelineItemType.event,
        text: 'بر اساس زمان وقوع',
        createdAt: DateTime.utc(2026, 8, 26, 9),
        occurredAt: DateTime.utc(2026, 8, 26, 13),
      ),
    );

    final items = await repository.listNewestFirst();

    expect(
      items.map((item) => item.id),
      <String>['occurred-later', 'created-later'],
    );
  });

  test('rejects a follow-up whose parent subject does not exist', () async {
    await expectLater(
      repository.upsert(
        TimelineItem(
          id: 'orphan-follow-up',
          parentId: 'missing-subject',
          type: TimelineItemType.activity,
          text: 'پیگیری بدون موضوع',
          createdAt: DateTime.utc(2026, 8, 26, 11),
        ),
      ),
      throwsA(isA<MissingFollowUpParentReferenceException>()),
    );

    expect(await storageFile.exists(), isFalse);
  });

  test('prevents a tracked subject with follow-ups from becoming a follow-up',
      () async {
    await repository.upsert(
      TimelineItem(
        id: 'subject-1',
        type: TimelineItemType.note,
        text: 'موضوع والد',
        createdAt: DateTime.utc(2026, 8, 26, 10),
      ),
    );
    await repository.upsert(
      TimelineItem(
        id: 'follow-up-1',
        parentId: 'subject-1',
        type: TimelineItemType.activity,
        text: 'پیگیری وابسته',
        createdAt: DateTime.utc(2026, 8, 26, 11),
      ),
    );

    await expectLater(
      repository.upsert(
        TimelineItem(
          id: 'subject-1',
          parentId: 'other-subject',
          type: TimelineItemType.activity,
          text: 'تبدیل نامعتبر',
          createdAt: DateTime.utc(2026, 8, 26, 10),
        ),
      ),
      throwsA(isA<TrackedSubjectCannotBecomeFollowUpException>()),
    );

    final items = await repository.listNewestFirst();
    expect(items.map((item) => item.id).toSet(),
        <String>{'subject-1', 'follow-up-1'});
    expect((await repository.findById('follow-up-1'))?.parentId, 'subject-1');
  });

  test('rejects nested follow-ups instead of creating an invalid parent chain',
      () async {
    await repository.upsert(
      TimelineItem(
        id: 'subject-1',
        type: TimelineItemType.note,
        text: 'موضوع',
        createdAt: DateTime.utc(2026, 8, 26, 10),
      ),
    );
    await repository.upsert(
      TimelineItem(
        id: 'follow-up-1',
        parentId: 'subject-1',
        type: TimelineItemType.activity,
        text: 'پیگیری',
        createdAt: DateTime.utc(2026, 8, 26, 11),
      ),
    );

    await expectLater(
      repository.upsert(
        TimelineItem(
          id: 'nested-follow-up',
          parentId: 'follow-up-1',
          type: TimelineItemType.activity,
          text: 'پیگیری تو در تو',
          createdAt: DateTime.utc(2026, 8, 26, 12),
        ),
      ),
      throwsA(isA<MissingFollowUpParentReferenceException>()),
    );

    final items = await repository.listNewestFirst();
    expect(items.map((item) => item.id).toSet(),
        <String>{'subject-1', 'follow-up-1'});
  });

  test(
      'rejects missing project, category and tag references on new root writes',
      () async {
    await expectLater(
      repository.upsert(
        TimelineItem(
          id: 'missing-project',
          type: TimelineItemType.note,
          text: 'پروژه ناموجود',
          projectId: 'project-x',
          createdAt: DateTime.utc(2026, 8, 26, 10),
        ),
      ),
      throwsA(isA<MissingProjectReferenceException>()),
    );
    await expectLater(
      repository.upsert(
        TimelineItem(
          id: 'missing-category',
          type: TimelineItemType.note,
          text: 'دسته ناموجود',
          categoryId: 'category-x',
          createdAt: DateTime.utc(2026, 8, 26, 10),
        ),
      ),
      throwsA(isA<MissingCategoryReferenceException>()),
    );
    await expectLater(
      repository.upsert(
        TimelineItem(
          id: 'missing-tag',
          type: TimelineItemType.note,
          text: 'برچسب ناموجود',
          tagIds: const <String>['tag-x'],
          createdAt: DateTime.utc(2026, 8, 26, 10),
        ),
      ),
      throwsA(isA<MissingTagReferenceException>()),
    );

    expect(await storageFile.exists(), isFalse);
  });

  test('rejects follow-up-only fields on a follow-up before persistence',
      () async {
    await repository.upsert(
      TimelineItem(
        id: 'subject-1',
        type: TimelineItemType.note,
        text: 'موضوع',
        createdAt: DateTime.utc(2026, 8, 26, 10),
      ),
    );

    await expectLater(
      repository.upsert(
        TimelineItem(
          id: 'follow-up-invalid',
          parentId: 'subject-1',
          projectId: 'project-x',
          type: TimelineItemType.activity,
          text: 'پیگیری نامعتبر',
          createdAt: DateTime.utc(2026, 8, 26, 11),
        ),
      ),
      throwsFormatException,
    );

    expect(await repository.findById('follow-up-invalid'), isNull);
  });

  test('rejects duplicate medication history ids before persistence', () async {
    final consumedAt = DateTime.utc(2026, 8, 26, 11);
    final record = MedicationConsumptionRecord(
      id: 'dose-1',
      actualTakenAt: consumedAt,
      medicationName: 'دارو',
    );

    await expectLater(
      repository.upsert(
        TimelineItem(
          id: 'medication-1',
          type: TimelineItemType.activity,
          text: 'یادآور مصرف',
          createdAt: DateTime.utc(2026, 8, 26, 10),
          medicationConsumptionHistory: <MedicationConsumptionRecord>[
            record,
            record,
          ],
          actualTakenAt: consumedAt,
        ),
      ),
      throwsFormatException,
    );

    expect(await repository.findById('medication-1'), isNull);
  });

  test('accepts root references only when their canonical entities exist',
      () async {
    await repository.upsertProject(
      const YadNegarProject(id: 'project-1', title: 'پروژه', colorValue: 1),
    );
    await repository.upsertCategory(
      const YadNegarCategory(id: 'category-1', title: 'دسته', colorValue: 2),
    );
    await repository.upsertTag(
      const YadNegarTag(id: 'tag-1', title: 'برچسب', colorValue: 3),
    );
    await repository.upsert(
      TimelineItem(
        id: 'subject-1',
        type: TimelineItemType.note,
        text: 'موضوع معتبر',
        projectId: 'project-1',
        categoryId: 'category-1',
        tagIds: const <String>['tag-1'],
        createdAt: DateTime.utc(2026, 8, 26, 10),
      ),
    );

    final stored = await repository.findById('subject-1');
    expect(stored?.projectId, 'project-1');
    expect(stored?.categoryId, 'category-1');
    expect(stored?.tagIds, <String>['tag-1']);
  });

  test(
      'rejects a backup with dangling relationships without replacing current data',
      () async {
    await repository.upsert(buildItem(text: 'داده فعلی'));
    final invalidBackup = <String, Object?>{
      'schemaVersion': JsonFileTimelineRepository.schemaVersion,
      'projects': <Object?>[],
      'categories': <Object?>[],
      'tags': <Object?>[],
      'items': <Object?>[
        <String, Object?>{
          'id': 'orphan-follow-up',
          'type': 'activity',
          'text': 'پیگیری یتیم',
          'description': null,
          'projectId': null,
          'categoryId': null,
          'tagIds': <String>[],
          'nextActionAt': null,
          'createdAt': '2026-08-26T11:00:00.000Z',
          'parentId': 'missing-subject',
          'occurredAt': null,
          'reminderAt': null,
          'reminderRecurrence': 'none',
          'reminderKind': 'standard',
          'medicationName': null,
          'medicationAmount': null,
          'medicationUnit': null,
          'medicationIntervalMs': null,
          'scheduledAt': null,
          'actualTakenAt': null,
          'medicationConsumptionHistory': <Object?>[],
          'medicationScheduleMode': null,
          'medicationDailyTimesMinutes': <int>[],
          'followUpStatus': 'open',
        },
      ],
    };

    await expectLater(
      repository.restoreValidatedSnapshotBytes(
        utf8.encode(jsonEncode(invalidBackup)),
      ),
      throwsA(isA<MissingFollowUpParentReferenceException>()),
    );

    final current = await repository.findById('note-1');
    expect(current?.text, 'داده فعلی');
  });

  test('preserves unsupported newer primary and older backup without downgrade',
      () async {
    await repository.upsert(buildItem(text: 'نسخه پشتیبان قدیمی'));
    final olderBackupBytes = await storageFile.readAsBytes();
    await storageFile.copy(backupFile.path);

    const newerPrimary = '{"schemaVersion":99,"items":[{"id":"newer-data"}]}';
    await storageFile.writeAsString(newerPrimary, flush: true);

    await expectLater(
      repository.listNewestFirst(),
      throwsA(isA<UnsupportedTimelineStorageSchemaException>()),
    );

    expect(await storageFile.readAsString(), newerPrimary);
    expect(await backupFile.readAsBytes(), olderBackupBytes);
  });

  test(
      'preserves unsupported newer staged snapshot and older backup without downgrade',
      () async {
    await repository.upsert(buildItem(text: 'نسخه پشتیبان قدیمی'));
    final olderBackupBytes = await storageFile.readAsBytes();
    await storageFile.copy(backupFile.path);
    await storageFile.delete();

    const newerStaged =
        '{"schemaVersion":99,"items":[{"id":"newer-staged-data"}]}';
    await temporaryFile.writeAsString(newerStaged, flush: true);

    await expectLater(
      repository.listNewestFirst(),
      throwsA(isA<UnsupportedTimelineStorageSchemaException>()),
    );

    expect(await storageFile.exists(), isFalse);
    expect(await temporaryFile.readAsString(), newerStaged);
    expect(await backupFile.readAsBytes(), olderBackupBytes);
  });

  test('fails fast for an unsupported storage schema version', () async {
    await storageFile.writeAsString(
      '{"schemaVersion":99,"items":[]}',
      flush: true,
    );

    await expectLater(
      repository.listNewestFirst(),
      throwsA(isA<FormatException>()),
    );
  });
  test(
      'serializes concurrent writes across repository instances without lost updates',
      () async {
    final secondRepository = JsonFileTimelineRepository(storageFile);
    final writes = List<Future<void>>.generate(40, (index) {
      final target = index.isEven ? repository : secondRepository;
      return target.upsert(
        TimelineItem(
          id: 'concurrent-$index',
          type: TimelineItemType.note,
          text: 'ثبت هم‌زمان $index',
          createdAt: DateTime.utc(2026, 8, 26).add(Duration(minutes: index)),
        ),
      );
    });

    await Future.wait(writes);

    final reloaded =
        await JsonFileTimelineRepository(storageFile).listNewestFirst();
    expect(reloaded, hasLength(40));
    expect(reloaded.map((item) => item.id).toSet(), hasLength(40));
  });

  test(
      'atomic update preserves stable identity and returns null for missing items',
      () async {
    await repository.upsert(buildItem());
    final updated = await repository.updateById(
      'note-1',
      (current) => TimelineItem(
        id: current.id,
        type: current.type,
        text: 'به‌روزرسانی اتمی',
        createdAt: current.createdAt,
        occurredAt: current.occurredAt,
      ),
    );

    expect(updated?.id, 'note-1');
    expect(updated?.text, 'به‌روزرسانی اتمی');
    expect((await repository.findById('note-1'))?.text, 'به‌روزرسانی اتمی');
    expect(
      await repository.updateById('missing-item', (current) => current),
      isNull,
    );

    await expectLater(
      repository.updateById(
        'note-1',
        (current) => TimelineItem(
          id: 'different-id',
          type: current.type,
          text: current.text,
          createdAt: current.createdAt,
        ),
      ),
      throwsFormatException,
    );
    expect((await repository.findById('note-1'))?.id, 'note-1');
  });

  test(
      'persists all seven subject entry types across repository reconstruction',
      () async {
    final now = DateTime.utc(2026, 12, 9, 8, 30);
    final subject = TimelineItem(
      id: 'subject-all-entry-types',
      type: TimelineItemType.activity,
      text: 'موضوع اصلی',
      createdAt: now,
    );
    await repository.upsert(subject);

    var nextId = 0;
    final add = AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'semantic-entry-${nextId++}',
    );

    final note = await add.add(
      subject: subject,
      type: TimelineItemType.note,
      text: 'یادداشت مستقل',
      occurredAt: now,
    );
    final followUp = await add.add(
      subject: subject,
      type: TimelineItemType.activity,
      text: 'پیگیری مستقل',
      occurredAt: now.add(const Duration(minutes: 1)),
    );
    final reminder = await add.add(
      subject: subject,
      type: TimelineItemType.activity,
      text: 'یادآور مستقل',
      occurredAt: now.add(const Duration(minutes: 2)),
      reminderAt: now.add(const Duration(hours: 2)),
      reminderKind: TimelineReminderKind.general,
    );
    final medication = await add.add(
      subject: subject,
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      occurredAt: now.add(const Duration(minutes: 3)),
      reminderAt: now.add(const Duration(hours: 8)),
      scheduledAt: now.add(const Duration(hours: 7)),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final call = await add.add(
      subject: subject,
      type: TimelineItemType.call,
      text: 'تماس ثبت‌شده',
      occurredAt: now.add(const Duration(minutes: 4)),
    );
    final event = await add.add(
      subject: subject,
      type: TimelineItemType.event,
      text: 'جلسه ثبت‌شده',
      occurredAt: now.add(const Duration(minutes: 5)),
    );
    final idea = await add.add(
      subject: subject,
      type: TimelineItemType.idea,
      text: 'ایده ثبت‌شده',
      occurredAt: now.add(const Duration(minutes: 6)),
    );

    final reopened = JsonFileTimelineRepository(storageFile);
    final expected = <TimelineItem>[
      note,
      followUp,
      reminder,
      medication,
      call,
      event,
      idea,
    ];
    for (final created in expected) {
      final persisted = await reopened.findById(created.id);
      expect(persisted, isNotNull,
          reason: 'Missing ${created.text} after reopen');
      expect(persisted!.parentId, subject.id);
      expect(persisted.type, created.type);
      expect(persisted.reminderKind, created.reminderKind);
      expect(persisted.occurredAt, created.occurredAt);
      expect(persisted.reminderAt, created.reminderAt);
    }
    expect((await reopened.findById(medication.id))!.scheduledAt,
        now.add(const Duration(hours: 7)));
    expect(
      (await reopened.findById(medication.id))!.medicationName,
      'داروی نمونه',
    );

    final edit = EditTimelineItem(repository: reopened);
    final editedCall = await edit.update(
      id: call.id,
      text: 'تماس ویرایش‌شده',
    );
    expect(editedCall.type, TimelineItemType.call);
    expect(editedCall.parentId, subject.id);

    final clearedReminder = await edit.update(
      id: reminder.id,
      text: reminder.text,
      replaceReminderAt: true,
      reminderAt: null,
    );
    expect(clearedReminder.reminderAt, isNull);
    expect(clearedReminder.occurredAt, reminder.occurredAt);
    expect(clearedReminder.reminderKind, TimelineReminderKind.general);

    final afterEdit = JsonFileTimelineRepository(storageFile);
    expect((await afterEdit.findById(call.id))!.text, 'تماس ویرایش‌شده');
    expect((await afterEdit.findById(call.id))!.type, TimelineItemType.call);
    expect((await afterEdit.findById(reminder.id))!.reminderAt, isNull);
    expect((await afterEdit.findById(reminder.id))!.occurredAt,
        reminder.occurredAt);

    expect(await afterEdit.deleteById(idea.id), isTrue);
    final afterDelete = JsonFileTimelineRepository(storageFile);
    expect(await afterDelete.findById(idea.id), isNull);
    expect((await afterDelete.findById(subject.id))!.text, subject.text);
  });

  test(
      'D-054 schedule modes reconcile latest/earliest/historical edits with enabled and disabled notifications',
      () async {
    Map<String, dynamic> snapshotItem(List<int> bytes, String id) {
      final payload = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final items =
          (payload['items'] as List<dynamic>).cast<Map<String, dynamic>>();
      return items.singleWhere((item) => item['id'] == id);
    }

    final modes = <MedicationScheduleMode>[
      MedicationScheduleMode.floatingFromLastConsumption,
      MedicationScheduleMode.fixedFromFirstConsumption,
      MedicationScheduleMode.dailyTimes,
    ];
    final positions = <String>['latest', 'earliest', 'historical'];
    for (final mode in modes) {
      for (final position in positions) {
        for (final notificationsEnabled in <bool>[true, false]) {
          final caseId =
              '${mode.name}-$position-${notificationsEnabled ? 'enabled' : 'disabled'}';
          final caseDirectory = Directory('${tempDirectory.path}/$caseId');
          await caseDirectory.create(recursive: true);
          final caseRepository = JsonFileTimelineRepository(
            File('${caseDirectory.path}/timeline.json'),
          );
          final firstAt = DateTime.utc(2026, 12, 14, 8, 5);
          final middleAt = DateTime.utc(2026, 12, 14, 16, 5);
          final latestAt = DateTime.utc(2026, 12, 15, 0, 5);
          final initialDue = DateTime.utc(2026, 12, 15, 8, 5);
          const interval = Duration(hours: 8);
          final root = TimelineItem(
            id: '$caseId-root',
            type: TimelineItemType.activity,
            subjectType: TrackedSubjectType.medicationReminder,
            text: 'داروی ماتریس آزمون',
            createdAt: firstAt,
            reminderAt: notificationsEnabled ? initialDue : null,
            reminderKind: TimelineReminderKind.medicationConsumption,
          );
          final active = TimelineItem(
            id: '$caseId-active',
            parentId: root.id,
            type: TimelineItemType.activity,
            text: 'یادآور دارو',
            createdAt: firstAt,
            reminderAt: notificationsEnabled ? initialDue : null,
            reminderKind: TimelineReminderKind.medicationConsumption,
            medicationName: 'داروی ماتریس آزمون',
            medicationInterval: interval,
            medicationScheduleMode: mode,
            medicationScheduleAnchorAt:
                mode == MedicationScheduleMode.fixedFromFirstConsumption
                    ? firstAt
                    : null,
            medicationDailyTimesMinutes:
                mode == MedicationScheduleMode.dailyTimes
                    ? const <int>[480, 960, 1320]
                    : const <int>[],
            scheduledAt: initialDue,
            actualTakenAt: latestAt,
          );
          TimelineItem dose(String id, DateTime takenAt) => TimelineItem(
                id: '$caseId-$id',
                parentId: root.id,
                type: TimelineItemType.activity,
                text: 'مصرف دارو',
                createdAt: takenAt,
                occurredAt: takenAt,
                reminderKind: TimelineReminderKind.medicationConsumptionEvent,
                medicationName: 'داروی ماتریس آزمون',
                scheduledAt: takenAt,
                actualTakenAt: takenAt,
                medicationScheduleSourceId: active.id,
              );
          final first = dose('first', firstAt);
          final middle = dose('middle', middleAt);
          final latest = dose('latest', latestAt);
          final ordinaryFollowUp = TimelineItem(
            id: '$caseId-follow-up',
            parentId: root.id,
            type: TimelineItemType.activity,
            text: 'پیگیری عادی؛ نباید تغییر کند',
            createdAt: middleAt,
            occurredAt: middleAt,
          );
          await caseRepository.upsert(root);
          await caseRepository.upsert(active);
          await caseRepository.upsert(first);
          await caseRepository.upsert(middle);
          await caseRepository.upsert(latest);
          await caseRepository.upsert(ordinaryFollowUp);

          final beforeEdit = await caseRepository.readValidatedSnapshotBytes();
          final target = switch (position) {
            'latest' => latest,
            'earliest' => first,
            _ => middle,
          };
          final editedAt = switch (position) {
            'latest' => latestAt.add(const Duration(hours: 2)),
            'earliest' => firstAt.add(const Duration(hours: 1)),
            _ => middleAt.add(const Duration(hours: 1)),
          };
          await RecordMedicationConsumption(caseRepository)
              .updateConsumptionRecord(
            event: target,
            scheduledAt: target.scheduledAt,
            actualTakenAt: editedAt,
            medicationAmount: 2,
            medicationUnit: 'قرص',
          );
          final afterEdit = await caseRepository.readValidatedSnapshotBytes();

          final allItems = await caseRepository.listNewestFirst();
          final storedEvents = allItems
              .where((item) => item.isMedicationConsumptionEvent)
              .toList(growable: false);
          expect(storedEvents, hasLength(3), reason: caseId);
          expect(storedEvents.map((item) => item.id).toSet(),
              <String>{first.id, middle.id, latest.id},
              reason: caseId);
          final storedTarget = (await caseRepository.findById(target.id))!;
          expect(storedTarget.actualTakenAt, editedAt, reason: caseId);
          expect(storedTarget.medicationAmount, 2, reason: caseId);
          expect(storedTarget.medicationUnit, 'قرص', reason: caseId);
          expect(
            classifyMedicationConsumptionTiming(
              scheduledAt: storedTarget.scheduledAt,
              actualTakenAt: storedTarget.actualTakenAt!,
            ),
            MedicationConsumptionTiming.late,
            reason:
                '$caseId: classification must be recalculated from the persisted edited timestamps.',
          );
          for (final sibling in <TimelineItem>[first, middle, latest]
              .where((item) => item.id != target.id)) {
            expect((await caseRepository.findById(sibling.id))!.actualTakenAt,
                sibling.actualTakenAt,
                reason: caseId);
            expect(
              snapshotItem(afterEdit, sibling.id),
              equals(snapshotItem(beforeEdit, sibling.id)),
              reason:
                  '$caseId: every serialized field of each sibling consumption event must remain byte-for-byte unchanged.',
            );
          }
          expect((await caseRepository.findById(ordinaryFollowUp.id))!.text,
              ordinaryFollowUp.text,
              reason: caseId);
          expect(
            snapshotItem(afterEdit, ordinaryFollowUp.id),
            equals(snapshotItem(beforeEdit, ordinaryFollowUp.id)),
            reason:
                '$caseId: every serialized field of the ordinary follow-up must remain unchanged.',
          );

          final actualTimes = <DateTime>[
            first.id == target.id ? editedAt : firstAt,
            middle.id == target.id ? editedAt : middleAt,
            latest.id == target.id ? editedAt : latestAt,
          ]..sort();
          final expectedEarliest = actualTimes.first;
          final expectedLatest = actualTimes.last;
          final expectedAnchor =
              mode == MedicationScheduleMode.fixedFromFirstConsumption
                  ? expectedEarliest
                  : null;
          final expectedDue = active.medicationDueAfter(
            expectedLatest,
            scheduleAnchorAt: expectedAnchor,
          );
          final storedActive = (await caseRepository.findById(active.id))!;
          expect(storedActive.actualTakenAt, expectedLatest, reason: caseId);
          expect(storedActive.medicationScheduleAnchorAt, expectedAnchor,
              reason: caseId);
          expect(storedActive.scheduledAt, expectedDue, reason: caseId);
          expect(storedActive.reminderAt,
              notificationsEnabled ? expectedDue : null,
              reason: caseId);
          expect((await caseRepository.findById(root.id))!.reminderAt,
              notificationsEnabled ? expectedDue : null,
              reason: caseId);
        }
      }
    }
  });

  test(
      'D-054 edits planned time, actual time, amount and unit independently and together',
      () async {
    Future<void> verifyCase({
      required String name,
      required DateTime? plannedAt,
      required DateTime actualAt,
      required double? amount,
      required String? unit,
    }) async {
      final directory = Directory('${tempDirectory.path}/field-$name');
      await directory.create(recursive: true);
      final caseRepository = JsonFileTimelineRepository(
        File('${directory.path}/timeline.json'),
      );
      final initialPlanned = DateTime.utc(2026, 12, 18, 8);
      final initialActual = DateTime.utc(2026, 12, 18, 8, 5);
      final root = TimelineItem(
        id: 'field-$name-root',
        type: TimelineItemType.activity,
        text: 'داروی آزمون مستقل',
        createdAt: initialPlanned,
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
      );
      final active = TimelineItem(
        id: 'field-$name-active',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'یادآور دارو',
        createdAt: initialPlanned,
        reminderAt: DateTime.utc(2026, 12, 18, 16, 5),
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'داروی آزمون مستقل',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.floatingFromLastConsumption,
        scheduledAt: DateTime.utc(2026, 12, 18, 16, 5),
        actualTakenAt: initialActual,
      );
      final event = TimelineItem(
        id: 'field-$name-event',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: initialActual,
        occurredAt: initialActual,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        medicationName: 'داروی آزمون مستقل',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        scheduledAt: initialPlanned,
        actualTakenAt: initialActual,
        medicationScheduleSourceId: active.id,
      );
      await caseRepository.upsert(root);
      await caseRepository.upsert(active);
      await caseRepository.upsert(event);

      final updated = await RecordMedicationConsumption(caseRepository)
          .updateConsumptionRecord(
        event: event,
        scheduledAt: plannedAt,
        actualTakenAt: actualAt,
        medicationAmount: amount,
        medicationUnit: unit,
      );
      final reopened = JsonFileTimelineRepository(
        File('${directory.path}/timeline.json'),
      );
      final stored = (await reopened.findById(event.id))!;
      expect(updated.id, event.id, reason: name);
      expect(stored.id, event.id, reason: name);
      expect(stored.parentId, root.id, reason: name);
      expect(stored.medicationScheduleSourceId, active.id, reason: name);
      expect(stored.scheduledAt, plannedAt, reason: name);
      expect(stored.actualTakenAt, actualAt, reason: name);
      expect(stored.medicationAmount, amount, reason: name);
      expect(stored.medicationUnit, unit, reason: name);
      expect(
        (await reopened.listNewestFirst())
            .where((item) => item.isMedicationConsumptionEvent),
        hasLength(1),
        reason: name,
      );
    }

    final initialPlanned = DateTime.utc(2026, 12, 18, 8);
    final initialActual = DateTime.utc(2026, 12, 18, 8, 5);
    await verifyCase(
      name: 'planned-only',
      plannedAt: DateTime.utc(2026, 12, 18, 8, 15),
      actualAt: initialActual,
      amount: 1,
      unit: 'قرص',
    );
    await verifyCase(
      name: 'actual-only',
      plannedAt: initialPlanned,
      actualAt: DateTime.utc(2026, 12, 18, 8, 30),
      amount: 1,
      unit: 'قرص',
    );
    await verifyCase(
      name: 'amount-only',
      plannedAt: initialPlanned,
      actualAt: initialActual,
      amount: 2,
      unit: 'قرص',
    );
    await verifyCase(
      name: 'unit-only',
      plannedAt: initialPlanned,
      actualAt: initialActual,
      amount: 1,
      unit: 'میلی‌لیتر',
    );
    await verifyCase(
      name: 'all-fields',
      plannedAt: DateTime.utc(2026, 12, 18, 9, 15),
      actualAt: DateTime.utc(2026, 12, 18, 9, 30),
      amount: 2.5,
      unit: 'میلی‌لیتر',
    );
  });

  test(
      'D-054 edit preserves every serialized sibling field and survives edit-specific backup restore',
      () async {
    final now = DateTime.utc(2026, 12, 18, 8);
    final root = TimelineItem(
      id: 'd054-backup-root',
      type: TimelineItemType.activity,
      text: 'داروی پشتیبان',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderAt: DateTime.utc(2026, 12, 18, 20, 5),
      reminderKind: TimelineReminderKind.medicationConsumption,
    );
    final active = TimelineItem(
      id: 'd054-backup-active',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: now,
      reminderAt: DateTime.utc(2026, 12, 18, 20, 5),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی پشتیبان',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      scheduledAt: DateTime.utc(2026, 12, 18, 20, 5),
      actualTakenAt: DateTime.utc(2026, 12, 18, 12, 5),
    );
    final event = TimelineItem(
      id: 'd054-backup-event',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: now,
      description: 'رویداد هدف',
      occurredAt: DateTime.utc(2026, 12, 18, 8, 5),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'داروی پشتیبان',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      scheduledAt: now,
      actualTakenAt: DateTime.utc(2026, 12, 18, 8, 5),
      medicationScheduleSourceId: active.id,
    );
    final sibling = TimelineItem(
      id: 'd054-backup-sibling',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف داروی دوم',
      createdAt: DateTime.utc(2026, 12, 18, 12, 5),
      description: 'تمام فیلدهای این رویداد باید ثابت بمانند',
      occurredAt: DateTime.utc(2026, 12, 18, 12, 5),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'داروی پشتیبان',
      medicationAmount: 0.5,
      medicationUnit: 'قرص',
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      medicationDailyTimesMinutes: const <int>[480, 960, 1320],
      scheduledAt: DateTime.utc(2026, 12, 18, 12),
      actualTakenAt: DateTime.utc(2026, 12, 18, 12, 5),
      medicationScheduleSourceId: active.id,
    );
    final ordinaryFollowUp = TimelineItem(
      id: 'd054-backup-follow-up',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'تماس با پزشک',
      createdAt: DateTime.utc(2026, 12, 18, 10),
      description: 'پیگیری عادی و مستقل',
      occurredAt: DateTime.utc(2026, 12, 18, 10),
      reminderAt: DateTime.utc(2026, 12, 19, 9),
      reminderRecurrence: TimelineReminderRecurrence.daily,
      reminderKind: TimelineReminderKind.standard,
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
    );
    await repository.upsert(root);
    await repository.upsert(active);
    await repository.upsert(event);
    await repository.upsert(sibling);
    await repository.upsert(ordinaryFollowUp);

    Map<String, dynamic> snapshotItem(List<int> bytes, String id) {
      final payload = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final items =
          (payload['items'] as List<dynamic>).cast<Map<String, dynamic>>();
      return items.singleWhere((item) => item['id'] == id);
    }

    final beforeEdit = await repository.readValidatedSnapshotBytes();
    final updated =
        await RecordMedicationConsumption(repository).updateConsumptionRecord(
      event: event,
      scheduledAt: DateTime.utc(2026, 12, 18, 8, 15),
      actualTakenAt: DateTime.utc(2026, 12, 18, 8, 30),
      medicationAmount: 2,
      medicationUnit: 'قرص',
    );
    final afterEdit = await repository.readValidatedSnapshotBytes();

    expect(updated.id, event.id);
    expect(
      snapshotItem(afterEdit, sibling.id),
      equals(snapshotItem(beforeEdit, sibling.id)),
      reason:
          'Every serialized field of a sibling consumption event must remain unchanged.',
    );
    expect(
      snapshotItem(afterEdit, ordinaryFollowUp.id),
      equals(snapshotItem(beforeEdit, ordinaryFollowUp.id)),
      reason:
          'Every serialized field of an ordinary follow-up must remain unchanged.',
    );

    final restoredDirectory =
        Directory('${tempDirectory.path}/d054-backup-restored');
    await restoredDirectory.create(recursive: true);
    final restored = JsonFileTimelineRepository(
      File('${restoredDirectory.path}/timeline.json'),
    );
    await restored.restoreValidatedSnapshotBytes(afterEdit);

    final restoredEvent = (await restored.findById(event.id))!;
    expect(restoredEvent.id, event.id);
    expect(restoredEvent.parentId, root.id);
    expect(restoredEvent.medicationScheduleSourceId, active.id);
    expect(restoredEvent.scheduledAt, DateTime.utc(2026, 12, 18, 8, 15));
    expect(restoredEvent.actualTakenAt, DateTime.utc(2026, 12, 18, 8, 30));
    expect(restoredEvent.medicationAmount, 2);
    expect(restoredEvent.medicationUnit, 'قرص');
    expect(
      (await restored.listNewestFirst())
          .where((item) => item.isMedicationConsumptionEvent),
      hasLength(2),
    );
    final restoredBytes = await restored.readValidatedSnapshotBytes();
    expect(snapshotItem(afterEdit, sibling.id),
        equals(snapshotItem(restoredBytes, sibling.id)));
    expect(
      snapshotItem(afterEdit, ordinaryFollowUp.id),
      equals(snapshotItem(restoredBytes, ordinaryFollowUp.id)),
    );
    final restoredActive = (await restored.findById(active.id))!;
    expect(restoredActive.actualTakenAt, sibling.actualTakenAt);
    expect(restoredActive.scheduledAt, DateTime.utc(2026, 12, 18, 20, 5));
    expect(restoredActive.reminderAt, DateTime.utc(2026, 12, 18, 20, 5));
    expect((await restored.findById(root.id))!.reminderAt,
        restoredActive.reminderAt);

    final ordered = await restored.listNewestFirst();
    expect(
      ordered.indexWhere((item) => item.id == sibling.id),
      lessThan(ordered.indexWhere((item) => item.id == ordinaryFollowUp.id)),
    );
    expect(
      ordered.indexWhere((item) => item.id == ordinaryFollowUp.id),
      lessThan(ordered.indexWhere((item) => item.id == event.id)),
    );
  });

  test(
      'D-054 recalculates early/on-time/late/unknown status from the edited event without a grace threshold',
      () async {
    Future<void> verify({
      required String name,
      required DateTime? scheduledAt,
      required DateTime actualTakenAt,
      required MedicationConsumptionTiming expected,
    }) async {
      final directory = Directory('${tempDirectory.path}/timing-$name');
      await directory.create(recursive: true);
      final caseRepository = JsonFileTimelineRepository(
        File('${directory.path}/timeline.json'),
      );
      final now = DateTime.utc(2026, 12, 19, 8);
      final root = TimelineItem(
        id: 'timing-$name-root',
        type: TimelineItemType.activity,
        text: 'داروی آزمون زمان‌بندی',
        createdAt: now,
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
      );
      final active = TimelineItem(
        id: 'timing-$name-active',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'یادآور دارو',
        createdAt: now,
        reminderAt: now.add(const Duration(hours: 8)),
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'داروی آزمون زمان‌بندی',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.floatingFromLastConsumption,
        scheduledAt: now.add(const Duration(hours: 8)),
        actualTakenAt: now,
      );
      final event = TimelineItem(
        id: 'timing-$name-event',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: now,
        occurredAt: now,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        medicationName: 'داروی آزمون زمان‌بندی',
        scheduledAt: now,
        actualTakenAt: now,
        medicationScheduleSourceId: active.id,
      );
      await caseRepository.upsert(root);
      await caseRepository.upsert(active);
      await caseRepository.upsert(event);

      final updated = await RecordMedicationConsumption(caseRepository)
          .updateConsumptionRecord(
        event: event,
        scheduledAt: scheduledAt,
        actualTakenAt: actualTakenAt,
        medicationAmount: null,
        medicationUnit: null,
      );
      expect(
        classifyMedicationConsumptionTiming(
          scheduledAt: updated.scheduledAt,
          actualTakenAt: updated.actualTakenAt!,
        ),
        expected,
        reason: name,
      );
      final reopened = JsonFileTimelineRepository(
        File('${directory.path}/timeline.json'),
      );
      final persisted = (await reopened.findById(event.id))!;
      expect(
        classifyMedicationConsumptionTiming(
          scheduledAt: persisted.scheduledAt,
          actualTakenAt: persisted.actualTakenAt!,
        ),
        expected,
        reason: 'classification must remain correct after reopen: $name',
      );
      expect(persisted.id, event.id);
      expect(
        (await reopened.listNewestFirst())
            .where((item) => item.isMedicationConsumptionEvent),
        hasLength(1),
      );
    }

    final scheduled = DateTime.utc(2026, 12, 19, 8);
    await verify(
      name: 'early-one-minute',
      scheduledAt: scheduled,
      actualTakenAt: scheduled.subtract(const Duration(minutes: 1)),
      expected: MedicationConsumptionTiming.early,
    );
    await verify(
      name: 'on-time-same-minute-seconds',
      scheduledAt: scheduled,
      actualTakenAt: scheduled.add(const Duration(seconds: 59)),
      expected: MedicationConsumptionTiming.onTime,
    );
    await verify(
      name: 'late-one-minute-no-grace',
      scheduledAt: scheduled,
      actualTakenAt: scheduled.add(const Duration(minutes: 1)),
      expected: MedicationConsumptionTiming.late,
    );
    await verify(
      name: 'unknown-no-planned-time',
      scheduledAt: null,
      actualTakenAt: scheduled,
      expected: MedicationConsumptionTiming.unknown,
    );
  });

  test(
      'schema v18 restore ignores retired priority and preserves independent child events',
      () async {
    final root = TimelineItem(
      id: 'v18-root',
      type: TimelineItemType.activity,
      text: 'موضوع اصلی',
      createdAt: DateTime.utc(2026, 12, 19, 8),
      subjectType: TrackedSubjectType.followUp,
      occurredAt: DateTime.utc(2026, 12, 20, 8),
    );
    final child = TimelineItem(
      id: 'v18-child-follow-up',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'پیگیری مستقل',
      createdAt: DateTime.utc(2026, 12, 19, 9),
      occurredAt: DateTime.utc(2026, 12, 19, 9),
      reminderKind: TimelineReminderKind.standard,
    );
    await repository.upsert(root);
    await repository.upsert(child);
    final bytes = await repository.readValidatedSnapshotBytes();
    final payload = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    expect(payload['schemaVersion'], JsonFileTimelineRepository.schemaVersion);
    final items =
        (payload['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    items.singleWhere((item) => item['id'] == root.id)['priority'] =
        'retired-unknown-value';

    final restored = JsonFileTimelineRepository(
      File('${tempDirectory.path}/legacy-v17-with-child.json'),
    );
    await restored
        .restoreValidatedSnapshotBytes(utf8.encode(jsonEncode(payload)));
    final restoredRoot = await restored.findById(root.id);
    final restoredChild = await restored.findById(child.id);
    expect(restoredRoot?.text, root.text);
    expect(restoredChild?.parentId, root.id);
    expect(restoredChild?.text, child.text);
    expect(restoredChild?.occurredAt, child.occurredAt);

    final restoredPayload = jsonDecode(
      utf8.decode(await restored.readValidatedSnapshotBytes()),
    ) as Map<String, dynamic>;
    final restoredItems = (restoredPayload['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(
      restoredItems
          .singleWhere((item) => item['id'] == root.id)
          .containsKey('priority'),
      isFalse,
    );
    expect(
      restoredItems
          .singleWhere((item) => item['id'] == child.id)
          .containsKey('priority'),
      isFalse,
    );
  });

  test(
      'schema v16 legacy priority metadata is ignored and removed from new backups',
      () async {
    final root = TimelineItem(
      id: 'legacy-priority-root',
      type: TimelineItemType.activity,
      text: 'موضوع قدیمی',
      createdAt: DateTime.utc(2026, 12, 19, 8),
      subjectType: TrackedSubjectType.followUp,
      occurredAt: DateTime.utc(2026, 12, 22, 8),
      reminderAt: DateTime.utc(2026, 12, 21, 8),
      description: 'توضیحات باید حفظ شود',
    );
    await repository.upsert(root);
    final bytes = await repository.readValidatedSnapshotBytes();
    final payload = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    payload['schemaVersion'] = 16;
    final items =
        (payload['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    final rootJson = items.singleWhere((item) => item['id'] == root.id);
    rootJson['medicationConsumptionHistory'] = <Object>[];
    rootJson['priority'] = 'retired-unknown-value';

    final restored = JsonFileTimelineRepository(
      File('${tempDirectory.path}/legacy-v16-restored.json'),
    );
    await restored
        .restoreValidatedSnapshotBytes(utf8.encode(jsonEncode(payload)));
    final actual = (await restored.findById(root.id))!;
    expect(actual.description, 'توضیحات باید حفظ شود');
    expect(actual.occurredAt, root.occurredAt);
    expect(actual.reminderAt, root.reminderAt);

    final restoredBytes = await restored.readValidatedSnapshotBytes();
    final restoredPayload =
        jsonDecode(utf8.decode(restoredBytes)) as Map<String, dynamic>;
    final restoredItems = (restoredPayload['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(
      restoredItems
          .singleWhere((item) => item['id'] == root.id)
          .containsKey('priority'),
      isFalse,
    );
  });

  test(
      'schema v21 stores date-only fields as calendar strings and restores their precision',
      () async {
    final dateOnly = DateTime(2026, 12, 21);
    final item = TimelineItem(
      id: 'date-only-round-trip',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'پیگیری بدون ساعت',
      createdAt: DateTime.utc(2026, 12, 20, 10),
      occurredAt: dateOnly,
      occurredAtHasTime: false,
      nextActionAt: dateOnly,
      nextActionAtHasTime: false,
      reminderAt: dateOnly,
      reminderAtHasTime: false,
    );

    await repository.upsert(item);

    final raw =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    expect(raw['schemaVersion'], 21);
    final stored =
        (raw['items'] as List<dynamic>).single as Map<String, dynamic>;
    expect(stored['occurredAt'], '2026-12-21');
    expect(stored['nextActionAt'], '2026-12-21');
    expect(stored['reminderAt'], '2026-12-21');

    final reopened = JsonFileTimelineRepository(storageFile);
    final restored = await reopened.findById(item.id);
    expect(restored!.occurredAt, dateOnly);
    expect(restored.occurredAtHasTime, isFalse);
    expect(restored.nextActionAt, dateOnly);
    expect(restored.nextActionAtHasTime, isFalse);
    expect(restored.reminderAt, dateOnly);
    expect(restored.reminderAtHasTime, isFalse);
  });

  test(
      'schema v18 midnight timestamps remain time-bearing through v21 migration',
      () async {
    final legacy = jsonDecode(
      await File('test/fixtures/timeline_schema_v18_recovery.json')
          .readAsString(),
    ) as Map<String, dynamic>;
    final legacyItem =
        (legacy['items'] as List<dynamic>).single as Map<String, dynamic>;
    legacyItem['occurredAt'] = '2026-12-21T00:00:00.000Z';
    legacyItem['nextActionAt'] = '2026-12-21T00:00:00.000Z';
    legacyItem['reminderAt'] = '2026-12-21T00:00:00.000Z';
    await storageFile.writeAsString(jsonEncode(legacy));

    final restored = (await repository.listNewestFirst()).single;
    expect(restored.occurredAt, DateTime.utc(2026, 12, 21));
    expect(restored.occurredAtHasTime, isTrue);
    expect(restored.nextActionAt, DateTime.utc(2026, 12, 21));
    expect(restored.nextActionAtHasTime, isTrue);
    expect(restored.reminderAt, DateTime.utc(2026, 12, 21));
    expect(restored.reminderAtHasTime, isTrue);
  });

  test('snapshot schema v22 persists event IANA timezone identity', () async {
    await repository.upsert(
      TimelineItem(
        id: 'zoned-backup-item',
        type: TimelineItemType.event,
        text: 'قرار در برلین',
        createdAt: DateTime.utc(2026, 12, 28, 8),
        occurredAt: DateTime(2027, 1, 2, 9),
        reminderAt: DateTime(2027, 1, 2, 8),
        timeZoneId: 'Europe/Berlin',
      ),
    );

    final encoded = jsonDecode(await storageFile.readAsString())
        as Map<String, dynamic>;
    expect(encoded['schemaVersion'], 22);
    final encodedItem = (encoded['items'] as List<dynamic>).single
        as Map<String, dynamic>;
    expect(encodedItem['timeZoneId'], 'Europe/Berlin');

    final reopened = JsonFileTimelineRepository(storageFile);
    expect(
      (await reopened.listNewestFirst()).single.timeZoneId,
      'Europe/Berlin',
    );
  });

  test('legacy schema v21 remains zone-null and is not backfilled', () async {
    await repository.upsert(
      TimelineItem(
        id: 'legacy-zone-item',
        type: TimelineItemType.event,
        text: 'قرار قدیمی',
        createdAt: DateTime.utc(2026, 12, 27, 8),
        occurredAt: DateTime(2027, 1, 2, 9),
      ),
    );
    final legacy = jsonDecode(await storageFile.readAsString())
        as Map<String, dynamic>;
    legacy['schemaVersion'] = 21;
    ((legacy['items'] as List<dynamic>).single as Map<String, dynamic>)
        .remove('timeZoneId');
    await storageFile.writeAsString(jsonEncode(legacy));

    final reopened = JsonFileTimelineRepository(storageFile);
    final restored = (await reopened.listNewestFirst()).single;
    expect(restored.id, 'legacy-zone-item');
    expect(restored.timeZoneId, isNull);
  });

}
