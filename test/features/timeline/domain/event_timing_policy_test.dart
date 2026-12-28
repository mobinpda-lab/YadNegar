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

  group('event-zone timing classification', () {
    const berlin = 'Europe/Berlin';

    test('compares planned Berlin time with the actual UTC instant', () {
      expect(
        EventTimingPolicy.classify(
          plannedAt: DateTime(2027, 6, 1, 9),
          plannedAtHasTime: true,
          actualAt: DateTime.utc(2027, 6, 1, 7, 30),
          actualAtHasTime: true,
          now: DateTime.utc(2027, 6, 1, 8),
          timeZoneId: berlin,
        ),
        EventTimingStatus.late,
      );
    });

    test('pending and overdue use the event-zone wall clock', () {
      final planned = DateTime(2027, 6, 1, 9);
      expect(
        EventTimingPolicy.classify(
          plannedAt: planned,
          plannedAtHasTime: true,
          actualAt: null,
          actualAtHasTime: true,
          now: DateTime.utc(2027, 6, 1, 6, 30),
          timeZoneId: berlin,
        ),
        EventTimingStatus.pending,
      );
      expect(
        EventTimingPolicy.classify(
          plannedAt: planned,
          plannedAtHasTime: true,
          actualAt: null,
          actualAtHasTime: true,
          now: DateTime.utc(2027, 6, 1, 7, 30),
          timeZoneId: berlin,
        ),
        EventTimingStatus.overdue,
      );
    });

    test('date-only comparison uses the event-zone date of actual instants', () {
      expect(
        EventTimingPolicy.classify(
          plannedAt: DateTime(2027, 6, 1),
          plannedAtHasTime: false,
          actualAt: DateTime.utc(2027, 5, 31, 22, 30),
          actualAtHasTime: true,
          now: DateTime.utc(2027, 6, 1, 8),
          timeZoneId: berlin,
        ),
        EventTimingStatus.onTime,
      );
      expect(
        EventTimingPolicy.classify(
          plannedAt: DateTime(2027, 6, 1),
          plannedAtHasTime: false,
          actualAt: DateTime.utc(2027, 5, 31, 21, 30),
          actualAtHasTime: true,
          now: DateTime.utc(2027, 6, 1, 8),
          timeZoneId: berlin,
        ),
        EventTimingStatus.early,
      );
    });

    test('ambiguous planned time follows the first DST overlap occurrence',
        () {
      expect(
        EventTimingPolicy.classify(
          plannedAt: DateTime(2027, 10, 31, 2, 30),
          plannedAtHasTime: true,
          actualAt: DateTime.utc(2027, 10, 31, 0, 45),
          actualAtHasTime: true,
          now: DateTime.utc(2027, 10, 31, 1),
          timeZoneId: berlin,
        ),
        EventTimingStatus.late,
      );
    });

    test('invalid event zone fails closed instead of using device zone', () {
      expect(
        EventTimingPolicy.classify(
          plannedAt: DateTime(2027, 6, 1, 9),
          plannedAtHasTime: true,
          actualAt: DateTime.utc(2027, 6, 1, 7, 30),
          actualAtHasTime: true,
          now: DateTime.utc(2027, 6, 1, 8),
          timeZoneId: 'Invalid/Unknown_Zone',
        ),
        EventTimingStatus.unknown,
      );
    });
  });

}
