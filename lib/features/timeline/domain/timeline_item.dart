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
  open,
  waitingForResponse,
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
    TimelineReminderRecurrence reminderRecurrence =
        TimelineReminderRecurrence.none,
    this.reminderKind = TimelineReminderKind.standard,
    this.followUpStatus = TimelineFollowUpStatus.open,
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
    this.actualTakenAt,
    this.archivedAt,
    this.medicationConsumptionHistory = const <MedicationConsumptionRecord>[],
  }) : reminderRecurrence = reminderAt == null
            ? TimelineReminderRecurrence.none
            : reminderRecurrence;

  final String id;
  final TimelineItemType type;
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
  final TimelineReminderRecurrence reminderRecurrence;
  final TimelineReminderKind reminderKind;
  final TimelineFollowUpStatus followUpStatus;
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
        reminderRecurrence: reminderRecurrence,
        reminderKind: reminderKind,
        followUpStatus: followUpStatus,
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
        actualTakenAt: actualTakenAt,
        archivedAt: value?.toUtc(),
        medicationConsumptionHistory: medicationConsumptionHistory,
      );

  /// Returns a copy with the event's planned wall-clock timezone identity.
  TimelineItem withTimeZoneId(String? value) => TimelineItem(
        id: id,
        type: type,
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
        reminderRecurrence: reminderRecurrence,
        reminderKind: reminderKind,
        followUpStatus: followUpStatus,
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
    if (planned != null) {
      final plannedInstant = _eventDateTimeAsInstant(
        planned,
        timeZoneId: timeZoneId,
        hasTime: true,
        isInstant: planned.isUtc,
      );
      if (plannedInstant != null &&
          plannedInstant.isAfter(actual.toUtc())) {
        return planned;
      }
    }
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

    if (timeZoneId == null) {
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

    try {
      final location = tz.getLocation(timeZoneId!);
      final localAnchor = tz.TZDateTime.from(anchor.toUtc(), location);
      for (final minute in times) {
        final candidate = EventWallClockResolver.resolve(
          location,
          year: localAnchor.year,
          month: localAnchor.month,
          day: localAnchor.day,
          hour: minute ~/ 60,
          minute: minute % 60,
        );
        if (candidate.toUtc().isAfter(referenceAt.toUtc())) return candidate;
      }
      final first = times.first;
      final nextDate = DateTime.utc(
        localAnchor.year,
        localAnchor.month,
        localAnchor.day + 1,
      );
      return EventWallClockResolver.resolve(
        location,
        year: nextDate.year,
        month: nextDate.month,
        day: nextDate.day,
        hour: first ~/ 60,
        minute: first % 60,
      );
    } catch (_) {
      // An invalid persisted IANA zone must not be silently reinterpreted in
      // the phone's unrelated current time zone.
      return null;
    }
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
    !event.isMedicationConsumptionReminder && !event.isGeneralReminder;

DateTime? _eventDateTimeAsInstant(
  DateTime value, {
  required String? timeZoneId,
  required bool hasTime,
  required bool isInstant,
}) {
  if (isInstant || timeZoneId == null) return value.toUtc();
  try {
    final location = tz.getLocation(timeZoneId);
    return EventWallClockResolver.resolve(
      location,
      year: value.year,
      month: value.month,
      day: value.day,
      hour: hasTime ? value.hour : 0,
      minute: hasTime ? value.minute : 0,
      second: hasTime ? value.second : 0,
      millisecond: hasTime ? value.millisecond : 0,
      microsecond: hasTime ? value.microsecond : 0,
    ).toUtc();
  } catch (_) {
    // Preserve deterministic wall-clock ordering without guessing an offset.
    return DateTime.utc(
      value.year,
      value.month,
      value.day,
      hasTime ? value.hour : 0,
      hasTime ? value.minute : 0,
      hasTime ? value.second : 0,
      hasTime ? value.millisecond : 0,
      hasTime ? value.microsecond : 0,
    );
  }
}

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
    final eventAt = event.actualAt;
    final latestAt = latest?.actualAt;
    final eventInstant = eventAt == null
        ? null
        : _eventDateTimeAsInstant(
            eventAt,
            timeZoneId: event.timeZoneId,
            hasTime: event.actualAtHasTime,
            isInstant: event.actualAtHasTime,
          );
    final latestInstant = latestAt == null
        ? null
        : _eventDateTimeAsInstant(
            latestAt,
            timeZoneId: latest!.timeZoneId,
            hasTime: latest.actualAtHasTime,
            isInstant: latest.actualAtHasTime,
          );
    if (latest == null ||
        (eventInstant != null &&
            latestInstant != null &&
            eventInstant.isAfter(latestInstant))) {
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
    final actualInstant = _eventDateTimeAsInstant(
      actualAt,
      timeZoneId: event.timeZoneId,
      hasTime: event.actualAtHasTime,
      isInstant: event.actualAtHasTime,
    );
    final latestInstant = latest == null || latestAt == null
        ? null
        : _eventDateTimeAsInstant(
            latestAt,
            timeZoneId: latest.timeZoneId,
            hasTime: latest.actualAtHasTime,
            isInstant: latest.actualAtHasTime,
          );
    if (latest == null ||
        (actualInstant != null &&
            latestInstant != null &&
            actualInstant.isAfter(latestInstant))) {
      latest = event;
      latestAt = actualAt;
    }
  }
  return latest;
}

typedef _TrackedSubjectHomeDateSelection = ({
  DateTime? value,
  bool hasTime,
  bool isInstant,
  String? timeZoneId,
});

_TrackedSubjectHomeDateSelection _selectTrackedSubjectHomeDate(
  TimelineItem item, {
  DateTime? now,
  Iterable<TimelineItem> followUps = const <TimelineItem>[],
}) {
  // Priority 1: the latest actual follow-up or independent consumption event.
  final actualFollowUps = followUps.where((event) => event.actualAt != null);
  final latestEvent = latestTrackedSubjectHomeActivity(
    actualFollowUps,
    parentId: item.id,
  );
  if (latestEvent != null) {
    final actual = latestEvent.actualAt!;
    return (
      value: actual,
      hasTime: latestEvent.actualAtHasTime,
      isInstant: latestEvent.actualAtHasTime,
      timeZoneId: latestEvent.timeZoneId ?? item.timeZoneId,
    );
  }

  // Priority 2: the explicitly planned next action. Do not inspect lower
  // priorities when this value exists.
  final nextAction = item.nextActionAt;
  if (nextAction != null) {
    return (
      value: nextAction,
      hasTime: item.nextActionAtHasTime,
      isInstant: item.nextActionAtHasTime && nextAction.isUtc,
      timeZoneId: item.timeZoneId,
    );
  }

  // Priority 3: medication's next planned dose, then the subject date.
  if (item.rootSubjectType == TrackedSubjectType.medicationReminder) {
    final due = item.medicationNextDueAt ??
        (now != null &&
                item.actualTakenAt == null &&
                item.effectiveMedicationScheduleMode ==
                    MedicationScheduleMode.dailyTimes
            ? item.medicationDueAfter(now)
            : null);
    if (due != null) {
      return (
        value: due,
        hasTime: true,
        isInstant: due.isUtc,
        timeZoneId: item.timeZoneId,
      );
    }
  }

  final subjectDate = item.occurredAt;
  if (subjectDate != null) {
    return (
      value: subjectDate,
      hasTime: item.occurredAtHasTime,
      isInstant: item.occurredAtHasTime && subjectDate.isUtc,
      timeZoneId: item.timeZoneId,
    );
  }

  return (
    value: null,
    hasTime: false,
    isInstant: false,
    timeZoneId: item.timeZoneId,
  );
}

bool trackedSubjectHomeDateHasTime(
  TimelineItem item, {
  DateTime? now,
  Iterable<TimelineItem> followUps = const <TimelineItem>[],
}) =>
    _selectTrackedSubjectHomeDate(
      item,
      now: now,
      followUps: followUps,
    ).hasTime;

DateTime? trackedSubjectHomeDate(
  TimelineItem item, {
  DateTime? now,
  Iterable<TimelineItem> followUps = const <TimelineItem>[],
}) =>
    _selectTrackedSubjectHomeDate(
      item,
      now: now,
      followUps: followUps,
    ).value;

/// Stable ascending order by each subject's effective date. The selected
/// priority date wins; creation date is used only when no higher-priority date
/// exists. Lower priorities are never consulted when a higher one is present.
int compareTrackedSubjectsForHome(
  TimelineItem left,
  TimelineItem right, {
  DateTime? now,
  Map<String, List<TimelineItem>>? followUpsBySubject,
}) {
  final leftSelection = _selectTrackedSubjectHomeDate(
    left,
    now: now,
    followUps: followUpsBySubject?[left.id] ?? const <TimelineItem>[],
  );
  final rightSelection = _selectTrackedSubjectHomeDate(
    right,
    now: now,
    followUps: followUpsBySubject?[right.id] ?? const <TimelineItem>[],
  );
  final leftEffectiveDate = leftSelection.value == null
      ? left.createdAt.toUtc()
      : _eventDateTimeAsInstant(
          leftSelection.value!,
          timeZoneId: leftSelection.timeZoneId,
          hasTime: leftSelection.hasTime,
          isInstant: leftSelection.isInstant,
        )!;
  final rightEffectiveDate = rightSelection.value == null
      ? right.createdAt.toUtc()
      : _eventDateTimeAsInstant(
          rightSelection.value!,
          timeZoneId: rightSelection.timeZoneId,
          hasTime: rightSelection.hasTime,
          isInstant: rightSelection.isInstant,
        )!;
  final comparison = leftEffectiveDate.compareTo(rightEffectiveDate);
  if (comparison != 0) return comparison;
  return left.id.compareTo(right.id);
}

/// Deterministic migration for records written before root subject types existed.
/// Child entries are excluded by [TimelineItem.rootSubjectType].
TrackedSubjectType legacyTrackedSubjectType({
  required TimelineItemType type,
  required TimelineReminderKind reminderKind,
}) {
  if (reminderKind == TimelineReminderKind.medicationConsumption) {
    return TrackedSubjectType.medicationReminder;
  }
  if (reminderKind == TimelineReminderKind.general) {
    return TrackedSubjectType.reminder;
  }
  return trackedSubjectTypeForTimelineItemType(type);
}
