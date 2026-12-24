import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/data/encrypted_timeline_backup_service.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_snapshot_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';

void main() {
  late Directory tempDirectory;
  late JsonFileTimelineRepository repository;
  late EncryptedTimelineBackupService service;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'yadnegar_encrypted_backup_test_',
    );
    repository = JsonFileTimelineRepository(
      File('${tempDirectory.path}/timeline.json'),
    );
    service = EncryptedTimelineBackupService(
      repository: JsonFileTimelineSnapshotRepository(repository),
    );
  });

  tearDown(() async {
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
    'preserves subject, follow-up and taxonomy identities through encrypted restore',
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
      final targetRepository = JsonFileTimelineRepository(
        File('${tempDirectory.path}/all-entities-restored.json'),
      );
      await EncryptedTimelineBackupService(
        repository: JsonFileTimelineSnapshotRepository(targetRepository),
      ).restoreEncryptedSnapshot(encrypted, password: 'correct-horse-battery');

      final restoredSubject = await targetRepository.findById('subject-stable');
      final restoredFollowUp = await targetRepository.findById(
        'follow-up-stable',
      );
      expect(restoredSubject, isNotNull);
      expect(restoredSubject!.projectId, 'project-stable');
      expect(restoredSubject.categoryId, 'category-stable');
      expect(restoredSubject.tagIds, <String>['tag-stable']);
      expect(restoredFollowUp, isNotNull);
      expect(restoredFollowUp!.parentId, 'subject-stable');
      expect(
        (await targetRepository.listProjects()).single.id,
        'project-stable',
      );
      expect(
        (await targetRepository.listCategories()).single.id,
        'category-stable',
      );
      expect((await targetRepository.listTags()).single.id, 'tag-stable');
    },
  );

  test('round trips an existing validated snapshot with a password', () async {
    await seed();
    final snapshot = await repository.readValidatedSnapshotBytes();

    final encrypted = await service.encryptSnapshot(
      snapshot,
      password: 'correct-horse-battery',
    );
    final clear = await service.decryptSnapshot(
      encrypted,
      password: 'correct-horse-battery',
    );

    expect(utf8.decode(clear), utf8.decode(snapshot));
    expect(utf8.decode(encrypted), isNot(contains('اطلاعات محرمانه یادنگار')));
  });

  test('uses a fresh salt and nonce for each encrypted backup', () async {
    await seed();
    final snapshot = await repository.readValidatedSnapshotBytes();

    final first =
        jsonDecode(
              utf8.decode(
                await service.encryptSnapshot(
                  snapshot,
                  password: 'correct-horse-battery',
                ),
              ),
            )
            as Map<String, dynamic>;
    final second =
        jsonDecode(
              utf8.decode(
                await service.encryptSnapshot(
                  snapshot,
                  password: 'correct-horse-battery',
                ),
              ),
            )
            as Map<String, dynamic>;

    expect(first['salt'], isNot(equals(second['salt'])));
    expect(first['nonce'], isNot(equals(second['nonce'])));
  });

  test('rejects a wrong password without restoring data', () async {
    await seed();
    final snapshot = await repository.readValidatedSnapshotBytes();
    final encrypted = await service.encryptSnapshot(
      snapshot,
      password: 'correct-horse-battery',
    );

    await expectLater(
      service.decryptSnapshot(encrypted, password: 'wrong-password'),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'failed encrypted restore leaves the existing target snapshot untouched',
    () async {
      await seed();
      final sourceSnapshot = await repository.readValidatedSnapshotBytes();
      final encrypted = await service.encryptSnapshot(
        sourceSnapshot,
        password: 'correct-horse-battery',
      );

      final targetFile = File('${tempDirectory.path}/existing-target.json');
      final targetRepository = JsonFileTimelineRepository(targetFile);
      await targetRepository.upsert(
        TimelineItem(
          id: 'existing-target-subject',
          type: TimelineItemType.note,
          text: 'داده فعلی باید حفظ شود',
          createdAt: DateTime.utc(2026, 12, 1, 8),
        ),
      );
      final targetService = EncryptedTimelineBackupService(
        repository: JsonFileTimelineSnapshotRepository(targetRepository),
      );

      await expectLater(
        targetService.restoreEncryptedSnapshot(
          encrypted,
          password: 'incorrect-password',
        ),
        throwsA(isA<FormatException>()),
      );

      final preserved = await targetRepository.findById(
        'existing-target-subject',
      );
      expect(preserved?.text, 'داده فعلی باید حفظ شود');
      expect(await targetRepository.findById('subject-1'), isNull);
    },
  );

  test('rejects ciphertext tampering without restoring data', () async {
    await seed();
    final snapshot = await repository.readValidatedSnapshotBytes();
    final envelope =
        jsonDecode(
              utf8.decode(
                await service.encryptSnapshot(
                  snapshot,
                  password: 'correct-horse-battery',
                ),
              ),
            )
            as Map<String, dynamic>;
    final cipherText = base64Decode(envelope['cipherText'] as String);
    cipherText[0] ^= 1;
    envelope['cipherText'] = base64Encode(cipherText);

    await expectLater(
      service.decryptSnapshot(
        utf8.encode(const JsonEncoder.withIndent('  ').convert(envelope)),
        password: 'correct-horse-battery',
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'restores the encrypted snapshot through the existing repository',
    () async {
      await seed();
      final snapshot = await repository.readValidatedSnapshotBytes();
      final encrypted = await service.encryptSnapshot(
        snapshot,
        password: 'correct-horse-battery',
      );

      final otherRepository = JsonFileTimelineRepository(
        File('${tempDirectory.path}/restored.json'),
      );
      final otherService = EncryptedTimelineBackupService(
        repository: JsonFileTimelineSnapshotRepository(otherRepository),
      );
      await otherService.restoreEncryptedSnapshot(
        encrypted,
        password: 'correct-horse-battery',
      );

      final restored = await otherRepository.listNewestFirst();
      expect(restored.single.text, 'اطلاعات محرمانه یادنگار');
    },
  );

  test(
    'rejects a truncated encrypted backup without changing existing data',
    () async {
      await seed();
      final snapshot = await repository.readValidatedSnapshotBytes();
      final encrypted = await service.encryptSnapshot(
        snapshot,
        password: 'correct-horse-battery',
      );
      final targetRepository = JsonFileTimelineRepository(
        File('${tempDirectory.path}/truncated-restore-target.json'),
      );
      await targetRepository.upsert(
        TimelineItem(
          id: 'existing-target',
          type: TimelineItemType.note,
          text: 'اطلاعات موجود باید حفظ شود',
          createdAt: DateTime.utc(2026, 12, 4, 9),
        ),
      );
      final targetService = EncryptedTimelineBackupService(
        repository: JsonFileTimelineSnapshotRepository(targetRepository),
      );
      final truncated = encrypted.sublist(0, encrypted.length ~/ 2);

      await expectLater(
        targetService.restoreEncryptedSnapshot(
          truncated,
          password: 'correct-horse-battery',
        ),
        throwsFormatException,
      );

      final unchanged = await targetRepository.listNewestFirst();
      expect(unchanged, hasLength(1));
      expect(unchanged.single.id, 'existing-target');
      expect(unchanged.single.text, 'اطلاعات موجود باید حفظ شود');
    },
  );

  test(
    'preserves every medication consumption event through encrypted restore',
    () async {
      final scheduled = DateTime.utc(2026, 12, 4, 8);
      final firstTaken = DateTime.utc(2026, 12, 4, 8, 15);
      final secondScheduled = DateTime.utc(2026, 12, 4, 14, 15);
      final secondTaken = DateTime.utc(2026, 12, 4, 14, 20);
      await seed();
      await repository.upsert(
        TimelineItem(
          id: 'medication-1',
          parentId: 'subject-1',
          type: TimelineItemType.activity,
          text: 'مصرف کردم',
          createdAt: scheduled,
          reminderAt: secondTaken.add(const Duration(hours: 6)),
          reminderKind: TimelineReminderKind.medicationConsumption,
          medicationName: 'نمونه',
          medicationAmount: 1,
          medicationUnit: 'drops',
          medicationInterval: const Duration(hours: 6),
          medicationScheduleMode:
              MedicationScheduleMode.fixedFromFirstConsumption,
          medicationScheduleAnchorAt: firstTaken,
          scheduledAt: firstTaken.add(const Duration(hours: 12)),
          actualTakenAt: secondTaken,
        ),
      );
      await repository.upsert(
        TimelineItem(
          id: 'medication-dose-subject-1-dose-1',
          parentId: 'subject-1',
          type: TimelineItemType.activity,
          text: 'مصرف دارو',
          createdAt: firstTaken,
          occurredAt: firstTaken,
          reminderKind: TimelineReminderKind.medicationConsumptionEvent,
          medicationName: 'نمونه',
          medicationAmount: 1,
          medicationUnit: 'drops',
          scheduledAt: scheduled,
          actualTakenAt: firstTaken,
          medicationScheduleSourceId: 'medication-1',
        ),
      );
      await repository.upsert(
        TimelineItem(
          id: 'medication-dose-subject-1-dose-2',
          parentId: 'subject-1',
          type: TimelineItemType.activity,
          text: 'مصرف دارو',
          createdAt: secondTaken,
          occurredAt: secondTaken,
          reminderKind: TimelineReminderKind.medicationConsumptionEvent,
          medicationName: 'نمونه',
          medicationAmount: 1,
          medicationUnit: 'drops',
          scheduledAt: secondScheduled,
          actualTakenAt: secondTaken,
          medicationScheduleSourceId: 'medication-1',
        ),
      );
      final snapshot = await repository.readValidatedSnapshotBytes();
      final encrypted = await service.encryptSnapshot(
        snapshot,
        password: 'correct-horse-battery',
      );
      final targetRepository = JsonFileTimelineRepository(
        File('${tempDirectory.path}/encrypted-history-restored.json'),
      );
      final targetService = EncryptedTimelineBackupService(
        repository: JsonFileTimelineSnapshotRepository(targetRepository),
      );

      await targetService.restoreEncryptedSnapshot(
        encrypted,
        password: 'correct-horse-battery',
      );

      final restored = await targetRepository.findById('medication-1');
      expect(restored, isNotNull);
      expect(restored!.medicationUnit, 'drops');
      expect(restored.medicationScheduleAnchorAt, firstTaken);
      expect(
        restored.medicationScheduleMode,
        MedicationScheduleMode.fixedFromFirstConsumption,
      );
      final restoredEvents = (await targetRepository.listNewestFirst())
          .where((item) => item.isMedicationConsumptionEvent)
          .toList();
      expect(restoredEvents, hasLength(2));
      expect(
        restoredEvents.every((event) => event.medicationUnit == 'drops'),
        isTrue,
      );
      expect(
        restoredEvents.map((event) => event.actualTakenAt).toSet(),
        <DateTime>{firstTaken, secondTaken},
      );
      expect(
        restoredEvents.every(
          (event) => event.medicationScheduleSourceId == 'medication-1',
        ),
        isTrue,
      );
      expect(restored.reminderAt, secondTaken.add(const Duration(hours: 6)));
    },
  );

  test('rejects passwords shorter than eight characters', () {
    expect(
      () => service.encryptSnapshot(const <int>[], password: 'short'),
      throwsArgumentError,
    );
  });
  test(
    'wrong password cannot partially replace existing restore data',
    () async {
      await seed();
      final encrypted = await service.encryptSnapshot(
        await repository.readValidatedSnapshotBytes(),
        password: 'correct-horse-battery',
      );
      final targetRepository = JsonFileTimelineRepository(
        File('${tempDirectory.path}/wrong-password-target.json'),
      );
      await targetRepository.upsert(
        TimelineItem(
          id: 'preserve-wrong-password',
          type: TimelineItemType.note,
          text: 'اطلاعات مقصد باید حفظ شود',
          createdAt: DateTime.utc(2026, 12, 5, 8),
        ),
      );
      await expectLater(
        EncryptedTimelineBackupService(
          repository: JsonFileTimelineSnapshotRepository(targetRepository),
        ).restoreEncryptedSnapshot(encrypted, password: 'wrong-password'),
        throwsA(isA<FormatException>()),
      );
      final unchanged = await targetRepository.listNewestFirst();
      expect(unchanged.map((item) => item.id), <String>[
        'preserve-wrong-password',
      ]);
      expect(unchanged.single.text, 'اطلاعات مقصد باید حفظ شود');
    },
  );

  test(
    'tampered ciphertext cannot partially replace existing restore data',
    () async {
      await seed();
      final envelope =
          jsonDecode(
                utf8.decode(
                  await service.encryptSnapshot(
                    await repository.readValidatedSnapshotBytes(),
                    password: 'correct-horse-battery',
                  ),
                ),
              )
              as Map<String, dynamic>;
      final cipherText = base64Decode(envelope['cipherText'] as String);
      cipherText[0] ^= 1;
      envelope['cipherText'] = base64Encode(cipherText);
      final tampered = utf8.encode(
        const JsonEncoder.withIndent('  ').convert(envelope),
      );
      final targetRepository = JsonFileTimelineRepository(
        File('${tempDirectory.path}/tampered-target.json'),
      );
      await targetRepository.upsert(
        TimelineItem(
          id: 'preserve-tampered',
          type: TimelineItemType.note,
          text: 'اطلاعات مقصد دستکاری‌شده نباید تغییر کند',
          createdAt: DateTime.utc(2026, 12, 5, 9),
        ),
      );
      await expectLater(
        EncryptedTimelineBackupService(
          repository: JsonFileTimelineSnapshotRepository(targetRepository),
        ).restoreEncryptedSnapshot(tampered, password: 'correct-horse-battery'),
        throwsA(isA<FormatException>()),
      );
      final unchanged = await targetRepository.listNewestFirst();
      expect(unchanged.map((item) => item.id), <String>['preserve-tampered']);
      expect(unchanged.single.text, 'اطلاعات مقصد دستکاری‌شده نباید تغییر کند');
    },
  );

  test(
    'unsupported encrypted envelope fails closed without replacing data',
    () async {
      await seed();
      final envelope =
          jsonDecode(
                utf8.decode(
                  await service.encryptSnapshot(
                    await repository.readValidatedSnapshotBytes(),
                    password: 'correct-horse-battery',
                  ),
                ),
              )
              as Map<String, dynamic>;
      envelope['kdf'] = <String, Object?>{
        ...Map<String, dynamic>.from(envelope['kdf'] as Map),
        'algorithm': 'unsupported-kdf',
      };
      final unsupported = utf8.encode(
        const JsonEncoder.withIndent('  ').convert(envelope),
      );
      final targetRepository = JsonFileTimelineRepository(
        File('${tempDirectory.path}/unsupported-envelope-target.json'),
      );
      await targetRepository.upsert(
        TimelineItem(
          id: 'preserve-unsupported',
          type: TimelineItemType.note,
          text: 'اطلاعات مقصد باید باقی بماند',
          createdAt: DateTime.utc(2026, 12, 5, 10),
        ),
      );
      await expectLater(
        EncryptedTimelineBackupService(
          repository: JsonFileTimelineSnapshotRepository(targetRepository),
        ).restoreEncryptedSnapshot(
          unsupported,
          password: 'correct-horse-battery',
        ),
        throwsA(isA<FormatException>()),
      );
      final unchanged = await targetRepository.listNewestFirst();
      expect(unchanged.map((item) => item.id), <String>[
        'preserve-unsupported',
      ]);
      expect(unchanged.single.text, 'اطلاعات مقصد باید باقی بماند');
    },
  );
  test('unsupported cipher cannot replace existing restore data', () async {
    await seed();
    final envelope =
        jsonDecode(
              utf8.decode(
                await service.encryptSnapshot(
                  await repository.readValidatedSnapshotBytes(),
                  password: 'correct-horse-battery',
                ),
              ),
            )
            as Map<String, dynamic>;
    envelope['cipher'] = <String, Object?>{
      ...Map<String, dynamic>.from(envelope['cipher'] as Map),
      'algorithm': 'unsupported-cipher',
    };
    final unsupported = utf8.encode(
      const JsonEncoder.withIndent('  ').convert(envelope),
    );
    final targetRepository = JsonFileTimelineRepository(
      File('${tempDirectory.path}/unsupported-cipher-target.json'),
    );
    await targetRepository.upsert(
      TimelineItem(
        id: 'preserve-unsupported-cipher',
        type: TimelineItemType.note,
        text: 'اطلاعات مقصد باید باقی بماند',
        createdAt: DateTime.utc(2026, 12, 5, 11),
      ),
    );
    await expectLater(
      EncryptedTimelineBackupService(
        repository: JsonFileTimelineSnapshotRepository(targetRepository),
      ).restoreEncryptedSnapshot(
        unsupported,
        password: 'correct-horse-battery',
      ),
      throwsA(isA<FormatException>()),
    );
    final unchanged = await targetRepository.listNewestFirst();
    expect(unchanged.map((item) => item.id), <String>[
      'preserve-unsupported-cipher',
    ]);
    expect(unchanged.single.text, 'اطلاعات مقصد باید باقی بماند');
  });
}
