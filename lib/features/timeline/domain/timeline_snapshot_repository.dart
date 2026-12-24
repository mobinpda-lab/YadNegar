/// Consistent validated backup/import boundary shared by durable repositories.
/// JSON bytes are an interchange format, never an application data store.
abstract interface class TimelineSnapshotRepository {
  Future<List<int>> readValidatedSnapshotBytes();
  Future<void> restoreValidatedSnapshotBytes(List<int> bytes);
}
