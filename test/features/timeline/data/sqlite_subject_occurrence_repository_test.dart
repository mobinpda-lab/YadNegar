import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_subject_occurrence.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory directory;
  late SqliteTimelineRepository repository;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('yadnegar-occurrence-');
    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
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

  test(
    'materializes a stable slot idempotently and preserves independent status',
    () async {
      final subject = TimelineItem(
        id: 'recurring-subject',
        type: TimelineItemType.activity,
        text: 'چک‌لیست روزانه',
        createdAt: DateTime.utc(2026, 12, 31, 8),
      );
      await repository.upsert(subject);
      final occurrence = TimelineSubjectOccurrence(
        id: 'occurrence-day-1',
        subjectId: subject.id,
        slotKey: 'Asia/Tehran:1405-10-10',
        templateVersion: 3,
        scheduledAt: DateTime(2026, 12, 31),
        scheduledAtHasTime: false,
        timeZoneId: 'Asia/Tehran',
        createdAt: DateTime.utc(2026, 12, 31, 8, 1),
      );

      final created = await repository.materializeOccurrence(occurrence);
      final repeated = await repository.materializeOccurrence(
        TimelineSubjectOccurrence(
          id: 'different-generated-id',
          subjectId: subject.id,
          slotKey: occurrence.slotKey,
          templateVersion: 3,
          scheduledAt: occurrence.scheduledAt,
          scheduledAtHasTime: false,
          timeZoneId: occurrence.timeZoneId,
          createdAt: DateTime.utc(2026, 12, 31, 8, 2),
        ),
      );
      expect(repeated.id, created.id);
      expect(await repository.listOccurrences(subject.id), hasLength(1));

      final completed = created.copyWith(
        status: TimelineSubjectOccurrenceStatus.completed,
        completedAt: DateTime.utc(2026, 12, 31, 9),
      );
      await repository.updateOccurrence(completed);
      expect(
        (await repository.findOccurrenceById(created.id))?.completedAt,
        DateTime.utc(2026, 12, 31, 9),
      );
    },
  );

  test(
    'same occurrence slot cannot be reused for different execution data',
    () async {
      final subject = TimelineItem(
        id: 'slot-conflict-subject',
        type: TimelineItemType.activity,
        text: 'موضوع تکرارشونده',
        createdAt: DateTime.utc(2026, 12, 31, 8),
      );
      await repository.upsert(subject);
      final original = TimelineSubjectOccurrence(
        id: 'slot-original',
        subjectId: subject.id,
        slotKey: 'Asia/Tehran:1405-10-10',
        templateVersion: 2,
        scheduledAt: DateTime(2026, 12, 31),
        scheduledAtHasTime: false,
        timeZoneId: 'Asia/Tehran',
        createdAt: DateTime.utc(2026, 12, 31, 8),
      );
      await repository.materializeOccurrence(original);
  
      await expectLater(
        repository.materializeOccurrence(
          TimelineSubjectOccurrence(
            id: 'slot-conflicting-retry',
            subjectId: subject.id,
            slotKey: original.slotKey,
            templateVersion: original.templateVersion,
            scheduledAt: DateTime(2027, 1, 1),
            scheduledAtHasTime: false,
            timeZoneId: original.timeZoneId,
            createdAt: DateTime.utc(2026, 12, 31, 8, 1),
          ),
        ),
        throwsA(isA<StateError>()),
      );
  
      final stored = await repository.listOccurrences(subject.id);
      expect(stored, hasLength(1));
      expect(stored.single.id, original.id);
      expect(stored.single.scheduledAt, original.scheduledAt);
    },
  );

  test('SQLite snapshot backup and restore preserve occurrences', () async {
    final subject = TimelineItem(
      id: 'backup-subject',
      type: TimelineItemType.activity,
      text: 'کار تکرارشونده',
      createdAt: DateTime.utc(2026, 12, 31, 8),
    );
    await repository.upsert(subject);
    final occurrence = TimelineSubjectOccurrence(
      id: 'backup-occurrence',
      subjectId: subject.id,
      slotKey: 'Asia/Tehran:1405-10-10:08:00',
      templateVersion: 1,
      scheduledAt: DateTime(2026, 12, 31, 8),
      timeZoneId: 'Asia/Tehran',
      createdAt: DateTime.utc(2026, 12, 31, 7),
    );
    await repository.materializeOccurrence(occurrence);
    final snapshot = await repository.readValidatedSnapshotBytes();
    final restored = SqliteTimelineRepository(
      databasePath: '${directory.path}/restored.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    addTearDown(restored.close);
    await restored.initialize();
    await restored.restoreValidatedSnapshotBytes(snapshot);
    expect(await restored.findOccurrenceById(occurrence.id), isNotNull);
    expect(await restored.listOccurrences(subject.id), hasLength(1));
  });

  test('occurrence cannot be attached to a child timeline entry', () async {
    final subject = TimelineItem(
      id: 'root-subject',
      type: TimelineItemType.activity,
      text: 'موضوع',
      createdAt: DateTime.utc(2026, 12, 31, 8),
    );
    await repository.upsert(subject);
    final child = TimelineItem(
      id: 'child-entry',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری',
      createdAt: DateTime.utc(2026, 12, 31, 8, 1),
    );
    await repository.upsert(child);
    await expectLater(
      repository.materializeOccurrence(
        TimelineSubjectOccurrence(
          id: 'invalid-occurrence',
          subjectId: child.id,
          slotKey: 'slot-1',
          templateVersion: 1,
          scheduledAt: DateTime(2026, 12, 31, 9),
          createdAt: DateTime.utc(2026, 12, 31, 8, 2),
        ),
      ),
      throwsArgumentError,
    );
  });

  test(
    'normalizes local occurrence instants to UTC through SQLite backup and restore',
    () async {
      final subject = TimelineItem(
        id: 'utc-subject',
        type: TimelineItemType.activity,
        text: 'موضوع زمان‌دار',
        createdAt: DateTime.utc(2026, 12, 31, 8),
      );
      await repository.upsert(subject);

      final localCreatedAt = DateTime(2026, 12, 31, 8, 15);
      final localStartedAt = DateTime(2026, 12, 31, 8, 30);
      final occurrence = TimelineSubjectOccurrence(
        id: 'utc-occurrence',
        subjectId: subject.id,
        slotKey: 'Asia/Tehran:1405-10-10:08:00',
        templateVersion: 1,
        scheduledAt: DateTime(2026, 12, 31, 8),
        timeZoneId: 'Asia/Tehran',
        status: TimelineSubjectOccurrenceStatus.inProgress,
        startedAt: localStartedAt,
        createdAt: localCreatedAt,
      );

      final saved = await repository.materializeOccurrence(occurrence);
      expect(saved.createdAt.isUtc, isTrue);
      expect(saved.startedAt?.isUtc, isTrue);
      expect(saved.createdAt, localCreatedAt.toUtc());
      expect(saved.startedAt, localStartedAt.toUtc());

      final localCompletedAt = DateTime(2026, 12, 31, 9, 45);
      final completed = await repository.updateOccurrence(
        saved.copyWith(
          status: TimelineSubjectOccurrenceStatus.completed,
          completedAt: localCompletedAt,
        ),
      );
      expect(completed.completedAt?.isUtc, isTrue);
      expect(completed.completedAt, localCompletedAt.toUtc());

      final localMissedAt = DateTime(2026, 12, 31, 10, 30);
      final missedOccurrence = TimelineSubjectOccurrence(
        id: 'utc-missed-occurrence',
        subjectId: subject.id,
        slotKey: 'Asia/Tehran:1405-10-10:10:00',
        templateVersion: 1,
        scheduledAt: DateTime(2026, 12, 31, 10),
        timeZoneId: 'Asia/Tehran',
        status: TimelineSubjectOccurrenceStatus.missed,
        missedAt: localMissedAt,
        createdAt: DateTime(2026, 12, 31, 10, 1),
      );
      final missed = await repository.materializeOccurrence(missedOccurrence);
      expect(missed.createdAt.isUtc, isTrue);
      expect(missed.missedAt?.isUtc, isTrue);
      expect(missed.missedAt, localMissedAt.toUtc());

      final localCancelledAt = DateTime(2026, 12, 31, 11, 30);
      final cancelledOccurrence = TimelineSubjectOccurrence(
        id: 'utc-cancelled-occurrence',
        subjectId: subject.id,
        slotKey: 'Asia/Tehran:1405-10-10:11:00',
        templateVersion: 1,
        scheduledAt: DateTime(2026, 12, 31, 11),
        timeZoneId: 'Asia/Tehran',
        status: TimelineSubjectOccurrenceStatus.cancelled,
        cancelledAt: localCancelledAt,
        createdAt: DateTime(2026, 12, 31, 11, 1),
      );
      final cancelled =
          await repository.materializeOccurrence(cancelledOccurrence);
      expect(cancelled.createdAt.isUtc, isTrue);
      expect(cancelled.cancelledAt?.isUtc, isTrue);
      expect(cancelled.cancelledAt, localCancelledAt.toUtc());

      final localCancelledUpdatedAt = DateTime(2026, 12, 31, 11, 45);
      final updatedCancelled = await repository.updateOccurrence(
        cancelled.copyWith(cancelledAt: localCancelledUpdatedAt),
      );
      expect(updatedCancelled.cancelledAt?.isUtc, isTrue);
      expect(updatedCancelled.cancelledAt, localCancelledUpdatedAt.toUtc());

      final reloaded = await repository.findOccurrenceById(occurrence.id);
      expect(reloaded?.createdAt, localCreatedAt.toUtc());
      expect(reloaded?.startedAt, localStartedAt.toUtc());
      expect(reloaded?.completedAt, localCompletedAt.toUtc());
      expect(reloaded?.scheduledAt, occurrence.scheduledAt);
      expect(reloaded?.timeZoneId, 'Asia/Tehran');
      final reloadedMissed =
          await repository.findOccurrenceById(missedOccurrence.id);
      expect(reloadedMissed?.createdAt, missedOccurrence.createdAt.toUtc());
      expect(reloadedMissed?.missedAt, localMissedAt.toUtc());
      final reloadedCancelled =
          await repository.findOccurrenceById(cancelledOccurrence.id);
      expect(
        reloadedCancelled?.createdAt,
        cancelledOccurrence.createdAt.toUtc(),
      );
      expect(
        reloadedCancelled?.cancelledAt,
        localCancelledUpdatedAt.toUtc(),
      );

      final snapshot = await repository.readValidatedSnapshotBytes();
      final restored = SqliteTimelineRepository(
        databasePath: '${directory.path}/utc-restored.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      addTearDown(restored.close);
      await restored.initialize();
      await restored.restoreValidatedSnapshotBytes(snapshot);
      final restoredOccurrence =
          await restored.findOccurrenceById(occurrence.id);
      expect(restoredOccurrence?.createdAt, localCreatedAt.toUtc());
      expect(restoredOccurrence?.startedAt, localStartedAt.toUtc());
      expect(restoredOccurrence?.completedAt, localCompletedAt.toUtc());
      expect(restoredOccurrence?.scheduledAt, occurrence.scheduledAt);
      final restoredMissed =
          await restored.findOccurrenceById(missedOccurrence.id);
      expect(restoredMissed?.createdAt, missedOccurrence.createdAt.toUtc());
      expect(restoredMissed?.missedAt, localMissedAt.toUtc());
      final restoredCancelled =
          await restored.findOccurrenceById(cancelledOccurrence.id);
      expect(
        restoredCancelled?.createdAt,
        cancelledOccurrence.createdAt.toUtc(),
      );
      expect(
        restoredCancelled?.cancelledAt,
        localCancelledUpdatedAt.toUtc(),
      );
    },
  );

  test(
    'migrates an existing SQLite v11 database to v12 without losing subjects',
    () async {
      final subject = TimelineItem(
        id: 'v11-migration-subject',
        type: TimelineItemType.activity,
        text: 'موضوع موجود پیش از مهاجرت',
        createdAt: DateTime.utc(2026, 12, 31, 8),
      );
      await repository.upsert(subject);
      await repository.close();

      final legacyDatabase = await databaseFactoryFfi.openDatabase(
        '${directory.path}/yadnegar.sqlite3',
      );
      try {
        await legacyDatabase.execute(
          'DROP TABLE timeline_subject_occurrences',
        );
        await legacyDatabase.execute('PRAGMA user_version = 11');
      } finally {
        await legacyDatabase.close();
      }

      repository = SqliteTimelineRepository(
        databasePath: '${directory.path}/yadnegar.sqlite3',
        databaseFactory: databaseFactoryFfi,
      );
      await repository.initialize();

      expect(await repository.findById(subject.id), isNotNull);
      final migratedDatabase = await databaseFactoryFfi.openDatabase(
        '${directory.path}/yadnegar.sqlite3',
      );
      try {
        final version = await migratedDatabase.rawQuery(
          'PRAGMA user_version',
        );
        expect(version.single.values.single, 12);
        final occurrenceTable = await migratedDatabase.rawQuery(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name = 'timeline_subject_occurrences'",
        );
        expect(occurrenceTable, hasLength(1));
      } finally {
        await migratedDatabase.close();
      }
    },
  );
}
