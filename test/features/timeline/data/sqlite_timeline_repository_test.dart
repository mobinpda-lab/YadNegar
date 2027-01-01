import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/application/manage_subject_checklist.dart';
import 'package:yadnegar/features/timeline/data/encrypted_timeline_backup_service.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_checklist_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_storage_exceptions.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory directory;
  late SqliteTimelineRepository repository;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('yadnegar-sqlite-test-');
    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
  });

  tearDown(() async {
    await repository.close();
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test('atomically persists an activity and its independent next action',
      () async {
    await repository.initialize();
    final now = DateTime.utc(2027, 1, 2, 10);
    final subject = TimelineItem(
      id: 'pair-subject',
      type: TimelineItemType.activity,
      text: 'موضوع جفتی',
      createdAt: now,
      subjectType: TrackedSubjectType.followUp,
    );
    final activity = TimelineItem(
      id: 'pair-activity',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'فعالیت انجام‌شده',
      createdAt: now,
      occurredAt: now,
    );
    final nextAction = TimelineItem(
      id: 'pair-next-action',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'اقدام بعدی',
      createdAt: now,
      scheduledAt: now.add(const Duration(days: 1)),
    );

    await repository.upsert(subject);
    await repository.upsertPair(activity, nextAction);

    final persistedActivity = await repository.findById(activity.id);
    final persistedNextAction = await repository.findById(nextAction.id);
    expect(persistedActivity?.actualAt, now);
    expect(persistedNextAction?.actualAt, isNull);
    expect(persistedNextAction?.scheduledAt, now.add(const Duration(days: 1)));
    await expectLater(
      repository.upsertPair(activity, nextAction),
      throwsA(isA<StateError>()),
    );
    expect(await repository.findById(activity.id), isNotNull);
    expect(await repository.findById(nextAction.id), isNotNull);
  });

  test('rolls back the first entry when the second pair entry is invalid',
      () async {
    await repository.initialize();
    final now = DateTime.utc(2027, 1, 2, 10);
    final subject = TimelineItem(
      id: 'rollback-pair-subject',
      type: TimelineItemType.activity,
      text: 'موضوع',
      createdAt: now,
      subjectType: TrackedSubjectType.followUp,
    );
    final first = TimelineItem(
      id: 'rollback-pair-first',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'فعالیت',
      createdAt: now,
      occurredAt: now,
    );
    final invalidSecond = TimelineItem(
      id: 'rollback-pair-second',
      parentId: 'missing-subject',
      type: TimelineItemType.activity,
      text: 'اقدام بعدی',
      createdAt: now,
      scheduledAt: now.add(const Duration(days: 1)),
    );
    await repository.upsert(subject);

    await expectLater(
      repository.upsertPair(first, invalidSecond),
      throwsA(isA<StateError>()),
    );
    expect(await repository.findById(first.id), isNull);
    expect(await repository.findById(invalidSecond.id), isNull);
    expect(await repository.findById(subject.id), isNotNull);
  });

  test(
    'serializes concurrent writes across SQLite repository instances without lost updates',
    () async {
      await repository.initialize();
      final second = SqliteTimelineRepository(
        databasePath: '${directory.path}/yadnegar.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      addTearDown(second.close);
      await second.initialize();

      final items = List<TimelineItem>.generate(
        20,
        (index) => TimelineItem(
          id: 'concurrent-$index',
          type: TimelineItemType.note,
          text: 'نوشتن هم‌زمان $index',
          createdAt: DateTime.utc(2026, 12, 30, 8).add(
            Duration(minutes: index),
          ),
        ),
      );
      await Future.wait(
        items.asMap().entries.map((entry) {
          final target = entry.key.isEven ? repository : second;
          return target.upsert(entry.value);
        }),
      );

      final persisted = await repository.listNewestFirst();
      expect(persisted, hasLength(items.length));
      expect(
        persisted.map((item) => item.id).toSet(),
        items.map((item) => item.id).toSet(),
      );
      for (final item in items) {
        expect((await second.findById(item.id))?.text, item.text);
      }
    },
  );

  test(
    'round-trips UTC instants and preserves local Planned and legacy values',
    () async {
      await repository.initialize();
      final createdAt = DateTime.utc(2026, 12, 27, 12);
      final actualAt = DateTime.utc(2026, 12, 27, 13, 5);
      final plannedAt = DateTime(2026, 12, 28, 8, 30);
      final subject = TimelineItem(
        id: 'instant-subject',
        type: TimelineItemType.activity,
        text: 'موضوع',
        createdAt: createdAt,
        occurredAt: plannedAt,
        occurredAtHasTime: true,
        subjectType: TrackedSubjectType.followUp,
      );
      final event = TimelineItem(
        id: 'instant-follow-up',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'پیگیری ثبت‌شده',
        createdAt: actualAt,
        occurredAt: actualAt,
        occurredAtHasTime: true,
        scheduledAt: plannedAt,
      );
      await repository.upsert(subject);
      await repository.upsert(event);

      final storedSubject = await repository.findById(subject.id);
      final storedEvent = await repository.findById(event.id);
      expect(storedSubject!.createdAt.isUtc, isTrue);
      expect(storedSubject.occurredAt, plannedAt);
      expect(storedSubject.occurredAt!.isUtc, isFalse);
      expect(storedEvent!.createdAt.isUtc, isTrue);
      expect(storedEvent.occurredAt, actualAt);
      expect(storedEvent.occurredAt!.isUtc, isTrue);
      expect(storedEvent.scheduledAt, plannedAt);
      expect(storedEvent.scheduledAt!.isUtc, isFalse);

      final snapshot = await repository.readValidatedSnapshotBytes();
      final restored = SqliteTimelineRepository(
        databasePath: '${directory.path}/instant-restored.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      addTearDown(restored.close);
      await restored.initialize();
      await restored.restoreValidatedSnapshotBytes(snapshot);

      final restoredSubject = await restored.findById(subject.id);
      final restoredEvent = await restored.findById(event.id);
      expect(restoredSubject!.createdAt.isUtc, isTrue);
      expect(restoredSubject.occurredAt!.isUtc, isFalse);
      expect(restoredEvent!.createdAt.isUtc, isTrue);
      expect(restoredEvent.occurredAt!.isUtc, isTrue);
      expect(restoredEvent.scheduledAt!.isUtc, isFalse);
    },
  );

  test(
    'stores tags and medication daily times in normalized relation tables',
    () async {
      await repository.initialize();
      await repository.upsertTag(
        const YadNegarTag(id: 'tag', title: 'برچسب', colorValue: 0xff4169a1),
      );
      final item = TimelineItem(
        id: 'medication',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: DateTime(2026, 12, 1),
        subjectType: TrackedSubjectType.medicationReminder,
        tagIds: const <String>['tag'],
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const <int>[480, 720, 1200],
      );
      await repository.upsert(item);

      final stored = await repository.findById(item.id);
      expect(stored!.medicationDailyTimesMinutes, <int>[480, 720, 1200]);
      expect(stored.tagIds, <String>['tag']);
      final database = await databaseFactoryFfi.openDatabase(
        '${directory.path}/yadnegar.sqlite3',
      );
      try {
        final tagTable = await database.rawQuery(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'timeline_item_tags'",
        );
        final timeTable = await database.rawQuery(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'medication_daily_times'",
        );
        expect(tagTable, hasLength(1));
        expect(timeTable, hasLength(1));
        final mode = await database.rawQuery('PRAGMA journal_mode');
        expect(mode.single.values.single.toString().toLowerCase(), 'wal');
        final foreignKeys = await database.rawQuery('PRAGMA foreign_keys');
        expect(foreignKeys.single.values.single, 1);
        final synchronous = await database.rawQuery('PRAGMA synchronous');
        expect(synchronous.single.values.single, 2);
        final busyTimeout = await database.rawQuery('PRAGMA busy_timeout');
        expect(busyTimeout.single.values.single, 5000);
      } finally {
        await database.close();
      }
    },
  );

  test(
    'rejects cross-subject medication source corruption before editing schedule',
    () async {
      await repository.initialize();
      final planned = DateTime(2026, 12, 24, 8);
      final subject = TimelineItem(
        id: 'medication-owner',
        type: TimelineItemType.note,
        text: 'موضوع دارو',
        createdAt: planned,
        subjectType: TrackedSubjectType.medicationReminder,
      );
      final otherSubject = TimelineItem(
        id: 'other-owner',
        type: TimelineItemType.note,
        text: 'موضوع دیگر',
        createdAt: planned,
        subjectType: TrackedSubjectType.note,
      );
      final active = TimelineItem(
        id: 'active-medication-reminder',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور دارو',
        createdAt: planned,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        medicationNotificationsEnabled: true,
        scheduledAt: planned,
        actualTakenAt: planned,
      );
      final event = TimelineItem(
        id: 'medication-event-owner',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: planned,
        occurredAt: planned,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        scheduledAt: planned,
        actualTakenAt: planned,
        medicationScheduleSourceId: active.id,
      );
      final foreignEvent = TimelineItem(
        id: 'medication-event-foreign',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: planned.add(const Duration(hours: 1)),
        occurredAt: planned.add(const Duration(hours: 1)),
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        scheduledAt: planned,
        actualTakenAt: planned.add(const Duration(hours: 1)),
        medicationScheduleSourceId: active.id,
      );

      await repository.upsert(subject);
      await repository.upsert(otherSubject);
      await repository.upsert(active);
      await repository.upsert(event);
      await repository.upsert(foreignEvent);
      await repository.close();

      // Simulate a pre-existing cross-subject reference that satisfies SQL
      // foreign keys but violates the medication source/owner invariant.
      final database = await databaseFactoryFfi.openDatabase(
        '${directory.path}/yadnegar.sqlite3',
      );
      try {
        await database.update(
          'timeline_items',
          <String, Object?>{'parent_id': otherSubject.id},
          where: 'id = ?',
          whereArgs: <Object?>[foreignEvent.id],
        );
      } finally {
        await database.close();
      }

      repository = SqliteTimelineRepository(
        databasePath: '${directory.path}/yadnegar.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      await repository.initialize();

      await expectLater(
        RecordMedicationConsumption(repository).updateConsumptionRecord(
          event: event,
          scheduledAt: planned,
          actualTakenAt: planned.add(const Duration(minutes: 5)),
          medicationAmount: 2,
          medicationUnit: 'قرص',
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('another subject'),
          ),
        ),
      );

      final activeAfter = await repository.findById(active.id);
      final eventAfter = await repository.findById(event.id);
      expect(activeAfter!.actualTakenAt, planned);
      expect(activeAfter.scheduledAt, planned);
      expect(eventAfter!.actualTakenAt, planned);
      expect(eventAfter.medicationAmount, 1);

      await repository.close();
      final verificationDb = await databaseFactoryFfi.openDatabase(
        '${directory.path}/yadnegar.sqlite3',
      );
      try {
        final foreignRow = await verificationDb.query(
          'timeline_items',
          columns: <String>['parent_id'],
          where: 'id = ?',
          whereArgs: <Object?>[foreignEvent.id],
        );
        expect(foreignRow.single['parent_id'], otherSubject.id);
      } finally {
        await verificationDb.close();
      }
    },
  );

  test(
      'archives tracked subjects without deleting history and restores from SQLite snapshot',
      () async {
    await repository.initialize();
    final createdAt = DateTime(2026, 12, 27, 8);
    final archivedAt = DateTime(2026, 12, 27, 10, 30);
    final subject = TimelineItem(
      id: 'archive-subject',
      type: TimelineItemType.note,
      text: 'موضوع بایگانی‌شده',
      createdAt: createdAt,
      subjectType: TrackedSubjectType.note,
    );
    final followUp = TimelineItem(
      id: 'archive-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری حفظ‌شده',
      createdAt: createdAt.add(const Duration(hours: 1)),
      occurredAt: createdAt.add(const Duration(hours: 1)),
    );
    final olderSubject = TimelineItem(
      id: 'archive-subject-older',
      type: TimelineItemType.note,
      text: 'موضوع قدیمی‌تر در بایگانی',
      createdAt: createdAt.subtract(const Duration(days: 1)),
      subjectType: TrackedSubjectType.note,
    );
    await repository.upsert(subject);
    await repository.upsert(followUp);
    await repository.upsert(olderSubject);

    expect(await repository.archiveSubject(subject.id, archivedAt), isTrue);
    expect(await repository.archiveSubject(subject.id, archivedAt), isFalse);
    expect(
      await repository.archiveSubject(
        olderSubject.id,
        archivedAt.subtract(const Duration(hours: 1)),
      ),
      isTrue,
    );
    expect((await repository.findById(subject.id))?.archivedAt,
        archivedAt.toUtc());
    expect((await repository.findById(followUp.id))?.text, followUp.text);
    expect(
      (await repository.listArchivedSubjects()).map((item) => item.id),
      <String>[subject.id, olderSubject.id],
    );

    final snapshot = await repository.readValidatedSnapshotBytes();
    final restored = SqliteTimelineRepository(
      databasePath: '${directory.path}/archive-restored.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    addTearDown(restored.close);
    await restored.initialize();
    await restored.restoreValidatedSnapshotBytes(snapshot);

    final restoredSubject = await restored.findById(subject.id);
    expect(restoredSubject?.archivedAt, archivedAt.toUtc());
    expect((await restored.findById(followUp.id))?.text, followUp.text);
    expect(await restored.restoreSubject(subject.id), isTrue);
    expect((await restored.findById(subject.id))?.archivedAt, isNull);
    expect(await restored.restoreSubject(olderSubject.id), isTrue);
    expect(await restored.listArchivedSubjects(), isEmpty);
  });

  test('upgrades SQLite v2 with nullable archive metadata and preserves rows',
      () async {
    await repository.initialize();
    final subject = TimelineItem(
      id: 'v2-archive-upgrade',
      type: TimelineItemType.note,
      text: 'موضوع قدیمی',
      createdAt: DateTime(2026, 12, 27, 9),
    );
    await repository.upsert(subject);
    await repository.close();

    final oldDatabase = await databaseFactoryFfi.openDatabase(
      '${directory.path}/yadnegar.sqlite3',
    );
    try {
      await oldDatabase
          .execute('ALTER TABLE timeline_items DROP COLUMN archived_at');
      await oldDatabase
          .execute('ALTER TABLE timeline_items DROP COLUMN time_zone_id');
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN response_target',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN next_follow_up_at',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN next_follow_up_at_has_time',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN reminder_enabled',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN entry_kind',
      );
      await oldDatabase.execute('PRAGMA user_version = 2');
    } finally {
      await oldDatabase.close();
    }

    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    final upgraded = await repository.findById(subject.id);
    expect(upgraded?.text, subject.text);
    expect(upgraded?.archivedAt, isNull);
  });

  test(
    'encrypted-backup interchange snapshot restores into SQLite atomically',
    () async {
      await repository.initialize();
      final root = TimelineItem(
        id: 'backup-root',
        type: TimelineItemType.note,
        text: 'یادداشت',
        createdAt: DateTime(2026, 12, 24, 8),
        subjectType: TrackedSubjectType.note,
        occurredAt: DateTime(2026, 12, 24),
        occurredAtHasTime: false,
      );
      await repository.upsert(root);
      final snapshot = await repository.readValidatedSnapshotBytes();

      final restored = SqliteTimelineRepository(
        databasePath: '${directory.path}/restored.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      addTearDown(restored.close);
      await restored.initialize();
      await restored.restoreValidatedSnapshotBytes(snapshot);

      final actual = await restored.findById(root.id);
      expect(actual, isNotNull);
      expect(actual!.text, root.text);
      expect(actual.occurredAt, root.occurredAt);
      expect(actual.occurredAtHasTime, isFalse);
    },
  );

  test('encrypted backup reads from and restores to SQLite', () async {
    await repository.initialize();
    final root = TimelineItem(
      id: 'encrypted-root',
      type: TimelineItemType.note,
      text: 'پشتیبان رمزگذاری‌شده',
      createdAt: DateTime(2026, 12, 24, 9),
      subjectType: TrackedSubjectType.note,
    );
    await repository.upsert(root);
    final sourceBackup = EncryptedTimelineBackupService(repository: repository);
    final encryptedFile = await sourceBackup.createEncryptedSnapshot(
      directory,
      password: 'correct-horse-battery',
      clock: () => DateTime.utc(2026, 12, 24, 9),
    );

    final restored = SqliteTimelineRepository(
      databasePath: '${directory.path}/encrypted-restored.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    addTearDown(restored.close);
    await restored.initialize();
    final targetBackup = EncryptedTimelineBackupService(repository: restored);
    await targetBackup.restoreEncryptedSnapshot(
      await encryptedFile.readAsBytes(),
      password: 'correct-horse-battery',
    );

    expect((await restored.findById(root.id))?.text, root.text);
  });

  test(
    'upgrades a populated SQLite v6 database and drops obsolete JSON metadata',
    () async {
      await repository.initialize();
      await repository.upsertProject(
        const YadNegarProject(
          id: 'preserve-project',
          title: 'پروژه موجود',
          colorValue: 0xff4169a1,
        ),
      );
      await repository.close();

      final oldDatabase = await databaseFactoryFfi.openDatabase(
        '${directory.path}/yadnegar.sqlite3',
      );
      try {
        await oldDatabase.execute('''
          CREATE TABLE metadata (
            key TEXT PRIMARY KEY NOT NULL,
            value TEXT NOT NULL
          )
        ''');
        await oldDatabase.insert('metadata', <String, Object?>{
          'key': 'legacy_json_import_completed',
          'value': 'complete',
        });
        await oldDatabase.execute(
          'ALTER TABLE timeline_items DROP COLUMN reminder_enabled',
        );
        await oldDatabase.execute(
          'ALTER TABLE timeline_items DROP COLUMN entry_kind',
        );
        await oldDatabase.execute('PRAGMA user_version = 6');
      } finally {
        await oldDatabase.close();
      }

      repository = SqliteTimelineRepository(
        databasePath: '${directory.path}/yadnegar.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      await repository.initialize();
      expect((await repository.listProjects()).single.id, 'preserve-project');
      final database = await databaseFactoryFfi.openDatabase(
        '${directory.path}/yadnegar.sqlite3',
      );
      try {
        final metadata = await database.rawQuery(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'metadata'",
        );
        expect(metadata, isEmpty);
        final version = await database.rawQuery('PRAGMA user_version');
        expect(version.single.values.single, 12);
      } finally {
        await database.close();
      }
    },
  );

  test(
    'rejects unknown persisted enum values instead of silently defaulting',
    () async {
      await repository.initialize();
      final item = TimelineItem(
        id: 'strict-enum-item',
        type: TimelineItemType.note,
        text: 'آزمون تمامیت داده',
        createdAt: DateTime(2026, 12, 24, 10),
      );
      await repository.upsert(item);
      await repository.close();

      const invalidValues = <String, String>{
        'type': 'unknown_item_type',
        'reminder_recurrence': 'unknown_recurrence',
        'reminder_kind': 'unknown_reminder_kind',
        'follow_up_status': 'unknown_follow_up_status',
        'subject_type': 'unknown_subject_type',
        'medication_schedule_mode': 'unknown_medication_schedule_mode',
      };
      const validValues = <String, Object?>{
        'type': 'note',
        'reminder_recurrence': 'none',
        'reminder_kind': 'standard',
        'follow_up_status': 'open',
        'subject_type': null,
        'medication_schedule_mode': null,
      };

      for (final entry in invalidValues.entries) {
        final database = await databaseFactoryFfi.openDatabase(
          '${directory.path}/yadnegar.sqlite3',
        );
        try {
          await database.update(
            'timeline_items',
            <String, Object?>{entry.key: entry.value},
            where: 'id = ?',
            whereArgs: <Object?>[item.id],
          );
        } finally {
          await database.close();
        }

        repository = SqliteTimelineRepository(
          databasePath: '${directory.path}/yadnegar.sqlite3',
          databaseFactory: databaseFactoryFfi,
        );
        try {
          await expectLater(
            repository.findById(item.id),
            throwsA(isA<FormatException>()),
            reason: 'Unknown ${entry.key} must fail closed.',
          );
        } finally {
          await repository.close();
        }

        final resetDatabase = await databaseFactoryFfi.openDatabase(
          '${directory.path}/yadnegar.sqlite3',
        );
        try {
          await resetDatabase.update(
            'timeline_items',
            <String, Object?>{entry.key: validValues[entry.key]},
            where: 'id = ?',
            whereArgs: <Object?>[item.id],
          );
        } finally {
          await resetDatabase.close();
        }
      }
    },
  );

  test('invalid parent reference rolls back the SQLite transaction', () async {
    await repository.initialize();
    final valid = TimelineItem(
      id: 'valid-root',
      type: TimelineItemType.note,
      text: 'معتبر',
      createdAt: DateTime(2026, 12, 24),
      subjectType: TrackedSubjectType.note,
    );
    await repository.upsert(valid);
    final invalid = TimelineItem(
      id: 'orphan-follow-up',
      parentId: 'missing-parent',
      type: TimelineItemType.activity,
      text: 'یتیم',
      createdAt: DateTime(2026, 12, 24),
    );

    await expectLater(
      repository.upsert(invalid),
      throwsA(isA<FormatException>()),
    );
    expect(await repository.findById(valid.id), isNotNull);
    expect(await repository.findById(invalid.id), isNull);
  });

  test(
    'deletes a subject with all Timeline descendants and preserves unrelated records',
    () async {
      await repository.initialize();
      final plannedAt = DateTime(2026, 12, 24, 8);
      final subject = TimelineItem(
        id: 'cascade-subject',
        type: TimelineItemType.note,
        text: 'موضوع دارویی',
        createdAt: plannedAt,
        subjectType: TrackedSubjectType.medicationReminder,
      );
      final followUp = TimelineItem(
        id: 'cascade-follow-up',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'پیگیری وابسته',
        createdAt: plannedAt.add(const Duration(hours: 1)),
      );
      final activeReminder = TimelineItem(
        id: 'cascade-active-reminder',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور دارو',
        createdAt: plannedAt,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'داروی آزمایشی',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        medicationNotificationsEnabled: true,
        scheduledAt: plannedAt,
      );
      final consumption = TimelineItem(
        id: 'cascade-consumption-event',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: plannedAt.add(const Duration(minutes: 5)),
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        medicationName: 'داروی آزمایشی',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        scheduledAt: plannedAt,
        actualTakenAt: plannedAt.add(const Duration(minutes: 5)),
        occurredAt: plannedAt.add(const Duration(minutes: 5)),
        medicationScheduleSourceId: activeReminder.id,
      );
      final unrelated = TimelineItem(
        id: 'unrelated-subject',
        type: TimelineItemType.note,
        text: 'موضوع مستقل',
        createdAt: plannedAt,
        subjectType: TrackedSubjectType.note,
      );

      await repository.upsert(subject);
      await repository.upsert(followUp);
      await repository.upsert(activeReminder);
      await repository.upsert(consumption);
      await repository.upsert(unrelated);

      expect(await repository.deleteById(subject.id), isTrue);

      for (final deletedId in <String>[
        subject.id,
        followUp.id,
        activeReminder.id,
        consumption.id,
      ]) {
        expect(
          await repository.findById(deletedId),
          isNull,
          reason: 'All linked Timeline records must be removed.',
        );
      }
      expect((await repository.findById(unrelated.id))?.text, unrelated.text);
      expect(
        (await repository.listNewestFirst()).map((item) => item.id),
        <String>[unrelated.id],
      );
      expect(await repository.deleteById(subject.id), isFalse);

      await repository.close();
      final database = await databaseFactoryFfi.openDatabase(
        '${directory.path}/yadnegar.sqlite3',
      );
      try {
        final integrity = await database.rawQuery('PRAGMA integrity_check');
        expect(integrity, hasLength(1));
        expect(integrity.single.values.single, 'ok');
        expect(await database.rawQuery('PRAGMA foreign_key_check'), isEmpty);
      } finally {
        await database.close();
      }
    },
  );
  test('round-trips generic planned date-only precision in SQLite and backup',
      () async {
    await repository.initialize();
    final now = DateTime(2026, 12, 27, 21);
    final root = TimelineItem(
      id: 'planned-date-root',
      type: TimelineItemType.note,
      text: 'موضوع',
      createdAt: now,
    );
    final child = TimelineItem(
      id: 'planned-date-event',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'اقدام انجام شد',
      createdAt: now,
      occurredAt: now,
      scheduledAt: DateTime(2026, 12, 28),
      scheduledAtHasTime: false,
    );
    await repository.upsert(root);
    await repository.upsert(child);

    final stored = await repository.findById(child.id);
    expect(stored!.plannedAt, DateTime(2026, 12, 28));
    expect(stored.plannedAtHasTime, isFalse);
    expect(stored.actualAt, now);

    final snapshot = await repository.readValidatedSnapshotBytes();
    final snapshotFile = File('${directory.path}/snapshot.sqlite3');
    await snapshotFile.writeAsBytes(snapshot, flush: true);
    final snapshotDatabase =
        await databaseFactoryFfi.openDatabase(snapshotFile.path);
    try {
      final storedRow = await snapshotDatabase.query(
        'timeline_items',
        columns: <String>['scheduled_at_has_time'],
        where: 'id = ?',
        whereArgs: <Object?>[child.id],
      );
      expect(storedRow.single['scheduled_at_has_time'], 0);
    } finally {
      await snapshotDatabase.close();
    }

    await repository.close();
    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    final reopened = await repository.findById(child.id);
    expect(reopened!.plannedAt, DateTime(2026, 12, 28));
    expect(reopened.plannedAtHasTime, isFalse);
  });

  test('upgrades existing SQLite v1 rows without changing planned timestamps',
      () async {
    await repository.initialize();
    final plannedAt = DateTime(2026, 12, 28, 9, 30);
    final root = TimelineItem(
      id: 'upgrade-root',
      type: TimelineItemType.activity,
      text: 'موضوع',
      createdAt: DateTime(2026, 12, 27, 8),
    );
    final child = TimelineItem(
      id: 'upgrade-event',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'اقدام',
      createdAt: DateTime(2026, 12, 27, 9),
      occurredAt: DateTime(2026, 12, 27, 9),
      scheduledAt: plannedAt,
    );
    await repository.upsert(root);
    await repository.upsert(child);
    await repository.close();

    final oldDatabase = await databaseFactoryFfi.openDatabase(
      '${directory.path}/yadnegar.sqlite3',
      options: OpenDatabaseOptions(version: 4),
    );
    try {
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN archived_at',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN scheduled_at_has_time',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN time_zone_id',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN response_target',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN next_follow_up_at',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN next_follow_up_at_has_time',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN reminder_enabled',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN entry_kind',
      );
      await oldDatabase.execute('PRAGMA user_version = 1');
    } finally {
      await oldDatabase.close();
    }

    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    final upgraded = await repository.findById(child.id);
    expect(upgraded!.scheduledAt, plannedAt);
    expect(upgraded.scheduledAtHasTime, isTrue);
    expect(upgraded.occurredAt, child.occurredAt);
  });

  test('creation and planned-time edits stamp the current IANA zone', () async {
    var zone = 'Asia/Tehran';
    await repository.initialize();
    final capture = QuickCapture(
      repository: repository,
      clock: () => DateTime.utc(2026, 12, 28, 8),
      idGenerator: () => 'zoned-subject',
      currentTimeZoneId: () => zone,
    );
    final subject = await capture.capture(
      text: 'قرار منطقه‌دار',
      type: TimelineItemType.event,
      occurredAt: DateTime(2027, 1, 2, 9),
      reminderAt: DateTime(2027, 1, 2, 8),
    );
    expect(subject.timeZoneId, 'Asia/Tehran');
    expect(
      (await repository.findById(subject.id))?.timeZoneId,
      'Asia/Tehran',
    );

    zone = 'Europe/Berlin';
    final edit = EditTimelineItem(
      repository: repository,
      currentTimeZoneId: () => zone,
    );
    await edit.update(
      id: subject.id,
      text: subject.text,
      replaceReminderAt: true,
      reminderAt: DateTime(2027, 1, 3, 8),
      reminderAtHasTime: true,
    );
    expect(
      (await repository.findById(subject.id))?.timeZoneId,
      'Europe/Berlin',
    );
  });

  test(
      'SQLite v3 to v12 migration preserves temporal fields and moves root reminders',
      () async {
    await repository.initialize();
    final legacy = TimelineItem(
      id: 'legacy-zone-null',
      type: TimelineItemType.event,
      text: 'قرار قدیمی',
      createdAt: DateTime.utc(2026, 12, 27, 8),
      occurredAt: DateTime(2027, 1, 2, 9),
      reminderAt: DateTime(2027, 1, 2, 8),
    );
    await repository.upsert(legacy);
    await repository.close();

    final oldDatabase = await databaseFactoryFfi.openDatabase(
      '${directory.path}/yadnegar.sqlite3',
    );
    try {
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN time_zone_id',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN response_target',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN next_follow_up_at',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN next_follow_up_at_has_time',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN reminder_enabled',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN entry_kind',
      );
      await oldDatabase.execute('PRAGMA user_version = 3');
    } finally {
      await oldDatabase.close();
    }

    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    final migrated = await repository.findById(legacy.id);
    expect(migrated?.text, legacy.text);
    expect(migrated?.occurredAt, legacy.occurredAt);
    expect(migrated?.reminderAt, isNull);
    expect(migrated?.timeZoneId, isNull);
    final migratedReminder = await repository.findById(
      '__legacy-root-reminder__:${legacy.id}',
    );
    expect(migratedReminder?.parentId, legacy.id);
    expect(migratedReminder?.reminderAt, legacy.reminderAt);
    expect(migratedReminder?.reminderAtHasTime, isTrue);
    expect(migratedReminder?.timeZoneId, isNull);
  });

  test('SQLite v7 to v8 migration preserves rows and infers entry kinds',
      () async {
    await repository.initialize();
    final root = TimelineItem(
      id: 'entry-kind-root',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع دسته‌بندی',
      createdAt: DateTime.utc(2026, 12, 28, 8),
    );
    final legacyItems = [
      TimelineItem(
        id: 'entry-kind-call',
        parentId: root.id,
        type: TimelineItemType.call,
        text: 'تماس قدیمی',
        createdAt: DateTime.utc(2026, 12, 28, 9),
      ),
      TimelineItem(
        id: 'entry-kind-event',
        parentId: root.id,
        type: TimelineItemType.event,
        text: 'جلسه قدیمی',
        createdAt: DateTime.utc(2026, 12, 28, 10),
      ),
      TimelineItem(
        id: 'entry-kind-note',
        parentId: root.id,
        type: TimelineItemType.note,
        text: 'یادداشت قدیمی',
        createdAt: DateTime.utc(2026, 12, 28, 11),
      ),
      TimelineItem(
        id: 'entry-kind-idea',
        parentId: root.id,
        type: TimelineItemType.idea,
        text: 'مورد قدیمی',
        createdAt: DateTime.utc(2026, 12, 28, 12),
      ),
    ];
    await repository.upsert(root);
    for (final item in legacyItems) {
      await repository.upsert(item);
    }
    await repository.close();

    final oldDatabase = await databaseFactoryFfi.openDatabase(
      '${directory.path}/yadnegar.sqlite3',
    );
    try {
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN reminder_enabled',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN entry_kind',
      );
      await oldDatabase.execute('PRAGMA user_version = 7');
    } finally {
      await oldDatabase.close();
    }

    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    final migrated = await repository.listNewestFirst();
    final byId = {for (final item in migrated) item.id: item};

    expect(byId[root.id]?.text, root.text);
    expect(byId['entry-kind-call']?.effectiveEntryKind, TimelineEntryKind.call);
    expect(
      byId['entry-kind-event']?.effectiveEntryKind,
      TimelineEntryKind.meeting,
    );
    expect(byId['entry-kind-note']?.effectiveEntryKind, TimelineEntryKind.note);
    expect(
        byId['entry-kind-idea']?.effectiveEntryKind, TimelineEntryKind.other);
  });

  test('SQLite v8 migration enables existing reminders and preserves IDs',
      () async {
    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    final root = TimelineItem(
      id: 'v8-reminder-root',
      type: TimelineItemType.activity,
      text: 'موضوع قدیمی',
      createdAt: DateTime.utc(2026, 12, 28, 8),
    );
    final existingReminder = TimelineItem(
      id: 'v8-existing-reminder',
      parentId: root.id,
      type: TimelineItemType.call,
      text: 'یادآور قدیمی',
      createdAt: DateTime.utc(2026, 12, 28, 9),
      reminderAt: DateTime(2027, 1, 2, 9),
      reminderAtHasTime: true,
      reminderEnabled: false,
      reminderRecurrence: TimelineReminderRecurrence.daily,
    );
    final noReminder = TimelineItem(
      id: 'v8-no-reminder',
      parentId: root.id,
      type: TimelineItemType.note,
      text: 'بدون یادآور',
      createdAt: DateTime.utc(2026, 12, 28, 10),
    );
    await repository.upsert(root);
    await repository.upsert(existingReminder);
    await repository.upsert(noReminder);
    await repository.close();

    final oldDatabase = await databaseFactoryFfi.openDatabase(
      '${directory.path}/yadnegar.sqlite3',
    );
    try {
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN reminder_enabled',
      );
      await oldDatabase.execute('PRAGMA user_version = 8');
    } finally {
      await oldDatabase.close();
    }

    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    final migrated = await repository.listNewestFirst();
    final byId = {for (final item in migrated) item.id: item};

    expect(
        byId.keys, containsAll([root.id, existingReminder.id, noReminder.id]));
    expect(byId[existingReminder.id]?.reminderAt, existingReminder.reminderAt);
    expect(byId[existingReminder.id]?.reminderEnabled, isTrue);
    expect(
      byId[existingReminder.id]?.reminderRecurrence,
      TimelineReminderRecurrence.daily,
    );
    expect(byId[noReminder.id]?.reminderAt, isNull);
    expect(byId[noReminder.id]?.reminderEnabled, isFalse);
  });

  test('SQLite snapshot round-trip preserves event IANA zone identity',
      () async {
    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    final item = TimelineItem(
      id: 'snapshot-zoned',
      type: TimelineItemType.activity,
      text: 'جلسه در برلین',
      createdAt: DateTime.utc(2026, 12, 28, 8),
      occurredAt: DateTime(2027, 1, 2, 9),
      reminderAt: DateTime(2027, 1, 2, 8),
      reminderEnabled: false,
      timeZoneId: 'Europe/Berlin',
      entryKind: TimelineEntryKind.payment,
    );
    await repository.upsert(item);
    final bytes = await repository.readValidatedSnapshotBytes();

    final restored = SqliteTimelineRepository(
      databasePath: '${directory.path}/restored-zoned.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    addTearDown(restored.close);
    await restored.initialize();
    await restored.restoreValidatedSnapshotBytes(bytes);
    expect(
      (await restored.findById(item.id))?.timeZoneId,
      'Europe/Berlin',
    );
    expect(
      (await restored.findById(item.id))?.effectiveEntryKind,
      TimelineEntryKind.payment,
    );
    expect((await restored.findById(item.id))?.reminderEnabled, isFalse);
  });
  test(
      'SQLite persists status-specific fields and archives only the latest terminal follow-up',
      () async {
    await repository.initialize();
    final root = TimelineItem(
      id: 'status-root',
      type: TimelineItemType.activity,
      text: 'پیگیری قرارداد',
      createdAt: DateTime.utc(2026, 12, 20, 8),
    );
    final waiting = TimelineItem(
      id: 'status-waiting',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'ارسال درخواست',
      createdAt: DateTime.utc(2026, 12, 20, 9),
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      responseTarget: 'واحد مالی',
      nextFollowUpAt: DateTime.utc(2026, 12, 21, 10),
    );
    await repository.upsert(root);
    await repository.upsert(waiting);

    final restoredWaiting = await repository.findById(waiting.id);
    expect(restoredWaiting?.followUpStatus,
        TimelineFollowUpStatus.waitingForResponse);
    expect(restoredWaiting?.responseTarget, 'واحد مالی');
    expect(restoredWaiting?.nextFollowUpAt, DateTime.utc(2026, 12, 21, 10));
    expect((await repository.findById(root.id))?.isArchived, isFalse);

    final terminal = TimelineItem(
      id: 'status-resolved',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'قرارداد نهایی شد',
      createdAt: DateTime.utc(2026, 12, 22, 11),
      followUpStatus: TimelineFollowUpStatus.resolved,
    );
    await repository.upsert(terminal);

    final archived = await repository.findById(root.id);
    expect(archived?.isArchived, isTrue);
    expect(archived?.archivedAt, terminal.createdAt);
    expect(
        (await repository.findById(waiting.id))?.responseTarget, 'واحد مالی');
    expect((await repository.listArchivedSubjects()).map((item) => item.id),
        contains(root.id));

    final reopened = TimelineItem(
      id: 'status-reopened',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'پیگیری جدید پس از نتیجه قبلی',
      createdAt: DateTime.utc(2026, 12, 23, 8),
      followUpStatus: TimelineFollowUpStatus.open,
    );
    await repository.upsert(reopened);
    expect((await repository.findById(root.id))?.isArchived, isFalse);
    expect((await repository.findById(terminal.id))?.followUpStatus,
        TimelineFollowUpStatus.resolved);
  });

  test('manual archive is not undone by a later non-terminal follow-up',
      () async {
    await repository.initialize();
    final root = TimelineItem(
      id: 'manual-archive-root',
      type: TimelineItemType.note,
      text: 'یادداشت بایگانی‌شده',
      createdAt: DateTime.utc(2026, 12, 20, 8),
    );
    await repository.upsert(root);
    final manualArchiveAt = DateTime.utc(2026, 12, 21, 8);
    expect(await repository.archiveSubject(root.id, manualArchiveAt), isTrue);
    await repository.upsert(TimelineItem(
      id: 'manual-archive-follow-up',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'پیگیری جدید',
      createdAt: DateTime.utc(2026, 12, 22, 8),
      followUpStatus: TimelineFollowUpStatus.open,
    ));
    final archived = await repository.findById(root.id);
    expect(archived?.isArchived, isTrue);
    expect(archived?.archivedAt, manualArchiveAt);
  });

  test('SQLite v4 to v7 preserves Timeline rows and removes obsolete metadata',
      () async {
    await repository.initialize();
    final root = TimelineItem(
      id: 'response-target-v4-root',
      type: TimelineItemType.activity,
      text: 'موضوع قدیمی',
      createdAt: DateTime.utc(2026, 12, 20, 8),
    );
    await repository.upsert(root);
    await repository.close();

    final oldDatabase = await databaseFactoryFfi.openDatabase(
      '${directory.path}/yadnegar.sqlite3',
    );
    try {
      await oldDatabase
          .execute('ALTER TABLE timeline_items DROP COLUMN response_target');
      await oldDatabase
          .execute('ALTER TABLE timeline_items DROP COLUMN next_follow_up_at');
      await oldDatabase.execute(
          'ALTER TABLE timeline_items DROP COLUMN next_follow_up_at_has_time');
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN reminder_enabled',
      );
      await oldDatabase.execute(
        'ALTER TABLE timeline_items DROP COLUMN entry_kind',
      );
      await oldDatabase.execute('PRAGMA user_version = 4');
    } finally {
      await oldDatabase.close();
    }

    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    expect((await repository.findById(root.id))?.text, root.text);
    final waiting = TimelineItem(
      id: 'response-target-v4-waiting',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'منتظر پاسخ',
      createdAt: DateTime.utc(2026, 12, 20, 9),
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      responseTarget: 'مشتری',
      nextFollowUpAt: DateTime.utc(2026, 12, 21, 10),
    );
    await repository.upsert(waiting);
    expect((await repository.findById(waiting.id))?.responseTarget, 'مشتری');
    expect((await repository.findById(waiting.id))?.nextFollowUpAt,
        DateTime.utc(2026, 12, 21, 10));
  });
  test(
      'upsert replaces an existing identity without creating duplicate Timeline rows',
      () async {
    await repository.initialize();
    final original = TimelineItem(
      id: 'stable-upsert-id',
      type: TimelineItemType.note,
      text: 'عنوان اول',
      createdAt: DateTime.utc(2026, 12, 20, 8),
    );
    await repository.upsert(original);
    await repository.upsert(
      TimelineItem(
        id: original.id,
        type: TimelineItemType.note,
        text: 'عنوان ویرایش‌شده',
        createdAt: original.createdAt,
      ),
    );
    final items = await repository.listNewestFirst();
    expect(items.where((item) => item.id == original.id), hasLength(1));
    expect((await repository.findById(original.id))?.text, 'عنوان ویرایش‌شده');
  });

  test('rejects missing project, category and tag references before commit',
      () async {
    await repository.initialize();
    final invalid = TimelineItem(
      id: 'missing-taxonomy-subject',
      type: TimelineItemType.note,
      text: 'موضوع با مرجع نامعتبر',
      createdAt: DateTime.utc(2026, 12, 20, 8),
      projectId: 'missing-project',
    );
    await expectLater(
        repository.upsert(invalid), throwsA(isA<FormatException>()));
    expect(await repository.findById(invalid.id), isNull);

    final categoryInvalid = TimelineItem(
      id: 'missing-category-subject',
      type: TimelineItemType.note,
      text: 'موضوع با دسته نامعتبر',
      createdAt: DateTime.utc(2026, 12, 20, 8),
      categoryId: 'missing-category',
    );
    await expectLater(
      repository.upsert(categoryInvalid),
      throwsA(isA<FormatException>()),
    );
    expect(await repository.findById(categoryInvalid.id), isNull);

    final tagInvalid = TimelineItem(
      id: 'missing-tag-subject',
      type: TimelineItemType.note,
      text: 'موضوع با برچسب نامعتبر',
      createdAt: DateTime.utc(2026, 12, 20, 8),
      tagIds: const <String>['missing-tag'],
    );
    await expectLater(
      repository.upsert(tagInvalid),
      throwsA(isA<FormatException>()),
    );
    expect(await repository.findById(tagInvalid.id), isNull);
  });

  test('rejects follow-up-owned taxonomy and nested follow-up relationships',
      () async {
    await repository.initialize();
    await repository.upsertProject(
      const YadNegarProject(
        id: 'follow-up-project',
        title: 'پروژه',
        colorValue: 1,
      ),
    );
    final root = TimelineItem(
      id: 'follow-up-root',
      type: TimelineItemType.note,
      text: 'موضوع اصلی',
      createdAt: DateTime.utc(2026, 12, 20, 8),
    );
    await repository.upsert(root);
    final invalidChild = TimelineItem(
      id: 'follow-up-with-project',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'پیگیری نامعتبر',
      createdAt: DateTime.utc(2026, 12, 20, 9),
      projectId: 'follow-up-project',
    );
    await expectLater(
      repository.upsert(invalidChild),
      throwsA(isA<FormatException>()),
    );
    expect(await repository.findById(invalidChild.id), isNull);

    final validChild = TimelineItem(
      id: 'follow-up-valid',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'پیگیری معتبر',
      createdAt: DateTime.utc(2026, 12, 20, 10),
    );
    await repository.upsert(validChild);
    final nested = TimelineItem(
      id: 'nested-follow-up',
      parentId: validChild.id,
      type: TimelineItemType.note,
      text: 'پیگیری تو در تو',
      createdAt: DateTime.utc(2026, 12, 20, 11),
    );
    await expectLater(
      repository.upsert(nested),
      throwsA(isA<FormatException>()),
    );
    expect(await repository.findById(nested.id), isNull);
  });

  test('prevents a tracked subject with children from becoming a follow-up',
      () async {
    await repository.initialize();
    await repository.upsert(
      TimelineItem(
        id: 'outer-root',
        type: TimelineItemType.note,
        text: 'موضوع بیرونی',
        createdAt: DateTime.utc(2026, 12, 20, 8),
      ),
    );
    final root = TimelineItem(
      id: 'subject-with-child',
      type: TimelineItemType.note,
      text: 'موضوع دارای پیگیری',
      createdAt: DateTime.utc(2026, 12, 20, 9),
    );
    await repository.upsert(root);
    await repository.upsert(
      TimelineItem(
        id: 'subject-child',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'پیگیری فرزند',
        createdAt: DateTime.utc(2026, 12, 20, 10),
      ),
    );

    await expectLater(
      repository.upsert(
        TimelineItem(
          id: root.id,
          parentId: 'outer-root',
          type: TimelineItemType.activity,
          text: 'تبدیل نامعتبر به پیگیری',
          createdAt: root.createdAt,
        ),
      ),
      throwsA(isA<TrackedSubjectCannotBecomeFollowUpException>()),
    );
    expect((await repository.findById(root.id))?.parentId, isNull);
    expect(await repository.findById('subject-child'), isNotNull);
  });

  test(
      'persists, edits, completes, reorders and deletes checklist rows without creating Timeline events',
      () async {
    await repository.initialize();
    final subject = TimelineItem(
      id: 'checklist-subject',
      type: TimelineItemType.note,
      text: 'آماده‌سازی سفر',
      createdAt: DateTime.utc(2026, 12, 31, 8),
      subjectType: TrackedSubjectType.followUp,
    );
    await repository.upsert(subject);
    final manager = ManageSubjectChecklist(
      repository: repository,
      clock: () => DateTime.utc(2026, 12, 31, 9),
      idGenerator: () => 'checklist-item-1',
    );

    final first =
        await manager.add(subject: subject, text: 'گذرنامه را بررسی کن');
    await repository.createChecklistItem(
      TimelineChecklistItem(
        id: 'checklist-item-2',
        subjectId: subject.id,
        text: 'بلیط را آماده کن',
        position: 1,
        createdAt: DateTime.utc(2026, 12, 31, 8, 30),
      ),
    );
    final listed = await manager.list(subject);
    expect(listed.map((item) => item.id), [
      'checklist-item-1',
      'checklist-item-2',
    ]);

    await manager.setCompleted(subject: subject, item: first, completed: true);
    final completed = (await manager.list(subject)).first;
    expect(completed.isCompleted, isTrue);
    expect(completed.completedAt, DateTime.utc(2026, 12, 31, 9));

    await manager.update(
      subject: subject,
      item: completed,
      text: 'گذرنامه و مدارک را بررسی کن',
    );
    final edited = (await manager.list(subject)).first;
    expect(edited.id, first.id);
    expect(edited.createdAt, first.createdAt);
    expect(edited.isCompleted, isTrue);
    expect(edited.text, 'گذرنامه و مدارک را بررسی کن');

    await manager.reorder(
      subject: subject,
      orderedIds: ['checklist-item-2', 'checklist-item-1'],
    );
    final reordered = await manager.list(subject);
    expect(reordered.map((item) => item.id), [
      'checklist-item-2',
      'checklist-item-1',
    ]);

    await manager.delete(subject: subject, item: reordered.last);
    expect(
      (await manager.list(subject)).map((item) => item.id),
      ['checklist-item-2'],
    );
    expect(
      (await repository.listNewestFirst()).map((item) => item.id),
      [subject.id],
      reason: 'Checklist rows are not Timeline events or reminders.',
    );
  });

  test(
      'checklist survives close, reopen, SQLite backup restore and subject archive/restore',
      () async {
    await repository.initialize();
    final subject = TimelineItem(
      id: 'checklist-backup-subject',
      type: TimelineItemType.note,
      text: 'آماده‌سازی جلسه',
      createdAt: DateTime.utc(2026, 12, 31, 8),
      subjectType: TrackedSubjectType.followUp,
    );
    await repository.upsert(subject);
    await repository.createChecklistItem(
      TimelineChecklistItem(
        id: 'checklist-backup-item',
        subjectId: subject.id,
        text: 'مدارک جلسه',
        position: 0,
        createdAt: DateTime.utc(2026, 12, 31, 8, 5),
        isCompleted: true,
        completedAt: DateTime.utc(2026, 12, 31, 8, 30),
      ),
    );
    await repository.archiveSubject(subject.id, DateTime.utc(2026, 12, 31, 9));
    expect(await repository.listChecklistItems(subject.id), hasLength(1));
    await repository.restoreSubject(subject.id);

    final snapshot = await repository.readValidatedSnapshotBytes();
    await repository.close();
    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    final reopened = await repository.listChecklistItems(subject.id);
    expect(reopened.single.text, 'مدارک جلسه');
    expect(reopened.single.isCompleted, isTrue);
    expect(reopened.single.completedAt, DateTime.utc(2026, 12, 31, 8, 30));

    final restored = SqliteTimelineRepository(
      databasePath: '${directory.path}/checklist-restored.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    addTearDown(restored.close);
    await restored.initialize();
    await restored.restoreValidatedSnapshotBytes(snapshot);
    final restoredItems = await restored.listChecklistItems(subject.id);
    expect(restoredItems.single.id, 'checklist-backup-item');
    expect(restoredItems.single.text, 'مدارک جلسه');
    expect(restoredItems.single.completedAt, DateTime.utc(2026, 12, 31, 8, 30));
  });

  test('deleting a subject removes its checklist rows atomically', () async {
    await repository.initialize();
    final subject = TimelineItem(
      id: 'checklist-delete-subject',
      type: TimelineItemType.note,
      text: 'موضوع قابل حذف',
      createdAt: DateTime.utc(2026, 12, 31, 8),
    );
    await repository.upsert(subject);
    await repository.createChecklistItem(
      TimelineChecklistItem(
        id: 'checklist-delete-item',
        subjectId: subject.id,
        text: 'مورد وابسته',
        position: 0,
        createdAt: DateTime.utc(2026, 12, 31, 8, 1),
      ),
    );

    expect(await repository.deleteById(subject.id), isTrue);
    expect(await repository.listChecklistItems(subject.id), isEmpty);
    expect(await repository.findById(subject.id), isNull);
  });

  test('migrates version 9 databases and version 9 backups to schema 12',
      () async {
    await repository.initialize();
    final subject = TimelineItem(
      id: 'checklist-v9-subject',
      type: TimelineItemType.note,
      text: 'موضوع نسخه قبلی',
      createdAt: DateTime.utc(2026, 12, 31, 8),
    );
    await repository.upsert(subject);
    await repository.close();

    final legacyDatabase = await databaseFactoryFfi.openDatabase(
      '${directory.path}/yadnegar.sqlite3',
    );
    try {
      await legacyDatabase.execute('DROP TABLE timeline_checklist_items');
      await legacyDatabase.execute('PRAGMA user_version = 9');
    } finally {
      await legacyDatabase.close();
    }
    final legacyBytes =
        await File('${directory.path}/yadnegar.sqlite3').readAsBytes();

    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    expect(await repository.findById(subject.id), isNotNull);
    expect(await repository.listChecklistItems(subject.id), isEmpty);

    final restored = SqliteTimelineRepository(
      databasePath: '${directory.path}/checklist-v9-restored.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    addTearDown(restored.close);
    await restored.initialize();
    await restored.restoreValidatedSnapshotBytes(legacyBytes);
    expect(await restored.findById(subject.id), isNotNull);
    expect(await restored.listChecklistItems(subject.id), isEmpty);
  });

  test(
    'v10 migration moves non-medication root reminders to stable child reminders',
    () async {
      await repository.initialize();
      final dateOnlyReminder = TimelineItem(
        id: 'v10-root-date-only-reminder',
        type: TimelineItemType.note,
        text: 'موضوع یادآور تاریخ‌دار',
        createdAt: DateTime.utc(2026, 12, 31, 8),
        timeZoneId: 'Asia/Tehran',
        reminderAt: DateTime(2027, 1, 2),
        reminderAtHasTime: false,
        reminderEnabled: false,
        reminderRecurrence: TimelineReminderRecurrence.weekly,
      );
      final legacyNullType = TimelineItem(
        id: 'v10-root-null-type-reminder',
        type: TimelineItemType.activity,
        text: 'موضوع قدیمی',
        createdAt: DateTime.utc(2026, 12, 31, 9),
        reminderAt: DateTime(2027, 1, 3, 10, 15),
      );
      final medication = TimelineItem(
        id: 'v10-medication-root-reminder',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: DateTime.utc(2026, 12, 31, 10),
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        reminderAt: DateTime(2027, 1, 3, 8),
      );
      final existingChildReminder = TimelineItem(
        id: 'v10-existing-child-reminder',
        parentId: dateOnlyReminder.id,
        type: TimelineItemType.activity,
        text: 'یادآور مستقل موجود',
        createdAt: DateTime.utc(2026, 12, 31, 11),
        reminderKind: TimelineReminderKind.general,
        reminderAt: DateTime(2027, 1, 4, 9),
      );
      await repository.upsert(dateOnlyReminder);
      await repository.upsert(legacyNullType);
      await repository.upsert(medication);
      await repository.upsert(existingChildReminder);
      await repository.close();

      final legacyDatabase = await databaseFactoryFfi.openDatabase(
        '${directory.path}/yadnegar.sqlite3',
      );
      try {
        await legacyDatabase.execute('PRAGMA user_version = 10');
      } finally {
        await legacyDatabase.close();
      }
      final legacyV10Backup =
          await File('${directory.path}/yadnegar.sqlite3').readAsBytes();

      repository = SqliteTimelineRepository(
        databasePath: '${directory.path}/yadnegar.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      await repository.initialize();

      final migratedDateOnly = await repository.findById(
        '__legacy-root-reminder__:${dateOnlyReminder.id}',
      );
      expect(migratedDateOnly, isNotNull);
      expect(migratedDateOnly!.parentId, dateOnlyReminder.id);
      expect(migratedDateOnly.isGeneralReminder, isTrue);
      expect(migratedDateOnly.reminderAt, dateOnlyReminder.reminderAt);
      expect(migratedDateOnly.reminderAtHasTime, isFalse);
      expect(migratedDateOnly.reminderEnabled, isFalse);
      expect(
        migratedDateOnly.reminderRecurrence,
        TimelineReminderRecurrence.weekly,
      );
      expect(migratedDateOnly.timeZoneId, 'Asia/Tehran');
      expect(migratedDateOnly.occurredAt, isNull);
      expect(migratedDateOnly.scheduledAt, isNull);

      final migratedNullType = await repository.findById(
        '__legacy-root-reminder__:${legacyNullType.id}',
      );
      expect(migratedNullType?.parentId, legacyNullType.id);
      expect(migratedNullType?.reminderAt, legacyNullType.reminderAt);

      final migratedRoot = await repository.findById(dateOnlyReminder.id);
      expect(migratedRoot?.reminderAt, isNull);
      expect(migratedRoot?.reminderEnabled, isFalse);
      expect(
        migratedRoot?.reminderRecurrence,
        TimelineReminderRecurrence.none,
      );
      expect(
        (await repository.findById(legacyNullType.id))?.reminderAt,
        isNull,
      );

      final preservedMedication = await repository.findById(medication.id);
      expect(preservedMedication?.reminderAt, medication.reminderAt);
      expect(
        preservedMedication?.reminderKind,
        TimelineReminderKind.medicationConsumption,
      );
      expect(
        (await repository.findById(existingChildReminder.id))?.reminderAt,
        existingChildReminder.reminderAt,
      );

      final migratedCount = (await repository.listNewestFirst())
          .where((item) => item.id.startsWith('__legacy-root-reminder__:'))
          .length;
      expect(migratedCount, 2);

      await repository.close();
      final repeatedUpgrade = await databaseFactoryFfi.openDatabase(
        '${directory.path}/yadnegar.sqlite3',
      );
      try {
        await repeatedUpgrade.execute('PRAGMA user_version = 10');
      } finally {
        await repeatedUpgrade.close();
      }
      repository = SqliteTimelineRepository(
        databasePath: '${directory.path}/yadnegar.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      await repository.initialize();
      final afterRepeatedUpgrade = (await repository.listNewestFirst())
          .where((item) => item.id.startsWith('__legacy-root-reminder__:'))
          .length;
      expect(afterRepeatedUpgrade, 2);

      final restoredV10 = SqliteTimelineRepository(
        databasePath: '${directory.path}/v10-reminder-backup-restored.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      addTearDown(restoredV10.close);
      await restoredV10.initialize();
      await restoredV10.restoreValidatedSnapshotBytes(legacyV10Backup);
      final restoredLegacyReminder = await restoredV10.findById(
        '__legacy-root-reminder__:${dateOnlyReminder.id}',
      );
      expect(restoredLegacyReminder?.parentId, dateOnlyReminder.id);
      expect(restoredLegacyReminder?.reminderAt, dateOnlyReminder.reminderAt);
      expect(
        (await restoredV10.findById(dateOnlyReminder.id))?.reminderAt,
        isNull,
      );
      expect(
        (await restoredV10.findById(medication.id))?.reminderAt,
        medication.reminderAt,
      );
    },
  );

  test('generic checklist is unavailable for medication subjects', () async {
    await repository.initialize();
    final medication = TimelineItem(
      id: 'checklist-medication-subject',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: DateTime.utc(2026, 12, 31, 8),
      subjectType: TrackedSubjectType.medicationReminder,
    );
    await repository.upsert(medication);
    final manager = ManageSubjectChecklist(
      repository: repository,
      clock: () => DateTime.utc(2026, 12, 31, 9),
      idGenerator: () => 'should-not-be-created',
    );

    await expectLater(
      manager.add(subject: medication, text: 'مورد عمومی'),
      throwsA(isA<ArgumentError>()),
    );
    expect(await repository.listChecklistItems(medication.id), isEmpty);
  });

  test(
      'assigns checklist order atomically for concurrent additions and isolates subjects',
      () async {
    await repository.initialize();
    final firstSubject = TimelineItem(
      id: 'checklist-concurrent-a',
      type: TimelineItemType.note,
      text: 'موضوع اول',
      createdAt: DateTime.utc(2026, 12, 31, 8),
    );
    final secondSubject = TimelineItem(
      id: 'checklist-concurrent-b',
      type: TimelineItemType.note,
      text: 'موضوع دوم',
      createdAt: DateTime.utc(2026, 12, 31, 8),
    );
    await repository.upsert(firstSubject);
    await repository.upsert(secondSubject);
    var id = 0;
    final manager = ManageSubjectChecklist(
      repository: repository,
      clock: () => DateTime.utc(2026, 12, 31, 9),
      idGenerator: () => 'concurrent-${id++}',
    );

    await Future.wait([
      manager.add(subject: firstSubject, text: 'اول'),
      manager.add(subject: firstSubject, text: 'دوم'),
      manager.add(subject: secondSubject, text: 'مستقل'),
    ]);

    final firstItems = await manager.list(firstSubject);
    final secondItems = await manager.list(secondSubject);
    expect(firstItems.map((item) => item.position), [0, 1]);
    expect(secondItems.map((item) => item.position), [0]);
    expect(
        firstItems.map((item) => item.id).toSet().intersection(
              secondItems.map((item) => item.id).toSet(),
            ),
        isEmpty);
  });
}
