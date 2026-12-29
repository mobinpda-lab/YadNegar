import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  final now = DateTime(2026, 12, 19, 8);

  TimelineItem ordinary({
    required String id,
    DateTime? createdAt,
    DateTime? occurredAt,
    DateTime? reminderAt,
    DateTime? nextActionAt,
    bool occurredAtHasTime = true,
    bool reminderAtHasTime = true,
    bool nextActionAtHasTime = true,
  }) =>
      TimelineItem(
        id: id,
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: id,
        createdAt: createdAt ?? now.subtract(const Duration(days: 30)),
        occurredAt: occurredAt,
        occurredAtHasTime: occurredAtHasTime,
        reminderAt: reminderAt,
        reminderAtHasTime: reminderAtHasTime,
        nextActionAt: nextActionAt,
        nextActionAtHasTime: nextActionAtHasTime,
      );

  TimelineItem medication({
    required String id,
    required MedicationScheduleMode mode,
    required DateTime actualAt,
    Duration? interval,
    List<int> times = const <int>[],
  }) =>
      TimelineItem(
        id: id,
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        text: id,
        createdAt: now.subtract(const Duration(days: 30)),
        actualTakenAt: actualAt,
        medicationScheduleMode: mode,
        medicationInterval: interval,
        medicationDailyTimesMinutes: times,
      );

  test(
      'ordinary subjects use only their own date and keep reminder-only dates unknown',
      () {
    expect(
      trackedSubjectHomeDate(ordinary(
        id: 'earlier',
        occurredAt: now.add(const Duration(days: 3)),
        reminderAt: now.add(const Duration(days: 1)),
      )),
      now.add(const Duration(days: 3)),
    );
    expect(
      trackedSubjectHomeDate(ordinary(
        id: 'occurred-only',
        occurredAt: now.add(const Duration(days: 2)),
      )),
      now.add(const Duration(days: 2)),
    );
    expect(
      trackedSubjectHomeDate(ordinary(
        id: 'reminder-only',
        reminderAt: now.add(const Duration(days: 1)),
      )),
      isNull,
    );
    expect(trackedSubjectHomeDate(ordinary(id: 'undated')), isNull);
  });

  test(
      'medication Home date uses only the canonical next scheduled consumption',
      () {
    final nextDose = now.add(const Duration(hours: 8));
    final reminder = now.add(const Duration(hours: 2));
    final subjectDate = now.add(const Duration(hours: 1));
    final item = TimelineItem(
      id: 'medication-earliest-date',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      text: 'دارو',
      createdAt: now,
      occurredAt: subjectDate,
      reminderAt: reminder,
      actualTakenAt: now,
      scheduledAt: nextDose,
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      medicationInterval: const Duration(hours: 8),
    );
    expect(trackedSubjectHomeDate(item), nextDose);

    final noSubjectDate = TimelineItem(
      id: 'medication-reminder-earlier',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      text: 'دارو',
      createdAt: now,
      reminderAt: reminder,
      actualTakenAt: now,
      scheduledAt: nextDose,
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      medicationInterval: const Duration(hours: 8),
    );
    expect(trackedSubjectHomeDate(noSubjectDate), nextDose);
  });

  test(
      'latest medication Home entry supports independent events and legacy history',
      () {
    final actualAt = now.add(const Duration(hours: 2));
    final legacy = TimelineItem(
      id: 'legacy-dose',
      parentId: 'medication',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: now,
      reminderKind: TimelineReminderKind.medicationConsumption,
      actualTakenAt: now,
    );
    final independent = TimelineItem(
      id: 'independent-dose',
      parentId: 'medication',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: actualAt,
      occurredAt: actualAt,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      actualTakenAt: actualAt,
    );

    expect(latestMedicationConsumptionEntry([legacy]), same(legacy));
    expect(latestMedicationConsumptionEntry([legacy, independent]),
        same(independent));

    final activeReminder = TimelineItem(
      id: 'active-reminder',
      parentId: 'medication',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: actualAt,
      reminderKind: TimelineReminderKind.medicationConsumption,
      actualTakenAt: actualAt,
      scheduledAt: actualAt.add(const Duration(hours: 8)),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: actualAt,
    );
    // Equal timestamps must still prefer the independent event, not the
    // active reminder's next scheduled time.
    expect(
      latestMedicationConsumptionEntry([activeReminder, independent]),
      same(independent),
    );
  });

  test(
      'Home sort uses latest actual follow-up or consumption before all lower priorities',
      () {
    final subject = ordinary(
      id: 'subject',
      occurredAt: now.subtract(const Duration(days: 4)),
      reminderAt: now.subtract(const Duration(days: 3)),
    );
    final followUp = TimelineItem(
      id: 'follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری',
      createdAt: now.add(const Duration(days: 2)),
      occurredAt: now.add(const Duration(days: 2)),
    );
    expect(
      trackedSubjectHomeDate(subject, followUps: [followUp]),
      followUp.timelineAt,
    );
  });

  test('latest follow-up next time precedes root next action and topic date',
      () {
    final rootNextAction = now.add(const Duration(days: 6));
    final followUpNext = now.add(const Duration(days: 2));
    final subject = ordinary(
      id: 'follow-up-next-priority',
      occurredAt: now.add(const Duration(days: 9)),
      nextActionAt: rootNextAction,
    );
    final latestFollowUp = TimelineItem(
      id: 'latest-waiting-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'منتظر پاسخ',
      createdAt: now.add(const Duration(hours: 1)),
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      responseTarget: 'مشتری',
      nextFollowUpAt: followUpNext,
    );

    expect(
      trackedSubjectHomeDate(subject, followUps: [latestFollowUp]),
      followUpNext,
    );
  });

  test(
      'a newer follow-up without next time prevents using a stale older next time',
      () {
    final rootNextAction = now.add(const Duration(days: 6));
    final subject = ordinary(
      id: 'stale-follow-up-next',
      nextActionAt: rootNextAction,
      occurredAt: now.add(const Duration(days: 9)),
    );
    final olderWaiting = TimelineItem(
      id: 'older-waiting',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'منتظر پاسخ',
      createdAt: now,
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      responseTarget: 'مشتری',
      nextFollowUpAt: now.add(const Duration(days: 2)),
    );
    final latestInProgress = TimelineItem(
      id: 'latest-in-progress',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'در جریان',
      createdAt: now.add(const Duration(days: 1)),
      followUpStatus: TimelineFollowUpStatus.open,
    );

    expect(
      trackedSubjectHomeDate(
        subject,
        followUps: [olderWaiting, latestInProgress],
      ),
      rootNextAction,
    );
  });

  test(
      'an undated follow-up uses Recorded time only and falls through to Next Action',
      () {
    final nextAction = now.add(const Duration(days: 2));
    final subject = ordinary(
      id: 'undated-follow-up-owner',
      nextActionAt: nextAction,
    );
    final undatedFollowUp = TimelineItem(
      id: 'undated-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری بدون زمان وقوع',
      createdAt: now.add(const Duration(days: 8)),
      occurredAt: null,
    );

    expect(
      undatedFollowUp.actualAt,
      isNull,
      reason: 'createdAt is Recorded time, not the event Actual time.',
    );
    expect(
      trackedSubjectHomeDate(subject, followUps: [undatedFollowUp]),
      nextAction,
    );
    expect(
      trackedSubjectHomeDateHasTime(subject, followUps: [undatedFollowUp]),
      isTrue,
    );
  });

  test('a newer undated Recorded event cannot shadow an older actual follow-up',
      () {
    final actualAt = now.subtract(const Duration(days: 1));
    final subject = ordinary(
      id: 'recorded-vs-actual-owner',
      nextActionAt: now.add(const Duration(days: 3)),
    );
    final actualFollowUp = TimelineItem(
      id: 'actual-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری دارای زمان واقعی',
      createdAt: now.add(const Duration(days: 1)),
      occurredAt: actualAt,
    );
    final newerRecordedOnly = TimelineItem(
      id: 'recorded-only-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری بدون زمان وقوع',
      createdAt: now.add(const Duration(days: 9)),
      occurredAt: null,
    );

    expect(
      trackedSubjectHomeDate(
        subject,
        followUps: [actualFollowUp, newerRecordedOnly],
      ),
      actualAt,
    );
  });

  test('Home sort falls back to next follow-up date only when no event exists',
      () {
    final nextFollowUp = now.add(const Duration(days: 2));
    final subject = TimelineItem(
      id: 'next-follow-up',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع',
      createdAt: now,
      nextActionAt: nextFollowUp,
      occurredAt: now.subtract(const Duration(days: 2)),
      reminderAt: now.subtract(const Duration(days: 1)),
    );
    expect(trackedSubjectHomeDate(subject), nextFollowUp);
  });

  test(
      'medication setup reminder is not mistaken for a recorded consumption event',
      () {
    final nextFollowUp = now.add(const Duration(days: 2));
    final subject = ordinary(
      id: 'medication-parent',
      nextActionAt: nextFollowUp,
    );
    final setupReminder = TimelineItem(
      id: 'medication-setup-reminder',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: now.subtract(const Duration(days: 5)),
      scheduledAt: now.subtract(const Duration(days: 4)),
      reminderKind: TimelineReminderKind.medicationConsumption,
    );
    expect(
      trackedSubjectHomeDate(subject, followUps: [setupReminder]),
      nextFollowUp,
    );
  });

  test(
      'Home sort uses topic date only when neither event nor next follow-up exists',
      () {
    final topicDate = now.add(const Duration(days: 3));
    final subject = ordinary(
      id: 'topic-date',
      occurredAt: topicDate,
      // A nearer reminder must not override the subject-date priority.
      reminderAt: now.subtract(const Duration(days: 1)),
    );
    expect(trackedSubjectHomeDate(subject), topicDate);
  });

  test('latest event wins within priority one', () {
    final subject = ordinary(
      id: 'subject',
      nextActionAt: now.subtract(const Duration(days: 10)),
    );
    final older = TimelineItem(
      id: 'older',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری قدیمی',
      createdAt: now.add(const Duration(days: 1)),
      occurredAt: now.add(const Duration(days: 1)),
    );
    final latest = TimelineItem(
      id: 'latest',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: now.add(const Duration(days: 3)),
      occurredAt: now.add(const Duration(days: 3)),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      actualTakenAt: now.add(const Duration(days: 3)),
    );
    expect(
      trackedSubjectHomeDate(subject, followUps: [older, latest]),
      latest.timelineAt,
    );
  });

  test(
      'first medication consumption uses the earliest actual dose event, never registration time',
      () {
    final registeredAt = DateTime(2026, 12, 17, 9);
    final firstTakenAt = DateTime(2026, 12, 18, 8, 30);
    final secondTakenAt = DateTime(2026, 12, 19, 8, 30);
    final events = <TimelineItem>[
      TimelineItem(
        id: 'second-dose',
        parentId: 'medication',
        type: TimelineItemType.activity,
        text: 'مصرف کردم',
        createdAt: registeredAt,
        occurredAt: secondTakenAt,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        actualTakenAt: secondTakenAt,
      ),
      TimelineItem(
        id: 'first-dose',
        parentId: 'medication',
        type: TimelineItemType.activity,
        text: 'مصرف کردم',
        createdAt: registeredAt,
        occurredAt: firstTakenAt,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        actualTakenAt: firstTakenAt,
      ),
    ];
    expect(firstMedicationConsumptionAt(events), firstTakenAt);
    expect(firstMedicationConsumptionAt(const <TimelineItem>[]), isNull);
  });

  test('first medication consumption may use occurredAt but never createdAt',
      () {
    final event = TimelineItem(
      id: 'dose-without-actual-field',
      parentId: 'medication',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime(2026, 12, 17, 9),
      occurredAt: DateTime(2026, 12, 18, 8, 30),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
    );
    final noActualTimestamp = TimelineItem(
      id: 'dose-without-consumption-time',
      parentId: 'medication',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime(2026, 12, 17, 9),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
    );
    expect(
        firstMedicationConsumptionAt([event]), DateTime(2026, 12, 18, 8, 30));
    expect(firstMedicationConsumptionAt([noActualTimestamp]), isNull);
  });

  test('active reminder latest actualTakenAt is not a first-consumption event',
      () {
    final activeReminder = TimelineItem(
      id: 'active-reminder',
      parentId: 'medication',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: DateTime(2026, 12, 17, 9),
      reminderKind: TimelineReminderKind.medicationConsumption,
      actualTakenAt: DateTime(2026, 12, 19, 8, 30),
    );
    // The active reminder stores the latest dose only. Without an independent
    // consumption event, the first-consumption timestamp remains unknown.
    expect(firstMedicationConsumptionAt([activeReminder]), isNull);
  });

  test(
      'medication ordering reuses fixed interval and daily-times next-dose calculation',
      () {
    expect(
      trackedSubjectHomeDate(medication(
        id: 'fixed',
        mode: MedicationScheduleMode.floatingFromLastConsumption,
        actualAt: now,
        interval: const Duration(hours: 8),
      )),
      now.add(const Duration(hours: 8)),
    );
    expect(
      trackedSubjectHomeDate(medication(
        id: 'daily',
        mode: MedicationScheduleMode.dailyTimes,
        actualAt: DateTime(2026, 12, 19, 10),
        times: const <int>[540, 1260],
      )),
      DateTime(2026, 12, 19, 21),
    );
  });

  test(
      'daily-times medication without a first dose uses the next explicit clock time',
      () {
    final item = TimelineItem(
      id: 'daily-before-first-dose',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      text: 'دارو',
      createdAt: now.subtract(const Duration(days: 3)),
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const <int>[540, 1260],
    );
    expect(trackedSubjectHomeDate(item, now: now), DateTime(2026, 12, 19, 9));
  });

  test('fixed interval without a dose anchor stays undated instead of guessing',
      () {
    final item = TimelineItem(
      id: 'fixed-without-anchor',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      text: 'دارو',
      createdAt: now,
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      medicationInterval: const Duration(hours: 8),
    );
    expect(trackedSubjectHomeDate(item, now: now), isNull);
  });

  test(
      'fixed-from-first and floating-from-last modes use their canonical anchors',
      () {
    final firstDose = now.subtract(const Duration(hours: 20));
    final latestDose = now.subtract(const Duration(hours: 3));
    final fixedFromFirst = TimelineItem(
      id: 'fixed-from-first',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      text: 'دارو',
      createdAt: now,
      actualTakenAt: latestDose,
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: firstDose,
      medicationInterval: const Duration(hours: 8),
    );
    final floatingFromLast = TimelineItem(
      id: 'floating-from-last',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      text: 'دارو',
      createdAt: now,
      actualTakenAt: latestDose,
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      medicationInterval: const Duration(hours: 8),
    );
    expect(trackedSubjectHomeDate(fixedFromFirst),
        firstDose.add(const Duration(hours: 24)));
    expect(trackedSubjectHomeDate(floatingFromLast),
        latestDose.add(const Duration(hours: 8)));
  });

  test('subjects are ordered by absolute distance, not past/future direction', () {
    final pastDue = ordinary(
        id: 'past-due', occurredAt: now.subtract(const Duration(days: 2)));
    final future =
        ordinary(id: 'future', occurredAt: now.add(const Duration(days: 1)));
    final values = <TimelineItem>[future, pastDue]..sort(
        (left, right) => compareTrackedSubjectsForHome(left, right, now: now),
      );
    expect(values.map((item) => item.id), <String>['future', 'past-due']);
  });

  test('medication and ordinary subjects share one global chronological order',
      () {
    final medication = TimelineItem(
      id: 'medication',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      text: 'دارو',
      createdAt: now,
      actualTakenAt: now,
      scheduledAt: now.add(const Duration(days: 3)),
      reminderAt: now.add(const Duration(hours: 4)),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      medicationInterval: const Duration(days: 3),
    );
    final ordinaryItem = ordinary(
      id: 'ordinary',
      occurredAt: now.add(const Duration(hours: 2)),
    );
    final values = <TimelineItem>[medication, ordinaryItem]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: now,
          ));
    expect(values.map((item) => item.id), <String>['medication', 'ordinary']);
  });

  test('undated subjects sort after dated subjects and ignore Created time',
      () {
    final createdEarlier = ordinary(
      id: 'created-earlier',
      createdAt: now.subtract(const Duration(days: 2)),
    );
    final createdLater = ordinary(
      id: 'created-later',
      createdAt: now.add(const Duration(days: 1)),
    );
    final datedLater = ordinary(
      id: 'dated-later',
      occurredAt: now.add(const Duration(days: 5)),
      createdAt: now.subtract(const Duration(days: 10)),
    );
    final datedEarlier = ordinary(
      id: 'dated-earlier',
      occurredAt: now.add(const Duration(days: 2)),
      createdAt: now.add(const Duration(days: 10)),
    );

    final values = <TimelineItem>[
      createdLater,
      datedLater,
      createdEarlier,
      datedEarlier,
    ]..sort((left, right) => compareTrackedSubjectsForHome(
          left,
          right,
          now: now,
        ));

    expect(
      values.map((item) => item.id),
      <String>[
        'created-later',
        'created-earlier',
        'dated-earlier',
        'dated-later',
      ],
    );
  });

  test('sorts by nearest candidate and deterministic ID ties', () {
    final values = <TimelineItem>[
      ordinary(id: 'z-later', occurredAt: now.add(const Duration(days: 2))),
      ordinary(
          id: 'b-earlier',
          occurredAt: now.add(const Duration(days: 1)),
          reminderAt: now.subtract(const Duration(days: 2))),
      ordinary(id: 'undated-z'),
      ordinary(id: 'undated-a'),
      ordinary(id: 'a-earlier', occurredAt: now.add(const Duration(days: 1))),
    ]..sort((left, right) => compareTrackedSubjectsForHome(
          left,
          right,
          now: now,
        ));
    expect(values.map((item) => item.id), <String>[
      'a-earlier',
      'b-earlier',
      'z-later',
      'undated-a',
      'undated-z',
    ]);
  });

  group('Nearest-to-now Home ordering', () {
    test('nearest past date sorts before a farther future date', () {
      final past = ordinary(
        id: 'past-near',
        occurredAt: now.subtract(const Duration(hours: 3)),
      );
      final future = ordinary(
        id: 'future-far',
        occurredAt: now.add(const Duration(days: 2)),
      );
      final values = <TimelineItem>[future, past]
        ..sort((left, right) => compareTrackedSubjectsForHome(
              left,
              right,
              now: now,
            ));
      expect(values.map((item) => item.id), <String>['past-near', 'future-far']);
    });

    test('reminder can be the nearest candidate across subject fields', () {
      final reminderNearest = ordinary(
        id: 'reminder-nearest',
        occurredAt: now.add(const Duration(days: 5)),
        reminderAt: now.subtract(const Duration(hours: 2)),
      );
      final subjectNearest = ordinary(
        id: 'subject-nearest',
        occurredAt: now.add(const Duration(hours: 4)),
      );
      final values = <TimelineItem>[subjectNearest, reminderNearest]
        ..sort((left, right) => compareTrackedSubjectsForHome(
              left,
              right,
              now: now,
            ));
      expect(
        values.map((item) => item.id),
        <String>['reminder-nearest', 'subject-nearest'],
      );
    });

    test('child Planned event time participates without becoming Next Follow-up', () {
      final subject = ordinary(
        id: 'planned-event-subject',
        occurredAt: now.add(const Duration(days: 8)),
      );
      final childEvent = TimelineItem(
        id: 'planned-child-event',
        parentId: subject.id,
        type: TimelineItemType.event,
        text: 'جلسه برنامه‌ریزی‌شده',
        createdAt: now.add(const Duration(days: 3)),
        scheduledAt: now.add(const Duration(minutes: 30)),
      );
      final other = ordinary(
        id: 'other',
        occurredAt: now.add(const Duration(hours: 1)),
      );
      final values = <TimelineItem>[other, subject]
        ..sort((left, right) => compareTrackedSubjectsForHome(
              left,
              right,
              now: now,
              followUpsBySubject: <String, List<TimelineItem>>{
                subject.id: <TimelineItem>[childEvent],
              },
            ));
      expect(
        values.map((item) => item.id),
        <String>['planned-event-subject', 'other'],
      );
      expect(childEvent.nextFollowUpAt, isNull);
    });

    test(
        'timeline Actual event is a candidate but remains separate from Next Follow-up',
        () {
      final subject = ordinary(
        id: 'actual-nearest',
        occurredAt: now.add(const Duration(days: 8)),
        nextActionAt: now.add(const Duration(days: 4)),
      );
      final actualEvent = TimelineItem(
        id: 'actual-event',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'اقدام انجام‌شده',
        createdAt: now.add(const Duration(days: 6)),
        occurredAt: now.subtract(const Duration(minutes: 30)),
      );
      final other = ordinary(
        id: 'other-nearest',
        occurredAt: now.add(const Duration(hours: 2)),
      );
      final values = <TimelineItem>[other, subject]
        ..sort((left, right) => compareTrackedSubjectsForHome(
              left,
              right,
              now: now,
              followUpsBySubject: <String, List<TimelineItem>>{
                subject.id: <TimelineItem>[actualEvent],
              },
            ));
      expect(
        values.map((item) => item.id),
        <String>['actual-nearest', 'other-nearest'],
      );
      expect(actualEvent.nextFollowUpAt, isNull);
    });

    test('explicit Next Follow-up is a separate scheduling candidate', () {
      final subject = ordinary(
        id: 'next-follow-up-nearest',
        occurredAt: now.add(const Duration(days: 9)),
      );
      final followUp = TimelineItem(
        id: 'waiting-follow-up',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'منتظر پاسخ',
        createdAt: now.subtract(const Duration(days: 4)),
        occurredAt: now.subtract(const Duration(days: 3)),
        followUpStatus: TimelineFollowUpStatus.waitingForResponse,
        responseTarget: 'مخاطب',
        nextFollowUpAt: now.add(const Duration(hours: 3)),
      );
      expect(
        trackedSubjectHomeSortDistance(subject, now: now, followUps: [followUp]),
        const Duration(hours: 3),
      );
    });

    test('Created and Recorded are candidates with distinct meanings', () {
    final createdNearest = ordinary(
      id: 'created-nearest',
      createdAt: now.subtract(const Duration(minutes: 30)),
      occurredAt: now.add(const Duration(days: 5)),
    );
    final recordedSubject = ordinary(
      id: 'recorded-nearest',
      createdAt: now.subtract(const Duration(days: 1)),
      occurredAt: now.add(const Duration(days: 8)),
    );
    final recordedOnly = TimelineItem(
      id: 'recorded-only-event',
      parentId: recordedSubject.id,
      type: TimelineItemType.activity,
      text: 'ثبت‌شده بدون زمان وقوع',
      createdAt: now.add(const Duration(minutes: 15)),
      occurredAt: null,
    );
    final plannedNearest = ordinary(
      id: 'planned-nearest',
      createdAt: now.subtract(const Duration(days: 30)),
      occurredAt: now.add(const Duration(hours: 1)),
    );
    expect(
      trackedSubjectHomeSortDistance(createdNearest, now: now),
      const Duration(minutes: 30),
    );
    expect(
      trackedSubjectHomeSortDistance(
        recordedSubject,
        now: now,
        followUps: <TimelineItem>[recordedOnly],
      ),
      const Duration(minutes: 15),
    );
    expect(recordedOnly.actualAt, isNull);
    expect(recordedOnly.nextFollowUpAt, isNull);
    final values = <TimelineItem>[
      plannedNearest,
      createdNearest,
      recordedSubject,
    ]..sort((left, right) => compareTrackedSubjectsForHome(
          left,
          right,
          now: now,
          followUpsBySubject: <String, List<TimelineItem>>{
            recordedSubject.id: <TimelineItem>[recordedOnly],
          },
        ));
    expect(values.map((item) => item.id),
        <String>['recorded-nearest', 'created-nearest', 'planned-nearest']);
  });
      final undated = ordinary(id: 'undated', createdAt: now);
      final dated = ordinary(
        id: 'dated',
        createdAt: now,
        occurredAt: now.add(const Duration(days: 1)),
      );
      expect(trackedSubjectHomeSortDistance(undated, now: now), isNull);
      expect(
        trackedSubjectHomeSortDistance(dated, now: now),
        const Duration(days: 1),
      );
    });

    test('date-only values compare at calendar-day precision', () {
      final today = ordinary(
        id: 'today-date-only',
        occurredAt: DateTime(2026, 12, 19),
        occurredAtHasTime: false,
      );
      final tomorrow = ordinary(
        id: 'tomorrow-date-only',
        occurredAt: DateTime(2026, 12, 20),
        occurredAtHasTime: false,
      );
      expect(trackedSubjectHomeSortDistance(today, now: now), Duration.zero);
      expect(
        trackedSubjectHomeSortDistance(tomorrow, now: now),
        const Duration(days: 1),
      );
    });

    test('equidistant past and future candidates use stable subject ID', () {
      final future = ordinary(
        id: 'z-future',
        occurredAt: now.add(const Duration(hours: 2)),
      );
      final past = ordinary(
        id: 'a-past',
        occurredAt: now.subtract(const Duration(hours: 2)),
      );
      final values = <TimelineItem>[future, past]
        ..sort((left, right) => compareTrackedSubjectsForHome(
              left,
              right,
              now: now,
            ));
      expect(values.map((item) => item.id), <String>['a-past', 'z-future']);
    });

    test('Created time is a candidate when no other subject date is closer', () {
      final createdZ = ordinary(
        id: 'created-z',
        createdAt: now.subtract(const Duration(days: 2)),
      );
      final createdA = ordinary(
        id: 'created-a',
        createdAt: now.add(const Duration(days: 2)),
      );
      final dated = ordinary(
        id: 'dated',
        createdAt: now.subtract(const Duration(days: 30)),
        occurredAt: now.add(const Duration(days: 5)),
      );
      final values = <TimelineItem>[createdZ, dated, createdA]
        ..sort((left, right) => compareTrackedSubjectsForHome(
              left,
              right,
              now: now,
            ));
      expect(
        values.map((item) => item.id),
        <String>['created-a', 'created-z', 'dated'],
      );
    });

    test(
        'medication sort uses canonical next-dose scheduling and actual dose time',
        () {
      final item = medication(
        id: 'medication',
        mode: MedicationScheduleMode.floatingFromLastConsumption,
        actualAt: now.subtract(const Duration(hours: 7)),
        interval: const Duration(hours: 8),
      );
      expect(
        trackedSubjectHomeSortDistance(item, now: now),
        const Duration(hours: 1),
      );
    });
  });
}
