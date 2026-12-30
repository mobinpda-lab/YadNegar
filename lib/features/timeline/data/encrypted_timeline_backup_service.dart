import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/helpers.dart';
import 'package:yadnegar/features/timeline/domain/timeline_snapshot_repository.dart';

/// Password-protected binary container for a standalone SQLite database file.
class EncryptedTimelineBackupService {
  EncryptedTimelineBackupService({required this.repository});

  static const int envelopeVersion = 2;
  static const int saltLength = 16;
  static const int nonceLength = 12;
  static const int keyLength = 32;
  static const int macLength = 16;
  static const int argon2MemoryKiB = 19 * 1024;
  static const int argon2Parallelism = 1;
  static const int argon2Iterations = 2;
  static const List<int> _magic = <int>[
    0x59,
    0x44,
    0x42,
    0x53,
    0x51,
    0x4c,
    0x30,
    0x32,
  ]; // YDBSQL02

  final TimelineSnapshotRepository repository;

  Future<File> createEncryptedSnapshot(
    Directory destinationDirectory, {
    required String password,
    DateTime Function()? clock,
  }) async {
    _validatePassword(password);
    final bytes = await repository.readValidatedSnapshotBytes();
    await destinationDirectory.create(recursive: true);
    final encrypted = await encryptSnapshot(bytes, password: password);
    final timestamp = (clock ?? DateTime.now)().toUtc();
    final name =
        'yadnegar-backup-${timestamp.toIso8601String().replaceAll(':', '-')}.ydb';
    final file = File('${destinationDirectory.path}/$name');
    await file.writeAsBytes(encrypted, flush: true);
    return file;
  }

  Future<List<int>> encryptSnapshot(
    List<int> snapshotBytes, {
    required String password,
  }) async {
    _validatePassword(password);
    _validateSqliteHeader(snapshotBytes);

    final salt = randomBytes(saltLength);
    final algorithm = Argon2id(
      memory: argon2MemoryKiB,
      parallelism: argon2Parallelism,
      iterations: argon2Iterations,
      hashLength: keyLength,
    );
    final secretKey = await algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    final cipher = AesGcm.with256bits(nonceLength: nonceLength);
    final nonce = cipher.newNonce();
    final box = await cipher.encrypt(
      snapshotBytes,
      secretKey: secretKey,
      nonce: nonce,
      aad: _associatedData(),
    );

    final builder = BytesBuilder(copy: false)
      ..add(_magic)
      ..add(salt)
      ..add(box.nonce)
      ..add(box.mac.bytes)
      ..add(box.cipherText);
    return builder.takeBytes();
  }

  Future<List<int>> decryptSnapshot(
    List<int> encryptedBytes, {
    required String password,
  }) async {
    _validatePassword(password);
    final headerLength = _magic.length + saltLength + nonceLength + macLength;
    if (encryptedBytes.length <= headerLength) {
      throw const FormatException('Encrypted SQLite backup is truncated.');
    }
    for (var index = 0; index < _magic.length; index++) {
      if (encryptedBytes[index] != _magic[index]) {
        throw const FormatException('Unsupported encrypted backup format.');
      }
    }
    var offset = _magic.length;
    final salt = encryptedBytes.sublist(offset, offset += saltLength);
    final nonce = encryptedBytes.sublist(offset, offset += nonceLength);
    final mac = encryptedBytes.sublist(offset, offset += macLength);
    final cipherText = encryptedBytes.sublist(offset);

    final algorithm = Argon2id(
      memory: argon2MemoryKiB,
      parallelism: argon2Parallelism,
      iterations: argon2Iterations,
      hashLength: keyLength,
    );
    final secretKey = await algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    final cipher = AesGcm.with256bits(nonceLength: nonceLength);
    try {
      final clearText = await cipher.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(mac)),
        secretKey: secretKey,
        aad: _associatedData(),
      );
      _validateSqliteHeader(clearText);
      return clearText;
    } on SecretBoxAuthenticationError {
      throw const FormatException(
        'Encrypted backup password is incorrect or data was tampered with.',
      );
    }
  }

  Future<void> restoreEncryptedSnapshot(
    List<int> encryptedBytes, {
    required String password,
  }) async {
    final snapshot = await decryptSnapshot(encryptedBytes, password: password);
    await repository.restoreValidatedSnapshotBytes(snapshot);
  }

  void _validateSqliteHeader(List<int> bytes) {
    const header = 'SQLite format 3\u0000';
    if (bytes.length < 16 || String.fromCharCodes(bytes.take(16)) != header) {
      throw const FormatException(
          'Backup payload is not a SQLite database.');
    }
  }

  List<int> _associatedData() => utf8.encode(
        'yadnegar-encrypted-sqlite-backup:v$envelopeVersion:argon2id:aes-256-gcm',
      );

  void _validatePassword(String password) {
    if (password.trim().length < 8) {
      throw ArgumentError.value(
        password,
        'password',
        'Backup password must contain at least 8 characters.',
      );
    }
  }
}
