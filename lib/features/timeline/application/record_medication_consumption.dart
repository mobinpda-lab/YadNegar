import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

/// Records a user's actual medication consumption on the existing Timeline
/// aggregate. This is scheduling state only; it never changes dose or interval.
class RecordMedicationConsumption {
  const RecordMedicationConsumption(
    this.repository, {
    this.clock = DateTime.now,
  });

  final AtomicMedicationConsumptionRepository repository;
  final DateTime Function() clock;

  Future<TimelineItem> call({
    required TimelineItem reminder,
    DateTime? actualTakenAt,
  }) async {
    final takenAt = (actualTakenAt ?? clock()).toUtc();
    return repository.recordMedicationConsumption(
      reminderId: reminder.id,
      actualTakenAt: takenAt,
      finalize: updatedAfterConsumption,
      createEvent: _createConsumptionEvent,
    );
  }

  /// Creates the initial active reminder and its first independent dose event
  /// atomically. The draft is never persisted separately.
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
    final takenAt = actualTakenAt.toUtc();
    final draft = await addFollowUp.add(
      subject: subject,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      occurredAt: takenAt,
      reminderAt: subject.reminderAt,
      reminderAtHasTime: subject.reminderAtHasTime,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: subject.medicationName,
      medicationAmount: subject.medicationAmount,
      medicationUnit: subject.medicationUnit,
      medicationInterval: subject.medicationInterval,
      medicationScheduleMode: subject.effectiveMedicationScheduleMode,
      medicationDailyTimesMinutes: subject.medicationDailyTimesMinutes,
      // The first actual dose establishes the medication's start date/time.
      // A preconfigured schedule is only a future plan and must not classify
      // this initial dose as early or late.
      scheduledAt: null,
      persist: false,
    );
    final zoneAwareDraft =
        draft.withTimeZoneId(subject.timeZoneId ?? draft.timeZoneId);
    return repository.createAndRecordFirstMedicationConsumption(
      item: zoneAwareDraft,
      actualTakenAt: takenAt,
      finalize: updatedAfterConsumption,
      createEvent: _createConsumptionEvent,
    );
  }

  /// Edits one stable consumption event and recalculates the active schedule
  /// from the canonical sibling events in one repository transaction.
  Future<TimelineItem> updateConsumptionRecord({
    required TimelineItem event,
    required DateTime? scheduledAt,
    required DateTime actualTakenAt,
    required double? medicationAmount,
    required String? medicationUnit,
  }) async {
    if (!event.isMedicationConsumptionEvent) {
      throw ArgumentError.value(
          event.id, 'event', 'Not a medication consumption event.');
    }
    if (medicationAmount != null &&
        (!medicationAmount.isFinite || medicationAmount <= 0)) {
      throw ArgumentError.value(medicationAmount, 'medicationAmount',
          'Must be a positive finite amount.');
    }
    final unit = medicationUnit?.trim();
    if (unit != null && unit.isEmpty) {
      throw ArgumentError.value(
          medicationUnit, 'medicationUnit', 'Must not be empty.');
    }
    // Keep amount and unit as one semantic value. The editor validates this
    // pair too, but enforce it at the application boundary so every caller
    // (including future non-UI callers) preserves the same invariant.
    if ((medicationAmount == null) != (unit == null)) {
      throw ArgumentError(
        'Medication amount and unit must either both be provided or both be null.',
      );
    }
    final takenAt = actualTakenAt.toUtc();
    final repository = this.repository;
    if (repository is! AtomicMedicationConsumptionEditRepository) {
      throw StateError(
          'The Timeline repository does not support atomic medication event editing.');
    }
    return repository.updateMedicationConsumptionRecord(
      eventId: event.id,
      updateEvent: (current) {
        if (!current.isMedicationConsumptionEvent ||
            current.parentId != event.parentId ||
            current.medicationScheduleSourceId !=
                event.medicationScheduleSourceId) {
          throw StateError('Medication consumption event identity changed.');
        }
        return TimelineItem(
          id: current.id,
          type: current.type,
          text: current.text,
          createdAt: current.createdAt,
          timeZoneId: current.timeZoneId,
          description: current.description,
          subjectType: current.subjectType,
          projectId: current.projectId,
          categoryId: current.categoryId,
          tagIds: current.tagIds,
          nextActionAt: current.nextActionAt,
          nextActionAtHasTime: current.nextActionAtHasTime,
          parentId: current.parentId,
          occurredAt: takenAt,
          reminderAt: null,
          reminderRecurrence: current.reminderRecurrence,
          reminderKind: current.reminderKind,
          followUpStatus: current.followUpStatus,
          medicationName: current.medicationName,
          medicationAmount: medicationAmount,
          medicationUnit: unit,
          medicationInterval: current.medicationInterval,
          medicationScheduleMode: current.medicationScheduleMode,
          medicationScheduleAnchorAt: current.medicationScheduleAnchorAt,
          medicationScheduleSourceId: current.medicationScheduleSourceId,
          medicationNotificationsEnabled:
              current.medicationNotificationsEnabled,
          medicationDailyTimesMinutes: current.medicationDailyTimesMinutes,
          scheduledAt: scheduledAt,
          actualTakenAt: takenAt,
        );
      },
      updateActiveReminder: (current, events) {
        if (events.isEmpty) {
          throw StateError(
            'A medication schedule must retain at least one consumption event.',
          );
        }
        final takenTimes = events
            .where((item) => item.isMedicationConsumptionEvent)
            .map((item) => item.actualTakenAt ?? item.occurredAt)
            .whereType<DateTime>()
            .toList()
          ..sort((left, right) => left.compareTo(right));
        if (takenTimes.isEmpty) {
          throw StateError(
              'Medication consumption events have no actual consumption timestamp.');
        }
        final earliestTakenAt = firstMedicationConsumptionAt(events)!;
        final latestTakenAt = takenTimes.last;
        final mode = current.effectiveMedicationScheduleMode;
        final anchor = mode == MedicationScheduleMode.fixedFromFirstConsumption
            ? earliestTakenAt
            : null;
        final nextDueAt = current.medicationDueAfter(
          latestTakenAt,
          scheduleAnchorAt: anchor,
        );
        return TimelineItem(
          id: current.id,
          type: current.type,
          text: current.text,
          createdAt: current.createdAt,
          timeZoneId: current.timeZoneId,
          description: current.description,
          subjectType: current.subjectType,
          projectId: current.projectId,
          categoryId: current.categoryId,
          tagIds: current.tagIds,
          nextActionAt: current.nextActionAt,
          nextActionAtHasTime: current.nextActionAtHasTime,
          parentId: current.parentId,
          occurredAt: current.occurredAt,
          occurredAtHasTime: current.occurredAtHasTime,
          reminderAt:
              current.isMedicationNotificationEnabled ? nextDueAt : null,
          reminderAtHasTime: true,
          reminderRecurrence: TimelineReminderRecurrence.none,
          reminderKind: current.reminderKind,
          followUpStatus: current.followUpStatus,
          medicationName: current.medicationName,
          medicationAmount: current.medicationAmount,
          medicationUnit: current.medicationUnit,
          medicationInterval: current.medicationInterval,
          medicationScheduleMode: current.medicationScheduleMode,
          medicationScheduleAnchorAt: anchor,
          medicationScheduleSourceId: current.medicationScheduleSourceId,
          medicationNotificationsEnabled:
              current.isMedicationNotificationEnabled,
          medicationDailyTimesMinutes: current.medicationDailyTimesMinutes,
          scheduledAt: nextDueAt,
          actualTakenAt: latestTakenAt,
        );
      },
      updateSubject: (current, activeReminder) => TimelineItem(
        id: current.id,
        type: current.type,
        text: current.text,
        createdAt: current.createdAt,
          timeZoneId: current.timeZoneId,
        description: current.description,
        subjectType: current.subjectType,
        projectId: current.projectId,
        categoryId: current.categoryId,
        tagIds: current.tagIds,
        nextActionAt: current.nextActionAt,
        nextActionAtHasTime: current.nextActionAtHasTime,
        parentId: current.parentId,
        occurredAt: current.occurredAt,
        occurredAtHasTime: current.occurredAtHasTime,
        reminderAt: activeReminder.reminderAt,
        reminderAtHasTime: activeReminder.reminderAtHasTime,
        reminderRecurrence: current.reminderRecurrence,
        reminderKind: current.reminderKind,
        followUpStatus: current.followUpStatus,
        medicationName: current.medicationName,
        medicationAmount: current.medicationAmount,
        medicationUnit: current.medicationUnit,
        medicationInterval: current.medicationInterval,
        medicationScheduleMode: current.medicationScheduleMode,
        medicationScheduleAnchorAt: activeReminder.medicationScheduleAnchorAt,
        medicationScheduleSourceId: current.medicationScheduleSourceId,
        medicationNotificationsEnabled:
            activeReminder.medicationNotificationsEnabled,
        medicationDailyTimesMinutes: current.medicationDailyTimesMinutes,
        scheduledAt: activeReminder.scheduledAt,
        actualTakenAt: activeReminder.actualTakenAt,
      ),
    );
  }

  /// Deletes exactly one persisted dose event and recalculates the
  /// canonical first/latest consumption mirrors and next planned dose.
  Future<TimelineItem> deleteConsumptionRecord({
    required TimelineItem event,
    required DateTime now,
  }) async {
    if (!event.isMedicationConsumptionEvent) {
      throw ArgumentError.value(
          event.id, 'event', 'Not a medication consumption event.');
    }
    final repository = this.repository;
    if (repository is! AtomicMedicationConsumptionDeleteRepository) {
      throw StateError(
          'The Timeline repository does not support atomic medication event deletion.');
    }
    return repository.deleteMedicationConsumptionRecord(
      eventId: event.id,
      updateActiveReminder: (current, remainingEvents) {
        final takenTimes = remainingEvents
            .where((item) => item.isMedicationConsumptionEvent)
            .map((item) => item.actualTakenAt ?? item.occurredAt)
            .whereType<DateTime>()
            .toList()
          ..sort((left, right) => left.compareTo(right));
        final earliestTakenAt = firstMedicationConsumptionAt(remainingEvents);
        final latestTakenAt = takenTimes.isEmpty ? null : takenTimes.last;
        final mode = current.effectiveMedicationScheduleMode;
        final anchor = mode == MedicationScheduleMode.fixedFromFirstConsumption
            ? earliestTakenAt
            : null;
        final nextDueAt = latestTakenAt != null
            ? current.medicationDueAfter(latestTakenAt,
                scheduleAnchorAt: anchor)
            : mode == MedicationScheduleMode.dailyTimes
                ? current.medicationDueAfter(now)
                : null;
        final notificationsEnabled = current.isMedicationNotificationEnabled;
        return TimelineItem(
          id: current.id,
          type: current.type,
          text: current.text,
          createdAt: current.createdAt,
          timeZoneId: current.timeZoneId,
          description: current.description,
          subjectType: current.subjectType,
          projectId: current.projectId,
          categoryId: current.categoryId,
          tagIds: current.tagIds,
          nextActionAt: current.nextActionAt,
          nextActionAtHasTime: current.nextActionAtHasTime,
          parentId: current.parentId,
          occurredAt: current.occurredAt,
          occurredAtHasTime: current.occurredAtHasTime,
          reminderAt: notificationsEnabled ? nextDueAt : null,
          reminderAtHasTime: true,
          reminderRecurrence: TimelineReminderRecurrence.none,
          reminderKind: current.reminderKind,
          followUpStatus: current.followUpStatus,
          medicationName: current.medicationName,
          medicationAmount: current.medicationAmount,
          medicationUnit: current.medicationUnit,
          medicationInterval: current.medicationInterval,
          medicationScheduleMode: current.medicationScheduleMode,
          medicationScheduleAnchorAt: anchor,
          medicationScheduleSourceId: current.medicationScheduleSourceId,
          medicationNotificationsEnabled: notificationsEnabled,
          medicationDailyTimesMinutes: current.medicationDailyTimesMinutes,
          scheduledAt: nextDueAt,
          actualTakenAt: latestTakenAt,
        );
      },
      updateSubject: (current, activeReminder) => TimelineItem(
        id: current.id,
        type: current.type,
        text: current.text,
        createdAt: current.createdAt,
          timeZoneId: current.timeZoneId,
        description: current.description,
        subjectType: current.subjectType,
        projectId: current.projectId,
        categoryId: current.categoryId,
        tagIds: current.tagIds,
        nextActionAt: current.nextActionAt,
        nextActionAtHasTime: current.nextActionAtHasTime,
        parentId: current.parentId,
        occurredAt: current.occurredAt,
        occurredAtHasTime: current.occurredAtHasTime,
        reminderAt: activeReminder.reminderAt,
        reminderAtHasTime: activeReminder.reminderAtHasTime,
        reminderRecurrence: current.reminderRecurrence,
        reminderKind: current.reminderKind,
        followUpStatus: current.followUpStatus,
        medicationName: current.medicationName,
        medicationAmount: current.medicationAmount,
        medicationUnit: current.medicationUnit,
        medicationInterval: current.medicationInterval,
        medicationScheduleMode: current.medicationScheduleMode,
        medicationScheduleAnchorAt: activeReminder.medicationScheduleAnchorAt,
        medicationScheduleSourceId: current.medicationScheduleSourceId,
        medicationNotificationsEnabled:
            activeReminder.medicationNotificationsEnabled,
        medicationDailyTimesMinutes: current.medicationDailyTimesMinutes,
        scheduledAt: activeReminder.scheduledAt,
        actualTakenAt: activeReminder.actualTakenAt,
      ),
    );
  }

  static TimelineItem _createConsumptionEvent(
    TimelineItem reminder,
    DateTime takenAt,
  ) {
    final parentId = reminder.parentId;
    if (parentId == null) {
      throw StateError('A medication schedule must belong to a subject.');
    }
    final instant = takenAt.toUtc();
    final eventId =
        'medication-dose-$parentId-dose-${instant.microsecondsSinceEpoch}';
    return TimelineItem(
      id: eventId,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: instant,
      timeZoneId: reminder.timeZoneId,
      parentId: parentId,
      occurredAt: instant,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: reminder.medicationName ?? reminder.text,
      medicationAmount: reminder.medicationAmount,
      medicationUnit: reminder.medicationUnit,
      // Preserve the planned timestamp as historical evidence. Home suppresses
      // early/late comparison for the first actual dose because it establishes
      // the fixed-from-first anchor; clearing this field would lose audit data.
      scheduledAt: reminder.scheduledAt,
      actualTakenAt: instant,
      medicationScheduleSourceId: reminder.id,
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
    final instant = takenAt.toUtc();
    final scheduleMode = currentReminder.effectiveMedicationScheduleMode;
    final scheduleAnchorAt =
        scheduleMode == MedicationScheduleMode.fixedFromFirstConsumption
            ? currentReminder.medicationScheduleAnchorAt ?? instant
            : null;
    final nextDueAt = currentReminder.medicationDueAfter(
      instant,
      scheduleAnchorAt: scheduleAnchorAt,
    );

    return TimelineItem(
      id: currentReminder.id,
      type: currentReminder.type,
      text: currentReminder.text,
      description: currentReminder.description,
      projectId: currentReminder.projectId,
      categoryId: currentReminder.categoryId,
      tagIds: currentReminder.tagIds,
      nextActionAt: currentReminder.nextActionAt,
      nextActionAtHasTime: currentReminder.nextActionAtHasTime,
      parentId: currentReminder.parentId,
      occurredAt: currentReminder.occurredAt,
      occurredAtHasTime: currentReminder.occurredAtHasTime,
      createdAt: currentReminder.createdAt,
      timeZoneId: currentReminder.timeZoneId,
      // A cleared reminder remains disabled after recording consumption.
      // Only an already-enabled reminder advances to the next scheduled dose.
      reminderAt:
          currentReminder.isMedicationNotificationEnabled ? nextDueAt : null,
      reminderAtHasTime: true,
      reminderRecurrence: TimelineReminderRecurrence.none,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: currentReminder.medicationName,
      medicationAmount: currentReminder.medicationAmount,
      medicationUnit: currentReminder.medicationUnit,
      medicationInterval: currentReminder.medicationInterval,
      medicationScheduleMode: scheduleMode,
      medicationScheduleAnchorAt: scheduleAnchorAt,
      medicationNotificationsEnabled:
          currentReminder.isMedicationNotificationEnabled,
      medicationDailyTimesMinutes: currentReminder.medicationDailyTimesMinutes,
      // The independent dose event retains the previous planned time. This
      // item stores only the active next-dose schedule.
      scheduledAt: nextDueAt,
      actualTakenAt: instant,
    );
  }
}
