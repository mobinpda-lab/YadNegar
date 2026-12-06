import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

/// Records a user's actual medication consumption on the existing Timeline
/// aggregate. This is scheduling state only; it never changes dose or interval.
class RecordMedicationConsumption {
  const RecordMedicationConsumption(this.repository);

  final TimelineRepository repository;

  Future<TimelineItem> call({
    required TimelineItem reminder,
    DateTime? actualTakenAt,
  }) async {
    final takenAt = actualTakenAt ?? DateTime.now();
    final currentRepository = repository;
    if (currentRepository is AtomicTimelineItemRepository) {
      final updated = await currentRepository.updateById(
        reminder.id,
        (current) => _updatedAfterConsumption(current, takenAt),
      );
      if (updated == null) {
        throw StateError('Medication reminder "${reminder.id}" was not found.');
      }
      return updated;
    }

    final currentReminder = await currentRepository.findById(reminder.id);
    if (currentReminder == null) {
      throw StateError('Medication reminder "${reminder.id}" was not found.');
    }
    final updated = _updatedAfterConsumption(currentReminder, takenAt);
    await currentRepository.upsert(updated);
    return updated;
  }

  TimelineItem _updatedAfterConsumption(
    TimelineItem currentReminder,
    DateTime takenAt,
  ) {
    if (!currentReminder.isMedicationConsumptionReminder) {
      throw ArgumentError.value(
        currentReminder.id,
        'reminder',
        'Not a medication reminder.',
      );
    }
    final interval = currentReminder.medicationInterval;
    if (interval == null || interval <= Duration.zero) {
      throw StateError('Medication reminder must have a positive interval.');
    }

    final nextDueAt = takenAt.add(interval);
    final eventId = 'dose-${takenAt.toUtc().microsecondsSinceEpoch}';
    final history = List<MedicationConsumptionRecord>.of(
      currentReminder.medicationConsumptionHistory,
    );
    if (!history.any((record) => record.id == eventId)) {
      history.add(
        MedicationConsumptionRecord(
          id: eventId,
          scheduledAt:
              currentReminder.reminderAt ?? currentReminder.scheduledAt ?? takenAt,
          actualTakenAt: takenAt,
          medicationName:
              currentReminder.medicationName ?? currentReminder.text,
          medicationAmount: currentReminder.medicationAmount,
          medicationUnit: currentReminder.medicationUnit,
        ),
      );
    }

    return TimelineItem(
      id: currentReminder.id,
      type: currentReminder.type,
      text: currentReminder.text,
      description: currentReminder.description,
      projectId: currentReminder.projectId,
      categoryId: currentReminder.categoryId,
      tagIds: currentReminder.tagIds,
      nextActionAt: currentReminder.nextActionAt,
      parentId: currentReminder.parentId,
      occurredAt: currentReminder.occurredAt,
      createdAt: currentReminder.createdAt,
      reminderAt: nextDueAt,
      reminderRecurrence: TimelineReminderRecurrence.none,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: currentReminder.medicationName,
      medicationAmount: currentReminder.medicationAmount,
      medicationUnit: currentReminder.medicationUnit,
      medicationInterval: interval,
      scheduledAt: currentReminder.scheduledAt ?? currentReminder.reminderAt,
      actualTakenAt: takenAt,
      medicationConsumptionHistory:
          List<MedicationConsumptionRecord>.unmodifiable(history),
    );
  }
}
