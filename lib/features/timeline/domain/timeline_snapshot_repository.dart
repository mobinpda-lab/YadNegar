/// SQLite database backup and restore boundary.
abstract interface class TimelineSnapshotRepository {
  /// Returns a validated, standalone SQLite database file.
  Future<List<int>> readValidatedSnapshotBytes();

  /// Validates and transactionally restores a standalone SQLite database file.
  Future<void> restoreValidatedSnapshotBytes(List<int> bytes);
}

/// Thrown when a backup uses a database schema this app cannot restore.
class UnsupportedTimelineStorageSchemaException extends FormatException {
  UnsupportedTimelineStorageSchemaException(Object? version)
      : super('Unsupported SQLite storage schema version: $version.');
}
