import 'package:timezone/timezone.dart' as tz;
import 'package:yadnegar/core/time/event_wall_clock_resolver.dart';

double? parseMedicationAmount(String input) {
  const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  var normalized = input.trim();
  for (var index = 0; index < 10; index++) {
    normalized = normalized
        .replaceAll(persianDigits[index], '$index')
        .replaceAll(arabicDigits[index], '$index');
  }
  normalized =
      normalized.replaceAll('٫', '.').replaceAll('٬', '').replaceAll(',', '.');
  return double.tryParse(normalized);
}

enum TrackedSubjectType {
  followUp,
  medicationReminder,
  note,
  reminder,
  contact,
  eventMeeting,
  idea,
}

enum TimelineItemType {
  note,
  event,
  call,
  idea,
  activity,
}

enum TimelineEntryLifecycle {
  completedActivity,
  nextAction,
}

extension TimelineEntryLifecycleLabels on TimelineEntryLifecycle {
  String get label => switch (this) {
        TimelineEntryLifecycle.completedActivity => 'فعالیت انجام‌شده',
        TimelineEntryLifecycle.nextAction => 'اقدام بعدی',
      };
}

enum TimelineEntryKind {
  followUp,
  call,
  meeting,
  visit,
  sendDocuments,
  receiveDocuments,
  payment,
  note,
  other,
}

extension TimelineEntryKindSemantics on TimelineEntryKind {
  String get label => switch (this) {
        TimelineEntryKind.followUp => 'پیگیری',
        TimelineEntryKind.call => 'تماس',
        TimelineEntryKind.meeting => 'جلسه',
        TimelineEntryKind.visit => 'مراجعه',
        TimelineEntryKind.sendDocuments => 'ارسال مدارک',
        TimelineEntryKind.receiveDocuments => 'دریافت مدارک',
        TimelineEntryKind.payment => 'پرداخت',
        TimelineEntryKind.note => 'یادداشت',
        TimelineEntryKind.other => 'سایر موارد',
      };

  TimelineItemType get timelineItemType => switch (this) {
        TimelineEntryKind.call => TimelineItemType.call,
        TimelineEntryKind.meeting ||
        TimelineEntryKind.visit =>
          TimelineItemType.event,
        TimelineEntryKind.note => TimelineItemType.note,
        TimelineEntryKind.followUp ||
        TimelineEntryKind.sendDocuments ||
        TimelineEntryKind.receiveDocuments ||
        TimelineEntryKind.payment =>
          TimelineItemType.activity,
        TimelineEntryKind.other => TimelineItemType.idea,
      };
}

TimelineEntryKind timelineEntryKindForItemType(TimelineItemType type) =>
    switch (type) {
      TimelineItemType.note => TimelineEntryKind.note,
      TimelineItemType.event => TimelineEntryKind.meeting,
      TimelineItemType.call => TimelineEntryKind.call,
      TimelineItemType.idea => TimelineEntryKind.other,
      TimelineItemType.activity => TimelineEntryKind.followUp,
    };

/// The canonical subject type behind each item that can be created from
/// Timeline Quick Capture. Both entry points must resolve to the same subject.
TrackedSubjectType trackedSubjectTypeForTimelineItemType(
  TimelineItemType type,
) =>
    switch (type) {
      TimelineItemType.note => TrackedSubjectType.note,
      TimelineItemType.event => TrackedSubjectType.eventMeeting,
      TimelineItemType.call => TrackedSubjectType.contact,
      TimelineItemType.idea => TrackedSubjectType.idea,
      TimelineItemType.activity => TrackedSubjectType.followUp,
    };

enum MedicationScheduleMode {
  /// Legacy value. Its historical behavior is floating from the latest dose.
  fixedInterval,
  dailyTimes,
  fixedFromFirstConsumption,
  floatingFromLastConsumption,
}

class TimelineReminderOccurrence {
  const TimelineReminderOccurrence({
    required this.scheduledAt,
    required this.hasTime,
    this.isResolved = false,
  });

  final DateTime scheduledAt;
  final bool hasTime;

  /// True when the value has already been resolved to an absolute instant by
  /// the production scheduler's timezone/recurrence engine.
  final bool isResolved;
}

enum TimelineReminderRecurrence {
  none,
  daily,
  weekly,
}

enum TimelineReminderKind {
  standard,
  medicationConsumption,

  /// A persisted, independently editable medication dose event.
  medicationConsumptionEvent,

  /// A standalone reminder entry, distinct from a follow-up with an optional reminder.
  general,
}

enum TimelineFollowUpStatus {
  /// Legacy serialized name retained for backwards compatibility.
  open,
  waitingForResponse,
  needsRevisit,
  resolved,
  cancelled,
}

extension TimelineFollowUpStatusSemantics on TimelineFollowUpStatus {
  bool get isTerminal =>
      this == TimelineFollowUpStatus.resolved ||
      this == TimelineFollowUpStatus.cancelled;
  bool get requiresResponseTarget =>
      this == TimelineFollowUpStatus.waitingForResponse;
  bool get requiresNextFollowUp =>
      this == TimelineFollowUpStatus.waitingForResponse ||
      this == TimelineFollowUpStatus.needsRevisit;
}

extension TrackedSubjectTypeDefaults on TrackedSubjectType {
  TimelineItemType get defaultEntryType => switch (this) {
        TrackedSubjectType.followUp => TimelineItemType.activity,
        TrackedSubjectType.medicationReminder => TimelineItemType.activity,
        TrackedSubjectType.note => TimelineItemType.note,
        TrackedSubjectType.reminder => TimelineItemType.activity,
        TrackedSubjectType.contact => TimelineItemType.call,
        TrackedSubjectType.eventMeeting => TimelineItemType.event,
        TrackedSubjectType.idea => TimelineItemType.idea,
      };

  TimelineReminderKind get defaultReminderKind => switch (this) {
        TrackedSubjectType.medicationReminder =>
          TimelineReminderKind.medicationConsumption,
        TrackedSubjectType.reminder => TimelineReminderKind.general,
        _ => TimelineReminderKind.standard,
      };
}

/// Legacy nested representation used only while migrating pre-v17 snapshots.
/// New dose history is represented by TimelineItems with
/// [TimelineReminderKind.medicationConsumptionEvent].
class MedicationConsumptionRecord {
  const MedicationConsumptionRecord({
    required this.id,
    this.scheduledAt,
    required this.actualTakenAt,
    required this.medicationName,
    this.medicationAmount,
    this.medicationUnit,
  });

  /// Stable event identity; repeated submission of the same timestamp is idempotent.
  final String id;
  final DateTime? scheduledAt;
  final DateTime actualTakenAt;
  final String? medicationName;
  final double? medicationAmount;
  final String? medicationUnit;
}

class TimelineItem {
  const TimelineItem({
    required this.id,
    required this.type,
    required this.text,
    this.entryKind,
    required this.createdAt,
    this.description,
    this.subjectType,
    this.projectId,
    this.categoryId,
    this.tagIds = const <String>[],
    this.timeZoneId,
    this.nextActionAt,
    this.nextActionAtHasTime = true,
    this.parentId,
    this.occurredAt,
    this.occurredAtHasTime = true,
    this.reminderAt,
    this.reminderAtHasTime = true,
    bool? reminderEnabled,
    TimelineReminderRecurrence reminderRecurrence =
        TimelineReminderRecurrence.none,
    this.reminderKind = TimelineReminderKind.standard,
    this.followUpStatus = TimelineFollowUpStatus.open,
    this.responseTarget,
    this.medicationName,
    this.medicationAmount,
    this.medicationUnit,
    this.medicationInterval,
    this.medicationScheduleMode,
    this.medicationScheduleAnchorAt,
    this.medicationScheduleSourceId,
    this.medicationNotificationsEnabled,
    this.medicationDailyTimesMinutes = const <int>[],
    this.scheduledAt,
    this.scheduledAtHasTime = true,
    this.nextFollowUpAt,
    this.nextFollowUpAtHasTime = true,
    this.actualTakenAt,
    this.archivedAt,
    this.medicationConsumptionHistory = const <MedicationConsumptionRecord>[],
  })  : reminderRecurrence = reminderAt == null
            ? TimelineReminderRecurrence.none
            : reminderRecurrence,
        reminderEnabled = reminderAt != null && (reminderEnabled ?? true);

  final String id;
  final TimelineItemType type;
  final TimelineEntryKind? entryKind;
  TimelineEntryKind get effectiveEntryKind =>
      entryKind ?? timelineEntryKindForItemType(type);
  final String text;
  final DateTime createdAt;
  final String? description;

  /// Semantic type of a root subject; child timeline entries never own one.
  /// Null on legacy objects is mapped deterministically by [rootSubjectType].
  final TrackedSubjectType? subjectType;
  final String? projectId;
  final String? categoryId;
  final List<String> tagIds;

  /// IANA zone that owns this item's planned wall-clock values. Null is
  /// reserved for legacy records whose original zone was never persisted.
  final String? timeZoneId;
  final DateTime? nextActionAt;

  /// False means [nextActionAt] is a calendar date, not a timestamp at midnight.
  final bool nextActionAtHasTime;
  final String? parentId;
  final DateTime? occurredAt;

  /// False means [occurredAt] is a calendar date, not a timestamp at midnight.
  final bool occurredAtHasTime;
  final DateTime? reminderAt;

  /// False means [reminderAt] is a calendar date, not a timestamp at midnight.
  final bool reminderAtHasTime;
  final bool reminderEnabled;
  final TimelineReminderRecurrence reminderRecurrence;
  final TimelineReminderKind reminderKind;
  final TimelineFollowUpStatus followUpStatus;

  /// Person or environment from whom a response is expected.
  final String? responseTarget;
  final String? medicationName;
  final double? medicationAmount;
  final String? medicationUnit;
  final Duration? medicationInterval;
  final MedicationScheduleMode? medicationScheduleMode;

  /// Frozen first actual-consumption time for fixed-from-first schedules.
  /// It is never inferred from creation time or notification time.
  final DateTime? medicationScheduleAnchorAt;

  /// Active medication reminder item that scheduled this independent dose event.
  final String? medicationScheduleSourceId;

  /// User preference for medication notifications, independent of whether a
  /// next dose can currently be calculated. Null decodes legacy snapshots and
  /// falls back to the historical reminderAt signal.
  final bool? medicationNotificationsEnabled;
  bool get isMedicationNotificationEnabled =>
      medicationNotificationsEnabled ?? reminderAt != null;

  /// Daily wall-clock times represented as minutes after midnight (0..1439).
  final List<int> medicationDailyTimesMinutes;

  /// Planned time for a child event. Date-only values remain date-only.
  final DateTime? scheduledAt;
  final bool scheduledAtHasTime;

  /// Planned time of the next follow-up, independent from this event's planned time.
  final DateTime? nextFollowUpAt;
  final bool nextFollowUpAtHasTime;
  final DateTime? actualTakenAt;

  /// Timestamp at which a root subject was archived. Null means active.
  /// Child Timeline events remain attached and are never archived separately.
  final DateTime? archivedAt;

  /// Legacy v11-v16 payload retained only for decoding and migration. Schema v17
  /// persists each consumption as its own TimelineItem instead.
  final List<MedicationConsumptionRecord> medicationConsumptionHistory;

  bool get isTrackedSubject => parentId == null;
  bool get isFollowUp => parentId != null;
  bool get isArchived => isTrackedSubject && archivedAt != null;

  /// Returns the same persisted subject with only its archive state changed.
  /// All domain fields and child-event identities remain untouched.
  TimelineItem withArchiveState(DateTime? value) => TimelineItem(
        id: id,
        type: type,
        entryKind: entryKind,
        text: text,
        createdAt: createdAt,
        description: description,
        subjectType: subjectType,
        projectId: projectId,
        categoryId: categoryId,
        tagIds: tagIds,
        timeZoneId: timeZoneId,
        nextActionAt: nextActionAt,
        nextActionAtHasTime: nextActionAtHasTime,
        parentId: parentId,
        occurredAt: occurredAt,
        occurredAtHasTime: occurredAtHasTime,
        reminderAt: reminderAt,
        reminderAtHasTime: reminderAtHasTime,
        reminderEnabled: reminderEnabled,
        reminderRecurrence: reminderRecurrence,
        reminderKind: reminderKind,
        followUpStatus: followUpStatus,
        responseTarget: responseTarget,
        medicationName: medicationName,
        medicationAmount: medicationAmount,
        medicationUnit: medicationUnit,
        medicationInterval: medicationInterval,
        medicationScheduleMode: medicationScheduleMode,
        medicationScheduleAnchorAt: medicationScheduleAnchorAt,
        medicationScheduleSourceId: medicationScheduleSourceId,
        medicationNotificationsEnabled: medicationNotificationsEnabled,
        medicationDailyTimesMinutes: medicationDailyTimesMinutes,
        scheduledAt: scheduledAt,
        scheduledAtHasTime: scheduledAtHasTime,
        nextFollowUpAt: nextFollowUpAt,
        nextFollowUpAtHasTime: nextFollowUpAtHasTime,
        actualTakenAt: actualTakenAt,
        archivedAt: value?.toUtc(),
        medicationConsumptionHistory: medicationConsumptionHistory,
      );

  /// Returns a copy with the event's planned wall-clock timezone identity.
  TimelineItem withTimeZoneId(String? value) => TimelineItem(
        id: id,
        type: type,
        entryKind: entryKind,
        text: text,
        createdAt: createdAt,
        description: description,
        subjectType: subjectType,
        projectId: projectId,
        categoryId: categoryId,
        tagIds: tagIds,
        timeZoneId: value,
        nextActionAt: nextActionAt,
        nextActionAtHasTime: nextActionAtHasTime,
        parentId: parentId,
        occurredAt: occurredAt,
        occurredAtHasTime: occurredAtHasTime,
        reminderAt: reminderAt,
        reminderAtHasTime: reminderAtHasTime,
        reminderEnabled: reminderEnabled,
        reminderRecurrence: reminderRecurrence,
        reminderKind: reminderKind,
        followUpStatus: followUpStatus,
        responseTarget: responseTarget,
        medicationName: medicationName,
        medicationAmount: medicationAmount,
        medicationUnit: medicationUnit,
        medicationInterval: medicationInterval,
        medicationScheduleMode: medicationScheduleMode,
        medicationScheduleAnchorAt: medicationScheduleAnchorAt,
        medicationScheduleSourceId: medicationScheduleSourceId,
        medicationNotificationsEnabled: medicationNotificationsEnabled,
        medicationDailyTimesMinutes: medicationDailyTimesMinutes,
        scheduledAt: scheduledAt,
        scheduledAtHasTime: scheduledAtHasTime,
        nextFollowUpAt: nextFollowUpAt,
        nextFollowUpAtHasTime: nextFollowUpAtHasTime,
        actualTakenAt: actualTakenAt,
        archivedAt: archivedAt,
        medicationConsumptionHistory: medicationConsumptionHistory,
      );

  /// Product-level names shared by ordinary events and medication events.
  DateTime? get plannedAt => isFollowUp ? scheduledAt : null;
  bool get plannedAtHasTime => scheduledAtHasTime;

  /// Ordinary events use occurredAt; medication consumption uses its actual
  /// consumption timestamp while retaining the legacy occurredAt mirror.
  DateTime? get actualAt => !isFollowUp
      ? null
      : isMedicationConsumptionEvent
          ? actualTakenAt ?? occurredAt
          : occurredAt;
  bool get actualAtHasTime =>
      isMedicationConsumptionEvent && actualTakenAt != null
          ? true
          : occurredAtHasTime;

  TrackedSubjectType? get rootSubjectType => isTrackedSubject
      ? subjectType ??
          legacyTrackedSubjectType(type: type, reminderKind: reminderKind)
      : null;
  bool get isWaitingForResponse =>
      isFollowUp && followUpStatus == TimelineFollowUpStatus.waitingForResponse;
  bool get isMedicationConsumptionReminder =>
      reminderKind == TimelineReminderKind.medicationConsumption;
  bool get isMedicationConsumptionEvent =>
      reminderKind == TimelineReminderKind.medicationConsumptionEvent;
  bool get isGeneralReminder => reminderKind == TimelineReminderKind.general;

  DateTime? get medicationNextDueAt {
    final actual = actualTakenAt;
    if (actual == null) return scheduledAt;

    // Legacy fixedInterval records historically derive the next due time from
    // the latest actual dose. New explicit modes persist the next planned
    // dose in scheduledAt, which may have been recalculated after a schedule
    // edit (for example, skipping already-missed fixed/daily slots).
    final isLegacyFloating = medicationScheduleMode ==
            MedicationScheduleMode.fixedInterval ||
        (medicationScheduleMode == null && medicationDailyTimesMinutes.isEmpty);
    if (isLegacyFloating) return medicationDueAfter(actual);
    final planned = scheduledAt;
    if (planned != null && planned.isAfter(actual)) return planned;
    return medicationDueAfter(actual) ?? planned;
  }

  /// Resolves old records without rewriting their persisted mode. In
  /// particular, legacy fixedInterval remains floating-from-last-consumption.
  MedicationScheduleMode get effectiveMedicationScheduleMode {
    final stored = medicationScheduleMode ??
        (medicationDailyTimesMinutes.isNotEmpty
            ? MedicationScheduleMode.dailyTimes
            : MedicationScheduleMode.fixedFromFirstConsumption);
    return stored == MedicationScheduleMode.fixedInterval
        ? MedicationScheduleMode.floatingFromLastConsumption
        : stored;
  }

  DateTime? medicationDueAfter(
    DateTime referenceAt, {
    DateTime? scheduleAnchorAt,
  }) {
    final mode = effectiveMedicationScheduleMode;
    switch (mode) {
      case MedicationScheduleMode.fixedInterval:
      case MedicationScheduleMode.floatingFromLastConsumption:
        final interval = medicationInterval;
        return interval == null || interval <= Duration.zero
            ? null
            : referenceAt.add(interval);
      case MedicationScheduleMode.fixedFromFirstConsumption:
        final anchor = scheduleAnchorAt ?? medicationScheduleAnchorAt;
        final interval = medicationInterval;
        if (anchor == null || interval == null || interval <= Duration.zero) {
          return null;
        }
        final elapsed = referenceAt.difference(anchor);
        if (elapsed.isNegative) return anchor.add(interval);
        final slots = elapsed.inMicroseconds ~/ interval.inMicroseconds + 1;
        return anchor.add(interval * slots);
      case MedicationScheduleMode.dailyTimes:
        break;
    }
    final anchor = scheduleAnchorAt ?? referenceAt;
    final times = medicationDailyTimesMinutes.toList()..sort();
    if (times.isEmpty) return null;
    final eventZoneId = timeZoneId;
    if (eventZoneId != null) {
      return EventWallClockResolver.nextDailyOccurrence(
        referenceAt: referenceAt,
        calendarAnchorAt: anchor,
        timeZoneId: eventZoneId,
        minuteOfDay: times,
      );
    }
    final localAnchor = anchor.toLocal();
    for (final minute in times) {
      final candidate = DateTime(
        localAnchor.year,
        localAnchor.month,
        localAnchor.day,
        minute ~/ 60,
        minute % 60,
      );
      if (candidate.isAfter(referenceAt)) return candidate;
    }
    final first = times.first;
    return DateTime(
      localAnchor.year,
      localAnchor.month,
      localAnchor.day + 1,
      first ~/ 60,
      first % 60,
    );
  }

  DateTime get timelineAt {
    if (isMedicationConsumptionEvent) {
      return actualTakenAt ?? occurredAt ?? createdAt;
    }
    if (isMedicationConsumptionReminder) {
      return actualTakenAt ?? scheduledAt ?? occurredAt ?? createdAt;
    }
    return occurredAt ?? createdAt;
  }

  /// Whether [timelineAt] represents a real timestamp or only a calendar date.
  bool get timelineAtHasTime {
    if (isMedicationConsumptionEvent) {
      if (actualTakenAt != null) return true;
      if (occurredAt != null) return occurredAtHasTime;
      return true;
    }
    if (isMedicationConsumptionReminder) {
      if (actualTakenAt != null) return true;
      if (scheduledAt != null) return scheduledAtHasTime;
      if (occurredAt != null) return occurredAtHasTime;
      return true;
    }
    if (occurredAt != null) return occurredAtHasTime;
    return true; // createdAt is always a real timestamp.
  }
}

/// True when a child record represents an event that actually happened.
/// Reminder configuration records are not activities. Medication consumption
/// events remain real events and keep their dedicated event identity.
bool isCompletedTimelineActivity(TimelineItem item) =>
    item.isFollowUp &&
    (item.actualAt != null ||
        (item.plannedAt == null &&
            item.nextFollowUpAt == null &&
            item.followUpStatus != TimelineFollowUpStatus.cancelled)) &&
    !item.isGeneralReminder &&
    !item.isMedicationConsumptionReminder;

/// True when a child record is still an action rather than a recorded event.
/// An overdue action remains an action until an actual completion timestamp is
/// written to the same TimelineItem. Cancellation never fabricates an event.
/// Legacy records with no Planned or Next Follow-up timestamp are retained as
/// recorded history and use Created/Recorded time rather than becoming actions.
bool isTimelineNextAction(TimelineItem item) =>
    item.isFollowUp &&
    item.actualAt == null &&
    (item.plannedAt != null ||
        item.nextFollowUpAt != null ||
        item.followUpStatus == TimelineFollowUpStatus.cancelled) &&
    !item.isGeneralReminder &&
    !item.isMedicationConsumptionReminder;

class _TimelinePlannedCandidate {
  const _TimelinePlannedCandidate({
    required this.item,
    required this.distance,
    required this.hasTime,
  });

  final TimelineItem item;
  final Duration distance;
  final bool hasTime;
}

/// Signed distance from the current instant for a planned wall-clock value.
/// Date-only values are compared as calendar days in their owning event zone;
/// they are never converted to a fabricated midnight timestamp.
Duration? _signedPlannedDifference(
  DateTime value,
  bool hasTime,
  DateTime now, {
  String? timeZoneId,
}) {
  final zoneId = timeZoneId?.trim();
  if (!hasTime) {
    DateTime candidateDay;
    DateTime nowDay;
    if (zoneId != null && zoneId.isNotEmpty) {
      try {
        final location = tz.getLocation(zoneId);
        final zonedNow = tz.TZDateTime.from(now.toUtc(), location);
        candidateDay = DateTime.utc(value.year, value.month, value.day);
        nowDay = DateTime.utc(zonedNow.year, zonedNow.month, zonedNow.day);
      } on Object {
        return null;
      }
    } else {
      final localNow = now.toLocal();
      candidateDay = DateTime.utc(value.year, value.month, value.day);
      nowDay = DateTime.utc(localNow.year, localNow.month, localNow.day);
    }
    return candidateDay.difference(nowDay);
  }

  DateTime candidateInstant;
  if (zoneId != null && zoneId.isNotEmpty) {
    try {
      final location = tz.getLocation(zoneId);
      candidateInstant = EventWallClockResolver.resolve(
        location,
        year: value.year,
        month: value.month,
        day: value.day,
        hour: value.hour,
        minute: value.minute,
        second: value.second,
        millisecond: value.millisecond,
        microsecond: value.microsecond,
      ).toUtc();
    } on Object {
      return null;
    }
  } else {
    candidateInstant = value.toUtc();
  }
  return candidateInstant.difference(now.toUtc());
}

/// Selects all open, non-overdue independent actions at the globally nearest
/// future planned time. Exact ties retain every matching action, irrespective
/// of type. Date-only precision and event-zone resolution are preserved.
List<TimelineItem> nearestFutureTimelineActions(
  Iterable<TimelineItem> entries, {
  required DateTime now,
  String? parentId,
}) {
  final candidates = <_TimelinePlannedCandidate>[];
  for (final item in timelineNextActions(entries, parentId: parentId)) {
    if (item.followUpStatus.isTerminal || item.plannedAt == null) continue;
    final hasTime = item.plannedAtHasTime;
    final difference = _signedPlannedDifference(
      item.plannedAt!,
      hasTime,
      now,
      timeZoneId: item.timeZoneId,
    );
    if (difference == null || difference.isNegative) continue;
    candidates.add(
      _TimelinePlannedCandidate(
        item: item,
        distance: difference,
        hasTime: hasTime,
      ),
    );
  }
  if (candidates.isEmpty) return const <TimelineItem>[];
  candidates.sort((left, right) {
    final byDistance = left.distance.compareTo(right.distance);
    return byDistance != 0 ? byDistance : left.item.id.compareTo(right.item.id);
  });
  final nearest = candidates.first;
  return List<TimelineItem>.unmodifiable(
    candidates
        .where((candidate) =>
            candidate.distance == nearest.distance &&
            candidate.hasTime == nearest.hasTime)
        .map((candidate) => candidate.item),
  );
}

/// Checks a planned date/time without inventing a clock time for date-only
/// values. Invalid event-zone identifiers fail closed.
bool isFutureTimelinePlannedValue(
  DateTime? value, {
  required bool hasTime,
  required DateTime now,
  String? timeZoneId,
}) {
  if (value == null) return false;
  final difference = _signedPlannedDifference(
    value,
    hasTime,
    now,
    timeZoneId: timeZoneId,
  );
  return difference != null && !difference.isNegative;
}

/// Selects every active non-medication reminder at the globally nearest
/// future occurrence. The caller supplies the scheduler's next occurrence
/// preview so recurring and date-only reminders use the same resolver as
/// notification delivery. A non-null reminderAt is the active-state signal;
/// action status does not implicitly enable or cancel its reminder.
List<TimelineItem> nearestActiveTimelineReminders(
  Iterable<TimelineItem> entries, {
  required DateTime now,
  required TimelineReminderOccurrence? Function(TimelineItem) nextOccurrence,
  String? parentId,
  TimelineItem? rootSubject,
}) {
  final candidates = <_TimelinePlannedCandidate>[];
  void addCandidate(TimelineItem item) {
    if (item.reminderAt == null ||
        !item.reminderEnabled ||
        item.isArchived ||
        item.isMedicationConsumptionReminder ||
        item.rootSubjectType == TrackedSubjectType.medicationReminder) {
      return;
    }
    if (parentId != null &&
        (item.id != parentId && item.parentId != parentId)) {
      return;
    }
    final occurrence = nextOccurrence(item);
    if (occurrence == null) return;
    final difference = _signedPlannedDifference(
      occurrence.scheduledAt,
      occurrence.hasTime,
      now,
      timeZoneId: occurrence.isResolved ? null : item.timeZoneId,
    );
    if (difference == null || difference.isNegative) return;
    candidates.add(
      _TimelinePlannedCandidate(
        item: item,
        distance: difference,
        hasTime: occurrence.hasTime,
      ),
    );
  }

  if (rootSubject != null) addCandidate(rootSubject);
  for (final item in entries) {
    addCandidate(item);
  }
  if (candidates.isEmpty) return const <TimelineItem>[];
  candidates.sort((left, right) {
    final byDistance = left.distance.compareTo(right.distance);
    return byDistance != 0 ? byDistance : left.item.id.compareTo(right.item.id);
  });
  final nearest = candidates.first;
  return List<TimelineItem>.unmodifiable(
    candidates
        .where((candidate) =>
            candidate.distance == nearest.distance &&
            candidate.hasTime == nearest.hasTime)
        .map((candidate) => candidate.item),
  );
}

/// Activity projection over the canonical child Timeline records.
/// The returned list is immutable and ordered by Actual time, newest first.
List<TimelineItem> completedTimelineActivities(
  Iterable<TimelineItem> entries, {
  String? parentId,
}) {
  final selected = entries
      .where((item) =>
          (parentId == null || item.parentId == parentId) &&
          isCompletedTimelineActivity(item))
      .toList()
    ..sort((left, right) {
      final byActual = right.actualAt!.compareTo(left.actualAt!);
      return byActual != 0 ? byActual : left.id.compareTo(right.id);
    });
  return List<TimelineItem>.unmodifiable(selected);
}

/// Next-action projection over the same canonical child Timeline records.
/// Cancelled actions remain visible here as cancelled history; they are never
/// reclassified as completed activities. Open/overdue filtering is a separate
/// summary concern and must not erase the action's persisted history.
List<TimelineItem> timelineNextActions(
  Iterable<TimelineItem> entries, {
  String? parentId,
}) {
  final selected = entries
      .where((item) =>
          (parentId == null || item.parentId == parentId) &&
          isTimelineNextAction(item))
      .toList()
    ..sort((left, right) {
      final leftAt = left.plannedAt ?? left.createdAt;
      final rightAt = right.plannedAt ?? right.createdAt;
      final byPlanned = rightAt.compareTo(leftAt);
      return byPlanned != 0 ? byPlanned : left.id.compareTo(right.id);
    });
  return List<TimelineItem>.unmodifiable(selected);
}

/// Canonical Home date: the earliest applicable planned medication dose,
/// reminder, or subject date. Every subject shares one chronological ordering.
/// Earliest actual dose time from the independent "مصرف کردم" Timeline events.
/// Registration/creation timestamps are deliberately never treated as consumption.
DateTime? firstMedicationConsumptionAt(Iterable<TimelineItem> events) {
  DateTime? first;
  for (final event in events) {
    if (!event.isMedicationConsumptionEvent) continue;
    final actualAt = event.actualTakenAt ?? event.occurredAt;
    if (actualAt != null && (first == null || actualAt.isBefore(first))) {
      first = actualAt;
    }
  }
  return first;
}

/// Identifies the first real dose event so Home and the detail timeline never
/// compare its setup-time plan against the actual first consumption.
bool isFirstMedicationConsumptionEvent(
  TimelineItem event,
  Iterable<TimelineItem> events,
) {
  if (!event.isMedicationConsumptionEvent) return false;
  final firstAt = firstMedicationConsumptionAt(events);
  final actualAt = event.actualTakenAt ?? event.occurredAt;
  return firstAt != null && actualAt == firstAt;
}

/// True when a child Timeline item represents a recorded activity rather
/// than a medication setup reminder or a standalone reminder.
bool isTrackedSubjectHomeActivity(TimelineItem event) =>
    isCompletedTimelineActivity(event);

/// Returns the latest activity eligible for the first Home-sort priority.
/// Callers share this selector so cards, sorting and widget projections cannot
/// disagree about which child records count as real activity.
TimelineItem? latestTrackedSubjectHomeActivity(
  Iterable<TimelineItem> events, {
  String? parentId,
}) {
  TimelineItem? latest;
  for (final event in events) {
    if ((parentId != null && event.parentId != parentId) ||
        !isTrackedSubjectHomeActivity(event)) {
      continue;
    }
    if (latest == null || event.timelineAt.isAfter(latest.timelineAt)) {
      latest = event;
    }
  }
  return latest;
}

/// Medication Home cards use independent dose events. The legacy reminder
/// child shape remains readable for already-migrated historical snapshots.
TimelineItem? latestMedicationConsumptionEntry(
  Iterable<TimelineItem> events,
) {
  // Independent dose events are authoritative whenever present. The active
  // reminder also mirrors actualTakenAt for scheduling; treating that mirror
  // as a legacy dose can compare the last dose against the *next* due time and
  // incorrectly label the Home card "early".
  final independentEvents = events
      .where((event) => event.isMedicationConsumptionEvent)
      .toList(growable: false);
  final candidates = independentEvents.isNotEmpty
      ? independentEvents
      : events.where(
          (event) =>
              event.isMedicationConsumptionReminder &&
              event.actualTakenAt != null,
        );
  TimelineItem? latest;
  DateTime? latestAt;
  for (final event in candidates) {
    final actualAt = event.actualTakenAt ?? event.occurredAt;
    if (actualAt == null) continue;
    if (latestAt == null || actualAt.isAfter(latestAt)) {
      latest = event;
      latestAt = actualAt;
    }
  }
  return latest;
}

TimelineItem? _latestOrdinaryFollowUpForHome(
  TimelineItem subject,
  Iterable<TimelineItem> followUps,
) {
  final ordinaryFollowUps = followUps
      .where((event) =>
          event.parentId == subject.id &&
          event.isFollowUp &&
          event.reminderKind == TimelineReminderKind.standard)
      .toList()
    ..sort((left, right) {
      final created = left.createdAt.compareTo(right.createdAt);
      return created != 0 ? created : left.id.compareTo(right.id);
    });
  return ordinaryFollowUps.isEmpty ? null : ordinaryFollowUps.last;
}

bool trackedSubjectHomeDateHasTime(
  TimelineItem item, {
  DateTime? now,
  Iterable<TimelineItem> followUps = const <TimelineItem>[],
}) {
  // Only an event's actual occurrence time qualifies for priority one.
  // Child createdAt is its Recorded time and must never masquerade as Actual.
  final actualFollowUps = followUps.where((event) => event.actualAt != null);
  final latestEvent = latestTrackedSubjectHomeActivity(
    actualFollowUps,
    parentId: item.id,
  );
  if (latestEvent != null) return latestEvent.actualAtHasTime;
  final latestOrdinaryFollowUp =
      _latestOrdinaryFollowUpForHome(item, followUps);
  if (latestOrdinaryFollowUp?.nextFollowUpAt != null) {
    return latestOrdinaryFollowUp!.nextFollowUpAtHasTime;
  }
  if (item.nextActionAt != null) return item.nextActionAtHasTime;
  if (item.rootSubjectType == TrackedSubjectType.medicationReminder) {
    if (item.medicationNextDueAt != null) return true;
    if (now != null &&
        item.actualTakenAt == null &&
        item.effectiveMedicationScheduleMode ==
            MedicationScheduleMode.dailyTimes) {
      return item.medicationDueAfter(now) != null;
    }
  }
  if (item.occurredAt != null) return item.occurredAtHasTime;
  return false;
}

DateTime? trackedSubjectHomeDate(
  TimelineItem item, {
  DateTime? now,
  Iterable<TimelineItem> followUps = const <TimelineItem>[],
}) {
  // Priority 1: latest follow-up or medication-consumption event with an
  // actual occurrence timestamp. A child's createdAt is Recorded time, not
  // Actual time, so an undated event must not shadow Next Action or topic date.
  final actualFollowUps = followUps.where((event) => event.actualAt != null);
  final latestEvent = latestTrackedSubjectHomeActivity(
    actualFollowUps,
    parentId: item.id,
  );
  if (latestEvent != null) return latestEvent.actualAt;

  // Priority 2: the latest ordinary follow-up's explicit next-follow-up
  // time. A stale next time from an older follow-up must never shadow the
  // status and intent of the latest recorded follow-up.
  final latestOrdinaryFollowUp =
      _latestOrdinaryFollowUpForHome(item, followUps);
  if (latestOrdinaryFollowUp?.nextFollowUpAt != null) {
    return latestOrdinaryFollowUp!.nextFollowUpAt;
  }

  // A root-level next action remains a distinct fallback when the latest
  // ordinary follow-up does not specify a next follow-up time.
  if (item.nextActionAt != null) return item.nextActionAt;

  // Priority 3: the subject's own date / medication schedule date.
  if (item.rootSubjectType == TrackedSubjectType.medicationReminder) {
    return item.medicationNextDueAt ??
        (now != null &&
                item.actualTakenAt == null &&
                item.effectiveMedicationScheduleMode ==
                    MedicationScheduleMode.dailyTimes
            ? item.medicationDueAfter(now)
            : null);
  }
  // Priority 3 is the subject's own date only. Reminder delivery time is
  // an independent concern and must not replace the subject date here.
  return item.occurredAt;
}

/// Returns the minimum absolute distance from [now] among all valid,
/// product-semantic dates/times owned by this root subject.
///
/// Planned and Actual timeline values remain separate candidates. Neither is
/// reinterpreted as Next Follow-up. Root Created and child Recorded timestamps
/// remain independent candidates. The selected display date remains
/// [trackedSubjectHomeDate]; this
/// distance is only the ordering key.
Duration? trackedSubjectHomeSortDistance(
  TimelineItem item, {
  DateTime? now,
  Iterable<TimelineItem> followUps = const <TimelineItem>[],
}) {
  final currentNow = now ?? DateTime.now();
  Duration? nearest;

  void consider(
    DateTime? value,
    bool hasTime, {
    required bool isActual,
    String? timeZoneId,
  }) {
    if (value == null) return;
    final distance = _homeSortCandidateDistance(
      value,
      hasTime,
      currentNow,
      isActual: isActual,
      timeZoneId: timeZoneId,
    );
    if (distance == null) return;
    if (nearest == null || distance < nearest!) nearest = distance;
  }

  // Root Created and Planned are separate candidates; Created is not merely a
  // fallback and never aliases Actual or Next Follow-up.
  consider(item.createdAt, true, isActual: true);
  consider(item.occurredAt, item.occurredAtHasTime,
      isActual: false, timeZoneId: item.timeZoneId);
  consider(item.nextActionAt, item.nextActionAtHasTime,
      isActual: false, timeZoneId: item.timeZoneId);
  if (item.isMedicationConsumptionReminder || item.reminderEnabled) {
    consider(item.reminderAt, item.reminderAtHasTime,
        isActual: false, timeZoneId: item.timeZoneId);
  }

  // Legacy root medication reminders may mirror the latest actual dose.
  consider(item.actualTakenAt, true, isActual: true);

  // Reuse the canonical medication scheduler. Daily-times values are event
  // wall-clock values; interval-based values are elapsed-time instants.
  if (item.rootSubjectType == TrackedSubjectType.medicationReminder) {
    final nextDose = item.medicationNextDueAt ??
        (item.actualTakenAt == null &&
                item.effectiveMedicationScheduleMode ==
                    MedicationScheduleMode.dailyTimes
            ? item.medicationDueAfter(currentNow)
            : null);
    consider(
      nextDose,
      true,
      isActual: false,
      timeZoneId: item.effectiveMedicationScheduleMode ==
              MedicationScheduleMode.dailyTimes
          ? item.timeZoneId
          : null,
    );
  }

  final childEvents = followUps.where((event) => event.parentId == item.id);
  for (final event in childEvents) {
    // A child's Created timestamp is its Recorded time. Keep it independent
    // from that event's Planned and Actual timestamps.
    consider(event.createdAt, true, isActual: true);
    // Every child event keeps its own Planned and Actual timestamps.
    consider(event.plannedAt, event.plannedAtHasTime,
        isActual: false, timeZoneId: event.timeZoneId);
    consider(event.actualAt, event.actualAtHasTime,
        isActual: true, timeZoneId: event.timeZoneId);
    // Legacy active medication reminders mirror the last actual dose here.
    if (event.isMedicationConsumptionReminder) {
      consider(event.actualTakenAt, true, isActual: true);
    }
    if (event.isMedicationConsumptionReminder || event.reminderEnabled) {
      consider(event.reminderAt, event.reminderAtHasTime,
          isActual: false, timeZoneId: event.timeZoneId);
    }
  }

  // Only the latest ordinary follow-up's explicit Next Follow-up remains
  // actionable; an older superseded value must not re-enter the candidate set.
  final latestOrdinaryFollowUp =
      _latestOrdinaryFollowUpForHome(item, followUps);
  consider(
    latestOrdinaryFollowUp?.nextFollowUpAt,
    latestOrdinaryFollowUp?.nextFollowUpAtHasTime ?? true,
    isActual: false,
    timeZoneId: latestOrdinaryFollowUp?.timeZoneId,
  );

  return nearest;
}

Duration? _homeSortCandidateDistance(
  DateTime candidate,
  bool hasTime,
  DateTime now, {
  required bool isActual,
  String? timeZoneId,
}) {
  final zoneId = timeZoneId?.trim();
  if (!hasTime) {
    DateTime candidateDay;
    DateTime nowDay;
    if (zoneId != null && zoneId.isNotEmpty) {
      try {
        final location = tz.getLocation(zoneId);
        final zonedNow = tz.TZDateTime.from(now.toUtc(), location);
        final zonedCandidate =
            isActual ? tz.TZDateTime.from(candidate.toUtc(), location) : null;
        candidateDay = DateTime.utc(
          zonedCandidate?.year ?? candidate.year,
          zonedCandidate?.month ?? candidate.month,
          zonedCandidate?.day ?? candidate.day,
        );
        nowDay = DateTime.utc(zonedNow.year, zonedNow.month, zonedNow.day);
      } on Object {
        // Invalid persisted zones fail closed for this candidate; never guess
        // another zone or silently reinterpret its wall-clock date.
        return null;
      }
    } else {
      final localCandidate = isActual ? candidate.toLocal() : candidate;
      final localNow = now.toLocal();
      candidateDay = DateTime.utc(
        localCandidate.year,
        localCandidate.month,
        localCandidate.day,
      );
      nowDay = DateTime.utc(localNow.year, localNow.month, localNow.day);
    }
    final dayDelta = candidateDay.difference(nowDay).inMicroseconds;
    return Duration(microseconds: dayDelta.abs());
  }

  DateTime candidateInstant;
  if (isActual) {
    candidateInstant = candidate.toUtc();
  } else if (zoneId != null && zoneId.isNotEmpty) {
    try {
      final location = tz.getLocation(zoneId);
      candidateInstant = EventWallClockResolver.resolve(
        location,
        year: candidate.year,
        month: candidate.month,
        day: candidate.day,
        hour: candidate.hour,
        minute: candidate.minute,
        second: candidate.second,
        millisecond: candidate.millisecond,
        microsecond: candidate.microsecond,
      ).toUtc();
    } on Object {
      return null;
    }
  } else {
    candidateInstant = candidate.toUtc();
  }

  final delta = candidateInstant.difference(now.toUtc()).inMicroseconds;
  return Duration(microseconds: delta.abs());
}

/// Stable global Home order by each subject's nearest absolute distance from
/// the current device time. Past and future values are treated symmetrically.
/// Undated subjects form a deterministic tail; equal distances use stable ID.
int compareTrackedSubjectsForHome(
  TimelineItem left,
  TimelineItem right, {
  DateTime? now,
  Map<String, List<TimelineItem>>? followUpsBySubject,
}) {
  final currentNow = now ?? DateTime.now();
  final leftDistance = trackedSubjectHomeSortDistance(
    left,
    now: currentNow,
    followUps: followUpsBySubject?[left.id] ?? const <TimelineItem>[],
  );
  final rightDistance = trackedSubjectHomeSortDistance(
    right,
    now: currentNow,
    followUps: followUpsBySubject?[right.id] ?? const <TimelineItem>[],
  );

  if (leftDistance == null && rightDistance == null) {
    return left.id.compareTo(right.id);
  }
  if (leftDistance == null) return 1;
  if (rightDistance == null) return -1;
  final comparison = leftDistance.compareTo(rightDistance);
  if (comparison != 0) return comparison;
  return left.id.compareTo(right.id);
}

/// Deterministic migration for records written before root subject types existed.
/// Child entries are excluded by [TimelineItem.rootSubjectType].
TrackedSubjectType legacyTrackedSubjectType({
  required TimelineItemType type,
  required TimelineReminderKind reminderKind,
}) =>
    switch (reminderKind) {
      TimelineReminderKind.medicationConsumption =>
        TrackedSubjectType.medicationReminder,
      TimelineReminderKind.general => TrackedSubjectType.reminder,
      _ => trackedSubjectTypeForTimelineItemType(type),
    };
