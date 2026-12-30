import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_backup_service.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory directory;
  late SqliteTimelineRepository source;
  late SqliteTimelineRepository target;

  setUp(() async {
    directory =
        await Directory.systemTemp.createTemp('yadnegar-sqlite-backup-');
    source = SqliteTimelineRepository(
      databasePath: '${directory.path}/source.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    target = SqliteTimelineRepository(
      databasePath: '${directory.path}/target.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await source.initialize();
    await target.initialize();
  });

  tearDown(() async {
    await source.close();
    await target.close();
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test('exports a native SQLite file and restores its relational data',
      () async {
    final subject = TimelineItem(
      id: 'backup-subject',
      type: TimelineItemType.note,
      text: 'موضوع پشتیبان',
      createdAt: DateTime.utc(2026, 12, 30, 8),
    );
    final followUp = TimelineItem(
      id: 'backup-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری مستقل',
      createdAt: DateTime.utc(2026, 12, 30, 9),
      occurredAt: DateTime.utc(2026, 12, 30, 9),
    );
    await source.upsert(subject);
    await source.upsert(followUp);

    final service = SqliteTimelineBackupService(
      repository: source,
      clock: () => DateTime.utc(2026, 12, 30, 10),
    );
    final file = await service.createSnapshot(directory);
    expect(file.path, endsWith('.sqlite3'));
    final bytes = await file.readAsBytes();
    expect(String.fromCharCodes(bytes.take(16)), 'SQLite format 3\u0000');

    await target.restoreValidatedSnapshotBytes(bytes);
    expect((await target.findById(subject.id))?.text, subject.text);
    final restoredFollowUp = await target.findById(followUp.id);
    expect(restoredFollowUp?.parentId, subject.id);
    expect(restoredFollowUp?.occurredAt, followUp.occurredAt);
  });

  test('rejects invalid SQLite bytes without changing target data', () async {
    final existing = TimelineItem(
      id: 'preserve-target',
      type: TimelineItemType.note,
      text: 'داده مقصد حفظ شود',
      createdAt: DateTime.utc(2026, 12, 30, 8),
    );
    await target.upsert(existing);

    await expectLater(
      target.restoreValidatedSnapshotBytes(const <int>[1, 2, 3, 4]),
      throwsA(isA<FormatException>()),
    );

    expect((await target.findById(existing.id))?.text, existing.text);
  });
}
