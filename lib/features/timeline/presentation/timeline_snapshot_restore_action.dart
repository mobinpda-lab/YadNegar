enum TimelineSnapshotRestoreResult {
  restored,
  restoredReminderSyncFailed,
  cancelled,
  invalidBackup,
  unsupportedSchema,
  duplicateId,
}

typedef TimelineSnapshotRestoreAction = Future<TimelineSnapshotRestoreResult> Function();
