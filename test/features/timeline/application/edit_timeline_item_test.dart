import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

void main() {
  late _RecordingTimelineRepository repository;
  late EditTimelineItem editTimelineItem;

  final original = TimelineItem(
    id: 'item-1',
    type: TimelineItemType.idea,
    text: 'متن قبلی',
    createdAt: DateTime.utc(2026, 8, 26, 12),
    occurredAt: DateTime.utc(2026, 8, 26, 11, 30),
  );

  setUp(() {
    repository = _RecordingTimelineRepository(<String, TimelineItem>{
      original.id: original,
    });
    editTimelineItem = EditTimelineItem(repository: repository);
  });

  test('updates normalized text while preserving Timeline metadata', () async {
    final updated = await editTimelineItem.updateText(
      id: ' item-1 ',
      text: '  متن جدید  ',
    );

    expect(updated.id, original.id);
    expect(updated.type, original.type);
    expect(updated.text, 'متن جدید');
    expect(updated.createdAt, original.createdAt);
    expect(updated.occurredAt, original.occurredAt);
    expect(repository.upsertedItems, <TimelineItem>[updated]);
  });

  test('explicitly replaces completion result on an existing child action',
      () async {
    final child = TimelineItem(
      id: 'action-with-result',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'تماس با پزشک',
      createdAt: DateTime.utc(2026, 8, 26, 8),
      scheduledAt: DateTime.utc(2026, 8, 26, 10),
      description: 'نتیجه قبلی',
    );
    repository.items[child.id] = child;

    final updated = await editTimelineItem.update(
      id: child.id,
      text: child.text,
      replaceDescription: true,
      description: 'تماس انجام شد؛ پاسخ نداد',
      replaceOccurredAt: true,
      occurredAt: DateTime.utc(2026, 8, 26, 10, 20),
      occurredAtHasTime: true,
    );

    expect(updated.id, child.id);
    expect(updated.createdAt, child.createdAt);
    expect(updated.scheduledAt, child.scheduledAt);
    expect(updated.occurredAt, DateTime.utc(2026, 8, 26, 10, 20));
    expect(updated.description, 'تماس انجام شد؛ پاسخ نداد');
    expect(repository.items.values.where((item) => item.id == child.id),
        hasLength(1));
  });

  test('changing entry kind preserves Actual time for note and other kinds',
      () async {
    final updated = await editTimelineItem.update(
      id: original.id,
      text: 'یادداشت ثبت‌شده',
      type: TimelineItemType.note,
      replaceEntryKind: true,
      entryKind: TimelineEntryKind.note,
    );

    expect(updated.type, TimelineItemType.note);
    expect(updated.effectiveEntryKind, TimelineEntryKind.note);
    expect(updated.occurredAt, original.occurredAt);
  });

  test('can replace occurredAt without changing identity metadata', () async {
    final occurredAt = DateTime.utc(2026, 8, 27, 9, 15);

    final updated = await editTimelineItem.update(
      id: original.id,
      text: 'متن جدید',
      replaceOccurredAt: true,
      occurredAt: occurredAt,
    );

    expect(updated.id, original.id);
    expect(updated.type, original.type);
    expect(updated.createdAt, original.createdAt);
    expect(updated.occurredAt, occurredAt);
  });

  test('normalizes a changed child Actual timestamp to UTC', () async {
    final legacyActual = DateTime(2026, 8, 26, 11, 30);
    final changedActual = DateTime(2026, 8, 27, 9, 15);
    final child = TimelineItem(
      id: 'follow-up-local-actual',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'پیگیری',
      createdAt: DateTime(2026, 8, 26, 12),
      occurredAt: legacyActual,
    );
    repository.items[child.id] = child;

    final updated = await editTimelineItem.update(
      id: child.id,
      text: child.text,
      replaceOccurredAt: true,
      occurredAt: changedActual,
    );

    expect(updated.createdAt, child.createdAt);
    expect(updated.createdAt.isUtc, isFalse);
    expect(updated.occurredAt, changedActual.toUtc());
    expect(updated.occurredAt!.isUtc, isTrue);
    expect(updated.occurredAt!.toLocal(), changedActual);
  });

  test(
      'no-op edit preserves legacy local Actual timestamp without reinterpretation',
      () async {
    final legacyActual = DateTime(2020, 3, 21, 8, 30);
    final child = TimelineItem(
      id: 'follow-up-legacy-local',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'پیگیری قدیمی',
      createdAt: DateTime(2020, 3, 20, 12),
      occurredAt: legacyActual,
    );
    repository.items[child.id] = child;

    final updated = await editTimelineItem.update(
      id: child.id,
      text: 'پیگیری قدیمی ویرایش‌شده',
    );

    expect(updated.occurredAt, legacyActual);
    expect(updated.occurredAt!.isUtc, isFalse);
    expect(updated.createdAt.isUtc, isFalse);
  });

  test('can explicitly clear occurredAt', () async {
    final updated = await editTimelineItem.update(
      id: original.id,
      text: original.text,
      replaceOccurredAt: true,
      occurredAt: null,
    );

    expect(updated.occurredAt, isNull);
    expect(updated.createdAt, original.createdAt);
    expect(updated.type, original.type);
  });

  test('can replace type while preserving id and createdAt', () async {
    final occurredAt = DateTime.utc(2026, 8, 28, 8, 45);

    final updated = await editTimelineItem.update(
      id: original.id,
      text: original.text,
      type: TimelineItemType.activity,
      replaceOccurredAt: true,
      occurredAt: occurredAt,
    );

    expect(updated.id, original.id);
    expect(updated.type, TimelineItemType.activity);
    expect(updated.createdAt, original.createdAt);
    expect(updated.occurredAt, occurredAt);
  });

  test('supported type change can preserve existing occurredAt', () async {
    final event = TimelineItem(
      id: 'event-1',
      type: TimelineItemType.event,
      text: 'جلسه',
      createdAt: DateTime.utc(2026, 8, 26, 12),
      occurredAt: DateTime.utc(2026, 8, 27, 10),
    );
    repository.items[event.id] = event;

    final updated = await editTimelineItem.update(
      id: event.id,
      text: event.text,
      type: TimelineItemType.activity,
    );

    expect(updated.type, TimelineItemType.activity);
    expect(updated.occurredAt, event.occurredAt);
  });

  test('changing entry type preserves the independent Actual timestamp',
      () async {
    final updated = await editTimelineItem.update(
      id: original.id,
      text: original.text,
      type: TimelineItemType.note,
    );

    expect(updated.type, TimelineItemType.note);
    expect(updated.occurredAt, original.occurredAt);
    expect(updated.createdAt, original.createdAt);
  });

  test('clears legacy embedded consumption history when editing a reminder',
      () async {
    final takenAt = DateTime(2026, 8, 29, 9, 15);
    final reminder = TimelineItem(
      id: 'medication-1',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: DateTime(2026, 8, 28, 8),
      reminderAt: DateTime(2026, 8, 29, 15, 15),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 6),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: takenAt,
      scheduledAt: DateTime(2026, 8, 28, 8),
      actualTakenAt: takenAt,
      medicationConsumptionHistory: <MedicationConsumptionRecord>[
        MedicationConsumptionRecord(
          id: 'event-1',
          scheduledAt: DateTime(2026, 8, 29, 8),
          actualTakenAt: takenAt,
          medicationName: 'نمونه',
          medicationAmount: 1,
          medicationUnit: 'قرص',
        ),
      ],
    );
    repository.items[reminder.id] = reminder;

    final updated = await editTimelineItem.update(
      id: reminder.id,
      text: 'یادآور داروی ویرایش‌شده',
    );

    expect(updated.text, 'یادآور داروی ویرایش‌شده');
    expect(updated.medicationConsumptionHistory, isEmpty);
    expect(updated.medicationScheduleAnchorAt, takenAt);
    expect(updated.medicationScheduleMode,
        MedicationScheduleMode.fixedFromFirstConsumption);
  });

  test(
      'allows editing a migrated medication reminder when legacy dose details are unknown',
      () async {
    final reminder = TimelineItem(
      id: 'legacy-medication-1',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: DateTime.utc(2026, 8, 28, 8),
      reminderAt: DateTime.utc(2026, 8, 28, 14),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: null,
      medicationUnit: null,
      medicationInterval: const Duration(hours: 6),
      scheduledAt: DateTime.utc(2026, 8, 28, 8),
      actualTakenAt: DateTime.utc(2026, 8, 28, 8, 30),
      medicationConsumptionHistory: <MedicationConsumptionRecord>[
        MedicationConsumptionRecord(
          id: 'legacy-1',
          actualTakenAt: DateTime.utc(2026, 8, 28, 8, 30),
          medicationName: 'نمونه',
        ),
      ],
    );
    repository.items[reminder.id] = reminder;

    final updated = await editTimelineItem.update(
      id: reminder.id,
      text: 'یادآور ویرایش‌شده',
    );

    expect(updated.text, 'یادآور ویرایش‌شده');
    expect(updated.medicationAmount, isNull);
    expect(updated.medicationUnit, isNull);
    expect(updated.medicationConsumptionHistory, isEmpty);
  });

  test(
      'preserves a fixed-first anchor when medication fields are edited without resupplying it',
      () async {
    final anchor = DateTime.utc(2026, 8, 29, 9, 15);
    final reminder = TimelineItem(
      id: 'medication-fixed-first-edit',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime.utc(2026, 8, 28, 8),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 6),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: anchor,
      scheduledAt: anchor.add(const Duration(hours: 6)),
      actualTakenAt: anchor,
    );
    repository.items[reminder.id] = reminder;

    final updated = await editTimelineItem.update(
      id: reminder.id,
      text: 'مصرف دارو - ویرایش‌شده',
      replaceMedication: true,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 6),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      scheduledAt: reminder.scheduledAt,
      actualTakenAt: reminder.actualTakenAt,
    );

    expect(updated.medicationScheduleAnchorAt, anchor);
    expect(updated.medicationScheduleMode,
        MedicationScheduleMode.fixedFromFirstConsumption);
  });

  test('clears the fixed-first anchor when switching to a floating schedule',
      () async {
    final anchor = DateTime.utc(2026, 8, 29, 9, 15);
    final reminder = TimelineItem(
      id: 'medication-switch-to-floating',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime.utc(2026, 8, 28, 8),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 6),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: anchor,
      scheduledAt: anchor.add(const Duration(hours: 6)),
      actualTakenAt: anchor,
    );
    repository.items[reminder.id] = reminder;

    final updated = await editTimelineItem.update(
      id: reminder.id,
      text: reminder.text,
      replaceMedication: true,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 6),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      scheduledAt: reminder.scheduledAt,
      actualTakenAt: reminder.actualTakenAt,
    );

    expect(updated.medicationScheduleAnchorAt, isNull);
    expect(updated.medicationScheduleMode,
        MedicationScheduleMode.floatingFromLastConsumption);
  });

  test('rejects invalid medication amounts without replacing stored data',
      () async {
    final reminder = TimelineItem(
      id: 'medication-validation-1',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: DateTime.utc(2026, 8, 28, 8),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 2,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    repository.items[reminder.id] = reminder;

    for (final invalidAmount in <double?>[
      null,
      0,
      -1,
      double.nan,
      double.infinity,
      double.negativeInfinity,
    ]) {
      await expectLater(
        editTimelineItem.update(
          id: reminder.id,
          text: reminder.text,
          replaceMedication: true,
          reminderKind: TimelineReminderKind.medicationConsumption,
          medicationName: 'نمونه',
          medicationAmount: invalidAmount,
          medicationUnit: 'قرص',
          medicationInterval: const Duration(hours: 8),
          medicationScheduleMode:
              MedicationScheduleMode.floatingFromLastConsumption,
        ),
        throwsFormatException,
      );
      expect(repository.items[reminder.id], same(reminder));
      expect(repository.upsertedItems, isEmpty);
    }
  });

  test('rejects an empty medication unit without replacing stored data',
      () async {
    final reminder = TimelineItem(
      id: 'medication-validation-unit',
      parentId: 'subject-1',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: DateTime.utc(2026, 8, 28, 8),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 2,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    repository.items[reminder.id] = reminder;

    await expectLater(
      editTimelineItem.update(
        id: reminder.id,
        text: reminder.text,
        replaceMedication: true,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 2,
        medicationUnit: '   ',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.floatingFromLastConsumption,
      ),
      throwsFormatException,
    );

    expect(repository.items[reminder.id], same(reminder));
    expect(repository.upsertedItems, isEmpty);
  });

  test('rejects empty text before writing', () async {
    await expectLater(
      editTimelineItem.updateText(id: original.id, text: '   '),
      throwsArgumentError,
    );

    expect(repository.upsertedItems, isEmpty);
  });

  test('rejects empty id before repository lookup', () async {
    await expectLater(
      editTimelineItem.updateText(id: '   ', text: 'متن'),
      throwsArgumentError,
    );

    expect(repository.findRequests, isEmpty);
    expect(repository.upsertedItems, isEmpty);
  });

  test('fails when the Timeline item does not exist', () async {
    await expectLater(
      editTimelineItem.updateText(id: 'missing', text: 'متن جدید'),
      throwsStateError,
    );

    expect(repository.findRequests, <String>['missing']);
    expect(repository.upsertedItems, isEmpty);
  });
  test(
      'stores explicit date-only precision for occurrence, next action and reminder',
      () async {
    final dateOnly = DateTime(2026, 12, 21);
    final updated = await editTimelineItem.update(
      id: original.id,
      text: 'موضوع با تاریخ بدون ساعت',
      replaceOccurredAt: true,
      occurredAt: dateOnly,
      occurredAtHasTime: false,
      replaceNextActionAt: true,
      nextActionAt: dateOnly,
      nextActionAtHasTime: false,
      replaceReminderAt: true,
      reminderAt: dateOnly,
      reminderAtHasTime: false,
    );

    expect(updated.occurredAt, dateOnly);
    expect(updated.occurredAtHasTime, isFalse);
    expect(updated.nextActionAt, dateOnly);
    expect(updated.nextActionAtHasTime, isFalse);
    expect(updated.reminderAt, dateOnly);
    expect(updated.reminderAtHasTime, isFalse);
  });

  test('preserves date-only precision when editing unrelated fields', () async {
    final dateOnly = DateTime(2026, 12, 21);
    final item = TimelineItem(
      id: 'date-only-edit',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع',
      createdAt: DateTime.utc(2026, 12, 20, 10),
      occurredAt: dateOnly,
      occurredAtHasTime: false,
      nextActionAt: dateOnly,
      nextActionAtHasTime: false,
      reminderAt: dateOnly,
      reminderAtHasTime: false,
    );
    repository.items[item.id] = item;

    final updated = await editTimelineItem.update(
      id: item.id,
      text: 'متن ویرایش‌شده',
    );

    expect(updated.occurredAtHasTime, isFalse);
    expect(updated.nextActionAtHasTime, isFalse);
    expect(updated.reminderAtHasTime, isFalse);
  });
}

class _RecordingTimelineRepository implements TimelineRepository {
  _RecordingTimelineRepository(this.items);

  final Map<String, TimelineItem> items;
  final List<String> findRequests = <String>[];
  final List<TimelineItem> upsertedItems = <TimelineItem>[];

  @override
  Future<bool> deleteById(String id) async => false;

  @override
  Future<TimelineItem?> findById(String id) async {
    findRequests.add(id);
    return items[id];
  }

  @override
  Future<void> upsert(TimelineItem item) async {
    upsertedItems.add(item);
    items[item.id] = item;
  }

  @override
  Future<List<TimelineItem>> listNewestFirst() async => items.values.toList();
}
