import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:yadnegar/core/time/event_wall_clock_resolver.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

class AndroidLocalTimelineReminderScheduler
    implements TimelineReminderScheduler, TimelineReminderOccurrencePreview {
  AndroidLocalTimelineReminderScheduler({
    required FlutterLocalNotificationsPlugin notifications,
    required DateTime Function() clock,
    required bool localTimezoneReady,
    Future<bool> Function()? ensureLocalTimezone,
    required TimeOfDay? Function() dateOnlyReminderTime,
  })  : _notifications = notifications,
        _clock = clock,
        _localTimezoneReady = localTimezoneReady,
        _ensureLocalTimezoneCallback = ensureLocalTimezone,
        _dateOnlyReminderTime = dateOnlyReminderTime;

  static const String _payloadPrefix = 'yadnegar:timeline:';
  static const String _channelId = 'timeline_reminders';
  static const String _channelName = 'یادآورهای یادنگار';
  static const String _channelDescription = 'یادآور موارد ثبت‌شده در یادنگار';

  final FlutterLocalNotificationsPlugin _notifications;
  final DateTime Function() _clock;
  bool _localTimezoneReady;
  final Future<bool> Function()? _ensureLocalTimezoneCallback;
  final TimeOfDay? Function() _dateOnlyReminderTime;

  Future<bool> _ensureLocalTimezone() async {
    final ensure = _ensureLocalTimezoneCallback;
    if (ensure == null) return _localTimezoneReady;
    // Refresh on every local-time schedule/reconciliation so a device timezone
    // change is applied without requiring an app restart.
    _localTimezoneReady = await ensure();
    return _localTimezoneReady;
  }

  @override
  TimelineReminderOccurrence? nextOccurrenceFor(TimelineItem item) {
    if (item.isArchived) return null;
    final next = _nextScheduledAt(item);
    if (next == null) return null;
    // _nextScheduledAt resolves date-only reminders through the same
    // configured execution time used by the notification scheduler.
    return TimelineReminderOccurrence(
      scheduledAt: next,
      hasTime: true,
      isResolved: true,
    );
  }

  @override
  Future<TimelineReminderScheduleResult> schedule(TimelineItem item) async {
    final reminderAt = item.reminderAt;
    if (item.isFollowUp &&
        item.reminderKind != TimelineReminderKind.medicationConsumption &&
        item.followUpStatus.isTerminal) {
      await cancel(item.id);
      return TimelineReminderScheduleResult.skippedByStatus;
    }
    if (reminderAt == null) {
      await cancel(item.id);
      return TimelineReminderScheduleResult.skippedPast;
    }

    if (!item.reminderAtHasTime && _dateOnlyReminderTime() == null) {
      await cancel(item.id);
      return TimelineReminderScheduleResult.skippedUnconfigured;
    }

    if (_requiresLocalTimezone(item) && !await _ensureLocalTimezone()) {
      // Keep any previously scheduled reminder until the replacement can be
      // calculated safely.
      throw StateError('Local timezone is required for local reminders.');
    }

    final occurrences = _nextScheduledOccurrences(item);
    if (occurrences.isEmpty) {
      await cancel(item.id);
      return TimelineReminderScheduleResult.skippedPast;
    }

    if (!await _ensurePermission()) {
      return TimelineReminderScheduleResult.permissionDenied;
    }

    for (final occurrence in occurrences) {
      await _scheduleWithoutPermission(
        item,
        scheduledAt: occurrence.scheduledAt,
        payload: occurrence.payload,
        oneOff: occurrence.oneOff,
      );
    }

    // A direct edit can change a split DST-gap schedule back to an ordinary
    // recurrence. Remove only obsolete siblings after every replacement
    // occurrence has been scheduled successfully.
    final retainedPayloads =
        occurrences.map((occurrence) => occurrence.payload).toSet();
    final basePayload = _payloadFor(item.id);
    final pending = await _notifications.pendingNotificationRequests();
    for (final request in pending) {
      final payload = request.payload;
      if ((payload == basePayload ||
              payload?.startsWith('$basePayload:') == true) &&
          !retainedPayloads.contains(payload)) {
        await _notifications.cancel(request.id);
      }
    }
    return TimelineReminderScheduleResult.scheduled;
  }

  @override
  Future<void> cancel(String timelineItemId) async {
    final payload = _payloadFor(timelineItemId);
    final pending = await _notifications.pendingNotificationRequests();
    for (final request in pending) {
      if (request.payload == payload ||
          request.payload?.startsWith('$payload:') == true) {
        await _notifications.cancel(request.id);
      }
    }
  }

  @override
  Future<void> reconcile(Iterable<TimelineItem> items) async {
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final notificationsEnabled = await android?.areNotificationsEnabled();
    if (notificationsEnabled == false) {
      return;
    }

    // Validate and calculate the complete desired set before mutating any
    // pending notification. A timezone/configuration error must not erase the
    // reminders that are already scheduled.
    final allItems = items.toList(growable: false);
    final medicationEntryCounts = <String, int>{};
    for (final item in allItems) {
      if (item.parentId != null && item.isMedicationConsumptionReminder) {
        medicationEntryCounts.update(
          item.parentId!,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }
    final medicationParentsWithEntries = medicationEntryCounts.keys.toSet();
    final ambiguousMedicationParents = medicationEntryCounts.entries
        .where((entry) => entry.value > 1)
        .map((entry) => entry.key)
        .toSet();
    final trackedSubjectsById = <String, TimelineItem>{
      for (final item in allItems)
        if (item.isTrackedSubject) item.id: item,
    };
    final archivedSubjectIds = allItems
        .where((item) => item.isArchived)
        .map((item) => item.id)
        .toSet();
    final medicationParentsWithWrongType =
        medicationParentsWithEntries.where((parentId) {
      final parent = trackedSubjectsById[parentId];
      // A missing parent is an orphaned historical record. Preserve it,
      // but never deliver a medication notification without a valid
      // medication subject owning the entry.
      return parent == null ||
          parent.rootSubjectType != TrackedSubjectType.medicationReminder;
    }).toSet();
    final desired = <({
      TimelineItem item,
      tz.TZDateTime scheduledAt,
      String payload,
      bool oneOff,
    })>[];
    final desiredPayloads = <String>{};
    var timezoneRefreshedForReconciliation = false;
    for (final item in allItems) {
      if (item.isArchived ||
          (item.parentId != null &&
              archivedSubjectIds.contains(item.parentId))) {
        continue;
      }
      if (item.isTrackedSubject &&
          (item.rootSubjectType == TrackedSubjectType.note ||
              item.rootSubjectType == TrackedSubjectType.idea)) {
        continue;
      }
      // Once a medication has a dose entry, that child owns the active
      // notification. The root reminder is only the initial template and
      // must not produce a second notification or re-enable a cleared child.
      if (item.isTrackedSubject &&
          item.rootSubjectType == TrackedSubjectType.medicationReminder &&
          medicationParentsWithEntries.contains(item.id)) {
        continue;
      }
      if (item.isMedicationConsumptionReminder &&
          item.parentId != null &&
          (ambiguousMedicationParents.contains(item.parentId) ||
              medicationParentsWithWrongType.contains(item.parentId))) {
        continue;
      }
      if (item.isFollowUp &&
          item.reminderKind != TimelineReminderKind.medicationConsumption &&
          item.followUpStatus.isTerminal) {
        continue;
      }
      if (item.reminderAt == null) {
        continue;
      }
      if (!item.reminderAtHasTime && _dateOnlyReminderTime() == null) {
        // Do not let an unconfigured date-only item block unrelated reminders.
        continue;
      }
      if (_requiresLocalTimezone(item) && !timezoneRefreshedForReconciliation) {
        if (!await _ensureLocalTimezone()) {
          throw StateError('Local timezone is required for local reminders.');
        }
        timezoneRefreshedForReconciliation = true;
      }
      for (final occurrence in _nextScheduledOccurrences(item)) {
        desired.add((
          item: item,
          scheduledAt: occurrence.scheduledAt,
          payload: occurrence.payload,
          oneOff: occurrence.oneOff,
        ));
        desiredPayloads.add(occurrence.payload);
      }
    }

    // Schedule/update every desired reminder first. With the locked
    // flutter_local_notifications 19.5.0 Android implementation, scheduling
    // with an existing notification ID updates its PendingIntent and cached
    // scheduled notification; do not cancel that ID before the replacement
    // succeeds.
    for (final entry in desired) {
      await _scheduleWithoutPermission(
        entry.item,
        scheduledAt: entry.scheduledAt,
        payload: entry.payload,
        oneOff: entry.oneOff,
      );
    }

    // Only after every desired schedule succeeded, remove stale notifications
    // and duplicate payloads. If scheduling throws above, this cleanup is not
    // reached and the old pending reminders remain available.
    final reconciledPending =
        await _notifications.pendingNotificationRequests();
    final retainedPayloads = <String>{};
    for (final request in reconciledPending) {
      final payload = request.payload;
      if (payload == null || !payload.startsWith(_payloadPrefix)) {
        continue;
      }
      if (!desiredPayloads.contains(payload) ||
          !retainedPayloads.add(payload)) {
        await _notifications.cancel(request.id);
      }
    }
  }

  Future<bool> _ensurePermission() async {
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) {
      return true;
    }

    final enabled = await android.areNotificationsEnabled();
    if (enabled == true) {
      return true;
    }

    final granted = await android.requestNotificationsPermission();
    return granted ?? true;
  }

  // Every legacy reminder is device-local by contract, including one-off
  // timed reminders. Refresh the device zone before resolving any such value.
  // New records carry an explicit IANA zone and never depend on tz.local.
  bool _requiresLocalTimezone(TimelineItem item) {
    if (item.timeZoneId != null) return false;
    if (!item.reminderAtHasTime && _dateOnlyReminderTime() == null) {
      return false;
    }
    return true;
  }

  tz.Location _locationFor(TimelineItem item) {
    final identifier = item.timeZoneId;
    if (identifier == null) return tz.local;
    try {
      return tz.getLocation(identifier);
    } catch (_) {
      throw StateError('Unknown event IANA timezone: $identifier');
    }
  }

  List<
      ({
        tz.TZDateTime scheduledAt,
        String payload,
        bool oneOff,
      })> _nextScheduledOccurrences(TimelineItem item) {
    final scheduledAt = _nextScheduledAt(item);
    if (scheduledAt == null) return const [];

    final basePayload = _payloadFor(item.id);
    if (item.reminderRecurrence == TimelineReminderRecurrence.none) {
      return [
        (scheduledAt: scheduledAt, payload: basePayload, oneOff: true),
      ];
    }

    final reminderAt = item.reminderAt!;
    final isDateOnly = !item.reminderAtHasTime;
    final dateOnlyTime = isDateOnly ? _dateOnlyReminderTime() : null;
    if (isDateOnly && dateOnlyTime == null) return const [];
    // Legacy UTC timestamps represent absolute instants, not floating
    // wall-clock values. Preserve their existing device-local interpretation.
    if (!isDateOnly && item.timeZoneId == null && reminderAt.isUtc) {
      return [
        (scheduledAt: scheduledAt, payload: basePayload, oneOff: false),
      ];
    }

    final hour = dateOnlyTime?.hour ?? reminderAt.hour;
    final minute = dateOnlyTime?.minute ?? reminderAt.minute;
    final second = isDateOnly ? 0 : reminderAt.second;
    final millisecond = isDateOnly ? 0 : reminderAt.millisecond;
    final microsecond = isDateOnly ? 0 : reminderAt.microsecond;
    final anchor = EventWallClockResolver.resolve(
      _locationFor(item),
      year: reminderAt.year,
      month: reminderAt.month,
      day: reminderAt.day,
      hour: hour,
      minute: minute,
      second: second,
      millisecond: millisecond,
      microsecond: microsecond,
    );

    final anchorWasShifted = anchor.year != reminderAt.year ||
        anchor.month != reminderAt.month ||
        anchor.day != reminderAt.day ||
        anchor.hour != hour ||
        anchor.minute != minute ||
        anchor.second != second;
    if (!anchorWasShifted ||
        !anchor
            .isAfter(tz.TZDateTime.from(_clock().toUtc(), anchor.location)) ||
        scheduledAt.millisecondsSinceEpoch != anchor.millisecondsSinceEpoch) {
      return [
        (scheduledAt: scheduledAt, payload: basePayload, oneOff: false),
      ];
    }

    // The plugin persists the wall-clock components for native recurrence.
    // Split a spring-gap first occurrence so only that one alarm shifts
    // (02:30 -> 03:30); later daily/weekly occurrences retain the intended
    // 02:30 instead of being permanently moved to 03:30.
    final intervalDays =
        item.reminderRecurrence == TimelineReminderRecurrence.daily ? 1 : 7;
    final nextDate = DateTime.utc(
      reminderAt.year,
      reminderAt.month,
      reminderAt.day + intervalDays,
    );
    final recurring = EventWallClockResolver.resolve(
      anchor.location,
      year: nextDate.year,
      month: nextDate.month,
      day: nextDate.day,
      hour: hour,
      minute: minute,
      second: second,
      millisecond: millisecond,
      microsecond: microsecond,
    );
    return [
      (
        scheduledAt: anchor,
        payload: '$basePayload:dst-first',
        oneOff: true,
      ),
      (
        scheduledAt: recurring,
        payload: '$basePayload:recurring',
        oneOff: false,
      ),
    ];
  }

  tz.TZDateTime? _nextScheduledAt(TimelineItem item) {
    final reminderAt = item.reminderAt;
    if (reminderAt == null) return null;

    final location = _locationFor(item);
    final hasEventZone = item.timeZoneId != null;
    final isDateOnly = !item.reminderAtHasTime;
    final dateOnlyTime = isDateOnly ? _dateOnlyReminderTime() : null;
    // An unset preference means "do not schedule date-only reminders". This
    // deliberately avoids inventing midnight and lets reconciliation remove
    // any stale notification without blocking unrelated reminders.
    if (isDateOnly && dateOnlyTime == null) return null;
    if (isDateOnly && !hasEventZone && !_localTimezoneReady) {
      throw StateError('Local timezone is required for date-only reminders.');
    }

    if (item.reminderRecurrence == TimelineReminderRecurrence.none) {
      if (isDateOnly) {
        final now = tz.TZDateTime.from(_clock().toUtc(), location);
        final candidate = EventWallClockResolver.resolve(
          location,
          year: reminderAt.year,
          month: reminderAt.month,
          day: reminderAt.day,
          hour: dateOnlyTime!.hour,
          minute: dateOnlyTime.minute,
        );
        return candidate.isAfter(now) ? candidate : null;
      }
      if (!hasEventZone) {
        // Legacy records retain their historical interpretation: a naive
        // timestamp is resolved in the device zone active when it is loaded.
        if (!reminderAt.isAfter(_clock())) return null;
        return tz.TZDateTime.from(reminderAt.toUtc(), tz.UTC);
      }
      final now = tz.TZDateTime.from(_clock().toUtc(), location);
      final candidate = EventWallClockResolver.resolve(
        location,
        year: reminderAt.year,
        month: reminderAt.month,
        day: reminderAt.day,
        hour: reminderAt.hour,
        minute: reminderAt.minute,
        second: reminderAt.second,
        millisecond: reminderAt.millisecond,
        microsecond: reminderAt.microsecond,
      );
      return candidate.isAfter(now) ? candidate : null;
    }

    if (!hasEventZone && !_localTimezoneReady) return null;
    final now = tz.TZDateTime.from(_clock().toUtc(), location);
    final anchor = isDateOnly
        ? EventWallClockResolver.resolve(
            location,
            year: reminderAt.year,
            month: reminderAt.month,
            day: reminderAt.day,
            hour: dateOnlyTime!.hour,
            minute: dateOnlyTime.minute,
          )
        : hasEventZone || !reminderAt.isUtc
            ? EventWallClockResolver.resolve(
                location,
                year: reminderAt.year,
                month: reminderAt.month,
                day: reminderAt.day,
                hour: reminderAt.hour,
                minute: reminderAt.minute,
                second: reminderAt.second,
                millisecond: reminderAt.millisecond,
                microsecond: reminderAt.microsecond,
              )
            : tz.TZDateTime.from(reminderAt, location);

    switch (item.reminderRecurrence) {
      case TimelineReminderRecurrence.none:
        return null;
      case TimelineReminderRecurrence.daily:
        // Preserve the selected start date for the first daily occurrence.
        if (anchor.isAfter(now)) return anchor;
        var candidate = EventWallClockResolver.resolve(
          location,
          year: now.year,
          month: now.month,
          day: now.day,
          hour: anchor.hour,
          minute: anchor.minute,
          second: anchor.second,
          millisecond: anchor.millisecond,
          microsecond: anchor.microsecond,
        );
        if (!candidate.isAfter(now)) {
          candidate = EventWallClockResolver.resolve(
            location,
            year: now.year,
            month: now.month,
            day: now.day + 1,
            hour: anchor.hour,
            minute: anchor.minute,
            second: anchor.second,
            millisecond: anchor.millisecond,
            microsecond: anchor.microsecond,
          );
        }
        return candidate;
      case TimelineReminderRecurrence.weekly:
        // Preserve the selected start date for the first weekly occurrence.
        if (anchor.isAfter(now)) return anchor;
        var daysUntil = (anchor.weekday - now.weekday) % DateTime.daysPerWeek;
        var candidate = EventWallClockResolver.resolve(
          location,
          year: now.year,
          month: now.month,
          day: now.day + daysUntil,
          hour: anchor.hour,
          minute: anchor.minute,
          second: anchor.second,
          millisecond: anchor.millisecond,
          microsecond: anchor.microsecond,
        );
        if (!candidate.isAfter(now)) {
          daysUntil += DateTime.daysPerWeek;
          candidate = EventWallClockResolver.resolve(
            location,
            year: now.year,
            month: now.month,
            day: now.day + daysUntil,
            hour: anchor.hour,
            minute: anchor.minute,
            second: anchor.second,
            millisecond: anchor.millisecond,
            microsecond: anchor.microsecond,
          );
        }
        return candidate;
    }
  }

  Future<void> _scheduleWithoutPermission(
    TimelineItem item, {
    required tz.TZDateTime scheduledAt,
    String? payload,
    bool oneOff = false,
  }) async {
    final pending = await _notifications.pendingNotificationRequests();
    final notificationPayload = payload ?? _payloadFor(item.id);
    int? existingId;
    final usedIds = <int>{};

    for (final request in pending) {
      if (request.payload == notificationPayload) {
        existingId ??= request.id;
      } else {
        usedIds.add(request.id);
      }
    }

    // Reusing the existing ID is an update in flutter_local_notifications
    // 19.5.0 on Android (PendingIntent.FLAG_UPDATE_CURRENT). Cancelling first
    // would lose the old reminder if zonedSchedule fails.
    final stableIdentity = notificationPayload == _payloadFor(item.id)
        ? item.id
        : notificationPayload;
    final notificationId =
        existingId ?? _allocateNotificationId(stableIdentity, usedIds);

    await _notifications.zonedSchedule(
      notificationId,
      'یادآور یادنگار',
      item.text,
      scheduledAt,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents:
          oneOff ? null : _matchDateTimeComponents(item.reminderRecurrence),
      payload: notificationPayload,
    );
  }

  DateTimeComponents? _matchDateTimeComponents(
    TimelineReminderRecurrence recurrence,
  ) {
    return switch (recurrence) {
      TimelineReminderRecurrence.none => null,
      TimelineReminderRecurrence.daily => DateTimeComponents.time,
      TimelineReminderRecurrence.weekly => DateTimeComponents.dayOfWeekAndTime,
    };
  }

  int _allocateNotificationId(String timelineItemId, Set<int> usedIds) {
    var candidate = _stableId(timelineItemId);
    while (usedIds.contains(candidate)) {
      candidate = candidate == 0x7fffffff ? 1 : candidate + 1;
    }
    return candidate;
  }

  int _stableId(String value) {
    var hash = 0x811c9dc5;
    for (final codeUnit in value.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  String _payloadFor(String timelineItemId) => '$_payloadPrefix$timelineItemId';
}
