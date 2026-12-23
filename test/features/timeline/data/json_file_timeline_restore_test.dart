import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  late Directory tempDirectory;
  late File storageFile;
  late File temporaryFile;
  late File backupFile;
  late JsonFileTimelineRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('yadnegar_restore_test_');
    storageFile = File('${tempDirectory.path}/timeline.json');
    temporaryFile = File('${storageFile.path}.tmp');
    backupFile = File('${storageFile.path}.bak');
    repository = JsonFileTimelineRepository(storageFile);

    await repository.upsert(
      TimelineItem(
        id: 'original',
        type: TimelineItemType.note,
        text: 'داده اصلی',
        createdAt: DateTime.utc(2026, 8, 27, 8),
      ),
    );
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('valid snapshot replaces primary through the crash-safe write path', () async {
    final candidate = utf8.encode('''
{
  "schemaVersion": 1,
  "items": [
    {
      "id": "older",
      "type": "note",
      "text": "قدیمی‌تر",
      "createdAt": "2026-08-27T09:00:00.000Z",
      "occurredAt": null
    },
    {
      "id": "newer",
      "type": "event",
      "text": "جدیدتر",
      "createdAt": "2026-08-27T09:30:00.000Z",
      "occurredAt": "2026-08-27T11:00:00.000Z"
    }
  ]
}
''');

    await repository.restoreValidatedSnapshotBytes(candidate);

    final restored = await JsonFileTimelineRepository(storageFile).listNewestFirst();
    expect(restored.map((item) => item.id), <String>['newer', 'older']);
    expect(await repository.findById('original'), isNull);
    expect(await temporaryFile.exists(), isFalse);
    expect(await backupFile.exists(), isFalse);
  });

  test('current v18 backup restores when the primary file is missing', () async {
    final fixture = File('test/fixtures/timeline_schema_v18_recovery.json');
    await backupFile.writeAsBytes(await fixture.readAsBytes(), flush: true);
    await storageFile.delete();

    final restored = await repository.listNewestFirst();

    expect(restored.map((item) => item.id), <String>['ci-smoke-1']);
    expect(restored.single.text, 'ci-smoke-recovery');
    expect(await storageFile.exists(), isTrue);
    expect(await temporaryFile.exists(), isFalse);
    expect(await backupFile.exists(), isFalse);
  });

  test('schema v19 backup restores date-only precision after primary loss', () async {
    final dateOnly = DateTime(2026, 12, 21);
    await repository.upsert(
      TimelineItem(
        id: 'date-only-backup',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'تاریخ بدون ساعت',
        createdAt: DateTime.utc(2026, 12, 20, 10),
        occurredAt: dateOnly,
        occurredAtHasTime: false,
        reminderAt: dateOnly,
        reminderAtHasTime: false,
      ),
    );
    final snapshot = await storageFile.readAsBytes();
    await backupFile.writeAsBytes(snapshot, flush: true);
    await storageFile.delete();

    final restored = JsonFileTimelineRepository(storageFile);
    final item = await restored.findById('date-only-backup');

    expect(item, isNotNull);
    expect(item!.occurredAt, dateOnly);
    expect(item.occurredAtHasTime, isFalse);
    expect(item.reminderAt, dateOnly);
    expect(item.reminderAtHasTime, isFalse);
    expect(await storageFile.exists(), isTrue);
    expect(await backupFile.exists(), isFalse);
  });

  test('malformed snapshot is rejected without changing primary bytes', () async {
    final before = await storageFile.readAsBytes();

    await expectLater(
      repository.restoreValidatedSnapshotBytes(utf8.encode('{broken')),
      throwsA(isA<FormatException>()),
    );

    expect(await storageFile.readAsBytes(), before);
    expect((await repository.listNewestFirst()).single.id, 'original');
    expect(await temporaryFile.exists(), isFalse);
    expect(await backupFile.exists(), isFalse);
  });

  test('unsupported schema is rejected without changing primary bytes', () async {
    final before = await storageFile.readAsBytes();

    await expectLater(
      repository.restoreValidatedSnapshotBytes(
        utf8.encode('{"schemaVersion":99,"items":[]}'),
      ),
      throwsA(isA<UnsupportedTimelineStorageSchemaException>()),
    );

    expect(await storageFile.readAsBytes(), before);
    expect((await repository.listNewestFirst()).single.id, 'original');
  });

  test('duplicate ids are rejected without changing primary bytes', () async {
    final before = await storageFile.readAsBytes();
    final duplicate = utf8.encode('''
{
  "schemaVersion": 1,
  "items": [
    {
      "id": "same",
      "type": "note",
      "text": "اول",
      "createdAt": "2026-08-27T09:00:00.000Z",
      "occurredAt": null
    },
    {
      "id": "same",
      "type": "idea",
      "text": "دوم",
      "createdAt": "2026-08-27T10:00:00.000Z",
      "occurredAt": null
    }
  ]
}
''');

    await expectLater(
      repository.restoreValidatedSnapshotBytes(duplicate),
      throwsA(isA<DuplicateTimelineItemIdException>()),
    );

    expect(await storageFile.readAsBytes(), before);
    expect((await repository.listNewestFirst()).single.id, 'original');
  });

  test('blank or invalid UTF-8 backup cannot erase existing Timeline', () async {
    final before = await storageFile.readAsBytes();

    await expectLater(
      repository.restoreValidatedSnapshotBytes(utf8.encode('   ')),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      repository.restoreValidatedSnapshotBytes(<int>[0xff]),
      throwsA(isA<FormatException>()),
    );

    expect(await storageFile.readAsBytes(), before);
    expect((await repository.listNewestFirst()).single.id, 'original');
  });
}
