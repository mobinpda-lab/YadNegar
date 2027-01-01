import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

final DateTime _now = DateTime(2026, 12, 19, 8);

TimelineItem _subject({
  required String id,
  DateTime? createdAt,
  DateTime? plannedAt,
  bool plannedHasTime = true,
  DateTime? nextActionAt,
  DateTime? reminderAt,
  bool reminderHasTime = true,
  String? timeZoneId,
}) =>
    TimelineItem(
      id: id,
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: id,
      createdAt: createdAt ?? _now.subtract(const Duration(days: 30)),
      occurredAt: plannedAt,
      occurredAtHasTime: plannedHasTime,
      nextActionAt: nextActionAt,
      reminderAt: reminderAt,
      reminderAtHasTime: reminderHasTime,
      timeZoneId: timeZoneId,
    );

TimelineItem _medication({
  required String id,
  required DateTime actualAt,
  required Duration interval,
}) =>
    TimelineItem(
      id: id,
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      text: id,
      createdAt: _now.subtract(const Duration(days: 30)),
      actualTakenAt: actualAt,
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      medicationInterval: interval,
    );

void main() {
  tzdata.initializeTimeZones();

  test('nearest future date sorts before a farther past date', () {
    final past = _subject(
      id: 'past-far',
      plannedAt: _now.subtract(const Duration(days: 2)),
    );
    final future = _subject(
      id: 'future-near',
      plannedAt: _now.add(const Duration(hours: 3)),
    );
    final values = <TimelineItem>[past, future]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: _now,
          ));
    expect(values.map((item) => item.id), <String>['future-near', 'past-far']);
  });

  test('nearest past date sorts before a farther future date', () {
    final past = _subject(
      id: 'past-near',
      plannedAt: _now.subtract(const Duration(hours: 3)),
    );
    final future = _subject(
      id: 'future-far',
      plannedAt: _now.add(const Duration(days: 2)),
    );
    final values = <TimelineItem>[future, past]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: _now,
          ));
    expect(values.map((item) => item.id), <String>['past-near', 'future-far']);
  });

  test('reminder can be nearer than the subject Planned date', () {
    final reminderNearest = _subject(
      id: 'reminder-nearest',
      plannedAt: _now.add(const Duration(days: 5)),
      reminderAt: _now.subtract(const Duration(hours: 2)),
    );
    final subjectNearest = _subject(
      id: 'subject-nearest',
      plannedAt: _now.add(const Duration(hours: 4)),
    );
    final values = <TimelineItem>[subjectNearest, reminderNearest]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: _now,
          ));
    expect(values.map((item) => item.id),
        <String>['reminder-nearest', 'subject-nearest']);
  });

  test('Next Action can be nearer than the subject Planned date', () {
    final nextActionNearest = _subject(
      id: 'next-action-nearest',
      plannedAt: _now.add(const Duration(days: 5)),
      nextActionAt: _now.add(const Duration(minutes: 30)),
    );
    final subjectNearest = _subject(
      id: 'subject-nearest',
      plannedAt: _now.add(const Duration(hours: 1)),
    );
    final values = <TimelineItem>[subjectNearest, nextActionNearest]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: _now,
          ));
    expect(values.map((item) => item.id),
        <String>['next-action-nearest', 'subject-nearest']);
  });

  test('child Planned event time participates without becoming Next Follow-up',
      () {
    final subject = _subject(
      id: 'planned-event-subject',
      plannedAt: _now.add(const Duration(days: 8)),
    );
    final childEvent = TimelineItem(
      id: 'planned-child-event',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'جلسه برنامه‌ریزی‌شده',
      createdAt: _now.subtract(const Duration(days: 3)),
      scheduledAt: _now.add(const Duration(minutes: 30)),
    );
    final other = _subject(
      id: 'other',
      plannedAt: _now.add(const Duration(hours: 1)),
    );
    final values = <TimelineItem>[other, subject]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: _now,
            followUpsBySubject: <String, List<TimelineItem>>{
              subject.id: <TimelineItem>[childEvent],
            },
          ));
    expect(values.map((item) => item.id),
        <String>['planned-event-subject', 'other']);
    expect(childEvent.nextFollowUpAt, isNull);
  });

  test(
      'timeline Actual is a candidate but remains separate from Next Follow-up',
      () {
    final subject = _subject(
      id: 'actual-nearest',
      plannedAt: _now.add(const Duration(days: 8)),
      nextActionAt: _now.add(const Duration(days: 4)),
    );
    final actualEvent = TimelineItem(
      id: 'actual-event',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'اقدام انجام‌شده',
      createdAt: _now.subtract(const Duration(days: 6)),
      occurredAt: _now.subtract(const Duration(minutes: 30)),
    );
    final other = _subject(
      id: 'other-nearest',
      plannedAt: _now.add(const Duration(hours: 2)),
    );
    final values = <TimelineItem>[other, subject]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: _now,
            followUpsBySubject: <String, List<TimelineItem>>{
              subject.id: <TimelineItem>[actualEvent],
            },
          ));
    expect(values.map((item) => item.id),
        <String>['actual-nearest', 'other-nearest']);
    expect(actualEvent.nextFollowUpAt, isNull);
  });

  test('explicit Next Follow-up remains a separate scheduling candidate', () {
    final subject = _subject(
      id: 'next-follow-up-nearest',
      plannedAt: _now.add(const Duration(days: 9)),
    );
    final followUp = TimelineItem(
      id: 'waiting-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'منتظر پاسخ',
      createdAt: _now.subtract(const Duration(days: 4)),
      occurredAt: _now.subtract(const Duration(days: 3)),
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      responseTarget: 'مخاطب',
      nextFollowUpAt: _now.add(const Duration(hours: 3)),
    );
    expect(
      trackedSubjectHomeSortDistance(
        subject,
        now: _now,
        followUps: <TimelineItem>[followUp],
      ),
      const Duration(hours: 3),
    );
  });

  test('root Created and child Recorded timestamps are independent candidates',
      () {
    final createdNearest = _subject(
      id: 'created-nearest',
      createdAt: _now.subtract(const Duration(minutes: 30)),
      plannedAt: _now.add(const Duration(days: 5)),
    );
    final recordedSubject = _subject(
      id: 'recorded-nearest',
      createdAt: _now.subtract(const Duration(days: 1)),
      plannedAt: _now.add(const Duration(days: 8)),
    );
    final recordedOnly = TimelineItem(
      id: 'recorded-only-event',
      parentId: recordedSubject.id,
      type: TimelineItemType.activity,
      text: 'ثبت‌شده بدون زمان وقوع',
      createdAt: _now.subtract(const Duration(minutes: 15)),
      occurredAt: null,
    );
    final plannedNearest = _subject(
      id: 'planned-nearest',
      createdAt: _now.subtract(const Duration(days: 30)),
      plannedAt: _now.add(const Duration(hours: 1)),
    );
    expect(
      trackedSubjectHomeSortDistance(createdNearest, now: _now),
      const Duration(minutes: 30),
    );
    expect(
      trackedSubjectHomeSortDistance(
        recordedSubject,
        now: _now,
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
          now: _now,
          followUpsBySubject: <String, List<TimelineItem>>{
            recordedSubject.id: <TimelineItem>[recordedOnly],
          },
        ));
    expect(values.map((item) => item.id),
        <String>['recorded-nearest', 'created-nearest', 'planned-nearest']);
  });

  test('date-only values compare at calendar-day precision', () {
    final today = _subject(
      id: 'today-date-only',
      plannedAt: DateTime(2026, 12, 19),
      plannedHasTime: false,
    );
    final tomorrow = _subject(
      id: 'tomorrow-date-only',
      plannedAt: DateTime(2026, 12, 20),
      plannedHasTime: false,
    );
    expect(trackedSubjectHomeSortDistance(today, now: _now), Duration.zero);
    expect(
      trackedSubjectHomeSortDistance(tomorrow, now: _now),
      const Duration(days: 1),
    );
  });

  test('event-zone planned times resolve through the existing temporal engine',
      () {
    final berlin = _subject(
      id: 'berlin-planned',
      createdAt: DateTime.utc(2026, 1, 1),
      plannedAt: DateTime(2026, 12, 19, 9),
      timeZoneId: 'Europe/Berlin',
    );
    expect(
      trackedSubjectHomeSortDistance(
        berlin,
        now: DateTime.utc(2026, 12, 19, 8),
      ),
      Duration.zero,
    );

    final dstTransition = _subject(
      id: 'berlin-dst-transition',
      createdAt: DateTime.utc(2026, 1, 1),
      plannedAt: DateTime(2026, 3, 29, 3, 30),
      timeZoneId: 'Europe/Berlin',
    );
    expect(
      trackedSubjectHomeSortDistance(
        dstTransition,
        now: DateTime.utc(2026, 3, 29, 1, 30),
      ),
      Duration.zero,
    );
  });

  test('equidistant past and future candidates use stable subject ID', () {
    final future = _subject(
      id: 'z-future',
      plannedAt: _now.add(const Duration(hours: 2)),
    );
    final past = _subject(
      id: 'a-past',
      plannedAt: _now.subtract(const Duration(hours: 2)),
    );
    final values = <TimelineItem>[future, past]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: _now,
          ));
    expect(values.map((item) => item.id), <String>['a-past', 'z-future']);
  });

  test('medication ordering reuses canonical next-dose scheduling', () {
    final item = _medication(
      id: 'medication',
      actualAt: _now.subtract(const Duration(hours: 7)),
      interval: const Duration(hours: 8),
    );
    expect(
      trackedSubjectHomeSortDistance(item, now: _now),
      const Duration(hours: 1),
    );
  });

  test(
      'completed child action Actual time participates in global nearest-now sorting without replacing Planned',
      () {
    final subject = _subject(
      id: 'completed-action-subject',
      plannedAt: _now.add(const Duration(days: 5)),
    );
    final planned = _now.add(const Duration(days: 5));
    final actual = _now.subtract(const Duration(minutes: 15));
    final completedAction = TimelineItem(
      id: 'completed-child-action',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'تماس انجام‌شده',
      createdAt: _now.subtract(const Duration(days: 1)),
      scheduledAt: planned,
      occurredAt: actual,
    );
    final other = _subject(
      id: 'other-subject',
      plannedAt: _now.add(const Duration(hours: 1)),
    );

    final values = <TimelineItem>[other, subject]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: _now,
            followUpsBySubject: <String, List<TimelineItem>>{
              subject.id: <TimelineItem>[completedAction],
            },
          ));

    expect(values.map((item) => item.id),
        <String>['completed-action-subject', 'other-subject']);
    expect(completedAction.scheduledAt, planned);
    expect(completedAction.occurredAt, actual);
  });

  test(
      'reordering child-event presentation input does not change canonical subject sort distance',
      () {
    final subject = _subject(
      id: 'stable-subject-order',
      plannedAt: _now.add(const Duration(days: 6)),
    );
    final nearEvent = TimelineItem(
      id: 'near-child-event',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'نزدیک',
      createdAt: _now.subtract(const Duration(days: 2)),
      scheduledAt: _now.add(const Duration(minutes: 20)),
    );
    final farEvent = TimelineItem(
      id: 'far-child-event',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'دور',
      createdAt: _now.subtract(const Duration(days: 3)),
      scheduledAt: _now.add(const Duration(days: 3)),
    );

    final forward = trackedSubjectHomeSortDistance(
      subject,
      now: _now,
      followUps: <TimelineItem>[nearEvent, farEvent],
    );
    final reversed = trackedSubjectHomeSortDistance(
      subject,
      now: _now,
      followUps: <TimelineItem>[farEvent, nearEvent],
    );

    expect(forward, const Duration(minutes: 20));
    expect(reversed, forward);
  });

  test(
      'overdue open child Planned time remains a sort candidate without becoming Actual or Next Follow-up',
      () {
    final subject = _subject(
      id: 'overdue-open-action-subject',
      plannedAt: _now.add(const Duration(days: 6)),
    );
    final overdueOpenAction = TimelineItem(
      id: 'overdue-open-action',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'اقدام عقب‌افتاده و انجام‌نشده',
      createdAt: _now.subtract(const Duration(days: 2)),
      scheduledAt: _now.subtract(const Duration(minutes: 15)),
      occurredAt: null,
    );
    final other = _subject(
      id: 'other-subject-near-now',
      plannedAt: _now.add(const Duration(hours: 1)),
    );
    final values = <TimelineItem>[other, subject]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: _now,
            followUpsBySubject: <String, List<TimelineItem>>{
              subject.id: <TimelineItem>[overdueOpenAction],
            },
          ));

    expect(values.map((item) => item.id),
        <String>['overdue-open-action-subject', 'other-subject-near-now']);
    expect(overdueOpenAction.scheduledAt,
        _now.subtract(const Duration(minutes: 15)));
    expect(overdueOpenAction.actualAt, isNull);
    expect(overdueOpenAction.nextFollowUpAt, isNull);
  });

  test(
      'mockup presentation and Home card display projection cannot replace the global sort key',
      () {
    final now = _now;
    final visuallyFirstButFar = _subject(
      id: 'visually-first-far',
      plannedAt: now.add(const Duration(days: 6)),
    );
    final visuallySecondButNear = _subject(
      id: 'visually-second-near',
      plannedAt: now.subtract(const Duration(minutes: 10)),
    );

    // Simulate presentation/widget-tree order changing during a visual refresh.
    final firstPresentation = <TimelineItem>[
      visuallyFirstButFar,
      visuallySecondButNear,
    ];
    final secondPresentation = <TimelineItem>[
      visuallySecondButNear,
      visuallyFirstButFar,
    ];

    List<TimelineItem> sortedItems(List<TimelineItem> input) => input
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: now,
          ));

    final firstSorted =
        sortedItems(firstPresentation).map((e) => e.id).toList();
    final secondSorted =
        sortedItems(secondPresentation).map((e) => e.id).toList();

    expect(firstSorted, <String>[
      'visually-second-near',
      'visually-first-far',
    ]);
    expect(secondSorted, firstSorted);

    // The card's selected display date is a separate projection. Its value
    // must not be used as a replacement for the all-candidates sort distance.
    expect(
      trackedSubjectHomeDate(visuallyFirstButFar, now: now),
      visuallyFirstButFar.occurredAt,
    );
    expect(
      trackedSubjectHomeSortDistance(visuallyFirstButFar, now: now),
      const Duration(days: 6),
    );
    expect(
      trackedSubjectHomeSortDistance(visuallySecondButNear, now: now),
      const Duration(minutes: 10),
    );
  });

  test(
      'completed activity Actual and separate pending next-action Planned remain independent sorting candidates',
      () {
    final subject = _subject(
      id: 'activity-plus-next-action',
      plannedAt: _now.add(const Duration(days: 8)),
    );
    final completedActivity = TimelineItem(
      id: 'completed-activity',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'فعالیت انجام‌شده',
      createdAt: _now.subtract(const Duration(days: 2)),
      occurredAt: _now.subtract(const Duration(minutes: 10)),
    );
    final pendingNextAction = TimelineItem(
      id: 'separate-next-action',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'اقدام بعدی',
      createdAt: _now.subtract(const Duration(days: 1)),
      scheduledAt: _now.add(const Duration(minutes: 20)),
      occurredAt: null,
    );
    final other = _subject(
      id: 'other-subject',
      plannedAt: _now.add(const Duration(minutes: 15)),
    );

    Duration? distanceFor(List<TimelineItem> children) =>
        trackedSubjectHomeSortDistance(
          subject,
          now: _now,
          followUps: children,
        );

    final forward = <TimelineItem>[completedActivity, pendingNextAction];
    final reversed = <TimelineItem>[pendingNextAction, completedActivity];

    expect(distanceFor(forward), const Duration(minutes: 10));
    expect(distanceFor(reversed), const Duration(minutes: 10));

    final values = <TimelineItem>[other, subject]
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: _now,
            followUpsBySubject: <String, List<TimelineItem>>{
              subject.id: forward,
            },
          ));
    expect(values.map((item) => item.id),
        <String>['activity-plus-next-action', 'other-subject']);

    // The two records keep their own lifecycle timestamps and identity.
    expect(
        completedActivity.actualAt, _now.subtract(const Duration(minutes: 10)));
    expect(completedActivity.scheduledAt, isNull);
    expect(
        pendingNextAction.scheduledAt, _now.add(const Duration(minutes: 20)));
    expect(pendingNextAction.actualAt, isNull);
    expect(completedActivity.id, isNot(pendingNextAction.id));

    // Each timestamp is an independent candidate: excluding Actual exposes
    // the next action's Planned timestamp without changing either record.
    expect(
      distanceFor(<TimelineItem>[pendingNextAction]),
      const Duration(minutes: 20),
    );
    expect(
        completedActivity.actualAt, _now.subtract(const Duration(minutes: 10)));
    expect(
        pendingNextAction.scheduledAt, _now.add(const Duration(minutes: 20)));
  });
}
