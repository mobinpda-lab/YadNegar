import 'timeline_checklist_item.dart';
import 'timeline_item.dart';
import 'timeline_subject_occurrence.dart';

class TimelineItemHasFollowUpsException implements Exception {
  const TimelineItemHasFollowUpsException(this.itemId);

  final String itemId;

  @override
  String toString() =>
      'Timeline item "$itemId" has follow-ups and cannot be deleted yet.';
}

/// Optional atomic update capability for repositories that can guarantee
/// read-modify-write updates within one storage transaction.
abstract interface class AtomicTimelineItemRepository
    implements TimelineRepository {
  Future<TimelineItem?> updateById(
    String id,
    TimelineItem Function(TimelineItem current) update,
  );
}

/// Atomic append of one first-class consumption event plus advancement of
/// the existing active medication reminder in the same Timeline transaction.
abstract interface class AtomicMedicationConsumptionRepository
    implements AtomicTimelineItemRepository {
  Future<TimelineItem> recordMedicationConsumption({
    required String reminderId,
    required DateTime actualTakenAt,
    required TimelineItem Function(TimelineItem current, DateTime actualTakenAt)
        finalize,
    required TimelineItem Function(TimelineItem current, DateTime actualTakenAt)
        createEvent,
  });
}

/// Atomic edit of one medication consumption event and all derived active
/// reminder/subject state. Implementations must commit every changed item in
/// one storage transaction or leave the previous snapshot untouched.
abstract interface class AtomicMedicationConsumptionEditRepository
    implements AtomicMedicationConsumptionRepository {
  Future<TimelineItem> updateMedicationConsumptionRecord({
    required String eventId,
    required TimelineItem Function(TimelineItem current) updateEvent,
    required TimelineItem Function(
      TimelineItem current,
      List<TimelineItem> updatedEvents,
    ) updateActiveReminder,
    required TimelineItem Function(
      TimelineItem current,
      TimelineItem activeReminder,
    ) updateSubject,
  });
}

/// Atomic deletion of one independent medication event plus recalculation of
/// the active reminder and root subject mirror. Implementations must commit
/// all three changes in one storage transaction or leave the prior snapshot.
abstract interface class AtomicMedicationConsumptionDeleteRepository
    implements AtomicMedicationConsumptionRepository {
  Future<TimelineItem> deleteMedicationConsumptionRecord({
    required String eventId,
    required TimelineItem Function(
      TimelineItem current,
      List<TimelineItem> remainingEvents,
    ) updateActiveReminder,
    required TimelineItem Function(
      TimelineItem current,
      TimelineItem activeReminder,
    ) updateSubject,
  });
}

/// Optional repository capability for creating the initial reminder and its
/// first independent consumption event in one storage transaction.
abstract interface class AtomicFirstMedicationConsumptionRepository
    implements AtomicMedicationConsumptionRepository {
  Future<TimelineItem> createAndRecordFirstMedicationConsumption({
    required TimelineItem item,
    required DateTime actualTakenAt,
    required TimelineItem Function(TimelineItem item, DateTime actualTakenAt)
        finalize,
    required TimelineItem Function(TimelineItem item, DateTime actualTakenAt)
        createEvent,
  });
}

abstract interface class ArchivableTimelineRepository {
  Future<bool> archiveSubject(String id, DateTime archivedAt);

  Future<bool> restoreSubject(String id);

  Future<List<TimelineItem>> listArchivedSubjects();
}

abstract interface class SubjectOccurrenceTimelineRepository
    implements TimelineRepository {
  Future<TimelineSubjectOccurrence> materializeOccurrence(
    TimelineSubjectOccurrence occurrence,
  );
  Future<TimelineSubjectOccurrence?> findOccurrenceById(String id);
  Future<List<TimelineSubjectOccurrence>> listOccurrences(String subjectId);
  Future<TimelineSubjectOccurrence> updateOccurrence(
    TimelineSubjectOccurrence occurrence,
  );
}

/// Optional atomic creation of multiple independent Timeline entries.
/// Implementations must commit every entry together or leave storage unchanged.
abstract interface class AtomicTimelinePairRepository
    implements TimelineRepository {
  Future<void> upsertPair(TimelineItem first, TimelineItem second);
}

abstract interface class TimelineRepository {
  Future<void> upsert(TimelineItem item);

  Future<TimelineItem?> findById(String id);

  Future<List<TimelineItem>> listNewestFirst();

  Future<bool> deleteById(String id);
}

/// Optional capability for checklist rows stored alongside canonical Timeline
/// data. Implementations must persist these rows in the same durable store and
/// transaction boundary as their tracked subjects.
abstract interface class ChecklistTimelineRepository
    implements TimelineRepository {
  Future<List<TimelineChecklistItem>> listChecklistItems(String subjectId);

  Future<TimelineChecklistItem> createChecklistItem(TimelineChecklistItem item);

  Future<TimelineChecklistItem> updateChecklistItem(TimelineChecklistItem item);

  Future<bool> setChecklistItemCompleted(
    String id, {
    required bool completed,
    DateTime? completedAt,
  });

  Future<bool> deleteChecklistItem(String id);

  Future<void> reorderChecklistItems(
    String subjectId,
    List<String> orderedIds,
  );
}
