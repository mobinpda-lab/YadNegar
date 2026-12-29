import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  test(
    'Add Entry child created by the use case persists through SQLite restart and backup restore',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'yadnegar-add-entry-sqlite-',
      );
      addTearDown(() => directory.delete(recursive: true));

      final databasePath = '${directory.path}/yadnegar.sqlite3';
      final legacyJsonFile = File('${directory.path}/timeline.json');
      SqliteTimelineRepository openRepository() => SqliteTimelineRepository(
            databasePath: databasePath,
            legacyJsonFile: legacyJsonFile,
            databaseFactory: databaseFactoryFfi,
          );

      var repository = openRepository();
      addTearDown(() => repository.close());
      await repository.initialize();

      final now = DateTime(2026, 12, 29, 10, 30);
      final subject = TimelineItem(
        id: 'sqlite-add-entry-subject',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'موضوع آزمون SQLite',
        createdAt: now,
      );
      await repository.upsert(subject);

      final addFollowUp = AddTimelineFollowUp(
        repository: repository,
        clock: () => now,
        idGenerator: () => 'sqlite-add-entry-note',
      );
      final created = await addFollowUp.add(
        subjectId: subject.id,
        type: TimelineItemType.note,
        text: '',
      );

      expect(created.parentId, subject.id);
      expect(created.type, TimelineItemType.note);
      expect(created.reminderKind, TimelineReminderKind.standard);
      expect(created.text, 'یادداشت');
      expect(created.occurredAt, now.toUtc());

      final saved = await repository.findById(created.id);
      expect(saved, isNotNull);
      expect(saved!.parentId, subject.id);
      expect(saved.type, TimelineItemType.note);
      expect(saved.text, 'یادداشت');
      expect(saved.occurredAt, now.toUtc());
      expect(await legacyJsonFile.exists(), isFalse);

      await repository.close();
      repository = openRepository();
      await repository.initialize();
      final reloaded = await repository.findById(created.id);
      expect(reloaded, isNotNull);
      expect(reloaded!.parentId, subject.id);
      expect(reloaded.type, TimelineItemType.note);
      expect(reloaded.reminderKind, TimelineReminderKind.standard);
      expect(reloaded.text, 'یادداشت');
      expect(reloaded.occurredAt, now.toUtc());

      final backupBytes = await repository.readValidatedSnapshotBytes();
      final restoredRepository = SqliteTimelineRepository(
        databasePath: '${directory.path}/restored.sqlite3',
        legacyJsonFile: File('${directory.path}/restored-legacy.json'),
        databaseFactory: databaseFactoryFfi,
      );
      addTearDown(() => restoredRepository.close());
      await restoredRepository.initialize();
      await restoredRepository.restoreValidatedSnapshotBytes(backupBytes);

      final restored = await restoredRepository.findById(created.id);
      expect(restored, isNotNull);
      expect(restored!.parentId, subject.id);
      expect(restored.type, TimelineItemType.note);
      expect(restored.reminderKind, TimelineReminderKind.standard);
      expect(restored.text, 'یادداشت');
      expect(restored.occurredAt, now.toUtc());
    },
  );
}
