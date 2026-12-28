import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

typedef TimelineFollowUpIdGenerator = String Function();
typedef TimelineFollowUpClock = DateTime Function();

class AddTimelineFollowUp {
  const AddTimelineFollowUp({
    required this.repository,
    required this.clock,
    required this.idGenerator,
    this.currentTimeZoneId,
  });

  final TimelineRepository repository;
  final TimelineFollowUpClock clock;
  final TimelineFollowUpIdGenerator idGenerator;
  final String? Function()? currentTimeZoneId;

  Future<TimelineItem> add({
    required TimelineItem subject,
    TimelineItemType? type,
    String text = '',
    DateTime? occurredAt,
    bool occurredAtHasTime = true,
    bool clearOccurredAt = false,
    DateTime? reminderAt,
    bool reminderAtHasTime = true,
    TimelineReminderRecurrence reminderRecurrence =
        TimelineReminderRecurrence.none,
    TimelineFollowUpStatus followUpStatus = TimelineFollowUpStatus.open,
    String? responseTarget,
    DateTime? nextFollowUpAt,
    bool nextFollowUpAtHasTime = true,
    TimelineReminderKind reminderKind = TimelineReminderKind.standard,
    String? medicationName,
    double? medicationAmount,
    String? medicationUnit,
    Duration? medicationInterval,
    MedicationScheduleMode? medicationScheduleMode,
    List<int>? medicationDailyTimesMinutes,
    DateTime? scheduledAt,
    bool scheduledAtHasTime = true,
    bool persist = true,
  }) async {
    if (!subject.isTrackedSubject) {
      throw ArgumentError.value(
          subject.id, 'subject', 'must be a root subject');
    }

    final normalized = text.trim();
    final now = clock();
    final selectedOccurredAt = clearOccurredAt ? null : occurredAt ?? now;
    final selectedOccurredAtHasTime =
        !clearOccurredAt && (occurredAt == null || occurredAtHasTime);
    final selectedType = type ?? subject.type;
    final defaultText = switch (reminderKind) {
      TimelineReminderKind.general => 'یادآور',
      TimelineReminderKind.medicationConsumption => 'مصرف کردم',
      TimelineReminderKind.medicationConsumptionEvent => 'مصرف دارو',
      TimelineReminderKind.standard => switch (selectedType) {
          TimelineItemType.note => 'یادداشت',
          TimelineItemType.event => 'رویداد',
          TimelineItemType.call => 'تماس',
          TimelineItemType.idea => 'ایده',
          TimelineItemType.activity => 'پیگیری',
        },
    };
    final selectedMedicationName =
        medicationName?.trim() ?? subject.medicationName;
    final selectedMedicationUnit =
        medicationUnit?.trim() ?? subject.medicationUnit;
    final selectedMedicationAmount =
        medicationAmount ?? subject.medicationAmount;
    final selectedDailyTimes =
        medicationDailyTimesMinutes ?? subject.medicationDailyTimesMinutes;
    final selectedScheduleMode = medicationScheduleMode ??
        subject.medicationScheduleMode ??
        (selectedDailyTimes.isNotEmpty
            ? MedicationScheduleMode.dailyTimes
            : MedicationScheduleMode.fixedFromFirstConsumption);
    final selectedInterval = medicationInterval ?? subject.medicationInterval;
    if (reminderKind == TimelineReminderKind.medicationConsumption) {
      if (scheduledAt != null && !scheduledAtHasTime) {
        throw const FormatException(
          'A medication dose schedule requires an explicit clock time.',
        );
      }
      // A medication may be tracked before the user has configured a
      // recurring schedule. Missing schedule data is valid for recording an
      // actual dose; only a configured but invalid schedule is rejected.
      final invalidInterval =
          selectedScheduleMode != MedicationScheduleMode.dailyTimes &&
              selectedInterval != null &&
              selectedInterval <= Duration.zero;
      final invalidDailyTimes = selectedScheduleMode ==
              MedicationScheduleMode.dailyTimes &&
          selectedDailyTimes.isNotEmpty &&
          (selectedDailyTimes.any((minute) => minute < 0 || minute >= 1440) ||
              selectedDailyTimes.toSet().length != selectedDailyTimes.length);
      if (selectedMedicationName == null ||
          selectedMedicationName.isEmpty ||
          selectedMedicationAmount == null ||
          !selectedMedicationAmount.isFinite ||
          selectedMedicationAmount <= 0 ||
          selectedMedicationUnit == null ||
          selectedMedicationUnit.isEmpty ||
          invalidInterval ||
          invalidDailyTimes) {
        throw const FormatException('Medication subject setup is incomplete.');
      }
    }

    final isOrdinaryFollowUp = reminderKind == TimelineReminderKind.standard;
    final normalizedResponseTarget = responseTarget?.trim();
    final selectedNextFollowUpAt =
        isOrdinaryFollowUp && followUpStatus.requiresNextFollowUp
            ? nextFollowUpAt
            : null;
    final selectedReminderAt =
        isOrdinaryFollowUp && !followUpStatus.allowsReminder
            ? null
            : reminderAt;
    if (isOrdinaryFollowUp &&
        followUpStatus.requiresResponseTarget &&
        (normalizedResponseTarget == null ||
            normalizedResponseTarget.isEmpty)) {
      throw const FormatException(
        'A waiting follow-up requires a person or environment.',
      );
    }
    if (isOrdinaryFollowUp &&
        followUpStatus.requiresNextFollowUp &&
        (selectedNextFollowUpAt == null || !nextFollowUpAtHasTime)) {
      throw const FormatException(
        'This follow-up status requires a planned next follow-up date/time.',
      );
    }
    if (isOrdinaryFollowUp &&
        followUpStatus.allowsReminder &&
        (selectedReminderAt == null || !reminderAtHasTime)) {
      throw const FormatException(
        'This follow-up status requires a reminder date/time.',
      );
    }

    final followUp = TimelineItem(
      id: idGenerator(),
      parentId: subject.id,
      type: selectedType,
      text: normalized.isEmpty ? defaultText : normalized,
      createdAt: now.toUtc(),
      timeZoneId: currentTimeZoneId?.call(),
      occurredAt: selectedOccurredAtHasTime
          ? selectedOccurredAt?.toUtc()
          : selectedOccurredAt,
      occurredAtHasTime: selectedOccurredAtHasTime,
      reminderAt: selectedReminderAt,
      reminderAtHasTime: selectedReminderAt != null && reminderAtHasTime,
      reminderRecurrence:
          reminderKind == TimelineReminderKind.medicationConsumption
              ? TimelineReminderRecurrence.none
              : reminderRecurrence,
      reminderKind: reminderKind,
      medicationName: reminderKind == TimelineReminderKind.medicationConsumption
          ? selectedMedicationName
          : null,
      medicationAmount:
          reminderKind == TimelineReminderKind.medicationConsumption
              ? selectedMedicationAmount
              : null,
      medicationUnit: reminderKind == TimelineReminderKind.medicationConsumption
          ? selectedMedicationUnit
          : null,
      medicationInterval:
          reminderKind == TimelineReminderKind.medicationConsumption
              ? selectedInterval
              : null,
      medicationScheduleMode:
          reminderKind == TimelineReminderKind.medicationConsumption
              ? selectedScheduleMode
              : null,
      medicationDailyTimesMinutes:
          reminderKind == TimelineReminderKind.medicationConsumption
              ? selectedDailyTimes
              : const <int>[],
      scheduledAt: scheduledAt,
      scheduledAtHasTime: scheduledAtHasTime,
      nextFollowUpAt: selectedNextFollowUpAt,
      nextFollowUpAtHasTime:
          selectedNextFollowUpAt != null && nextFollowUpAtHasTime,
      followUpStatus: followUpStatus,
      responseTarget:
          isOrdinaryFollowUp && followUpStatus.requiresResponseTarget
              ? normalizedResponseTarget
              : null,
    );
    if (persist) await repository.upsert(followUp);
    return followUp;
  }
}
Formatted 1 file (1 changed) in 0.20 seconds.
