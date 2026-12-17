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
    expect(restored!.medicationName, 'نمونه');
    expect(restored.reminderAt, scheduledAt);
    final event = (await repository.listNewestFirst()).singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(event.actualTakenAt, DateTime.utc(2026, 12, 4, 8, 30));
    expect(event.scheduledAt, isNull);
    expect(event.medicationAmount, isNull);
    expect(event.medicationUnit, isNull);
    expect(event.medicationScheduleSourceId, restored.id);

    await repository.upsert(restored);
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
    expect(eventJson['medicationScheduleSourceId'], restored.id);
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
    final event = (await reopened.listNewestFirst()).singleWhere((entry) => entry.isMedicationConsumptionEvent);
    expect(event.actualTakenAt, firstTaken);
    expect(event.scheduledAt, scheduled);
    expect(event.medicationScheduleSourceId, item.id);
    expect(restored.medicationScheduleMode, MedicationScheduleMode.fixedFromFirstConsumption);
    expect(restored.medicationScheduleAnchorAt, firstTaken);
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
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 6),
        medicationScheduleMode: MedicationScheduleMode.fixedInterval,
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
    final medication = items.cast<Map<String, dynamic>>().singleWhere(
      (entry) => entry['id'] == 'legacy-medication',
    );
    medication.remove('medicationScheduleAnchorAt');
    await file.writeAsString(jsonEncode(payload));

    final restored = await JsonFileTimelineRepository(file).findById('legacy-medication');
    expect(restored, isNotNull);
    expect(restored!.medicationScheduleMode, MedicationScheduleMode.fixedInterval);
    expect(restored.medicationScheduleAnchorAt, isNull);
    expect(restored.medicationNextDueAt, taken.add(const Duration(hours: 6)));
  });

}
