import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

class _MemoryTimelineRepository implements TimelineRepository {
  final Map<String, TimelineItem> items = <String, TimelineItem>{};

  @override
  Future<bool> deleteById(String id) async => items.remove(id) != null;

  @override
  Future<TimelineItem?> findById(String id) async => items[id];

  @override
  Future<List<TimelineItem>> listNewestFirst() async => items.values.toList();

  @override
  Future<void> upsert(TimelineItem item) async => items[item.id] = item;
}

void main() {
  test('creates a medication follow-up on the existing Timeline aggregate',
      () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 25, 8);
    final subject = TimelineItem(
      id: 'subject-1',
      type: TimelineItemType.activity,
      text: 'پیگیری درمان',
      createdAt: scheduled,
    );

    final created = await AddTimelineFollowUp(
      repository: repository,
      clock: () => scheduled,
      idGenerator: () => 'med-1',
    ).add(
      subject: subject,
      reminderAt: scheduled,
      scheduledAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );

    expect(created.parentId, subject.id);
    expect(created.isMedicationConsumptionReminder, isTrue);
    expect(created.medicationName, 'نمونه');
    expect(created.medicationAmount, 1);
    expect(created.medicationUnit, 'قرص');
    expect(created.medicationInterval, const Duration(hours: 8));
    expect(created.scheduledAt, scheduled);
    expect(created.actualTakenAt, isNull);
    expect(created.reminderRecurrence, TimelineReminderRecurrence.none);
    expect(repository.items, contains('med-1'));
  });

  test(
      'inherits medication setup from its root and uses the approved blank fallback',
      () async {
    final repository = _MemoryTimelineRepository();
    final now = DateTime(2026, 12, 11, 9);
    final subject = TimelineItem(
      id: 'subject-medication',
      type: TimelineItemType.activity,
      text: 'داروی روزانه',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationAmount: 2,
      medicationUnit: 'میلی‌لیتر',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [480, 840, 1320],
    );
    final created = await AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'med-dose',
    ).add(
      subject: subject,
      reminderKind: TimelineReminderKind.medicationConsumption,
      scheduledAt: DateTime(2026, 12, 11, 14),
    );
    expect(created.text, 'مصرف کردم');
    expect(created.parentId, subject.id);
    expect(created.medicationName, 'داروی نمونه');
    expect(created.medicationAmount, 2);
    expect(created.medicationUnit, 'میلی‌لیتر');
    expect(created.medicationScheduleMode, MedicationScheduleMode.dailyTimes);
    expect(created.medicationDailyTimesMinutes, [480, 840, 1320]);
    expect(created.medicationInterval, isNull);
    expect(created.scheduledAt, DateTime(2026, 12, 11, 14));
    expect(created.actualTakenAt, isNull);
  });

  test(
    'defaults new interval medication follow-ups to first-consumption anchoring',
    () async {
      final repository = _MemoryTimelineRepository();
      final now = DateTime(2026, 12, 12, 9);
      final subject = TimelineItem(
        id: 'subject-medication-default-anchor',
        type: TimelineItemType.activity,
        text: 'داروی با فاصله ثابت',
        createdAt: now,
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
      );

      final created = await AddTimelineFollowUp(
        repository: repository,
        clock: () => now,
        idGenerator: () => 'default-first-anchor',
      ).add(
        subject: subject,
        reminderKind: TimelineReminderKind.medicationConsumption,
      );

      expect(
        created.medicationScheduleMode,
        MedicationScheduleMode.fixedFromFirstConsumption,
      );
    },
  );

  test('allows first medication consumption without a configured schedule',
      () async {
    final repository = _MemoryTimelineRepository();
    final now = DateTime(2026, 12, 13, 9);
    final subject = TimelineItem(
      id: 'subject-medication-no-schedule',
      type: TimelineItemType.activity,
      text: 'داروی بدون برنامه',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      medicationInterval: null,
    );

    final created = await AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'first-dose-no-schedule',
    ).add(
      subject: subject,
      reminderKind: TimelineReminderKind.medicationConsumption,
      occurredAt: now,
    );

    expect(created.parentId, subject.id);
    expect(created.isMedicationConsumptionReminder, isTrue);
    expect(created.text, 'مصرف کردم');
    expect(created.actualTakenAt, isNull);
    expect(created.scheduledAt, isNull);
    expect(created.reminderAt, isNull);
    expect(created.medicationInterval, isNull);
    expect(repository.items['first-dose-no-schedule'], created);
  });

  test('still rejects a configured fixed interval that is zero', () async {
    final repository = _MemoryTimelineRepository();
    final now = DateTime(2026, 12, 13, 9);
    final subject = TimelineItem(
      id: 'subject-medication-invalid-interval',
      type: TimelineItemType.activity,
      text: 'داروی با فاصله نامعتبر',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      medicationInterval: Duration.zero,
    );

    await expectLater(
      AddTimelineFollowUp(
        repository: repository,
        clock: () => now,
        idGenerator: () => 'invalid-dose',
      ).add(
        subject: subject,
        reminderKind: TimelineReminderKind.medicationConsumption,
      ),
      throwsA(isA<FormatException>()),
    );
    expect(repository.items, isEmpty);
  });

  test('allows a user-cleared default occurrence date and time', () async {
    final repository = _MemoryTimelineRepository();
    final now = DateTime(2026, 12, 8, 14, 30);
    final subject = TimelineItem(
      id: 'subject-2',
      type: TimelineItemType.activity,
      text: 'موضوع بدون زمان',
      createdAt: now,
    );

    final created = await AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'entry-without-time',
    ).add(
      subject: subject,
      clearOccurredAt: true,
    );

    expect(created.occurredAt, isNull);
    expect(created.createdAt, now.toUtc());
    expect(created.createdAt.isUtc, isTrue);
    expect(repository.items['entry-without-time']?.occurredAt, isNull);
  });

  test('persists the selected child activity type and its default title',
      () async {
    final repository = _MemoryTimelineRepository();
    final now = DateTime(2026, 12, 8, 20);
    final subject = TimelineItem(
      id: 'subject-3',
      type: TimelineItemType.activity,
      text: 'موضوع اصلی',
      createdAt: now,
    );

    final created = await AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'note-entry-1',
    ).add(
      subject: subject,
      type: TimelineItemType.note,
    );

    expect(created.parentId, subject.id);
    expect(created.createdAt.isUtc, isTrue);
    expect(created.occurredAt!.isUtc, isTrue);
    expect(created.type, TimelineItemType.note);
    expect(created.text, 'یادداشت');
    expect(repository.items['note-entry-1']?.type, TimelineItemType.note);
  });
  test(
      'creates a standalone general reminder using the canonical Timeline item',
      () async {
    final repository = _MemoryTimelineRepository();
    final now = DateTime(2026, 12, 8, 20, 30);
    final subject = TimelineItem(
      id: 'subject-general-reminder',
      type: TimelineItemType.activity,
      text: 'موضوع اصلی',
      createdAt: now,
    );

    final created = await AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'general-reminder-1',
    ).add(
      subject: subject,
      type: TimelineItemType.activity,
      reminderKind: TimelineReminderKind.general,
      reminderAt: now,
    );

    expect(created.parentId, subject.id);
    expect(created.type, TimelineItemType.activity);
    expect(created.isGeneralReminder, isTrue);
    expect(created.isMedicationConsumptionReminder, isFalse);
    expect(created.text, 'یادآور');
    expect(created.occurredAt, now.toUtc());
    expect(created.occurredAt!.isUtc, isTrue);
    expect(created.createdAt.isUtc, isTrue);
    expect(created.reminderAt, now);
    expect(repository.items['general-reminder-1']?.reminderKind,
        TimelineReminderKind.general);
  });

  test('allows a medication reminder without a scheduled notification time',
      () async {
    final repository = _MemoryTimelineRepository();
    final now = DateTime(2026, 12, 8, 21);
    final subject = TimelineItem(
      id: 'subject-med-no-time',
      type: TimelineItemType.activity,
      text: 'موضوع درمان',
      createdAt: now,
    );

    final created = await AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'med-no-time',
    ).add(
      subject: subject,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );

    expect(created.isMedicationConsumptionReminder, isTrue);
    expect(created.reminderAt, isNull);
    expect(created.scheduledAt, isNull);
    expect(created.medicationInterval, const Duration(hours: 8));
  });

  test('creates a follow-up with a calendar date and no selected clock time',
      () async {
    final repository = _MemoryTimelineRepository();
    final now = DateTime(2026, 12, 20, 10);
    final dateOnly = DateTime(2026, 12, 21);
    final subject = TimelineItem(
      id: 'subject-date-only',
      type: TimelineItemType.activity,
      text: 'پیگیری قرارداد',
      createdAt: now,
    );

    final created = await AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'follow-up-date-only',
    ).add(
      subject: subject,
      occurredAt: dateOnly,
      occurredAtHasTime: false,
      reminderKind: TimelineReminderKind.general,
      reminderAt: dateOnly,
      reminderAtHasTime: false,
    );

    expect(created.occurredAt, dateOnly);
    expect(created.occurredAt!.isUtc, isFalse);
    expect(created.createdAt.isUtc, isTrue);
    expect(created.occurredAtHasTime, isFalse);
    expect(created.reminderAt, dateOnly);
    expect(created.reminderAtHasTime, isFalse);
  });

  test('first-dose draft keeps the event zone before a next dose is calculated',
      () async {
    final repository = _MemoryTimelineRepository();
    final now = DateTime.utc(2026, 12, 28, 8);
    final subject = TimelineItem(
      id: 'first-dose-subject',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      reminderKind: TimelineReminderKind.medicationConsumption,
    );

    final draft = await AddTimelineFollowUp(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'first-dose-draft',
      currentTimeZoneId: () => 'Europe/Berlin',
    ).add(
      subject: subject,
      text: 'مصرف کردم',
      occurredAt: now,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      persist: false,
    );

    expect(draft.scheduledAt, isNull);
    expect(draft.reminderAt, isNull);
    expect(draft.timeZoneId, 'Europe/Berlin');
  });
}
