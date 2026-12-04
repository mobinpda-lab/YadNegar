enum TimelineSnapshotRestoreResult {
  restored,
  restoredWithReminderSyncFailure,
  cancelled,
  invalidBackup,
  unsupportedSchema,
  duplicateId,
}

typedef TimelineSnapshotRestoreAction = Future<TimelineSnapshotRestoreResult> Function();
