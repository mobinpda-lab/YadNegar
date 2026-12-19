import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  final now = DateTime(2026, 12, 19, 8);

  TimelineItem ordinary({
    required String id,
    DateTime? occurredAt,
    DateTime? reminderAt,
  }) =>
      TimelineItem(
        id: id,
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: id,
        createdAt: now,
        occurredAt: occurredAt,
        reminderAt: reminderAt,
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
        createdAt: now,
        actualTakenAt: actualAt,
        medicationScheduleMode: mode,
        medicationInterval: interval,
        medicationDailyTimesMinutes: times,
      );

  test('ordinary subjects use the earlier subject/reminder date and preserve missing dates', () {
    expect(
      trackedSubjectHomeDate(ordinary(
        id: 'earlier-reminder',
        occurredAt: now.add(const Duration(days: 3)),
        reminderAt: now.add(const Duration(days: 1)),
      )),
      now.add(const Duration(days: 1)),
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
      now.add(const Duration(days: 1)),
    );
    expect(trackedSubjectHomeDate(ordinary(id: 'undated')), isNull);
  });

  test('medication ordering reuses fixed-interval and daily-times next-dose calculation', () {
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

  test('ascending order puts nearest first, undated last, and breaks ties by stable ID', () {
    final values = <TimelineItem>[
      ordinary(id: 'z-later', reminderAt: now.add(const Duration(days: 2))),
      ordinary(id: 'b-earlier', reminderAt: now.add(const Duration(days: 1))),
      ordinary(id: 'undated'),
      ordinary(id: 'a-earlier', reminderAt: now.add(const Duration(days: 1))),
    ]..sort(compareTrackedSubjectsForHome);

    expect(
      values.map((item) => item.id),
      <String>['a-earlier', 'b-earlier', 'z-later', 'undated'],
    );
  });

  test('legacy priority values have no active product meaning', () {
    final legacy = TimelineItem(
      id: 'legacy',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع قدیمی',
      createdAt: now,
      priority: TrackedSubjectPriority.p1,
    );
    expect(legacy.rootSubjectPriority, isNull);
  });
}
