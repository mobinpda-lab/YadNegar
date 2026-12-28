import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:yadnegar/features/timeline/domain/event_timing_policy.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  final planned = DateTime(2026, 12, 27, 10);

  test('classifies early, on-time and late events at timestamp precision', () {
    final now = DateTime(2026, 12, 27, 22);
    expect(
      EventTimingPolicy.classify(
        plannedAt: planned,
        plannedAtHasTime: true,
        actualAt: planned.subtract(const Duration(minutes: 5)),
        actualAtHasTime: true,
        now: now,
      ),
      EventTimingStatus.early,
    );
    expect(
      EventTimingPolicy.classify(
        plannedAt: planned,
        plannedAtHasTime: true,
        actualAt: planned,
        actualAtHasTime: true,
        now: now,
      ),
      EventTimingStatus.onTime,
    );
    expect(
      EventTimingPolicy.classify(
        plannedAt: planned,
        plannedAtHasTime: true,
        actualAt: planned.add(const Duration(minutes: 5)),
        actualAtHasTime: true,
        now: now,
      ),
      EventTimingStatus.late,
    );
  });

  test('date-only comparison uses shared calendar-day precision', () {
    expect(
      EventTimingPolicy.classify(
        plannedAt: DateTime(2026, 12, 27),
        plannedAtHasTime: false,
        actualAt: DateTime(2026, 12, 27, 23, 55),
        actualAtHasTime: true,
        now: DateTime(2026, 12, 28),
      ),
      EventTimingStatus.onTime,
    );
    expect(
      EventTimingPolicy.classify(
        plannedAt: DateTime(2026, 12, 27),
        plannedAtHasTime: false,
        actualAt: DateTime(2026, 12, 28, 0, 1),
        actualAtHasTime: true,
        now: DateTime(2026, 12, 28),
      ),
      EventTimingStatus.late,
    );
  });

  test(
      'does not claim on-time when actual date-only hides a planned clock time',
      () {
    expect(
      EventTimingPolicy.classify(
        plannedAt: DateTime(2026, 12, 27, 10),
        plannedAtHasTime: true,
        actualAt: DateTime(2026, 12, 27),
        actualAtHasTime: false,
        now: DateTime(2026, 12, 27, 22),
      ),
      EventTimingStatus.unknown,
    );
  });

  test('classifies pending, overdue, unscheduled and unknown independently',
      () {
    final now = DateTime(2026, 12, 27, 12);
    EventTimingStatus classify(DateTime? plan, DateTime? actual) =>
        EventTimingPolicy.classify(
          plannedAt: plan,
          plannedAtHasTime: true,
          actualAt: actual,
          actualAtHasTime: true,
          now: now,
        );

    expect(classify(now.add(const Duration(hours: 1)), null),
        EventTimingStatus.pending);
    expect(classify(now.subtract(const Duration(hours: 1)), null),
        EventTimingStatus.overdue);
    expect(classify(null, now), EventTimingStatus.unscheduled);
    expect(classify(null, null), EventTimingStatus.unknown);
  });
  test('uses the event IANA zone when comparing planned and actual instants',
      () {
    final planned = DateTime(2026, 12, 27, 10);
    final plannedInstant = DateTime.utc(2026, 12, 27, 6, 30);

    EventTimingStatus classify(DateTime actual) => EventTimingPolicy.classify(
          plannedAt: planned,
          plannedAtHasTime: true,
          actualAt: actual,
          actualAtHasTime: true,
          now: DateTime.utc(2026, 12, 27, 12),
          timeZoneId: 'Asia/Tehran',
        );

    expect(classify(plannedInstant.subtract(const Duration(minutes: 5))),
        EventTimingStatus.early);
    expect(classify(plannedInstant), EventTimingStatus.onTime);
    expect(classify(plannedInstant.add(const Duration(minutes: 5))),
        EventTimingStatus.late);
  });

  test('uses the event zone for pending and overdue date-only boundaries', () {
    final plannedDate = DateTime(2026, 12, 27);

    EventTimingStatus classify(DateTime now) => EventTimingPolicy.classify(
          plannedAt: plannedDate,
          plannedAtHasTime: false,
          actualAt: null,
          actualAtHasTime: false,
          now: now,
          timeZoneId: 'Asia/Tehran',
        );

    expect(classify(DateTime.utc(2026, 12, 27, 20, 29)),
        EventTimingStatus.pending);
    expect(classify(DateTime.utc(2026, 12, 27, 20, 31)),
        EventTimingStatus.overdue);
  });

  test('date-only planned comparison uses actual event-zone calendar day', () {
    final status = EventTimingPolicy.classify(
      plannedAt: DateTime(2026, 12, 27),
      plannedAtHasTime: false,
      actualAt: DateTime.utc(2026, 12, 27, 21),
      actualAtHasTime: true,
      now: DateTime.utc(2026, 12, 28),
      timeZoneId: 'Asia/Tehran',
    );

    // 21:00 UTC is 00:30 on the next calendar day in Tehran.
    expect(status, EventTimingStatus.late);
  });

  test('date-only actual uses the event zone when planned time is known', () {
    EventTimingStatus classify(DateTime actual) => EventTimingPolicy.classify(
          plannedAt: DateTime(2026, 12, 27, 10),
          plannedAtHasTime: true,
          actualAt: actual,
          actualAtHasTime: false,
          now: DateTime.utc(2026, 12, 28),
          timeZoneId: 'Asia/Tehran',
        );

    // 21:00 UTC on Dec 26 is 00:30 on Dec 27 in Tehran.
    // The date-only actual hides its time, so same-day timing is unknown.
    expect(classify(DateTime.utc(2026, 12, 26, 21)), EventTimingStatus.unknown);
    // 21:00 UTC on Dec 27 is Dec 28 in Tehran, so it is late.
    expect(classify(DateTime.utc(2026, 12, 27, 21)), EventTimingStatus.late);
  });

  test('date-only actual with date-only plan uses event calendar day', () {
    final status = EventTimingPolicy.classify(
      plannedAt: DateTime(2026, 12, 27),
      plannedAtHasTime: false,
      actualAt: DateTime.utc(2026, 12, 27, 21),
      actualAtHasTime: false,
      now: DateTime.utc(2026, 12, 28),
      timeZoneId: 'Asia/Tehran',
    );

    // Both values are date-only at the UI precision, but Actual is a UTC
    // instant and falls on Dec 28 in the event's Tehran calendar.
    expect(status, EventTimingStatus.late);
  });

  test('invalid event zone fails closed as unknown', () {
    expect(
      EventTimingPolicy.classify(
        plannedAt: DateTime(2026, 12, 27, 10),
        plannedAtHasTime: true,
        actualAt: DateTime.utc(2026, 12, 27, 6, 30),
        actualAtHasTime: true,
        now: DateTime.utc(2026, 12, 27, 12),
        timeZoneId: 'Not/A_Real_Zone',
      ),
      EventTimingStatus.unknown,
    );
  });
}
