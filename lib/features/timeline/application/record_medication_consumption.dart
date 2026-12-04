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
    final currentReminder = await repository.findById(reminder.id);
    if (currentReminder == null) {
      throw StateError('Medication reminder "${reminder.id}" was not found.');
    }
    if (!currentReminder.isMedicationConsumptionReminder) {
      throw ArgumentError.value(reminder.id, 'reminder', 'Not a medication reminder.');
    }
    if (currentReminder.medicationInterval == null ||
        currentReminder.medicationInterval! <= Duration.zero) {
      throw StateError('Medication reminder must have a positive interval.');
    }

    final takenAt = actualTakenAt ?? DateTime.now();
    final nextDueAt = takenAt.add(currentReminder.medicationInterval!);
    final eventId = 'dose-${takenAt.toUtc().microsecondsSinceEpoch}';
    final history = List<MedicationConsumptionRecord>.of(currentReminder.medicationConsumptionHistory);
    if (!history.any((record) => record.id == eventId)) {
      history.add(
        MedicationConsumptionRecord(
          id: eventId,
          scheduledAt: currentReminder.reminderAt ?? currentReminder.scheduledAt ?? takenAt,
          actualTakenAt: takenAt,
          medicationName: currentReminder.medicationName ?? currentReminder.text,
          medicationAmount: currentReminder.medicationAmount,
          medicationUnit: currentReminder.medicationUnit,
        ),
      );
    }
    final updated = TimelineItem(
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
      medicationInterval: currentReminder.medicationInterval,
      scheduledAt: currentReminder.scheduledAt ?? currentReminder.reminderAt,
      actualTakenAt: takenAt,
      medicationConsumptionHistory: List<MedicationConsumptionRecord>.unmodifiable(history),
    );
    await repository.upsert(updated);
    return updated;
  }
}
