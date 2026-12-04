import 'timeline_item.dart';

class TimelineItemHasFollowUpsException implements Exception {
  const TimelineItemHasFollowUpsException(this.itemId);

  final String itemId;

  @override
  String toString() =>
      'Timeline item "$itemId" has follow-ups and cannot be deleted yet.';
}

abstract interface class TimelineRepository {
  Future<void> upsert(TimelineItem item);

  Future<TimelineItem?> findById(String id);

  Future<List<TimelineItem>> listNewestFirst();

  Future<bool> deleteById(String id);
}
