import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  late Directory tempDirectory;
  late File storageFile;
  late JsonFileTimelineRepository repository;

  setUp(() async {
    tempDirectory =
        await Directory.systemTemp.createTemp('yadnegar_reminder_schema_');
    storageFile = File('${tempDirectory.path}/timeline.json');
    repository = JsonFileTimelineRepository(storageFile);
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('reads schema v1 unchanged and upgrades it on the next safe write',
      () async {
    await storageFile.writeAsString(
      '''
{
  "schemaVersion": 1,
  "items": [
    {
      "id": "legacy-note",
      "type": "note",
      "text": "داده قدیمی",
      "createdAt": "2026-08-27T06:00:00.000Z",
      "occurredAt": null
    }
  ]
}
''',
      flush: true,
    );

    final legacyBytes = await storageFile.readAsBytes();
    final items = await repository.listNewestFirst();

    expect(items.single.id, 'legacy-note');
    expect(items.single.parentId, isNull);
    expect(items.single.reminderAt, isNull);
    expect(items.single.reminderRecurrence, TimelineReminderRecurrence.none);
    expect(await storageFile.readAsBytes(), legacyBytes);

    await repository.upsert(items.single);

    final decoded =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], JsonFileTimelineRepository.schemaVersion);
    final storedItem =
        (decoded['items'] as List<dynamic>).single as Map<String, dynamic>;
    expect(storedItem['parentId'], isNull);
    expect(storedItem['reminderAt'], isNull);
    expect(storedItem['reminderRecurrence'], 'none');
  });

  test(
      'reads schema v2 unchanged and preserves reminderAt on current safe write',
      () async {
    const v2 = '''
{
  "schemaVersion": 2,
  "items": [
    {
      "id": "v2-reminder",
      "type": "call",
      "text": "تماس قدیمی",
      "createdAt": "2026-08-27T07:00:00.000Z",
      "occurredAt": null,
      "reminderAt": "2026-08-28T09:30:00.000Z"
    }
  ]
}
''';
    await storageFile.writeAsString(v2, flush: true);
    final before = await storageFile.readAsBytes();

    final item = (await repository.listNewestFirst()).single;

    expect(item.parentId, isNull);
    expect(item.reminderAt, DateTime.utc(2026, 8, 28, 9, 30));
    expect(item.reminderRecurrence, TimelineReminderRecurrence.none);
    expect(await storageFile.readAsBytes(), before);

    await repository.upsert(item);

    final decoded =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], JsonFileTimelineRepository.schemaVersion);
    final storedItem =
        (decoded['items'] as List<dynamic>).single as Map<String, dynamic>;
    expect(storedItem['parentId'], isNull);
    expect(storedItem['reminderAt'], '2026-08-28T09:30:00.000Z');
    expect(storedItem['reminderRecurrence'], 'none');
  });

  test('reads schema v3 recurrence as root and upgrades on safe write',
      () async {
    const v3 = '''
{
  "schemaVersion": 3,
  "items": [
    {
      "id": "daily-reminder",
      "type": "note",
      "text": "پیگیری روزانه",
      "createdAt": "2026-08-27T07:00:00.000Z",
      "occurredAt": null,
      "reminderAt": "2026-08-28T09:30:00.000Z",
      "reminderRecurrence": "daily"
    }
  ]
}
''';
    await storageFile.writeAsString(v3, flush: true);

    final item = (await repository.listNewestFirst()).single;
    expect(item.parentId, isNull);
    expect(item.reminderRecurrence, TimelineReminderRecurrence.daily);

    await repository.upsert(item);
    final decoded =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], JsonFileTimelineRepository.schemaVersion);
  });

  test('current schema round-trips daily reminder recurrence', () async {
    final createdAt = DateTime.utc(2026, 8, 27, 7);
    final reminderAt = DateTime.utc(2026, 8, 28, 9, 30);

    await repository.upsert(
      TimelineItem(
        id: 'daily-reminder',
        type: TimelineItemType.note,
        text: 'پیگیری روزانه',
        createdAt: createdAt,
        reminderAt: reminderAt,
        reminderRecurrence: TimelineReminderRecurrence.daily,
      ),
    );

    final reloaded =
        (await JsonFileTimelineRepository(storageFile).listNewestFirst())
            .single;
    expect(reloaded.parentId, isNull);
    expect(reloaded.reminderAt, reminderAt);
    expect(reloaded.reminderRecurrence, TimelineReminderRecurrence.daily);

    final decoded =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], JsonFileTimelineRepository.schemaVersion);
    final storedItem =
        (decoded['items'] as List<dynamic>).single as Map<String, dynamic>;
    expect(storedItem['reminderRecurrence'], 'daily');
  });

  test(
      'restoring a valid v2 snapshot upgrades it through the current safe write path',
      () async {
    final v2Snapshot = utf8.encode('''
{
  "schemaVersion": 2,
  "items": [
    {
      "id": "legacy-restore",
      "type": "idea",
      "text": "از پشتیبان قدیمی",
      "createdAt": "2026-08-27T05:00:00.000Z",
      "occurredAt": null,
      "reminderAt": "2026-08-29T10:00:00.000Z"
    }
  ]
}
''');

    await repository.restoreValidatedSnapshotBytes(v2Snapshot);

    final decoded =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], JsonFileTimelineRepository.schemaVersion);
    final restored = (await repository.listNewestFirst()).single;
    expect(restored.id, 'legacy-restore');
    expect(restored.parentId, isNull);
    expect(restored.reminderAt, DateTime.utc(2026, 8, 29, 10));
    expect(restored.reminderRecurrence, TimelineReminderRecurrence.none);
  });

  test('backup snapshot preserves weekly recurrence in current schema',
      () async {
    final reminderAt = DateTime.utc(2026, 8, 28, 10);
    await repository.upsert(
      TimelineItem(
        id: 'backup-reminder',
        type: TimelineItemType.call,
        text: 'تماس هفتگی',
        createdAt: DateTime.utc(2026, 8, 27, 10),
        reminderAt: reminderAt,
        reminderRecurrence: TimelineReminderRecurrence.weekly,
      ),
    );

    final snapshot = utf8.decode(await repository.readValidatedSnapshotBytes());
    final decoded = jsonDecode(snapshot) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], JsonFileTimelineRepository.schemaVersion);
    final storedItem =
        (decoded['items'] as List<dynamic>).single as Map<String, dynamic>;
    expect(storedItem['parentId'], isNull);
    expect(storedItem['reminderAt'], reminderAt.toIso8601String());
    expect(storedItem['reminderRecurrence'], 'weekly');
  });

  test('schema v3 rejects an invalid recurrence value', () async {
    await storageFile.writeAsString(
      '{"schemaVersion":3,"items":[{"id":"bad","type":"note","text":"bad","createdAt":"2026-08-27T06:00:00.000Z","occurredAt":null,"reminderAt":"2026-08-28T06:00:00.000Z","reminderRecurrence":"monthly"}]}',
      flush: true,
    );

    await expectLater(
      repository.listNewestFirst(),
      throwsA(isA<FormatException>()),
    );
  });
  test('current schema v21 round-trips standalone general reminder semantics',
      () async {
    final now = DateTime.utc(2026, 12, 8, 17, 0);
    final reminderAt = now.add(const Duration(hours: 2));
    final subject = TimelineItem(
      id: 'general-reminder-subject',
      type: TimelineItemType.activity,
      text: 'موضوع',
      createdAt: now,
    );
    await repository.upsert(subject);
    await repository.upsert(
      TimelineItem(
        id: 'general-reminder-v12',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور',
        createdAt: now,
        occurredAt: now,
        reminderAt: reminderAt,
        reminderKind: TimelineReminderKind.general,
      ),
    );

    final reloadedItems =
        await JsonFileTimelineRepository(storageFile).listNewestFirst();
    final reloaded =
        reloadedItems.singleWhere((item) => item.id == 'general-reminder-v12');
    expect(JsonFileTimelineRepository.schemaVersion, 21);
    expect(reloaded.isGeneralReminder, isTrue);
    expect(reloaded.reminderKind, TimelineReminderKind.general);
    expect(reloaded.reminderAt, reminderAt);

    final decoded =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], 21);
    final storedItem = (decoded['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .singleWhere((item) => item['id'] == 'general-reminder-v12');
    expect(storedItem['reminderKind'], 'general');

    final snapshot = await repository.readValidatedSnapshotBytes();
    await repository.restoreValidatedSnapshotBytes(snapshot);
    final restoredItems = await repository.listNewestFirst();
    final restored =
        restoredItems.singleWhere((item) => item.id == 'general-reminder-v12');
    expect(restored.isGeneralReminder, isTrue);
    expect(restored.reminderKind, TimelineReminderKind.general);
  });

  test('schema v21 round-trips archive metadata in backup interchange', () async {
    final subject = TimelineItem(
      id: 'archived-json-subject',
      type: TimelineItemType.note,
      text: 'موضوع بایگانی‌شده',
      createdAt: DateTime.utc(2026, 12, 27, 8),
    );
    await repository.upsert(subject);
    final archivedAt = DateTime.utc(2026, 12, 27, 10, 30);

    expect(await repository.archiveSubject(subject.id, archivedAt), isTrue);
    final reloaded =
        (await JsonFileTimelineRepository(storageFile).listArchivedSubjects())
            .single;
    expect(reloaded.isArchived, isTrue);
    expect(reloaded.archivedAt, archivedAt);

    final payload =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    expect(payload['schemaVersion'], 21);
    final stored = (payload['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .single;
    expect(stored['archivedAt'], archivedAt.toIso8601String());

    expect(await repository.restoreSubject(subject.id), isTrue);
    expect((await repository.listArchivedSubjects()), isEmpty);
  });

  test('schema v20 remains readable and upgrades safely to v21', () async {
    await repository.upsert(
      TimelineItem(
        id: 'legacy-v20-subject',
        type: TimelineItemType.note,
        text: 'موضوع نسخه بیست',
        createdAt: DateTime.utc(2026, 12, 27, 8),
      ),
    );
    final payload =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    payload['schemaVersion'] = 20;
    for (final item in payload['items'] as List<dynamic>) {
      (item as Map<String, dynamic>).remove('archivedAt');
    }
    await storageFile.writeAsString(jsonEncode(payload), flush: true);
    repository = JsonFileTimelineRepository(storageFile);

    final legacy = (await repository.listNewestFirst()).single;
    expect(legacy.isArchived, isFalse);
    expect(legacy.archivedAt, isNull);

    await repository.upsert(legacy);
    final upgraded =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    expect(upgraded['schemaVersion'], 21);
    final stored = (upgraded['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .single;
    expect(stored['archivedAt'], isNull);
  });

  test('schema v11 remains readable with the legacy standard reminder kind',
      () async {
    const legacyV11 = '''
{
  "schemaVersion": 11,
  "projects": [],
  "categories": [],
  "tags": [],
  "items": [
    {
      "id": "legacy-v11-reminder",
      "type": "activity",
      "text": "پیگیری قدیمی",
      "createdAt": "2026-12-08T17:00:00.000Z",
      "parentId": null,
      "occurredAt": null,
      "reminderAt": null,
      "reminderRecurrence": "none",
      "reminderKind": "standard",
      "followUpStatus": "open",
      "medicationConsumptionHistory": []
    }
  ]
}
''';
    await storageFile.writeAsString(legacyV11, flush: true);
    final before = await storageFile.readAsBytes();
    final items = await repository.listNewestFirst();
    expect(items.single.reminderKind, TimelineReminderKind.standard);
    expect(await storageFile.readAsBytes(), before);
  });

  test('schema v19 planned timestamps remain time-bearing after v21 migration',
      () async {
    final root = TimelineItem(
      id: 'legacy-root',
      type: TimelineItemType.activity,
      text: 'موضوع',
      createdAt: DateTime(2026, 12, 27, 19),
    );
    final child = TimelineItem(
      id: 'legacy-planned',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'اقدام قدیمی',
      createdAt: DateTime(2026, 12, 27, 20),
      occurredAt: DateTime(2026, 12, 27, 21),
      scheduledAt: DateTime(2026, 12, 28, 9, 30),
    );
    await repository.upsert(root);
    await repository.upsert(child);

    final payload =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    payload['schemaVersion'] = 19;
    for (final item in (payload['items'] as List<dynamic>)) {
      (item as Map<String, dynamic>).remove('scheduledAtHasTime');
    }
    await storageFile.writeAsString(jsonEncode(payload), flush: true);
    repository = JsonFileTimelineRepository(storageFile);

    final legacyChild = (await repository.listNewestFirst())
        .singleWhere((item) => item.id == child.id);
    expect(legacyChild.scheduledAtHasTime, isTrue);
    expect(legacyChild.scheduledAt, DateTime(2026, 12, 28, 9, 30));

    await repository.upsert(legacyChild);
    final upgraded =
        jsonDecode(await storageFile.readAsString()) as Map<String, dynamic>;
    final upgradedChild = (upgraded['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .singleWhere((item) => item['id'] == child.id);
    expect(upgraded['schemaVersion'], 21);
    expect(upgradedChild['scheduledAtHasTime'], isTrue);
  });

  test('current schema round-trips date-only planned event time', () async {
    final root = TimelineItem(
      id: 'date-root',
      type: TimelineItemType.note,
      text: 'موضوع',
      createdAt: DateTime(2026, 12, 27, 20),
    );
    final child = TimelineItem(
      id: 'date-child',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'اقدام',
      createdAt: DateTime(2026, 12, 27, 21),
      occurredAt: DateTime(2026, 12, 27, 21),
      scheduledAt: DateTime(2026, 12, 28),
      scheduledAtHasTime: false,
    );
    await repository.upsert(root);
    await repository.upsert(child);

    final restored =
        (await JsonFileTimelineRepository(storageFile).listNewestFirst())
            .singleWhere((item) => item.id == child.id);
    expect(restored.scheduledAt, DateTime(2026, 12, 28));
    expect(restored.scheduledAtHasTime, isFalse);
  });
}
