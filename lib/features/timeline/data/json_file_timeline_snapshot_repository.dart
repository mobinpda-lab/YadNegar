import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_snapshot_repository.dart';

/// Test/interchange adapter for the legacy JSON repository.
///
/// Production application wiring uses SqliteTimelineRepository directly.
class JsonFileTimelineSnapshotRepository implements TimelineSnapshotRepository {
  const JsonFileTimelineSnapshotRepository(this.repository);

  final JsonFileTimelineRepository repository;

  @override
  Future<List<int>> readValidatedSnapshotBytes() =>
      repository.readValidatedSnapshotBytes();

  @override
  Future<void> restoreValidatedSnapshotBytes(List<int> bytes) =>
      repository.restoreValidatedSnapshotBytes(bytes);
}
