import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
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
      (current) => updatedAfterConsumption(current, takenAt),
    );
    if (updated == null) {
      throw StateError('Medication reminder "${reminder.id}" was not found.');
    }
    return updated;
  }

  /// Creates the first medication entry and records the actual dose in one
  /// repository transaction. The draft is never persisted separately.
  Future<TimelineItem> recordFirstDose({
    required AddTimelineFollowUp addFollowUp,
    required TimelineItem subject,
    required DateTime actualTakenAt,
  }) async {
    final repository = this.repository;
    if (repository is! AtomicFirstMedicationConsumptionRepository) {
      throw StateError(
        'The Timeline repository does not support atomic first-dose creation.',
      );
    }
    final draft = await addFollowUp.add(
      subject: subject,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      occurredAt: actualTakenAt,
      reminderAt: subject.reminderAt,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: subject.medicationName,
      medicationAmount: subject.medicationAmount,
      medicationUnit: subject.medicationUnit,
      medicationInterval: subject.medicationInterval,
      medicationScheduleMode: subject.medicationScheduleMode,
      medicationDailyTimesMinutes: subject.medicationDailyTimesMinutes,
      scheduledAt: subject.scheduledAt,
      persist: false,
    );
    return repository.createAndRecordFirstMedicationConsumption(
      item: draft,
      actualTakenAt: actualTakenAt,
      finalize: updatedAfterConsumption,
    );
  }

  static TimelineItem updatedAfterConsumption(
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
      text: 'مصرف کردم',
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
