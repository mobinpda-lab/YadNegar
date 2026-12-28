import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  group('TimelineItem', () {
    test('uses createdAt when occurredAt is absent', () {
      final createdAt = DateTime(2026, 8, 26, 12, 30);
      final item = TimelineItem(
        id: 'note-1',
        type: TimelineItemType.note,
        text: 'یادداشت روزانه',
        createdAt: createdAt,
      );

      expect(item.timelineAt, createdAt);
    });

    test('uses occurredAt as the effective timeline time when present', () {
      final createdAt = DateTime(2026, 8, 26, 12, 30);
      final occurredAt = DateTime(2026, 8, 25, 9);
      final item = TimelineItem(
        id: 'event-1',
        type: TimelineItemType.event,
        text: 'رویداد',
        createdAt: createdAt,
        occurredAt: occurredAt,
      );

      expect(item.timelineAt, occurredAt);
    });

    test(
        'uses actual consumption time for a medication entry in the global timeline',
        () {
      final createdAt = DateTime(2026, 12, 11, 8);
      final takenAt = DateTime(2026, 12, 11, 9, 15);
      final item = TimelineItem(
        id: 'med-timeline-actual',
        type: TimelineItemType.activity,
        text: 'مصرف کردم',
        createdAt: createdAt,
        reminderKind: TimelineReminderKind.medicationConsumption,
        scheduledAt: DateTime(2026, 12, 11, 17),
        actualTakenAt: takenAt,
      );

      expect(item.timelineAt, takenAt);
    });

    test('uses planned dose time for a medication reminder not yet consumed',
        () {
      final createdAt = DateTime(2026, 12, 11, 8);
      final scheduledAt = DateTime(2026, 12, 11, 17);
      final item = TimelineItem(
        id: 'med-timeline-planned',
        type: TimelineItemType.activity,
        text: 'مصرف کردم',
        createdAt: createdAt,
        reminderKind: TimelineReminderKind.medicationConsumption,
        scheduledAt: scheduledAt,
        actualTakenAt: null,
      );

      expect(item.timelineAt, scheduledAt);
    });

    test(
        'maps legacy root subject types deterministically without conflating child entries',
        () {
      expect(
        legacyTrackedSubjectType(
            type: TimelineItemType.note,
            reminderKind: TimelineReminderKind.standard),
        TrackedSubjectType.note,
      );
      expect(
        legacyTrackedSubjectType(
            type: TimelineItemType.event,
            reminderKind: TimelineReminderKind.standard),
        TrackedSubjectType.eventMeeting,
      );
      expect(
        legacyTrackedSubjectType(
            type: TimelineItemType.call,
            reminderKind: TimelineReminderKind.standard),
        TrackedSubjectType.contact,
      );
      expect(
        legacyTrackedSubjectType(
            type: TimelineItemType.idea,
            reminderKind: TimelineReminderKind.standard),
        TrackedSubjectType.idea,
      );
      expect(
        legacyTrackedSubjectType(
            type: TimelineItemType.activity,
            reminderKind: TimelineReminderKind.standard),
        TrackedSubjectType.followUp,
      );
      expect(
        legacyTrackedSubjectType(
            type: TimelineItemType.activity,
            reminderKind: TimelineReminderKind.general),
        TrackedSubjectType.reminder,
      );
      expect(
        legacyTrackedSubjectType(
            type: TimelineItemType.activity,
            reminderKind: TimelineReminderKind.medicationConsumption),
        TrackedSubjectType.medicationReminder,
      );
      final child = TimelineItem(
        id: 'child',
        parentId: 'root',
        type: TimelineItemType.activity,
        text: 'پیگیری',
        createdAt: DateTime.utc(2026, 8, 26),
        reminderKind: TimelineReminderKind.medicationConsumption,
      );
      expect(child.rootSubjectType, isNull);
    });

    test(
        'explicit root subject type takes precedence over legacy entry metadata',
        () {
      final item = TimelineItem(
        id: 'root',
        type: TimelineItemType.activity,
        text: 'موضوع',
        createdAt: DateTime.utc(2026, 8, 26),
        subjectType: TrackedSubjectType.contact,
      );
      expect(item.rootSubjectType, TrackedSubjectType.contact);
    });

    test(
        'computes fixed-interval and daily-clock medication due times independently',
        () {
      final takenAt = DateTime(2026, 12, 11, 9, 30);
      final fixed = TimelineItem(
        id: 'fixed',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: takenAt,
        actualTakenAt: takenAt,
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      );
      expect(fixed.medicationNextDueAt, DateTime(2026, 12, 11, 17, 30));

      final daily = TimelineItem(
        id: 'daily',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: takenAt,
        actualTakenAt: takenAt,
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const [8 * 60, 14 * 60, 22 * 60],
      );
      expect(daily.medicationNextDueAt, DateTime(2026, 12, 11, 14));

      final afterLast = TimelineItem(
        id: 'daily-late',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: DateTime(2026, 12, 11, 23),
        actualTakenAt: DateTime(2026, 12, 11, 23),
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const [8 * 60, 14 * 60, 22 * 60],
      );
      expect(afterLast.medicationNextDueAt, DateTime(2026, 12, 12, 8));

      final utcLate = DateTime.utc(2026, 12, 11, 23);
      final dailyUtc = TimelineItem(
        id: 'daily-utc',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: utcLate,
        actualTakenAt: utcLate,
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const [8 * 60, 14 * 60, 22 * 60],
      );
      expect(dailyUtc.medicationNextDueAt, DateTime(2026, 12, 12, 8));
      expect(dailyUtc.medicationNextDueAt!.isUtc, isFalse);
    });


    test('daily medication times resolve in the persisted IANA event zone', () {
      final summer = TimelineItem(
        id: 'berlin-summer-medication',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: DateTime.utc(2027, 6, 1),
        actualTakenAt: DateTime.utc(2027, 6, 1, 6, 30),
        timeZoneId: 'Europe/Berlin',
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const [9 * 60, 13 * 60],
      );
      expect(
        summer.medicationNextDueAt!.toUtc(),
        DateTime.utc(2027, 6, 1, 7),
      );

      final springGap = TimelineItem(
        id: 'berlin-spring-gap-medication',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: DateTime.utc(2027, 3, 28),
        actualTakenAt: DateTime.utc(2027, 3, 28),
        timeZoneId: 'Europe/Berlin',
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const [2 * 60 + 30],
      );
      expect(springGap.medicationNextDueAt!.hour, 3);
      expect(springGap.medicationNextDueAt!.minute, 30);
      expect(
        springGap.medicationNextDueAt!.toUtc(),
        DateTime.utc(2027, 3, 28, 1, 30),
      );

      final afterGapOccurrence = TimelineItem(
        id: 'berlin-after-gap-medication',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: DateTime.utc(2027, 3, 28, 2),
        actualTakenAt: DateTime.utc(2027, 3, 28, 2),
        timeZoneId: 'Europe/Berlin',
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const [2 * 60 + 30],
      );
      expect(afterGapOccurrence.medicationNextDueAt!.day, 29);
      expect(afterGapOccurrence.medicationNextDueAt!.hour, 2);
      expect(afterGapOccurrence.medicationNextDueAt!.minute, 30);
    });

    test('parses Persian and Arabic medication amounts', () {
      expect(parseMedicationAmount('۲٫۵'), 2.5);
      expect(parseMedicationAmount('١٢'), 12);
      expect(parseMedicationAmount('1,75'), 1.75);
      expect(parseMedicationAmount(''), isNull);
    });

    test('maps every root subject type to its own default child entry behavior',
        () {
      expect(TrackedSubjectType.followUp.defaultEntryType,
          TimelineItemType.activity);
      expect(TrackedSubjectType.followUp.defaultReminderKind,
          TimelineReminderKind.standard);
      expect(TrackedSubjectType.medicationReminder.defaultEntryType,
          TimelineItemType.activity);
      expect(TrackedSubjectType.medicationReminder.defaultReminderKind,
          TimelineReminderKind.medicationConsumption);
      expect(TrackedSubjectType.note.defaultEntryType, TimelineItemType.note);
      expect(TrackedSubjectType.note.defaultReminderKind,
          TimelineReminderKind.standard);
      expect(TrackedSubjectType.reminder.defaultEntryType,
          TimelineItemType.activity);
      expect(TrackedSubjectType.reminder.defaultReminderKind,
          TimelineReminderKind.general);
      expect(
          TrackedSubjectType.contact.defaultEntryType, TimelineItemType.call);
      expect(TrackedSubjectType.eventMeeting.defaultEntryType,
          TimelineItemType.event);
      expect(TrackedSubjectType.idea.defaultEntryType, TimelineItemType.idea);
    });

    test(
        'does not treat a notification reminder as the scheduled medication dose',
        () {
      final item = TimelineItem(
        id: 'scheduled-vs-reminder',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: DateTime(2026, 12, 11, 8),
        reminderAt: DateTime(2026, 12, 11, 10),
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const [480, 840, 1320],
      );
      expect(item.medicationNextDueAt, isNull);
    });

    test('supports the initial shared timeline item types', () {
      expect(
        TimelineItemType.values,
        containsAll(<TimelineItemType>[
          TimelineItemType.note,
          TimelineItemType.event,
          TimelineItemType.call,
          TimelineItemType.idea,
          TimelineItemType.activity,
        ]),
      );
    });

    test('fixed-from-first keeps the original actual-consumption cadence', () {
      final firstTaken = DateTime(2026, 12, 11, 8, 37);
      final lateTaken = DateTime(2026, 12, 11, 17);
      final fixed = TimelineItem(
        id: 'fixed-from-first',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: firstTaken,
        actualTakenAt: lateTaken,
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.fixedFromFirstConsumption,
        medicationScheduleAnchorAt: firstTaken,
      );

      expect(fixed.medicationNextDueAt, DateTime(2026, 12, 12, 0, 37));
      expect(
        fixed.medicationDueAfter(DateTime(2026, 12, 11, 15)),
        DateTime(2026, 12, 11, 16, 37),
      );
    });

    test('explicit schedule edits retain the persisted next planned time', () {
      final anchor = DateTime(2026, 12, 11, 8, 37);
      final actual = DateTime(2026, 12, 11, 17);
      final fixed = TimelineItem(
        id: 'fixed-first-edited',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: anchor,
        actualTakenAt: actual,
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.fixedFromFirstConsumption,
        medicationScheduleAnchorAt: anchor,
        scheduledAt: DateTime(2026, 12, 12, 8, 37),
      );
      expect(fixed.medicationNextDueAt, DateTime(2026, 12, 12, 8, 37));

      final daily = TimelineItem(
        id: 'daily-edited',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: anchor,
        actualTakenAt: DateTime(2026, 12, 11, 9),
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const [480, 840, 1320],
        scheduledAt: DateTime(2026, 12, 11, 22),
      );
      expect(daily.medicationNextDueAt, DateTime(2026, 12, 11, 22));
    });

    test('floating schedule uses the latest actual consumption', () {
      final taken = DateTime(2026, 12, 11, 17);
      final floating = TimelineItem(
        id: 'floating',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: taken,
        actualTakenAt: taken,
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.floatingFromLastConsumption,
      );
      expect(floating.medicationNextDueAt, DateTime(2026, 12, 12, 1));
    });
  });

  test('normalizes newly created archive timestamps to UTC instants', () {
    final archivedAt = DateTime(2026, 12, 27, 10, 30);
    final item = TimelineItem(
      id: 'archive-instant',
      type: TimelineItemType.note,
      text: 'موضوع',
      createdAt: DateTime(2026, 12, 27, 8),
    );

    final archived = item.withArchiveState(archivedAt);

    expect(archived.archivedAt, archivedAt.toUtc());
    expect(archived.archivedAt!.isUtc, isTrue);
    expect(archived.archivedAt!.toLocal(), archivedAt);
  });
}
