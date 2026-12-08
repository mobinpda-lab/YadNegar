import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

typedef TimelineFollowUpIdGenerator = String Function();
typedef TimelineFollowUpClock = DateTime Function();

class AddTimelineFollowUp {
  const AddTimelineFollowUp({
    required this.repository,
    required this.clock,
    required this.idGenerator,
  });

  final TimelineRepository repository;
  final TimelineFollowUpClock clock;
  final TimelineFollowUpIdGenerator idGenerator;

  Future<TimelineItem> add({
    required TimelineItem subject,
    TimelineItemType? type,
    String text = '',
    DateTime? occurredAt,
    bool clearOccurredAt = false,
    DateTime? reminderAt,
    TimelineReminderRecurrence reminderRecurrence = TimelineReminderRecurrence.none,
    TimelineFollowUpStatus followUpStatus = TimelineFollowUpStatus.open,
    TimelineReminderKind reminderKind = TimelineReminderKind.standard,
    String? medicationName,
    double? medicationAmount,
    String? medicationUnit,
    Duration? medicationInterval,
    DateTime? scheduledAt,
  }) async {
    if (!subject.isTrackedSubject) {
      throw ArgumentError.value(subject.id, 'subject', 'must be a root subject');
    }

    final normalized = text.trim();
    final now = clock();
    final selectedType = type ?? subject.type;
    final defaultText = switch (reminderKind) {
      TimelineReminderKind.general => 'یادآور',
      TimelineReminderKind.medicationConsumption => 'یادآور دارو',
      TimelineReminderKind.standard => switch (selectedType) {
          TimelineItemType.note => 'یادداشت',
          TimelineItemType.event => 'رویداد',
          TimelineItemType.call => 'تماس',
          TimelineItemType.idea => 'ایده',
          TimelineItemType.activity => 'پیگیری',
        },
    };
    if (reminderKind == TimelineReminderKind.medicationConsumption) {
      final normalizedMedicationName = medicationName?.trim();
      final normalizedMedicationUnit = medicationUnit?.trim();
      if (normalizedMedicationName == null || normalizedMedicationName.isEmpty) {
        throw ArgumentError.value(medicationName, 'medicationName', 'Medication name is required.');
      }
      if (medicationAmount == null || !medicationAmount.isFinite || medicationAmount <= 0) {
        throw ArgumentError.value(medicationAmount, 'medicationAmount', 'Medication amount must be positive.');
      }
      if (normalizedMedicationUnit == null || normalizedMedicationUnit.isEmpty) {
        throw ArgumentError.value(medicationUnit, 'medicationUnit', 'Medication unit is required.');
      }
      if (medicationInterval == null || medicationInterval <= Duration.zero) {
        throw ArgumentError.value(medicationInterval, 'medicationInterval', 'Medication interval must be positive.');
      }
      if (reminderAt == null) {
        throw ArgumentError.value(reminderAt, 'reminderAt', 'Medication reminder requires a first scheduled time.');
      }
    }

    final followUp = TimelineItem(
      id: idGenerator(),
      parentId: subject.id,
      type: selectedType,
      text: normalized.isEmpty ? defaultText : normalized,
      createdAt: now,
      occurredAt: clearOccurredAt ? null : occurredAt ?? now,
      reminderAt: reminderAt,
      reminderRecurrence: reminderKind == TimelineReminderKind.medicationConsumption
          ? TimelineReminderRecurrence.none
          : reminderRecurrence,
      reminderKind: reminderKind,
      medicationName: medicationName?.trim(),
      medicationAmount: medicationAmount,
      medicationUnit: medicationUnit?.trim(),
      medicationInterval: medicationInterval,
      scheduledAt: reminderKind == TimelineReminderKind.medicationConsumption
          ? (scheduledAt ?? reminderAt)
          : null,
      followUpStatus: followUpStatus,
    );
    await repository.upsert(followUp);
    return followUp;
  }
}
