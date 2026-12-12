import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

/// Records a user's actual medication consumption on the existing Timeline
/// aggregate. This is scheduling state only; it never changes dose or interval.
class RecordMedicationConsumption {
  const RecordMedicationConsumption(this.repository);

  final AtomicTimelineItemRepository repository;

  Future<TimelineItem> call({
    required TimelineItem reminder,
    DateTime? actualTakenAt,
  }) async {
    final takenAt = actualTakenAt ?? DateTime.now();
    final updated = await repository.updateById(
      reminder.id,
      (current) => _updatedAfterConsumption(current, takenAt),
    );
    if (updated == null) {
      throw StateError('Medication reminder "${reminder.id}" was not found.');
    }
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
    final scheduleMode = currentReminder.medicationScheduleMode ??
        (currentReminder.medicationDailyTimesMinutes.isNotEmpty
            ? MedicationScheduleMode.dailyTimes
            : MedicationScheduleMode.fixedInterval);
    final nextDueAt = currentReminder.medicationDueAfter(takenAt);
    if (nextDueAt == null) {
      throw StateError('Medication reminder schedule is incomplete.');
    }
    final interval = currentReminder.medicationInterval;
    final eventId = 'dose-${takenAt.toUtc().microsecondsSinceEpoch}';
    final history = List<MedicationConsumptionRecord>.of(
      currentReminder.medicationConsumptionHistory,
    );
    if (!history.any((record) => record.id == eventId)) {
      history.add(
        MedicationConsumptionRecord(
          id: eventId,
          // A notification time is not proof of the planned dose time.
          // Preserve only the explicit scheduledAt value; unknown stays null.
          scheduledAt: currentReminder.scheduledAt,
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
      subjectType: currentReminder.subjectType,
      text: currentReminder.text,
      description: currentReminder.description,
      projectId: currentReminder.projectId,
      categoryId: currentReminder.categoryId,
      tagIds: currentReminder.tagIds,
      nextActionAt: currentReminder.nextActionAt,
      parentId: currentReminder.parentId,
      occurredAt: currentReminder.occurredAt,
      createdAt: currentReminder.createdAt,
      // A cleared reminder remains disabled after recording consumption.
      // Only an already-enabled reminder advances to the next scheduled dose.
      reminderAt: currentReminder.reminderAt == null ? null : nextDueAt,
      reminderRecurrence: TimelineReminderRecurrence.none,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: currentReminder.medicationName,
      medicationAmount: currentReminder.medicationAmount,
      medicationUnit: currentReminder.medicationUnit,
      medicationInterval: interval,
      medicationScheduleMode: scheduleMode,
      medicationDailyTimesMinutes: currentReminder.medicationDailyTimesMinutes,
      // Advance the active reminder to the next planned dose. The consumed
      // dose's original scheduledAt is preserved in the append-only history.
      scheduledAt: nextDueAt,
      actualTakenAt: takenAt,
      medicationConsumptionHistory:
          List<MedicationConsumptionRecord>.unmodifiable(history),
    );
  }
}
