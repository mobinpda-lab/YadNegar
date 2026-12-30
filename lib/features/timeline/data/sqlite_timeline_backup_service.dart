import 'dart:io';

import 'package:yadnegar/features/timeline/domain/timeline_snapshot_repository.dart';

/// Exports the canonical repository as a standalone SQLite database file.
class SqliteTimelineBackupService {
  const SqliteTimelineBackupService({
    required this.repository,
    required this.clock,
  });

  final TimelineSnapshotRepository repository;
  final DateTime Function() clock;

  Future<File> createSnapshot(Directory destinationDirectory) async {
    final bytes = await repository.readValidatedSnapshotBytes();
    if (bytes.length < 16 ||
        String.fromCharCodes(bytes.take(16)) != 'SQLite format 3\u0000') {
      throw const FormatException(
          'Repository did not produce a SQLite backup.');
    }
    await destinationDirectory.create(recursive: true);
    final iso = clock().toUtc().toIso8601String().replaceAll(':', '-');
    final snapshot = File(
      '${destinationDirectory.path}/yadnegar-backup-$iso.sqlite3',
    );
    await snapshot.writeAsBytes(bytes, flush: true);
    return snapshot;
  }
}
