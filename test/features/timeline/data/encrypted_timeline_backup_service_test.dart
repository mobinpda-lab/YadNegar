import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/data/encrypted_timeline_backup_service.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  late Directory tempDirectory;
  late JsonFileTimelineRepository repository;
  late EncryptedTimelineBackupService service;

  setUp(() async {
    tempDirectory =
        await Directory.systemTemp.createTemp('yadnegar_encrypted_backup_test_');
    repository = JsonFileTimelineRepository(
      File('${tempDirectory.path}/timeline.json'),
    );
    service = EncryptedTimelineBackupService(repository: repository);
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

    final first = jsonDecode(utf8.decode(await service.encryptSnapshot(
      snapshot,
      password: 'correct-horse-battery',
    ))) as Map<String, dynamic>;
    final second = jsonDecode(utf8.decode(await service.encryptSnapshot(
      snapshot,
      password: 'correct-horse-battery',
    ))) as Map<String, dynamic>;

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
      service.decryptSnapshot(
        encrypted,
        password: 'wrong-password',
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects ciphertext tampering without restoring data', () async {
    await seed();
    final snapshot = await repository.readValidatedSnapshotBytes();
    final envelope = jsonDecode(
      utf8.decode(await service.encryptSnapshot(
        snapshot,
        password: 'correct-horse-battery',
      )),
    ) as Map<String, dynamic>;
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

  test('restores the encrypted snapshot through the existing repository',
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
      repository: otherRepository,
    );
    await otherService.restoreEncryptedSnapshot(
      encrypted,
      password: 'correct-horse-battery',
    );

    final restored = await otherRepository.listNewestFirst();
    expect(restored.single.text, 'اطلاعات محرمانه یادنگار');
  });

  test('encrypted restore preserves medication reminder state', () async {
    final createdAt = DateTime.utc(2026, 12, 4, 6);
    final reminderAt = DateTime.utc(2026, 12, 4, 14);
    final scheduledAt = DateTime.utc(2026, 12, 4, 6);
    final actualTakenAt = DateTime.utc(2026, 12, 4, 6, 5);
    await repository.upsert(
      TimelineItem(
        id: 'medication-reminder-1',
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: createdAt,
        reminderAt: reminderAt,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'داروی نمونه',
        medicationAmount: 2,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        scheduledAt: scheduledAt,
        actualTakenAt: actualTakenAt,
      ),
    );
    final encrypted = await service.encryptSnapshot(
      await repository.readValidatedSnapshotBytes(),
      password: 'correct-horse-battery',
    );
    final restoredRepository = JsonFileTimelineRepository(
      File('${tempDirectory.path}/medication-restored.json'),
    );
    await EncryptedTimelineBackupService(repository: restoredRepository)
        .restoreEncryptedSnapshot(
      encrypted,
      password: 'correct-horse-battery',
    );

    final restored = await restoredRepository.findById('medication-reminder-1');
    expect(restored, isNotNull);
    expect(restored!.reminderKind, TimelineReminderKind.medicationConsumption);
    expect(restored.medicationName, 'داروی نمونه');
    expect(restored.medicationAmount, 2);
    expect(restored.medicationUnit, 'قرص');
    expect(restored.medicationInterval, const Duration(hours: 8));
    expect(restored.scheduledAt, scheduledAt);
    expect(restored.actualTakenAt, actualTakenAt);
    expect(restored.reminderAt, reminderAt);
  });

  test('wrong password cannot partially replace existing restore data', () async {
    await seed();
    final encrypted = await service.encryptSnapshot(
      await repository.readValidatedSnapshotBytes(),
      password: 'correct-horse-battery',
    );
    final target = JsonFileTimelineRepository(
      File('${tempDirectory.path}/protected-target.json'),
    );
    await target.upsert(
      TimelineItem(
        id: 'keep-existing',
        type: TimelineItemType.note,
        text: 'این اطلاعات باید حفظ شود',
        createdAt: DateTime.utc(2026, 12, 4, 12),
      ),
    );

    await expectLater(
      EncryptedTimelineBackupService(repository: target).restoreEncryptedSnapshot(
        encrypted,
        password: 'wrong-password',
      ),
      throwsA(isA<FormatException>()),
    );
    final remaining = await target.listNewestFirst();
    expect(remaining.map((item) => item.id), <String>['keep-existing']);
    expect(remaining.single.text, 'این اطلاعات باید حفظ شود');
  });

  test('tampered backup cannot partially replace existing restore data', () async {
    await seed();
    final envelope = jsonDecode(
      utf8.decode(await service.encryptSnapshot(
        await repository.readValidatedSnapshotBytes(),
        password: 'correct-horse-battery',
      )),
    ) as Map<String, dynamic>;
    final cipherText = base64Decode(envelope['cipherText'] as String);
    cipherText[0] ^= 1;
    envelope['cipherText'] = base64Encode(cipherText);
    final tampered = utf8.encode(const JsonEncoder.withIndent('  ').convert(envelope));
    final target = JsonFileTimelineRepository(
      File('${tempDirectory.path}/tamper-protected-target.json'),
    );
    await target.upsert(
      TimelineItem(
        id: 'keep-existing-tamper',
        type: TimelineItemType.note,
        text: 'این اطلاعات هم باید حفظ شود',
        createdAt: DateTime.utc(2026, 12, 4, 12),
      ),
    );

    await expectLater(
      EncryptedTimelineBackupService(repository: target).restoreEncryptedSnapshot(
        tampered,
        password: 'correct-horse-battery',
      ),
      throwsA(isA<FormatException>()),
    );
    final remaining = await target.listNewestFirst();
    expect(remaining.map((item) => item.id), <String>['keep-existing-tamper']);
    expect(remaining.single.text, 'این اطلاعات هم باید حفظ شود');
  });

  test('unsupported envelope algorithms fail closed without replacing data', () async {
    await seed();
    final encrypted = await service.encryptSnapshot(
      await repository.readValidatedSnapshotBytes(),
      password: 'correct-horse-battery',
    );
    final original = jsonDecode(utf8.decode(encrypted)) as Map<String, dynamic>;

    Future<void> expectRejectedEnvelope({
      required String fileName,
      required Map<String, dynamic> envelope,
    }) async {
      final target = JsonFileTimelineRepository(
        File('${tempDirectory.path}/$fileName.json'),
      );
      await target.upsert(
        TimelineItem(
          id: 'preserve-$fileName',
          type: TimelineItemType.note,
          text: 'داده مقصد باید حفظ شود',
          createdAt: DateTime.utc(2026, 12, 4, 12),
        ),
      );
      await expectLater(
        EncryptedTimelineBackupService(repository: target).restoreEncryptedSnapshot(
          utf8.encode(const JsonEncoder.withIndent('  ').convert(envelope)),
          password: 'correct-horse-battery',
        ),
        throwsA(isA<FormatException>()),
      );
      final remaining = await target.listNewestFirst();
      expect(remaining.map((item) => item.id), <String>['preserve-$fileName']);
      expect(remaining.single.text, 'داده مقصد باید حفظ شود');
    }

    final unsupportedKdf = Map<String, dynamic>.from(original);
    unsupportedKdf['kdf'] = <String, Object?>{
      ...Map<String, dynamic>.from(original['kdf'] as Map),
      'algorithm': 'unsupported-kdf',
    };
    await expectRejectedEnvelope(
      fileName: 'unsupported-kdf',
      envelope: unsupportedKdf,
    );

    final unsupportedCipher = Map<String, dynamic>.from(original);
    unsupportedCipher['cipher'] = <String, Object?>{
      ...Map<String, dynamic>.from(original['cipher'] as Map),
      'algorithm': 'unsupported-cipher',
    };
    await expectRejectedEnvelope(
      fileName: 'unsupported-cipher',
      envelope: unsupportedCipher,
    );
  });

  test('rejects passwords shorter than eight characters', () {
    expect(
      () => service.encryptSnapshot(
        const <int>[],
        password: 'short',
      ),
      throwsArgumentError,
    );
  });
}
