import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

class EditTimelineItem {
  const EditTimelineItem({
    required this.repository,
    this.currentTimeZoneId,
  });
  final TimelineRepository repository;
  final String? Function()? currentTimeZoneId;

  Future<TimelineItem> updateText({required String id, required String text}) =>
      update(id: id, text: text);

  Future<TimelineItem> update({
    required String id,
    required String text,
    TimelineItemType? type,
    bool replaceEntryKind = false,
    TimelineEntryKind? entryKind,
    TrackedSubjectType? subjectType,
    bool replaceDescription = false,
    String? description,
    bool replaceProjectId = false,
    String? projectId,
    bool replaceCategoryId = false,
    String? categoryId,
    bool replaceTagIds = false,
    List<String>? tagIds,
    bool replaceNextActionAt = false,
    DateTime? nextActionAt,
    bool? nextActionAtHasTime,
    bool replaceOccurredAt = false,
    DateTime? occurredAt,
    bool? occurredAtHasTime,
    bool replaceReminderAt = false,
    DateTime? reminderAt,
    bool? reminderAtHasTime,
    bool replaceReminderRecurrence = false,
    TimelineReminderRecurrence? reminderRecurrence,
    bool replaceFollowUpStatus = false,
    TimelineFollowUpStatus? followUpStatus,
    bool replaceResponseTarget = false,
    String? responseTarget,
    bool replaceNextFollowUpAt = false,
    DateTime? nextFollowUpAt,
    bool? nextFollowUpAtHasTime,
    bool replaceMedication = false,
    bool replaceScheduledAt = false,
    bool? scheduledAtHasTime,
    TimelineReminderKind? reminderKind,
    String? medicationName,
    double? medicationAmount,
    String? medicationUnit,
    Duration? medicationInterval,
    DateTime? scheduledAt,
    DateTime? actualTakenAt,
    MedicationScheduleMode? medicationScheduleMode,
    DateTime? medicationScheduleAnchorAt,
    bool? medicationNotificationsEnabled,
    List<int>? medicationDailyTimesMinutes,
  }) async {
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw ArgumentError.value(id, 'id', 'Timeline item id cannot be empty.');
    }
    final existing = await repository.findById(normalizedId);
    if (existing == null) {
      throw StateError('Timeline item "$normalizedId" was not found.');
    }

    final normalizedText = text.trim();
    final defaultFollowUpText = switch (existing.reminderKind) {
      TimelineReminderKind.general => 'یادآور',
      TimelineReminderKind.medicationConsumption => 'مصرف کردم',
      TimelineReminderKind.medicationConsumptionEvent => 'مصرف دارو',
      TimelineReminderKind.standard => switch (existing.type) {
          TimelineItemType.note => 'یادداشت',
          TimelineItemType.event => 'رویداد',
          TimelineItemType.call => 'تماس',
          TimelineItemType.idea => 'ایده',
          TimelineItemType.activity => 'پیگیری',
        },
    };
    final targetText = existing.isFollowUp && normalizedText.isEmpty
        ? defaultFollowUpText
        : normalizedText;
    if (targetText.isEmpty) {
      throw ArgumentError.value(
          text, 'text', 'Timeline item text cannot be empty.');
    }

    final normalizedDescription = description?.trim();
    final replacementDescription =
        normalizedDescription == null || normalizedDescription.isEmpty
            ? null
            : normalizedDescription;
    final targetDescription = existing.isFollowUp
        ? existing.description
        : replaceDescription
            ? replacementDescription
            : existing.description;

    final normalizedProjectId = projectId?.trim();
    final replacementProjectId =
        normalizedProjectId == null || normalizedProjectId.isEmpty
            ? null
            : normalizedProjectId;
    final targetProjectId = existing.isFollowUp
        ? null
        : replaceProjectId
            ? replacementProjectId
            : existing.projectId;

    final normalizedCategoryId = categoryId?.trim();
    final replacementCategoryId =
        normalizedCategoryId == null || normalizedCategoryId.isEmpty
            ? null
            : normalizedCategoryId;
    final targetCategoryId = existing.isFollowUp
        ? null
        : replaceCategoryId
            ? replacementCategoryId
            : existing.categoryId;

    final replacementTagIds = (tagIds ?? const <String>[])
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final targetTagIds = existing.isFollowUp
        ? const <String>[]
        : replaceTagIds
            ? replacementTagIds
            : existing.tagIds;

    if (existing.isFollowUp && replaceNextActionAt && nextActionAt != null) {
      throw ArgumentError.value(
          nextActionAt, 'nextActionAt', 'FollowUps cannot own a next action.');
    }
    final targetNextActionAt = existing.isFollowUp
        ? null
        : replaceNextActionAt
            ? nextActionAt
            : existing.nextActionAt;
    final targetNextActionAtHasTime = targetNextActionAt == null
        ? false
        : replaceNextActionAt
            ? nextActionAtHasTime ?? true
            : existing.nextActionAtHasTime;

    final targetType = type ?? existing.type;
    final targetEntryKind =
        replaceEntryKind ? entryKind : existing.entryKind;
    final targetSubjectType = existing.isTrackedSubject
        ? subjectType ?? existing.rootSubjectType
        : null;
    final changedToTypeWithoutOccurredAt = type != null &&
        !_supportsOccurredAt(targetType) &&
        !existing.isFollowUp;
    final targetReminderAt =
        replaceReminderAt ? reminderAt : existing.reminderAt;
    final targetReminderAtHasTime = targetReminderAt == null
        ? false
        : replaceReminderAt
            ? reminderAtHasTime ?? true
            : existing.reminderAtHasTime;
    final targetOccurredAt = changedToTypeWithoutOccurredAt
        ? null
        : replaceOccurredAt
            ? occurredAt
            : existing.occurredAt;
    final targetOccurredAtHasTime = targetOccurredAt == null
        ? false
        : replaceOccurredAt
            ? occurredAtHasTime ?? true
            : existing.occurredAtHasTime;
    final storedOccurredAt = existing.isFollowUp &&
            replaceOccurredAt &&
            targetOccurredAtHasTime &&
            targetOccurredAt != existing.occurredAt
        ? targetOccurredAt.toUtc()
        : targetOccurredAt;
    final targetScheduledAt = (replaceScheduledAt || replaceMedication)
        ? scheduledAt
        : existing.scheduledAt;
    final targetScheduledAtHasTime = !(replaceScheduledAt || replaceMedication)
        ? existing.scheduledAtHasTime
        : targetScheduledAt == null
            ? false
            : scheduledAtHasTime ?? existing.scheduledAtHasTime;
    final targetFollowUpStatus = existing.isFollowUp && replaceFollowUpStatus
        ? (followUpStatus ?? TimelineFollowUpStatus.open)
        : existing.followUpStatus;
    final isOrdinaryFollowUp = existing.isFollowUp &&
        existing.reminderKind == TimelineReminderKind.standard;
    final normalizedResponseTarget = responseTarget?.trim();
    final targetResponseTarget =
        !isOrdinaryFollowUp || !targetFollowUpStatus.requiresResponseTarget
            ? null
            : replaceResponseTarget
                ? (normalizedResponseTarget == null ||
                        normalizedResponseTarget.isEmpty
                    ? null
                    : normalizedResponseTarget)
                : existing.responseTarget;
    final targetNextFollowUpAt = !isOrdinaryFollowUp
        ? existing.nextFollowUpAt
        : !targetFollowUpStatus.requiresNextFollowUp
            ? null
            : replaceNextFollowUpAt
                ? nextFollowUpAt
                : existing.nextFollowUpAt;
    final targetNextFollowUpAtHasTime = targetNextFollowUpAt == null
        ? false
        : replaceNextFollowUpAt
            ? nextFollowUpAtHasTime ?? true
            : existing.nextFollowUpAtHasTime;
    // Reminder time is independent of Planned time, but an explicitly
    // terminal/cancelled follow-up deactivates its attached reminder.
    final targetFollowUpReminderAt =
        existing.isFollowUp &&
                targetReminderKind !=
                    TimelineReminderKind.medicationConsumption &&
                targetFollowUpStatus.isTerminal
            ? null
            : targetReminderAt;
    if (isOrdinaryFollowUp &&
        targetFollowUpStatus.requiresResponseTarget &&
        (targetResponseTarget == null || targetResponseTarget.isEmpty)) {
      throw const FormatException(
        'A waiting follow-up requires a person or environment.',
      );
    }
    if (isOrdinaryFollowUp &&
        targetFollowUpStatus.requiresNextFollowUp &&
        (targetNextFollowUpAt == null || !targetNextFollowUpAtHasTime)) {
      throw const FormatException(
        'This follow-up status requires a planned next follow-up date/time.',
      );
    }
    final targetReminderRecurrence = targetFollowUpReminderAt == null
        ? TimelineReminderRecurrence.none
        : replaceReminderRecurrence
            ? (reminderRecurrence ?? TimelineReminderRecurrence.none)
            : existing.reminderRecurrence;
    final targetReminderKind = targetSubjectType != null
        ? targetSubjectType.defaultReminderKind
        : replaceMedication
            ? (reminderKind ?? TimelineReminderKind.standard)
            : existing.reminderKind;
    final targetMedicationName =
        replaceMedication ? medicationName?.trim() : existing.medicationName;
    final targetMedicationAmount =
        replaceMedication ? medicationAmount : existing.medicationAmount;
    final targetMedicationUnit =
        replaceMedication ? medicationUnit?.trim() : existing.medicationUnit;
    final targetMedicationInterval =
        replaceMedication ? medicationInterval : existing.medicationInterval;
    final targetActualTakenAt =
        replaceMedication ? actualTakenAt : existing.actualTakenAt;
    final storedActualTakenAt =
        replaceMedication && targetActualTakenAt != existing.actualTakenAt
            ? targetActualTakenAt?.toUtc()
            : targetActualTakenAt;
    final targetMedicationDailyTimes = replaceMedication
        ? List<int>.unmodifiable(
            medicationDailyTimesMinutes ?? existing.medicationDailyTimesMinutes,
          )
        : existing.medicationDailyTimesMinutes;
    final targetMedicationScheduleMode = replaceMedication
        ? medicationScheduleMode ??
            existing.medicationScheduleMode ??
            (targetMedicationDailyTimes.isNotEmpty
                ? MedicationScheduleMode.dailyTimes
                : MedicationScheduleMode.fixedFromFirstConsumption)
        : existing.medicationScheduleMode;
    final targetMedicationScheduleAnchorAt = !replaceMedication
        ? existing.medicationScheduleAnchorAt
        : targetMedicationScheduleMode ==
                MedicationScheduleMode.fixedFromFirstConsumption
            ? medicationScheduleAnchorAt ?? existing.medicationScheduleAnchorAt
            : medicationScheduleAnchorAt;
    final storedMedicationScheduleAnchorAt = replaceMedication &&
            targetMedicationScheduleAnchorAt !=
                existing.medicationScheduleAnchorAt &&
            targetMedicationScheduleAnchorAt != null
        ? targetMedicationScheduleAnchorAt.toUtc()
        : targetMedicationScheduleAnchorAt;
    final targetMedicationNotificationsEnabled =
        existing.isMedicationConsumptionReminder
            ? medicationNotificationsEnabled ??
                (replaceReminderAt
                    ? reminderAt != null
                    : existing.isMedicationNotificationEnabled)
            : existing.medicationNotificationsEnabled;
    final requiresMedicationSetup = targetSubjectType ==
            TrackedSubjectType.medicationReminder ||
        (replaceMedication &&
            targetReminderKind == TimelineReminderKind.medicationConsumption);
    if (requiresMedicationSetup) {
      if (targetReminderKind == TimelineReminderKind.medicationConsumption &&
          targetScheduledAt != null &&
          !targetScheduledAtHasTime) {
        throw const FormatException(
          'A medication dose schedule requires an explicit clock time.',
        );
      }
      // Validate every explicit medication edit, including child medication
      // reminders. Legacy incomplete records remain editable when medication
      // fields are not being replaced. Only a medication root requires a
      // configured schedule; a child dose may be recorded without one.
      _validateMedicationFields(
        name: targetMedicationName,
        amount: targetMedicationAmount,
        unit: targetMedicationUnit,
        interval: targetMedicationInterval,
        scheduleMode: targetMedicationScheduleMode,
        dailyTimes: targetMedicationDailyTimes,
        requireSchedule:
            targetSubjectType == TrackedSubjectType.medicationReminder,
      );
    }

    final plannedValuesChanged = (existing.isTrackedSubject &&
            existing.occurredAt != storedOccurredAt) ||
        existing.nextActionAt != targetNextActionAt ||
        existing.nextActionAtHasTime != targetNextActionAtHasTime ||
        existing.reminderAt != targetFollowUpReminderAt ||
        existing.reminderAtHasTime !=
            (targetFollowUpReminderAt == null
                ? false
                : targetReminderAtHasTime) ||
        existing.nextFollowUpAt != targetNextFollowUpAt ||
        existing.nextFollowUpAtHasTime != targetNextFollowUpAtHasTime ||
        existing.reminderRecurrence != targetReminderRecurrence;
    final currentZone = plannedValuesChanged ? currentTimeZoneId?.call() : null;
    final updated = TimelineItem(
      id: existing.id,
      parentId: existing.parentId,
      type: targetType,
      entryKind: targetEntryKind,
      text: targetText,
      description: targetDescription,
      subjectType: targetSubjectType,
      projectId: targetProjectId,
      categoryId: targetCategoryId,
      tagIds: targetTagIds,
      timeZoneId: currentZone ?? existing.timeZoneId,
      nextActionAt: targetNextActionAt,
      nextActionAtHasTime: targetNextActionAtHasTime,
      createdAt: existing.createdAt,
      occurredAt: storedOccurredAt,
      occurredAtHasTime: targetOccurredAtHasTime,
      reminderAt: targetFollowUpReminderAt,
      reminderAtHasTime:
          targetFollowUpReminderAt == null ? false : targetReminderAtHasTime,
      reminderRecurrence:
          targetReminderKind == TimelineReminderKind.medicationConsumption
              ? TimelineReminderRecurrence.none
              : targetReminderRecurrence,
      reminderKind: targetSubjectType == TrackedSubjectType.medicationReminder
          ? TimelineReminderKind.medicationConsumption
          : targetReminderKind,
      medicationName: targetMedicationName,
      medicationAmount: targetMedicationAmount,
      medicationUnit: targetMedicationUnit,
      medicationInterval: targetMedicationInterval,
      medicationScheduleMode: targetMedicationScheduleMode,
      medicationScheduleAnchorAt: storedMedicationScheduleAnchorAt,
      medicationScheduleSourceId: existing.medicationScheduleSourceId,
      medicationNotificationsEnabled: targetMedicationNotificationsEnabled,
      medicationDailyTimesMinutes: targetMedicationDailyTimes,
      scheduledAt: targetScheduledAt,
      scheduledAtHasTime: targetScheduledAtHasTime,
      nextFollowUpAt: targetNextFollowUpAt,
      nextFollowUpAtHasTime: targetNextFollowUpAtHasTime,
      actualTakenAt: storedActualTakenAt,
      medicationConsumptionHistory: const <MedicationConsumptionRecord>[],
      followUpStatus: targetFollowUpStatus,
      responseTarget: targetResponseTarget,
    );
    await repository.upsert(updated);
    return updated;
  }

  void _validateMedicationFields({
    required String? name,
    required double? amount,
    required String? unit,
    required Duration? interval,
    required MedicationScheduleMode? scheduleMode,
    required List<int> dailyTimes,
    required bool requireSchedule,
  }) {
    final mode = scheduleMode ??
        (dailyTimes.isNotEmpty
            ? MedicationScheduleMode.dailyTimes
            : MedicationScheduleMode.fixedFromFirstConsumption);
    final intervalMode = mode != MedicationScheduleMode.dailyTimes;
    final invalidInterval = intervalMode &&
        (requireSchedule
            ? interval == null || interval <= Duration.zero
            : interval != null && interval <= Duration.zero);
    final invalidDailyTimes = mode == MedicationScheduleMode.dailyTimes &&
        ((requireSchedule && dailyTimes.isEmpty) ||
            dailyTimes.any((minute) => minute < 0 || minute >= 1440) ||
            dailyTimes.toSet().length != dailyTimes.length);
    if (name == null ||
        name.isEmpty ||
        amount == null ||
        !amount.isFinite ||
        amount <= 0 ||
        unit == null ||
        unit.isEmpty ||
        invalidInterval ||
        invalidDailyTimes) {
      throw const FormatException(
          'Medication fields are incomplete or invalid.');
    }
  }

  bool _supportsOccurredAt(TimelineItemType type) =>
      type == TimelineItemType.event || type == TimelineItemType.activity;
}
