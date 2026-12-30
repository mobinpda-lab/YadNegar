import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/data/encrypted_timeline_backup_service.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory tempDirectory;
  late SqliteTimelineRepository repository;
  final openedRepositories = <SqliteTimelineRepository>[];
  late EncryptedTimelineBackupService service;

  SqliteTimelineRepository openRepository(String filename) {
    final value = SqliteTimelineRepository(
      databasePath: '${tempDirectory.path}/$filename',
      databaseFactory: databaseFactoryFfi,
    );
    openedRepositories.add(value);
    return value;
  }

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'yadnegar_encrypted_sqlite_backup_test_',
    );
    openedRepositories.clear();
    repository = openRepository('source.sqlite3');
    await repository.initialize();
    service = EncryptedTimelineBackupService(repository: repository);
  });

  tearDown(() async {
    for (final value in openedRepositories.reversed) {
      await value.close();
    }
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> seed() async {
    await repository.upsert(
      TimelineItem(
        id: 'subject-1',
        type: TimelineItemType.note,
        text: 'اطلاعات محرمانه یادنگار',
        createdAt: DateTime.utc(2026, 9, 25, 10),
      ),
    );
  }

  test(
    'preserves subject, follow-up, taxonomy and medication identities through encrypted SQLite restore',
    () async {
      await repository.upsertProject(
        const YadNegarProject(
          id: 'project-stable',
          title: 'پروژه پایدار',
          colorValue: 11,
        ),
      );
      await repository.upsertCategory(
        const YadNegarCategory(
          id: 'category-stable',
          title: 'دسته پایدار',
          colorValue: 22,
        ),
      );
      await repository.upsertTag(
        const YadNegarTag(
          id: 'tag-stable',
          title: 'برچسب پایدار',
          colorValue: 33,
        ),
      );
      await repository.upsert(
        TimelineItem(
          id: 'subject-stable',
          type: TimelineItemType.note,
          text: 'موضوع دارای روابط',
          projectId: 'project-stable',
          categoryId: 'category-stable',
          tagIds: const <String>['tag-stable'],
          createdAt: DateTime.utc(2026, 12, 6, 8),
        ),
      );
      await repository.upsert(
        TimelineItem(
          id: 'follow-up-stable',
          parentId: 'subject-stable',
          type: TimelineItemType.activity,
          text: 'پیگیری وابسته',
          occurredAt: DateTime.utc(2026, 12, 6, 9),
          createdAt: DateTime.utc(2026, 12, 6, 9),
        ),
      );

      final encrypted = await service.encryptSnapshot(
        await repository.readValidatedSnapshotBytes(),
        password: 'correct-horse-battery',
      );
      final target = openRepository('restored.sqlite3');
      final targetService = EncryptedTimelineBackupService(repository: target);
      await targetService.restoreEncryptedSnapshot(
        encrypted,
        password: 'correct-horse-battery',
      );

      final restoredSubject = await target.findById('subject-stable');
      final restoredFollowUp = await target.findById('follow-up-stable');
      expect(restoredSubject, isNotNull);
      expect(restoredSubject!.projectId, 'project-stable');
      expect(restoredSubject.categoryId, 'category-stable');
      expect(restoredSubject.tagIds, <String>['tag-stable']);
      expect(restoredFollowUp, isNotNull);
      expect(restoredFollowUp!.parentId, 'subject-stable');
      expect((await target.listProjects()).single.id, 'project-stable');
      expect((await target.listCategories()).single.id, 'category-stable');
      expect((await target.listTags()).single.id, 'tag-stable');
    },
  );

  test(
    'preserves every medication consumption event and active reminder through encrypted SQLite restore',
    () async {
      final planned = DateTime.utc(2026, 12, 4, 8);
      final firstTaken = DateTime.utc(2026, 12, 4, 8, 12);
      final secondTaken = DateTime.utc(2026, 12, 4, 16, 5);
      await repository.upsert(
        TimelineItem(
          id: 'medication-subject',
          type: TimelineItemType.note,
          text: 'داروی پایدار',
          createdAt: planned,
          subjectType: TrackedSubjectType.medicationReminder,
        ),
      );
      final reminder = TimelineItem(
        id: 'medication-active-reminder',
        parentId: 'medication-subject',
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: planned,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 1.5,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.floatingFromLastConsumption,
        scheduledAt: planned,
        reminderAt: planned,
      );
      await repository.upsert(reminder);
      final recorder = RecordMedicationConsumption(repository);
      final afterFirst = await recorder(
        reminder: reminder,
        actualTakenAt: firstTaken,
      );
      await recorder(reminder: afterFirst, actualTakenAt: secondTaken);

      final encrypted = await service.encryptSnapshot(
        await repository.readValidatedSnapshotBytes(),
        password: 'correct-horse-battery',
      );
      final target = openRepository('medication-restored.sqlite3');
      await EncryptedTimelineBackupService(repository: target)
          .restoreEncryptedSnapshot(
        encrypted,
        password: 'correct-horse-battery',
      );

      final active = await target.findById(reminder.id);
      expect(active, isNotNull);
      expect(active!.actualTakenAt, secondTaken);
      expect(active.scheduledAt, secondTaken.add(const Duration(hours: 8)));
      expect(active.medicationAmount, 1.5);
      expect(active.medicationUnit, 'قرص');
      final events = (await target.listNewestFirst())
          .where((item) => item.isMedicationConsumptionEvent)
          .toList();
      expect(events, hasLength(2));
      expect(
        events.map((item) => item.actualTakenAt).toSet(),
        <DateTime>{firstTaken, secondTaken},
      );
      expect(
        events.every(
          (item) => item.medicationScheduleSourceId == reminder.id,
        ),
        isTrue,
      );
    },
  );

  test('encrypted payload round trips a native SQLite database', () async {
    await seed();
    final snapshot = await repository.readValidatedSnapshotBytes();
    expect(String.fromCharCodes(snapshot.take(16)), 'SQLite format 3\u0000');

    final encrypted = await service.encryptSnapshot(
      snapshot,
      password: 'correct-horse-battery',
    );
    final clear = await service.decryptSnapshot(
      encrypted,
      password: 'correct-horse-battery',
    );

    expect(clear, snapshot);
    expect(latin1.decode(encrypted, allowInvalid: true),
        isNot(contains('اطلاعات محرمانه یادنگار')));
  });

  test('uses a fresh salt and nonce for every encrypted backup', () async {
    await seed();
    final snapshot = await repository.readValidatedSnapshotBytes();
    final first = await service.encryptSnapshot(
      snapshot,
      password: 'correct-horse-battery',
    );
    final second = await service.encryptSnapshot(
      snapshot,
      password: 'correct-horse-battery',
    );

    expect(first.sublist(8, 24), isNot(equals(second.sublist(8, 24))));
    expect(first.sublist(24, 36), isNot(equals(second.sublist(24, 36))));
  });

  test('rejects a wrong password without restoring data', () async {
    await seed();
    final encrypted = await service.encryptSnapshot(
      await repository.readValidatedSnapshotBytes(),
      password: 'correct-horse-battery',
    );
    await expectLater(
      service.decryptSnapshot(encrypted, password: 'wrong-password'),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects ciphertext tampering', () async {
    await seed();
    final encrypted = await service.encryptSnapshot(
      await repository.readValidatedSnapshotBytes(),
      password: 'correct-horse-battery',
    );
    encrypted[encrypted.length - 1] ^= 1;
    await expectLater(
      service.decryptSnapshot(
        encrypted,
        password: 'correct-horse-battery',
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects truncated or unsupported encrypted backup headers', () async {
    await expectLater(
      service.decryptSnapshot(
        const <int>[1, 2, 3],
        password: 'correct-horse-battery',
      ),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      service.decryptSnapshot(
        List<int>.filled(80, 0),
        password: 'correct-horse-battery',
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('failed encrypted restore preserves all existing target data', () async {
    await seed();
    final encrypted = await service.encryptSnapshot(
      await repository.readValidatedSnapshotBytes(),
      password: 'correct-horse-battery',
    );
    final target = openRepository('preserved-target.sqlite3');
    final existing = TimelineItem(
      id: 'existing-target',
      type: TimelineItemType.note,
      text: 'داده فعلی باید حفظ شود',
      createdAt: DateTime.utc(2026, 12, 1, 8),
    );
    await target.upsert(existing);

    await expectLater(
      EncryptedTimelineBackupService(repository: target)
          .restoreEncryptedSnapshot(
        encrypted,
        password: 'incorrect-password',
      ),
      throwsA(isA<FormatException>()),
    );

    expect((await target.findById(existing.id))?.text, existing.text);
    expect(await target.findById('subject-1'), isNull);
  });

  test('tampered encrypted restore preserves all existing target data',
      () async {
    await seed();
    final encrypted = await service.encryptSnapshot(
      await repository.readValidatedSnapshotBytes(),
      password: 'correct-horse-battery',
    );
    encrypted[encrypted.length - 1] ^= 1;
    final target = openRepository('tampered-target.sqlite3');
    final existing = TimelineItem(
      id: 'existing-tampered-target',
      type: TimelineItemType.note,
      text: 'داده مقصد در برابر دستکاری حفظ شود',
      createdAt: DateTime.utc(2026, 12, 1, 8),
    );
    await target.upsert(existing);

    await expectLater(
      EncryptedTimelineBackupService(repository: target)
          .restoreEncryptedSnapshot(
        encrypted,
        password: 'correct-horse-battery',
      ),
      throwsA(isA<FormatException>()),
    );

    expect((await target.findById(existing.id))?.text, existing.text);
    expect(await target.findById('subject-1'), isNull);
  });

  test('unsupported encrypted envelope preserves all existing target data',
      () async {
    await seed();
    final encrypted = await service.encryptSnapshot(
      await repository.readValidatedSnapshotBytes(),
      password: 'correct-horse-battery',
    );
    encrypted[0] ^= 0xff;
    final target = openRepository('unsupported-target.sqlite3');
    final existing = TimelineItem(
      id: 'existing-unsupported-target',
      type: TimelineItemType.note,
      text: 'داده مقصد در برابر قالب ناشناخته حفظ شود',
      createdAt: DateTime.utc(2026, 12, 1, 9),
    );
    await target.upsert(existing);

    await expectLater(
      EncryptedTimelineBackupService(repository: target)
          .restoreEncryptedSnapshot(
        encrypted,
        password: 'correct-horse-battery',
      ),
      throwsA(isA<FormatException>()),
    );

    expect((await target.findById(existing.id))?.text, existing.text);
    expect(await target.findById('subject-1'), isNull);
  });

  test('rejects passwords shorter than eight characters', () {
    expect(
      () => service.encryptSnapshot(const <int>[], password: 'short'),
      throwsArgumentError,
    );
  });
}
