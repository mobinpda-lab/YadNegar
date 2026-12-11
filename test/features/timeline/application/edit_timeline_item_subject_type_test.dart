import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

class _MemoryTimelineRepository implements TimelineRepository {
  _MemoryTimelineRepository(this.item);

  TimelineItem item;

  @override
  Future<bool> deleteById(String id) async {
    if (item.id != id) return false;
    return true;
  }

  @override
  Future<TimelineItem?> findById(String id) async => item.id == id ? item : null;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => [item];

  @override
  Future<void> upsert(TimelineItem value) async => item = value;
}

void main() {
  test('root type can change to medication with a daily schedule and later change back without losing setup', () async {
    final repository = _MemoryTimelineRepository(
      TimelineItem(
        id: 'root-1',
        type: TimelineItemType.activity,
        text: 'موضوع',
        createdAt: DateTime(2026, 12, 11, 8),
        subjectType: TrackedSubjectType.followUp,
      ),
    );
    final edit = EditTimelineItem(repository: repository);

    final medication = await edit.update(
      id: 'root-1',
      text: 'داروی روزانه',
      subjectType: TrackedSubjectType.medicationReminder,
      replaceMedication: true,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationAmount: 2,
      medicationUnit: 'میلی‌لیتر',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [480, 840, 1320],
      medicationInterval: null,
    );

    expect(medication.rootSubjectType, TrackedSubjectType.medicationReminder);
    expect(medication.reminderKind, TimelineReminderKind.medicationConsumption);
    expect(medication.medicationScheduleMode, MedicationScheduleMode.dailyTimes);
    expect(medication.medicationDailyTimesMinutes, [480, 840, 1320]);
    expect(medication.medicationInterval, isNull);

    final changedBack = await edit.update(
      id: 'root-1',
      text: 'یادداشت بعدی',
      subjectType: TrackedSubjectType.note,
      replaceDescription: true,
      description: 'اطلاعات قدیمی دارو باید باقی بماند',
    );

    expect(changedBack.rootSubjectType, TrackedSubjectType.note);
    expect(changedBack.reminderKind, TimelineReminderKind.standard);
    expect(changedBack.medicationName, 'داروی نمونه');
    expect(changedBack.medicationAmount, 2);
    expect(changedBack.medicationUnit, 'میلی‌لیتر');
    expect(changedBack.medicationScheduleMode, MedicationScheduleMode.dailyTimes);
    expect(changedBack.medicationDailyTimesMinutes, [480, 840, 1320]);
    expect(changedBack.description, 'اطلاعات قدیمی دارو باید باقی بماند');
  });

  test('changing a legacy general reminder root normalizes its reminder kind to the selected type', () async {
    final repository = _MemoryTimelineRepository(
      TimelineItem(
        id: 'root-general',
        type: TimelineItemType.activity,
        text: 'یادآور',
        createdAt: DateTime(2026, 12, 11, 8),
        reminderKind: TimelineReminderKind.general,
        reminderAt: DateTime(2026, 12, 12, 8),
      ),
    );
    final updated = await EditTimelineItem(repository: repository).update(
      id: 'root-general',
      text: 'یادداشت',
      subjectType: TrackedSubjectType.note,
    );
    expect(updated.rootSubjectType, TrackedSubjectType.note);
    expect(updated.reminderKind, TimelineReminderKind.standard);
    expect(updated.reminderAt, DateTime(2026, 12, 12, 8));
  });

  test('rejects an empty daily schedule without changing the stored subject', () async {
    final original = TimelineItem(
      id: 'root-2',
      type: TimelineItemType.activity,
      text: 'موضوع',
      createdAt: DateTime(2026, 12, 11, 8),
      subjectType: TrackedSubjectType.followUp,
    );
    final repository = _MemoryTimelineRepository(original);
    final edit = EditTimelineItem(repository: repository);

    await expectLater(
      edit.update(
        id: original.id,
        text: 'دارو',
        subjectType: TrackedSubjectType.medicationReminder,
        replaceMedication: true,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationScheduleMode: MedicationScheduleMode.dailyTimes,
        medicationDailyTimesMinutes: const [],
      ),
      throwsA(isA<FormatException>()),
    );
    expect(repository.item.rootSubjectType, TrackedSubjectType.followUp);
    expect(repository.item.text, 'موضوع');
  });

  test('changing medication schedule preserves every recorded dose', () async {
    final scheduledAt = DateTime(2026, 12, 11, 8);
    final actualTakenAt = DateTime(2026, 12, 11, 8, 20);
    final history = <MedicationConsumptionRecord>[
      MedicationConsumptionRecord(
        id: 'dose-history-1',
        scheduledAt: scheduledAt,
        actualTakenAt: actualTakenAt,
        medicationName: 'داروی قدیمی',
        medicationAmount: 1,
        medicationUnit: 'قرص',
      ),
    ];
    final original = TimelineItem(
      id: 'med-schedule-edit',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: DateTime(2026, 12, 10, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی قدیمی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      scheduledAt: scheduledAt,
      actualTakenAt: actualTakenAt,
      medicationConsumptionHistory: history,
    );
    final repository = _MemoryTimelineRepository(original);

    final updated = await EditTimelineItem(repository: repository).update(
      id: original.id,
      text: 'داروی جدید',
      replaceMedication: true,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی جدید',
      medicationAmount: 2,
      medicationUnit: 'drops',
      medicationInterval: null,
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const <int>[480, 840, 1320],
      scheduledAt: DateTime(2026, 12, 11, 14),
      actualTakenAt: actualTakenAt,
    );

    expect(updated.medicationScheduleMode, MedicationScheduleMode.dailyTimes);
    expect(updated.medicationDailyTimesMinutes, <int>[480, 840, 1320]);
    expect(updated.medicationName, 'داروی جدید');
    expect(updated.medicationAmount, 2);
    expect(updated.medicationUnit, 'drops');
    expect(updated.actualTakenAt, actualTakenAt);
    expect(updated.medicationConsumptionHistory, hasLength(1));
    expect(updated.medicationConsumptionHistory.single.id, 'dose-history-1');
    expect(updated.medicationConsumptionHistory.single.scheduledAt, scheduledAt);
    expect(updated.medicationConsumptionHistory.single.actualTakenAt, actualTakenAt);
    expect(updated.medicationConsumptionHistory.single.medicationName, 'داروی قدیمی');
    expect(updated.medicationConsumptionHistory.single.medicationAmount, 1);
    expect(updated.medicationConsumptionHistory.single.medicationUnit, 'قرص');
  });


  test('rejects an incomplete medication subject even when caller omits replaceMedication', () async {
    final original = TimelineItem(
      id: 'root-incomplete-medication',
      type: TimelineItemType.activity,
      text: 'موضوع',
      createdAt: DateTime(2026, 12, 11, 8),
      subjectType: TrackedSubjectType.followUp,
    );
    final repository = _MemoryTimelineRepository(original);

    await expectLater(
      EditTimelineItem(repository: repository).update(
        id: original.id,
        text: 'دارو',
        subjectType: TrackedSubjectType.medicationReminder,
      ),
      throwsA(isA<FormatException>()),
    );

    expect(repository.item.rootSubjectType, TrackedSubjectType.followUp);
    expect(repository.item.text, 'موضوع');
    expect(repository.item.medicationName, isNull);
  });


  test('infers legacy daily-times mode when validating an existing medication subject', () async {
    final original = TimelineItem(
      id: 'legacy-daily-medication',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: DateTime(2026, 12, 11, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی قدیمی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationDailyTimesMinutes: const <int>[480, 840, 1320],
    );
    final repository = _MemoryTimelineRepository(original);

    final updated = await EditTimelineItem(repository: repository).update(
      id: original.id,
      text: 'داروی ویرایش‌شده',
      subjectType: TrackedSubjectType.medicationReminder,
    );

    expect(updated.text, 'داروی ویرایش‌شده');
    expect(updated.medicationScheduleMode, isNull);
    expect(updated.medicationInterval, isNull);
    expect(updated.medicationDailyTimesMinutes, <int>[480, 840, 1320]);
  });

}