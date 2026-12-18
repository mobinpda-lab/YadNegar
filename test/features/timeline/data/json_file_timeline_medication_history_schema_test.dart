import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  late Directory directory;
  late File file;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('yadnegar-medication-history-schema-');
    file = File('${directory.path}/timeline.json');
  });

  tearDown(() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  test('migrates schema v10 legacy consumption into a first-class Timeline event', () async {
    final scheduledAt = DateTime.utc(2026, 12, 4, 8);
    await file.writeAsString(jsonEncode(<String, Object?>{
      'schemaVersion': 10,
      'projects': <Object>[],
      'categories': <Object>[],
      'tags': <Object>[],
      'items': <Object?>[
        <String, Object?>{
          'id': 'subject-1',
          'type': 'note',
          'text': 'موضوع دارو',
          'createdAt': DateTime.utc(2026, 12, 3, 8).toIso8601String(),
          'occurredAt': null,
          'reminderRecurrence': 'none',
          'reminderKind': 'standard',
          'followUpStatus': 'open',
        },
        <String, Object?>{
          'id': 'medication-v10',
          'type': 'activity',
          'text': 'یادآور دارو',
          'description': null,
          'projectId': null,
          'categoryId': null,
          'tagIds': <String>[],
          'nextActionAt': null,
          'createdAt': scheduledAt.toIso8601String(),
          'parentId': 'subject-1',
          'occurredAt': null,
          'reminderAt': scheduledAt.toIso8601String(),
          'reminderRecurrence': 'none',
          'reminderKind': 'medicationConsumption',
          'medicationName': 'نمونه',
          'medicationAmount': null,
          'medicationUnit': null,
          'medicationIntervalMs': 21600000,
          'scheduledAt': scheduledAt.toIso8601String(),
          'actualTakenAt': '2026-12-04T08:30:00.000Z',
          'followUpStatus': 'open',
        },
      ],
    }));

    final repository = JsonFileTimelineRepository(file);
    final restored = await repository.findById('medication-v10');
    final restoredSubject = await repository.findById('subject-1');

    expect(restoredSubject, isNotNull);
    expect(restoredSubject!.reminderRecurrence, TimelineReminderRecurrence.none);
    expect(restoredSubject.reminderKind, TimelineReminderKind.standard);
    expect(restoredSubject.followUpStatus, TimelineFollowUpStatus.open);
    expect(restored, isNotNull);
    final restoredItem = restored!;
    expect(restoredItem.medicationName, 'نمونه');
    expect(restoredItem.reminderAt, scheduledAt);
    final event = (await repository.listNewestFirst()).singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(event.actualTakenAt, DateTime.utc(2026, 12, 4, 8, 30));
    expect(event.scheduledAt, isNull);
    expect(event.medicationAmount, isNull);
    expect(event.medicationUnit, isNull);
    expect(event.medicationScheduleSourceId, restoredItem.id);

    await repository.upsert(restoredItem);
    final migrated = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(migrated['schemaVersion'], JsonFileTimelineRepository.schemaVersion);
    final items = migrated['items'] as List<dynamic>;
    final item = items.cast<Map<String, dynamic>>().singleWhere((entry) => entry['id'] == 'medication-v10');
    expect(item['id'], 'medication-v10');
    expect(item['medicationName'], 'نمونه');
    expect(item.containsKey('medicationConsumptionHistory'), isFalse);
    final eventJson = items.cast<Map<String, dynamic>>().singleWhere((entry) => entry['id'] == event.id);
    expect(eventJson['reminderKind'], 'medicationConsumptionEvent');
    expect(eventJson['actualTakenAt'], '2026-12-04T08:30:00.000Z');
    expect(eventJson['medicationScheduleSourceId'], restoredItem.id);
  });

  test('migrates schema v16 histories to stable Timeline events exactly once and rolls back failed writes', () async {
    final seedRepository = JsonFileTimelineRepository(file);
    final createdAt = DateTime.utc(2026, 12, 17, 7);
    final plannedOne = DateTime.utc(2026, 12, 17, 8);
    final actualOne = DateTime.utc(2026, 12, 17, 8, 12);
    final plannedTwo = DateTime.utc(2026, 12, 17, 16);
    final actualTwo = DateTime.utc(2026, 12, 17, 16, 5);
    final plannedThree = DateTime.utc(2026, 12, 18, 0);
    final actualThree = DateTime.utc(2026, 12, 18, 0, 7);
    await seedRepository.upsert(TimelineItem(
      id: 'subject-v16',
      type: TimelineItemType.activity,
      text: 'داروی نسخه ۱۶',
      createdAt: createdAt,
      subjectType: TrackedSubjectType.medicationReminder,
    ));
    await seedRepository.upsert(TimelineItem(
      id: 'schedule-v16',
      parentId: 'subject-v16',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: createdAt,
      reminderAt: DateTime.utc(2026, 12, 18, 8),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 2,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      scheduledAt: DateTime.utc(2026, 12, 18, 8),
      actualTakenAt: actualTwo,
    ));

    final legacy = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    legacy['schemaVersion'] = 16;
    final rawItems = legacy['items'] as List<dynamic>;
    // Schema v16 requires the legacy history list on every item, including
    // subjects and non-medication entries with no consumption history.
    for (final entry in rawItems.cast<Map<String, dynamic>>()) {
      entry.putIfAbsent('medicationConsumptionHistory', () => <Object?>[]);
    }
    final scheduleJson = rawItems.cast<Map<String, dynamic>>()
        .singleWhere((item) => item['id'] == 'schedule-v16');
    scheduleJson['medicationConsumptionHistory'] = <Map<String, Object?>>[
      <String, Object?>{
        'id': 'dose-v16-1',
        'scheduledAt': plannedOne.toIso8601String(),
        'actualTakenAt': actualOne.toIso8601String(),
        'medicationName': 'نمونه',
        'medicationAmount': 2,
        'medicationUnit': 'قرص',
      },
      <String, Object?>{
        'id': 'dose-v16-2',
        'scheduledAt': plannedTwo.toIso8601String(),
        'actualTakenAt': actualTwo.toIso8601String(),
        'medicationName': 'نمونه',
        'medicationAmount': 2,
        'medicationUnit': 'قرص',
      },
      <String, Object?>{
        'id': 'dose-v16-3',
        'scheduledAt': plannedThree.toIso8601String(),
        'actualTakenAt': actualThree.toIso8601String(),
        'medicationName': null,
        'medicationAmount': null,
        'medicationUnit': null,
      },
    ];
    await file.writeAsString(jsonEncode(legacy), flush: true);

    final failingRepository = JsonFileTimelineRepository(
      file,
      temporarySnapshotWriter: (temporaryFile, contents) async {
        throw FileSystemException('simulated migration write failure', temporaryFile.path);
      },
    );
    await expectLater(
      failingRepository.listNewestFirst(),
      throwsA(isA<FileSystemException>()),
    );
    final untouched = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(untouched['schemaVersion'], 16);
    final untouchedSchedule = (untouched['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .singleWhere((item) => item['id'] == 'schedule-v16');
    expect(untouchedSchedule['medicationConsumptionHistory'], hasLength(3));

    final reopened = JsonFileTimelineRepository(file);
    final items = await reopened.listNewestFirst();
    final events = items.where((item) => item.isMedicationConsumptionEvent).toList();
    expect(events, hasLength(3));
    expect(events.map((event) => event.id).toSet(), <String>{
      'medication-dose-subject-v16-dose-v16-1',
      'medication-dose-subject-v16-dose-v16-2',
      'medication-dose-subject-v16-dose-v16-3',
    });
    expect(events.map((event) => event.scheduledAt).toSet(), <DateTime>{
      plannedOne,
      plannedTwo,
      plannedThree,
    });
    expect(events.map((event) => event.actualTakenAt).toSet(), <DateTime>{
      actualOne,
      actualTwo,
      actualThree,
    });
    expect(events.every((event) => event.medicationScheduleSourceId == 'schedule-v16'), isTrue);
    final incomplete = events.singleWhere((event) => event.id.endsWith('dose-v16-3'));
    expect(incomplete.medicationName, isNull);
    expect(incomplete.medicationAmount, isNull);
    expect(incomplete.medicationUnit, isNull);
    final active = await reopened.findById('schedule-v16');
    expect(active, isNotNull);
    expect(active!.medicationConsumptionHistory, isEmpty);

    final persisted = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(persisted['schemaVersion'], JsonFileTimelineRepository.schemaVersion);
    final persistedSchedule = (persisted['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .singleWhere((item) => item['id'] == 'schedule-v16');
    expect(persistedSchedule.containsKey('medicationConsumptionHistory'), isFalse);

    final afterRestart = await JsonFileTimelineRepository(file).listNewestFirst();
    expect(afterRestart.where((item) => item.isMedicationConsumptionEvent), hasLength(3));
  });

  test('rejects malformed medication history instead of silently discarding it', () async {
    final now = DateTime.utc(2026, 12, 4, 8);
    await file.writeAsString(jsonEncode(<String, Object?>{
      'schemaVersion': 11,
      'projects': <Object>[],
      'categories': <Object>[],
      'tags': <Object>[],
      'items': <Object?>[
        <String, Object?>{
          'id': 'medication-invalid-history',
          'type': 'activity',
          'text': 'یادآور دارو',
          'createdAt': now.toIso8601String(),
          'parentId': 'subject-1',
          'reminderAt': now.toIso8601String(),
          'reminderRecurrence': 'none',
          'reminderKind': 'medicationConsumption',
          'medicationName': 'نمونه',
          'medicationAmount': 1,
          'medicationUnit': 'قرص',
          'medicationIntervalMs': const Duration(hours: 6).inMilliseconds,
          'scheduledAt': now.toIso8601String(),
          'actualTakenAt': null,
          'followUpStatus': 'open',
          'medicationConsumptionHistory': <Object?>[
            <String, Object?>{'id': 'broken'},
          ],
        },
      ],
    }));

    final repository = JsonFileTimelineRepository(file);
    await expectLater(repository.listNewestFirst(), throwsFormatException);
  });

  test('round-trips independent dose events in canonical Timeline JSON', () async {
    final scheduled = DateTime.utc(2026, 12, 4, 8);
    final firstTaken = DateTime.utc(2026, 12, 4, 8, 15);
    final item = TimelineItem(
      id: 'medication-v11',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: scheduled,
      reminderAt: firstTaken.add(const Duration(hours: 6)),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 6),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: firstTaken,
      scheduledAt: firstTaken.add(const Duration(hours: 6)),
      actualTakenAt: firstTaken,
    );

    final repository = JsonFileTimelineRepository(file);
    await repository.upsert(
      TimelineItem(
        id: 'subject-1',
        type: TimelineItemType.note,
        text: 'موضوع دارو',
        createdAt: scheduled,
      ),
    );
    await repository.upsert(item);
    await repository.upsert(TimelineItem(
      id: 'medication-dose-subject-1-dose-1',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: firstTaken,
      occurredAt: firstTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      scheduledAt: scheduled,
      actualTakenAt: firstTaken,
      medicationScheduleSourceId: item.id,
    ));
    final reopened = JsonFileTimelineRepository(file);
    final restored = await reopened.findById(item.id);

    expect(restored, isNotNull);
    final restoredSchedule = restored!;
    final event = (await reopened.listNewestFirst()).singleWhere((entry) => entry.isMedicationConsumptionEvent);
    expect(event.actualTakenAt, firstTaken);
    expect(event.scheduledAt, scheduled);
    expect(event.medicationScheduleSourceId, item.id);
    expect(restoredSchedule.medicationScheduleMode, MedicationScheduleMode.fixedFromFirstConsumption);
    expect(restoredSchedule.medicationScheduleAnchorAt, firstTaken);
  });
  test('schema v14 preserves legacy floating fixedInterval without inventing an anchor', () async {
    final planned = DateTime.utc(2026, 12, 5, 8);
    final taken = DateTime.utc(2026, 12, 5, 9);
    final repository = JsonFileTimelineRepository(file);
    await repository.upsert(
      TimelineItem(
        id: 'legacy-subject',
        type: TimelineItemType.note,
        text: 'موضوع دارو',
        createdAt: planned,
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.standard,
      ),
    );
    await repository.upsert(
      TimelineItem(
        id: 'legacy-medication',
        parentId: 'legacy-subject',
        type: TimelineItemType.activity,
        text: 'مصرف کردم',
        createdAt: planned,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 6),
        medicationScheduleMode: MedicationScheduleMode.fixedInterval,
        scheduledAt: planned,
        actualTakenAt: taken,
      ),
    );

    final payload = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    payload['schemaVersion'] = 14;
    final items = payload['items'] as List<dynamic>;
    for (final entry in items.cast<Map<String, dynamic>>()) {
      entry['medicationConsumptionHistory'] = <Object?>[];
    }
    final medication = items.cast<Map<String, dynamic>>().singleWhere(
      (entry) => entry['id'] == 'legacy-medication',
    );
    medication.remove('medicationScheduleAnchorAt');
    medication['medicationConsumptionHistory'] = <Object?>[];
    await file.writeAsString(jsonEncode(payload), flush: true);

    final restored = await JsonFileTimelineRepository(file).findById('legacy-medication');
    expect(restored, isNotNull);
    final restoredItem = restored!;
    expect(restoredItem.medicationScheduleMode, MedicationScheduleMode.fixedInterval);
    expect(restoredItem.medicationScheduleAnchorAt, isNull);
    expect(restoredItem.medicationNextDueAt, taken.add(const Duration(hours: 6)));
  });


  test('rejects embedded dose history in schema v17', () async {
    final now = DateTime.utc(2026, 12, 19, 8);
    final seedRepository = JsonFileTimelineRepository(file);
    await seedRepository.upsert(TimelineItem(
      id: 'subject-v17',
      type: TimelineItemType.note,
      text: 'موضوع دارو',
      createdAt: now,
    ));
    await seedRepository.upsert(TimelineItem(
      id: 'schedule-v17',
      parentId: 'subject-v17',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: now,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 6),
    ));
    final payload = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final items = (payload['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    items.singleWhere((item) => item['id'] == 'schedule-v17')['medicationConsumptionHistory'] =
        <Map<String, Object?>>[
      <String, Object?>{
        'id': 'unexpected-legacy-dose',
        'scheduledAt': now.toIso8601String(),
        'actualTakenAt': now.toIso8601String(),
        'medicationName': 'نمونه',
      },
    ];
    await file.writeAsString(jsonEncode(payload), flush: true);
    await expectLater(JsonFileTimelineRepository(file).listNewestFirst(), throwsFormatException);
  });


}
