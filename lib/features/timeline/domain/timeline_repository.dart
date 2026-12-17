import 'timeline_item.dart';

class TimelineItemHasFollowUpsException implements Exception {
  const TimelineItemHasFollowUpsException(this.itemId);

  final String itemId;

  @override
  String toString() =>
      'Timeline item "$itemId" has follow-ups and cannot be deleted yet.';
}

/// Optional atomic update capability for repositories that can guarantee
/// read-modify-write updates within one storage transaction.
abstract interface class AtomicTimelineItemRepository implements TimelineRepository {
  Future<TimelineItem?> updateById(
    String id,
    TimelineItem Function(TimelineItem current) update,
  );
}

/// Optional repository capability for creating and recording a first dose
/// within one serialized read/modify/write transaction.
abstract interface class AtomicFirstMedicationConsumptionRepository
    implements AtomicTimelineItemRepository {
  Future<TimelineItem> createAndRecordFirstMedicationConsumption({
    required TimelineItem item,
    required DateTime actualTakenAt,
    required TimelineItem Function(TimelineItem item, DateTime actualTakenAt)
        finalize,
  });
}

abstract interface class TimelineRepository {
  Future<void> upsert(TimelineItem item);

  Future<TimelineItem?> findById(String id);

  Future<List<TimelineItem>> listNewestFirst();

  Future<bool> deleteById(String id);
}
