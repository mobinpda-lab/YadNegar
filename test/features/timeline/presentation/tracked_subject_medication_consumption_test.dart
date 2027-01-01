import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_screen.dart';
import 'package:yadnegar/theme/app_theme.dart';

class _MemoryTimelineRepository
    implements
        TimelineRepository,
        AtomicFirstMedicationConsumptionRepository,
        AtomicMedicationConsumptionEditRepository,
        AtomicMedicationConsumptionDeleteRepository {
  _MemoryTimelineRepository(this.items) {
    final original = List<TimelineItem>.of(items);
    items.clear();
    for (final item in original) {
      final history = item.medicationConsumptionHistory;
      if (history.isEmpty ||
          item.parentId == null ||
          !item.isMedicationConsumptionReminder) {
        items.add(item);
        continue;
      }
      items.add(_withoutLegacyHistory(item));
      for (final record in history) {
        items.add(TimelineItem(
          id: 'medication-dose-${item.parentId}-${record.id}',
          parentId: item.parentId,
          type: TimelineItemType.activity,
          text: 'مصرف دارو',
          createdAt: record.actualTakenAt,
          occurredAt: record.actualTakenAt,
          reminderKind: TimelineReminderKind.medicationConsumptionEvent,
          medicationName: record.medicationName,
          medicationAmount: record.medicationAmount,
          medicationUnit: record.medicationUnit,
          scheduledAt: record.scheduledAt,
          actualTakenAt: record.actualTakenAt,
          medicationScheduleSourceId: item.id,
        ));
      }
    }
  }

  final List<TimelineItem> items;

  TimelineItem _withoutLegacyHistory(TimelineItem item) => TimelineItem(
        id: item.id,
        type: item.type,
        entryKind: item.entryKind,
        text: item.text,
        createdAt: item.createdAt,
        description: item.description,
        subjectType: item.subjectType,
        projectId: item.projectId,
        categoryId: item.categoryId,
        tagIds: item.tagIds,
        nextActionAt: item.nextActionAt,
        nextActionAtHasTime: item.nextActionAtHasTime,
        parentId: item.parentId,
        occurredAt: item.occurredAt,
        occurredAtHasTime: item.occurredAtHasTime,
        reminderAt: item.reminderAt,
        reminderAtHasTime: item.reminderAtHasTime,
        reminderRecurrence: item.reminderRecurrence,
        reminderKind: item.reminderKind,
        followUpStatus: item.followUpStatus,
        medicationName: item.medicationName,
        medicationAmount: item.medicationAmount,
        medicationUnit: item.medicationUnit,
        medicationInterval: item.medicationInterval,
        medicationScheduleMode: item.medicationScheduleMode,
        medicationScheduleAnchorAt: item.medicationScheduleAnchorAt,
        medicationScheduleSourceId: item.medicationScheduleSourceId,
        medicationDailyTimesMinutes: item.medicationDailyTimesMinutes,
        scheduledAt: item.scheduledAt,
        scheduledAtHasTime: item.scheduledAtHasTime,
        actualTakenAt: item.actualTakenAt,
      );

  @override
  Future<TimelineItem> recordMedicationConsumption({
    required String reminderId,
    required DateTime actualTakenAt,
    required TimelineItem Function(TimelineItem current, DateTime actualTakenAt)
        finalize,
    required TimelineItem Function(TimelineItem current, DateTime actualTakenAt)
        createEvent,
  }) async {
    final index = items.indexWhere((candidate) => candidate.id == reminderId);
    if (index < 0) throw StateError('Missing reminder: $reminderId');
    final current = items[index];
    final event = createEvent(current, actualTakenAt);
    if (items.any((candidate) => candidate.id == event.id)) return current;
    final updated = finalize(current, actualTakenAt);
    items[index] = updated;
    items.add(event);
    return updated;
  }

  @override
  Future<TimelineItem> createAndRecordFirstMedicationConsumption({
    required TimelineItem item,
    required DateTime actualTakenAt,
    required TimelineItem Function(TimelineItem item, DateTime actualTakenAt)
        finalize,
    required TimelineItem Function(TimelineItem item, DateTime actualTakenAt)
        createEvent,
  }) async {
    final event = createEvent(item, actualTakenAt);
    final existingEvent =
        items.where((candidate) => candidate.id == event.id).toList();
    if (existingEvent.isNotEmpty) {
      final active = items
          .where((candidate) =>
              candidate.parentId == item.parentId &&
              candidate.isMedicationConsumptionReminder)
          .toList();
      if (active.length == 1) return active.single;
    }
    if (items.any((candidate) => candidate.id == item.id)) {
      throw StateError('Duplicate timeline item id: ${item.id}');
    }
    final completed = finalize(item, actualTakenAt);
    items.addAll(<TimelineItem>[completed, event]);
    return completed;
  }

  @override
  Future<bool> deleteById(String id) async {
    final before = items.length;
    items.removeWhere((item) => item.id == id);
    return items.length != before;
  }

  @override
  Future<TimelineItem?> findById(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<TimelineItem>> listNewestFirst() async {
    final result = List<TimelineItem>.of(items)
      ..sort((left, right) => right.timelineAt.compareTo(left.timelineAt));
    return result;
  }

  @override
  Future<TimelineItem?> updateById(
    String id,
    TimelineItem Function(TimelineItem current) update,
  ) async {
    final index = items.indexWhere((item) => item.id == id);
    if (index == -1) return null;
    final updated = update(items[index]);
    items[index] = updated;
    return updated;
  }

  @override
  Future<TimelineItem> updateMedicationConsumptionRecord({
    required String eventId,
    required TimelineItem Function(TimelineItem current) updateEvent,
    required TimelineItem Function(
            TimelineItem current, List<TimelineItem> updatedEvents)
        updateActiveReminder,
    required TimelineItem Function(
            TimelineItem current, TimelineItem activeReminder)
        updateSubject,
  }) async {
    final eventIndex = items.indexWhere((item) => item.id == eventId);
    if (eventIndex < 0) {
      throw StateError('Missing medication consumption event.');
    }
    final currentEvent = items[eventIndex];
    final sourceId = currentEvent.medicationScheduleSourceId;
    final parentId = currentEvent.parentId;
    if (sourceId == null || parentId == null) {
      throw StateError('Invalid event relationship.');
    }
    final activeIndex = items.indexWhere((item) => item.id == sourceId);
    final subjectIndex = items.indexWhere((item) => item.id == parentId);
    if (activeIndex < 0 || subjectIndex < 0) {
      throw StateError('Missing active reminder or subject.');
    }
    final updatedEvent = updateEvent(currentEvent);
    final updatedEvents = items
        .where((item) =>
            item.isMedicationConsumptionEvent &&
            item.medicationScheduleSourceId == sourceId)
        .map((item) => item.id == eventId ? updatedEvent : item)
        .toList(growable: false);
    final updatedActive =
        updateActiveReminder(items[activeIndex], updatedEvents);
    final updatedSubject = updateSubject(items[subjectIndex], updatedActive);
    items[eventIndex] = updatedEvent;
    items[activeIndex] = updatedActive;
    items[subjectIndex] = updatedSubject;
    return updatedEvent;
  }

  @override
  Future<TimelineItem> deleteMedicationConsumptionRecord({
    required String eventId,
    required TimelineItem Function(
            TimelineItem current, List<TimelineItem> remainingEvents)
        updateActiveReminder,
    required TimelineItem Function(
            TimelineItem current, TimelineItem activeReminder)
        updateSubject,
  }) async {
    final eventIndex = items.indexWhere((item) => item.id == eventId);
    if (eventIndex < 0) {
      throw StateError('Missing medication consumption event.');
    }
    final event = items[eventIndex];
    if (!event.isMedicationConsumptionEvent ||
        event.parentId == null ||
        event.medicationScheduleSourceId == null) {
      throw StateError('Invalid medication consumption event relationship.');
    }
    final sourceId = event.medicationScheduleSourceId!;
    final parentId = event.parentId!;
    final activeIndex = items.indexWhere((item) => item.id == sourceId);
    final subjectIndex = items.indexWhere((item) => item.id == parentId);
    if (activeIndex < 0 || subjectIndex < 0) {
      throw StateError('Missing active reminder or subject.');
    }
    final remaining = items
        .where((item) =>
            item.isMedicationConsumptionEvent &&
            item.medicationScheduleSourceId == sourceId &&
            item.id != eventId)
        .toList(growable: false);
    final active = updateActiveReminder(items[activeIndex], remaining);
    final subject = updateSubject(items[subjectIndex], active);
    items.removeAt(eventIndex);
    items[items.indexWhere((item) => item.id == sourceId)] = active;
    items[items.indexWhere((item) => item.id == parentId)] = subject;
    return active;
  }

  @override
  Future<void> upsert(TimelineItem item) async {
    final index = items.indexWhere((candidate) => candidate.id == item.id);
    if (index == -1) {
      items.add(item);
    } else {
      items[index] = item;
    }
  }
}

class _FakeReminderScheduler implements TimelineReminderScheduler {
  TimelineItem? scheduledItem;
  String? cancelledId;
  bool failScheduling = false;
  bool failCancellation = false;
  TimelineReminderScheduleResult scheduleResult =
      TimelineReminderScheduleResult.scheduled;
  int scheduleCalls = 0;

  @override
  Future<TimelineReminderScheduleResult> schedule(TimelineItem item) async {
    scheduleCalls++;
    if (failScheduling) throw StateError('scheduler unavailable');
    scheduledItem = item;
    return scheduleResult;
  }

  @override
  Future<void> cancel(String timelineItemId) async {
    cancelledId = timelineItemId;
    if (failCancellation) throw StateError('notification cancellation failed');
  }

  @override
  Future<void> reconcile(Iterable<TimelineItem> items) async {}
}

class _FakeMedicationRecorder extends RecordMedicationConsumption {
  _FakeMedicationRecorder(
      this.result, AtomicMedicationConsumptionRepository repository)
      : super(repository);

  final TimelineItem result;
  TimelineItem? receivedReminder;
  DateTime? receivedActualTakenAt;
  Completer<TimelineItem>? pendingResult;
  int callCount = 0;

  @override
  Future<TimelineItem> call({
    required TimelineItem reminder,
    DateTime? actualTakenAt,
  }) async {
    callCount++;
    receivedReminder = reminder;
    receivedActualTakenAt = actualTakenAt;
    final pending = pendingResult;
    final value = pending == null ? result : await pending.future;
    final takenAt = (actualTakenAt ?? DateTime.now()).toUtc();
    await repository.upsert(value);
    if (reminder.parentId != null) {
      await repository.upsert(TimelineItem(
        id: 'medication-dose-${reminder.parentId}-dose-${takenAt.toUtc().microsecondsSinceEpoch}',
        parentId: reminder.parentId,
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: takenAt,
        occurredAt: takenAt,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        medicationName: reminder.medicationName ?? reminder.text,
        medicationAmount: reminder.medicationAmount,
        medicationUnit: reminder.medicationUnit,
        scheduledAt: reminder.scheduledAt,
        actualTakenAt: takenAt,
        medicationScheduleSourceId: reminder.id,
      ));
    }
    return value;
  }
}

Future<void> _enterMedicationValue(
  WidgetTester tester, {
  required String rowMenuKey,
  required String customLabel,
  required String inputKey,
  required String value,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  final row = find.byKey(Key(rowMenuKey));
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
  await tester.tap(find.text(customLabel).last);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(Key(inputKey)), value);
  await tester.tap(find.text('تأیید').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'past scheduled medication dose is marked unrecorded without creating consumption history',
      (
    tester,
  ) async {
    final now = DateTime(2026, 12, 12, 12);
    final plannedAt = DateTime(2026, 12, 12, 8);
    final subject = TimelineItem(
      id: 'med-root-missed-dose',
      type: TimelineItemType.activity,
      text: 'داروی روزانه',
      createdAt: DateTime(2026, 12, 10, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
    );
    final reminder = TimelineItem(
      id: 'med-reminder-missed-dose',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'نوبت مصرف',
      createdAt: DateTime(2026, 12, 12, 7),
      reminderKind: TimelineReminderKind.medicationConsumption,
      scheduledAt: plannedAt,
      medicationName: 'داروی نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
    );
    final repository = _MemoryTimelineRepository([subject, reminder]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused-missed-dose',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final missedDose = find.byKey(
      const Key(
          'tracked-subject-medication-missed-dose-med-reminder-missed-dose'),
    );
    expect(missedDose, findsOneWidget);
    expect(
      tester.widget<Text>(missedDose).data,
      contains('مصرف ثبت‌نشده • برنامه:'),
    );
    expect(
      tester.widget<Text>(missedDose).style?.color,
      YadNegarTheme.semanticColorsOf(
        tester.element(missedDose),
      ).dangerForeground,
    );
    expect(find.textContaining('دیرتر از موعد'), findsNothing);

    final unchanged = await repository.findById(reminder.id);
    expect(unchanged, isNotNull);
    expect(unchanged!.actualTakenAt, isNull);
    expect(unchanged.medicationConsumptionHistory, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'medication next-dose relative label refreshes for future, now and overdue times',
      (
    tester,
  ) async {
    var now = DateTime(2026, 12, 12, 8);
    final dueAt = DateTime(2026, 12, 12, 10);
    final subject = TimelineItem(
      id: 'medication-subject',
      type: TimelineItemType.activity,
      text: 'داروی نمونه',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
    );
    final reminder = TimelineItem(
      id: 'medication-reminder',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'نوبت مصرف',
      createdAt: now,
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: dueAt,
      scheduledAt: dueAt,
      medicationName: 'نمونه',
    );
    final repository = _MemoryTimelineRepository([subject, reminder]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final relative = find.byKey(
      const Key('tracked-subject-medication-next-dose-relative'),
    );
    expect(find.text('تا مصرف بعدی: ۲ ساعت مانده'), findsOneWidget);
    expect(find.text('اقدام بعدی'), findsNothing);
    expect(find.byKey(const Key('tracked-subject-reminder-value')),
        findsOneWidget);

    now = dueAt;
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('موعد مصرف همین حالاست'), findsOneWidget);

    now = dueAt.add(const Duration(minutes: 5));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('از موعد مصرف: ۵ دقیقه گذشته'), findsOneWidget);
    expect(tester.widget<Text>(relative).data, 'از موعد مصرف: ۵ دقیقه گذشته');

    await tester.pumpWidget(const SizedBox.shrink());
  });

  // D-044: never derive a first dose from the current clock when no valid anchor exists.
  testWidgets(
      'medication next dose stays hidden without a valid planned or actual dose time',
      (
    tester,
  ) async {
    final now = DateTime(2026, 12, 12, 8);
    final subject = TimelineItem(
      id: 'medication-subject-without-dose-time',
      type: TimelineItemType.activity,
      text: 'داروی نمونه',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
    );
    final repository = _MemoryTimelineRepository([subject]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('tracked-subject-medication-summary')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tracked-subject-medication-next-dose-card')),
      findsNothing,
    );
    expect(find.text('مصرف بعدی'), findsNothing);
    expect(
      tester
          .widget<Semantics>(
            find.byKey(const Key('tracked-subject-reminder-value')),
          )
          .properties
          .label,
      'یادآور مصرف دارو: تنظیم یادآور مصرف دارو',
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'next action and reminder rows are conditional and countdown refreshes', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 12, 8);
    final dueAt = DateTime(2026, 12, 12, 10);
    final subject = TimelineItem(
      id: 'follow-up-subject',
      type: TimelineItemType.activity,
      text: 'موضوع نمونه',
      createdAt: now,
      subjectType: TrackedSubjectType.followUp,
      nextActionAt: dueAt,
    );
    final repository = _MemoryTimelineRepository([subject]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('tracked-subject-next-action')),
      findsOneWidget,
    );
    expect(find.text('تا اقدام بعدی: ۲ ساعت مانده'), findsOneWidget);
    expect(find.text('یادآور'), findsNothing);
    expect(
      find.byKey(const Key('tracked-subject-reminder-row')),
      findsNothing,
    );
    final remindersTile = find.byKey(
      const PageStorageKey<String>('tracked-subject-reminders'),
    );
    expect(remindersTile, findsOneWidget);
    await tester.ensureVisible(remindersTile);
    await tester.tap(remindersTile);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('tracked-subject-reminder-empty')),
      findsOneWidget,
    );

    now = dueAt;
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('موعد اقدام بعدی همین حالاست'), findsOneWidget);

    now = dueAt.add(const Duration(minutes: 5));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('از موعد اقدام بعدی: ۵ دقیقه گذشته'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'medication confirmation passes the date and time selected in Persian pickers to the recorder',
    (tester) async {
      // This interaction opens the canonical editor in a modal bottom sheet.
      // Use a realistic portrait phone viewport so the date/time controls are
      // inside the sheet's hit-testable area rather than clipped by the
      // default 800x600 landscape test surface.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final plannedAt = DateTime(2026, 9, 27, 8);
      final initialActualAt = DateTime(2026, 9, 27, 9, 17);
      final selectedActualAt = DateTime(2026, 9, 30, 10, 42);
      final nextDueAt = selectedActualAt.add(const Duration(hours: 8));
      final subject = TimelineItem(
        id: 'edited-dose-subject',
        type: TimelineItemType.activity,
        text: 'داروی نمونه',
        createdAt: plannedAt,
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      );
      final reminder = TimelineItem(
        id: 'edited-dose-reminder',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'نوبت مصرف',
        createdAt: plannedAt,
        reminderAt: plannedAt,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode: MedicationScheduleMode.fixedInterval,
        scheduledAt: plannedAt,
      );
      final recorded = TimelineItem(
        id: reminder.id,
        parentId: reminder.parentId,
        type: reminder.type,
        text: reminder.text,
        createdAt: reminder.createdAt,
        reminderAt: nextDueAt,
        reminderKind: reminder.reminderKind,
        medicationName: reminder.medicationName,
        medicationAmount: reminder.medicationAmount,
        medicationUnit: reminder.medicationUnit,
        medicationInterval: reminder.medicationInterval,
        medicationScheduleMode: MedicationScheduleMode.fixedInterval,
        scheduledAt: nextDueAt,
        actualTakenAt: selectedActualAt.toUtc(),
      );
      final repository = _MemoryTimelineRepository([subject, reminder]);
      final recorder = _FakeMedicationRecorder(recorded, repository);
      final scheduler = _FakeReminderScheduler();

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectDetail(
              subject: subject,
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => initialActualAt,
                idGenerator: () => 'unused-edited-dose',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              reminderScheduler: scheduler,
              recordMedicationConsumption: recorder,
              clock: () => initialActualAt,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final action = find.byKey(const Key('tracked-subject-add-follow-up'));
      expect(action, findsOneWidget);
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();

      expect(find.text('ثبت مصرف دارو'), findsOneWidget);
      expect(recorder.callCount, 0);
      expect((await repository.findById(reminder.id))?.actualTakenAt, isNull);

      final dateTimeField = find.byKey(const Key('follow-up-date-time-field'));
      await tester.ensureVisible(dateTimeField);
      await tester.tap(dateTimeField);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('follow-up-occurrence-custom-picker')),
      );
      await tester.pumpAndSettle();

      final selectedDay = find.byKey(const ValueKey('jalali-day-8'));
      expect(selectedDay, findsOneWidget);
      await tester.tap(selectedDay);
      await tester.tap(find.byKey(const ValueKey('jalali-date-confirm')));
      await tester.pumpAndSettle();

      // The unified selection flow opens the clock after the calendar date.
      await tester
          .tap(find.byKey(const ValueKey('universal-time-manual-toggle')));
      await tester.pumpAndSettle();
      final manualTime =
          find.byKey(const ValueKey('universal-time-manual-input'));
      await tester.enterText(manualTime, '10:42');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('universal-time-save')));
      await tester.pumpAndSettle();

      expect(find.text('ثبت مصرف دارو'), findsOneWidget);
      expect(recorder.callCount, 0);
      await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
      await tester.pumpAndSettle();

      expect(recorder.callCount, 1);
      expect(recorder.receivedReminder?.id, reminder.id);
      expect(recorder.receivedActualTakenAt, selectedActualAt);
      expect(recorder.receivedReminder?.scheduledAt, plannedAt);
      expect(recorder.receivedReminder?.reminderAt, plannedAt);

      final persisted = await repository.findById(reminder.id);
      expect(persisted?.actualTakenAt, selectedActualAt.toUtc());
      final persistedEvent = repository.items
          .singleWhere((item) => item.isMedicationConsumptionEvent);
      expect(persistedEvent.scheduledAt, plannedAt);
      expect(persistedEvent.actualTakenAt, selectedActualAt.toUtc());
      expect(persistedEvent.medicationScheduleSourceId, reminder.id);
      expect(persisted?.scheduledAt, nextDueAt);
      expect(persisted?.reminderAt, nextDueAt);
      expect(scheduler.scheduledItem?.id, reminder.id);
      expect(scheduler.scheduledItem?.reminderAt, nextDueAt);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('early medication consumption timing uses yellow status', (
    tester,
  ) async {
    final scheduledAt = DateTime(2026, 12, 12, 8);
    final takenAt = DateTime(2026, 12, 12, 7, 30);
    final subject = TimelineItem(
      id: 'subject-early',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: scheduledAt,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
    );
    final baselineAt = scheduledAt.subtract(const Duration(hours: 8));
    final baselineHistory = MedicationConsumptionRecord(
      id: 'dose-baseline',
      scheduledAt: baselineAt,
      actualTakenAt: baselineAt,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
    );
    final history = MedicationConsumptionRecord(
      id: 'dose-early',
      scheduledAt: scheduledAt,
      actualTakenAt: takenAt,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
    );
    final secondHistory = MedicationConsumptionRecord(
      id: 'dose-late',
      scheduledAt: scheduledAt,
      actualTakenAt: scheduledAt.add(const Duration(minutes: 20)),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
    );
    final onTimeHistory = MedicationConsumptionRecord(
      id: 'dose-on-time',
      scheduledAt: scheduledAt,
      actualTakenAt: scheduledAt,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
    );
    final medication = TimelineItem(
      id: 'med-early',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduledAt,
      reminderAt: scheduledAt,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      scheduledAt: scheduledAt,
      actualTakenAt: takenAt,
      medicationConsumptionHistory: <MedicationConsumptionRecord>[
        baselineHistory,
        history,
        secondHistory,
        onTimeHistory,
      ],
    );
    final repository = _MemoryTimelineRepository([subject, medication]);

    await tester.pumpWidget(
      MaterialApp(
        theme: YadNegarTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => takenAt,
              idGenerator: () => 'unused',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => takenAt,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final status = tester.widget<Text>(
      find.byKey(const Key(
          'tracked-subject-medication-timing-medication-dose-subject-early-dose-early')),
    );
    final colors = YadNegarTheme.light().extension<YadNegarSemanticColors>()!;
    expect(status.data, startsWith('زودتر از موعد'));
    expect(
      find.byKey(const Key(
          'tracked-subject-medication-timing-medication-dose-subject-early-dose-baseline')),
      findsNothing,
      reason: 'The first actual dose is the neutral schedule baseline.',
    );
    expect(status.style?.color, const Color(0xFF514900));
    final statusPill = tester.widget<DecoratedBox>(
      find.byKey(const Key(
          'tracked-subject-medication-timing-pill-medication-dose-subject-early-dose-early')),
    );
    final pillDecoration = statusPill.decoration as BoxDecoration;
    expect(pillDecoration.color, const Color(0xFFFFFBD1));
    expect(pillDecoration.border, isNotNull);
    final statusIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const Key(
            'tracked-subject-medication-timing-pill-medication-dose-subject-early-dose-early')),
        matching: find.byIcon(Icons.schedule_rounded),
      ),
    );
    expect(statusIcon.color, const Color(0xFF8A7600));
    expect(
      find.byKey(const Key(
          'tracked-subject-medication-history-card-medication-dose-subject-early-dose-early')),
      findsOneWidget,
    );
    final earlyHistoryDate = tester.widget<Text>(
      find.byKey(const Key(
          'tracked-subject-medication-history-medication-dose-subject-early-dose-early')),
    );
    expect(earlyHistoryDate.data, 'شنبه ۲۱ آذر ۱۴۰۵ _ ۰۷:۳۰');
    expect(
      find.byKey(const Key(
          'tracked-subject-medication-history-card-medication-dose-subject-early-dose-late')),
      findsOneWidget,
      reason:
          'Each consumption history event must render in its own separate card.',
    );
    expect(
      find.byKey(const Key(
          'tracked-subject-medication-timing-medication-dose-subject-early-dose-late')),
      findsOneWidget,
    );
    final lateStatus = tester.widget<Text>(
      find.byKey(const Key(
          'tracked-subject-medication-timing-medication-dose-subject-early-dose-late')),
    );
    expect(lateStatus.data, startsWith('دیرتر از موعد'));
    expect(lateStatus.style?.color, colors.dangerForeground);
    final latePill = tester.widget<DecoratedBox>(
      find.byKey(const Key(
          'tracked-subject-medication-timing-pill-medication-dose-subject-early-dose-late')),
    );
    expect(
        (latePill.decoration as BoxDecoration).color, colors.dangerBackground);
    final lateIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(
          const Key(
              'tracked-subject-medication-timing-pill-medication-dose-subject-early-dose-late'),
        ),
        matching: find.byIcon(Icons.error_outline_rounded),
      ),
    );
    expect(lateIcon.color, colors.dangerIcon);
    final onTimeStatus = tester.widget<Text>(
      find.byKey(const Key(
          'tracked-subject-medication-timing-medication-dose-subject-early-dose-on-time')),
    );
    expect(onTimeStatus.data, 'به‌موقع');
    expect(onTimeStatus.style?.color, colors.successForeground);
    final onTimePill = tester.widget<DecoratedBox>(
      find.byKey(const Key(
          'tracked-subject-medication-timing-pill-medication-dose-subject-early-dose-on-time')),
    );
    expect((onTimePill.decoration as BoxDecoration).color,
        colors.successBackground);
    final onTimeIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(
          const Key(
              'tracked-subject-medication-timing-pill-medication-dose-subject-early-dose-on-time'),
        ),
        matching: find.byIcon(Icons.check_circle_outline_rounded),
      ),
    );
    expect(onTimeIcon.color, colors.successIcon);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'consumption action records the result and reschedules the same reminder',
      (
    tester,
  ) async {
    final scheduledAt = DateTime(2026, 9, 27, 8);
    final takenAt = DateTime(2026, 9, 27, 9, 17);
    final nextDueAt = takenAt.add(const Duration(hours: 8));
    final subject = TimelineItem(
      id: 'subject-1',
      type: TimelineItemType.activity,
      text: 'پیگیری درمان',
      createdAt: scheduledAt,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: scheduledAt,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
    );
    final medication = TimelineItem(
      id: 'med-1',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'یادآور مصرف',
      createdAt: scheduledAt,
      reminderAt: scheduledAt,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: scheduledAt,
    );
    final updated = TimelineItem(
      id: medication.id,
      parentId: medication.parentId,
      type: medication.type,
      text: medication.text,
      createdAt: medication.createdAt,
      reminderAt: nextDueAt,
      reminderKind: medication.reminderKind,
      medicationName: medication.medicationName,
      medicationAmount: medication.medicationAmount,
      medicationUnit: medication.medicationUnit,
      medicationInterval: medication.medicationInterval,
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      scheduledAt: nextDueAt,
      actualTakenAt: takenAt,
    );
    final previousDoseAt = scheduledAt.subtract(const Duration(hours: 8));
    final previousDose = TimelineItem(
      id: 'medication-dose-subject-1-baseline',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: previousDoseAt,
      occurredAt: previousDoseAt,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      scheduledAt: previousDoseAt,
      actualTakenAt: previousDoseAt,
      medicationScheduleSourceId: medication.id,
    );
    final repository =
        _MemoryTimelineRepository([subject, medication, previousDose]);
    final recorder = _FakeMedicationRecorder(updated, repository);
    final scheduler = _FakeReminderScheduler();

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => scheduledAt,
              idGenerator: () => 'unused',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            reminderScheduler: scheduler,
            recordMedicationConsumption: recorder,
            clock: () => takenAt,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final action = find.byKey(const Key('tracked-subject-add-follow-up'));
    expect(action, findsOneWidget);
    final detailScaffold = tester.widget<Scaffold>(
      find.ancestor(of: action, matching: find.byType(Scaffold)).first,
    );
    expect(detailScaffold.floatingActionButton, isNull);
    expect(detailScaffold.bottomNavigationBar, isNotNull);
    final detailBodyRect = tester.getRect(
      find.byKey(const Key('tracked-subject-detail-scroll')),
    );
    final detailActionRect = tester.getRect(action);
    expect(
      detailBodyRect.bottom,
      lessThanOrEqualTo(detailActionRect.top),
      reason: 'The docked medication action must not cover timeline content.',
    );

    recorder.pendingResult = Completer<TimelineItem>();
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    expect(find.byKey(const Key('follow-up-occurrence-value')), findsOneWidget);
    expect(find.text('افزودن زمان'), findsNothing);
    expect(find.text('تاریخ مصرف'), findsNothing);
    expect(find.text('ساعت مصرف'), findsNothing);
    expect(recorder.callCount, 0);
    expect((await repository.findById(medication.id))?.actualTakenAt, isNull);
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pump();
    expect(find.text('در حال ثبت...'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(action).onPressed, isNull);
    // D-038 changed the follow-up row from ListTile to a Card/InkWell layout.
    // Keep verifying that an in-flight medication record cannot be edited.
    final medicationCard = find.byKey(const Key('follow-up-med-1'));
    final medicationTapTarget = find.descendant(
      of: medicationCard,
      matching: find.byType(InkWell),
    );
    expect(medicationTapTarget, findsOneWidget);
    expect(tester.widget<InkWell>(medicationTapTarget).onTap, isNull);
    await tester.tap(action);
    expect(recorder.callCount, 1);
    recorder.pendingResult!.complete(updated);
    await tester.pumpAndSettle();

    expect(recorder.receivedReminder?.id, medication.id);
    expect(recorder.receivedReminder?.scheduledAt, scheduledAt);
    final persistedMedication =
        repository.items.singleWhere((item) => item.id == medication.id);
    expect(persistedMedication.actualTakenAt, takenAt);
    final persistedEvent = repository.items.singleWhere(
      (item) =>
          item.isMedicationConsumptionEvent &&
          item.actualTakenAt == takenAt.toUtc(),
    );
    expect(persistedEvent.medicationScheduleSourceId, medication.id);
    expect(persistedEvent.actualTakenAt, takenAt.toUtc());
    final loadedFollowUps =
        await LoadTimelineFollowUps(repository: repository).load(subject.id);
    final loadedMedicationEvents = loadedFollowUps
        .where((item) => item.isMedicationConsumptionEvent)
        .toList(growable: false);
    expect(
      loadedMedicationEvents,
      hasLength(2),
      reason:
          'The canonical loader must retain the earlier baseline and new independent dose event.',
    );
    expect(loadedMedicationEvents.map((item) => item.id),
        containsAll(<String>[previousDose.id, persistedEvent.id]));
    expect(
        repository.items
            .singleWhere((item) => item.id == medication.id)
            .reminderAt,
        nextDueAt);
    expect(
        repository.items
            .singleWhere((item) => item.id == subject.id)
            .reminderAt,
        nextDueAt);
    expect(scheduler.cancelledId, subject.id);
    expect(scheduler.scheduledItem?.id, medication.id);
    expect(scheduler.scheduledItem?.reminderAt, nextDueAt);
    expect(find.text('مصرف ثبت شد و نوبت بعدی زمان‌بندی شد.'), findsOneWidget);
    // The action is enabled again after the asynchronous record completes.
    final medicationAction =
        find.byKey(const Key('tracked-subject-add-follow-up'));
    expect(medicationAction, findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(medicationAction).onPressed,
      isNotNull,
    );
    final eventId =
        'medication-dose-${subject.id}-dose-${takenAt.toUtc().microsecondsSinceEpoch}';
    final historyEntry =
        find.byKey(Key('tracked-subject-medication-history-$eventId'));
    expect(historyEntry, findsOneWidget);
    expect(
      find.byKey(Key('tracked-subject-medication-history-card-$eventId')),
      findsOneWidget,
      reason:
          'Each medication consumption record must have its own independent card.',
    );
    expect(find.byKey(Key('medication-consumption-actions-$eventId')),
        findsOneWidget);
    expect(
      find.byKey(const Key(
          'tracked-subject-medication-timing-medication-dose-subject-1-baseline')),
      findsNothing,
      reason: 'The earlier actual dose establishes the schedule baseline.',
    );
    expect(
      find.text('دیرتر از موعد • ۱ ساعت و ۱۷ دقیقه'),
      findsOneWidget,
      reason:
          'A later dose must show the exact delay against its planned dose time.',
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('follow-up-med-1')),
        matching: historyEntry,
      ),
      findsNothing,
      reason:
          'Each medication consumption is an independent sibling timeline event.',
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('tracked-subject-medication-summary')),
        matching: historyEntry,
      ),
      findsNothing,
      reason:
          'Medication history must not be repeated in the medication summary.',
    );

    // Exercise scheduler failure in a fresh detail screen. Reusing the prior
    // lazy ListView after the success/reload path made the failure assertion
    // depend on a stale element/viewport rather than the product behavior.
    final failureRepository = _MemoryTimelineRepository([subject, medication]);
    final failureRecorder = _FakeMedicationRecorder(updated, failureRepository);
    final failureScheduler = _FakeReminderScheduler()..failScheduling = true;
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey<String>('scheduler-failure-app'),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: failureRepository),
            addFollowUp: AddTimelineFollowUp(
              repository: failureRepository,
              clock: () => scheduledAt,
              idGenerator: () => 'unused',
            ),
            editTimelineItem: EditTimelineItem(repository: failureRepository),
            reminderScheduler: failureScheduler,
            recordMedicationConsumption: failureRecorder,
            clock: () => takenAt,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final failureAction =
        find.byKey(const Key('tracked-subject-add-follow-up'));
    expect(failureAction, findsOneWidget);
    await tester.ensureVisible(failureAction);
    await tester.pumpAndSettle();
    await tester.tap(failureAction);
    await tester.pumpAndSettle();
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    expect(failureRecorder.callCount, 0);
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    expect(failureRecorder.callCount, 1);
    expect(failureScheduler.scheduleCalls, 1);
    expect(find.byType(TrackedSubjectDetail), findsOneWidget);
    expect(find.text('اطلاعات ذخیره شد؛ همگام‌سازی یادآور انجام نشد.'),
        findsOneWidget);
    expect(find.text('مصرف ثبت شد و نوبت بعدی زمان‌بندی شد.'), findsNothing);
  });
  testWidgets(
      'permission denial records consumption without claiming the next reminder was scheduled',
      (
    tester,
  ) async {
    final scheduledAt = DateTime(2026, 9, 27, 8);
    final takenAt = DateTime(2026, 9, 27, 9, 17);
    final nextDueAt = takenAt.add(const Duration(hours: 8));
    final subject = TimelineItem(
      id: 'permission-subject',
      type: TimelineItemType.activity,
      text: 'پیگیری درمان',
      createdAt: scheduledAt,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final medication = TimelineItem(
      id: 'permission-medication',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'یادآور مصرف',
      createdAt: scheduledAt,
      reminderAt: scheduledAt,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: scheduledAt,
    );
    final updated = TimelineItem(
      id: medication.id,
      parentId: medication.parentId,
      type: medication.type,
      text: medication.text,
      createdAt: medication.createdAt,
      reminderAt: nextDueAt,
      reminderKind: medication.reminderKind,
      medicationName: medication.medicationName,
      medicationAmount: medication.medicationAmount,
      medicationUnit: medication.medicationUnit,
      medicationInterval: medication.medicationInterval,
      scheduledAt: medication.scheduledAt,
      actualTakenAt: takenAt,
    );
    final repository = _MemoryTimelineRepository([subject, medication]);
    final recorder = _FakeMedicationRecorder(updated, repository);
    final scheduler = _FakeReminderScheduler()
      ..scheduleResult = TimelineReminderScheduleResult.permissionDenied;

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => scheduledAt,
              idGenerator: () => 'unused',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            reminderScheduler: scheduler,
            recordMedicationConsumption: recorder,
            clock: () => takenAt,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final takeAction = find.byKey(const Key('tracked-subject-add-follow-up'));
    await tester.ensureVisible(takeAction);
    await tester.pumpAndSettle();
    await tester.tap(takeAction);
    await tester.pumpAndSettle();
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    expect(recorder.callCount, 0);
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final persisted = await repository.findById(medication.id);
    expect(repository.items.where((item) => item.isMedicationConsumptionEvent),
        hasLength(1));
    expect(persisted?.reminderAt, nextDueAt);
    expect(scheduler.scheduleCalls, 1);
    expect(
      find.text('اطلاعات ذخیره شد؛ اجازه نمایش اعلان یادآور داده نشد.'),
      findsOneWidget,
    );
    expect(find.text('مصرف ثبت شد و نوبت بعدی زمان‌بندی شد.'), findsNothing);
  });

  testWidgets(
      'medication Add records on the existing reminder without creating a duplicate',
      (tester) async {
    final now = DateTime(2026, 12, 11, 15);
    final lastTaken = DateTime(2026, 12, 11, 14, 10);
    final subject = TimelineItem(
      id: 'daily-med-root',
      type: TimelineItemType.activity,
      text: 'داروی روزانه',
      createdAt: DateTime(2026, 12, 10, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationAmount: 2,
      medicationUnit: 'میلی‌لیتر',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [480, 840, 1320],
    );
    final lastDose = TimelineItem(
      id: 'daily-med-dose-1',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: lastTaken,
      reminderAt: DateTime(2026, 12, 11, 22),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationAmount: 2,
      medicationUnit: 'میلی‌لیتر',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [480, 840, 1320],
      scheduledAt: DateTime(2026, 12, 11, 14),
      actualTakenAt: lastTaken,
    );
    final repository = _MemoryTimelineRepository([subject, lastDose]);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'daily-med-dose-2',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            reminderScheduler: _FakeReminderScheduler(),
            recordMedicationConsumption:
                RecordMedicationConsumption(repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-root-type')), findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-medication-last-taken')),
        findsNothing);
    expect(find.byKey(const Key('tracked-subject-medication-next-due')),
        findsOneWidget);

    await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
    await tester.pumpAndSettle();
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    expect(find.byKey(const Key('follow-up-editor-confirm')), findsOneWidget);
    expect(
      (await repository.findById('daily-med-dose-1'))?.actualTakenAt,
      lastTaken,
      reason: 'Opening the confirmation sheet must not write consumption.',
    );
    await tester.tap(find.byKey(const Key('follow-up-editor-cancel')));
    await tester.pumpAndSettle();
    expect((await repository.findById('daily-med-dose-1'))?.actualTakenAt,
        lastTaken);
    expect(
      (await repository.listNewestFirst())
          .where((item) => item.isMedicationConsumptionEvent),
      isEmpty,
    );

    await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
    await tester.pumpAndSettle();
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final updated = await repository.findById('daily-med-dose-1');
    expect(updated, isNotNull);
    expect(updated!.actualTakenAt, now.toUtc());
    expect(updated.scheduledAt, DateTime(2026, 12, 11, 22));
    expect(updated.reminderAt, DateTime(2026, 12, 11, 22));
    final doseEvent = repository.items
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(doseEvent.scheduledAt, DateTime(2026, 12, 11, 14));
    expect(doseEvent.actualTakenAt, now.toUtc());
    expect(await repository.findById('daily-med-dose-2'), isNull);
    expect(
      (await repository.listNewestFirst())
          .where((item) =>
              item.parentId == subject.id &&
              item.isMedicationConsumptionReminder)
          .length,
      1,
    );
    expect(
        find.byKey(const Key('tracked-subject-last-follow-up')), findsNothing);
    final reminderValue = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('tracked-subject-reminder-value')),
        matching: find.byType(Text),
      ),
    );
    expect(reminderValue.data, isNot(contains('یادآوری تعیین نشده است')));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'first consume opens confirmation and creates the first dose only after confirmation',
      (tester) async {
    final now = DateTime(2026, 12, 11, 9);
    final subject = TimelineItem(
      id: 'med-root-no-reminder',
      type: TimelineItemType.activity,
      text: 'داروی بدون نوبت فعال',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
    );
    final repository = _MemoryTimelineRepository([subject]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'first-dose-entry',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            reminderScheduler: _FakeReminderScheduler(),
            recordMedicationConsumption:
                RecordMedicationConsumption(repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مصرف کردم'), findsOneWidget);
    expect(find.text('تنظیم نوبت اول'), findsNothing);
    await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    expect(find.byKey(const Key('follow-up-occurrence-value')), findsOneWidget);
    expect(find.text('افزودن زمان'), findsNothing);
    expect(find.byKey(const Key('follow-up-scheduled-at-summary-section')),
        findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('follow-up-scheduled-at-summary')))
          .data,
      'برای این نوبت زمان برنامه‌ریزی‌شده تعیین نشده است',
    );
    expect(find.byKey(const Key('follow-up-date-time-field')), findsOneWidget);
    expect(
        find.byKey(const Key('follow-up-scheduled-date-field')), findsNothing);
    final reminderSection = find.byKey(const Key('follow-up-reminder'));
    final editorScroll = find
        .descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      reminderSection,
      200,
      scrollable: editorScroll,
    );
    await tester.pumpAndSettle();
    expect(reminderSection, findsOneWidget);
    expect(repository.items, hasLength(1));

    await tester.tap(find.byKey(const Key('follow-up-editor-cancel')));
    await tester.pumpAndSettle();
    expect(repository.items, hasLength(1));
    expect(
      (await repository.findById(subject.id))?.medicationConsumptionHistory,
      isEmpty,
    );

    await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
    await tester.pumpAndSettle();
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final firstDose = repository.items.singleWhere(
      (item) =>
          item.parentId == subject.id && item.isMedicationConsumptionReminder,
    );
    expect(firstDose.id, 'first-dose-entry');
    expect(firstDose.text, 'مصرف کردم');
    expect(firstDose.actualTakenAt, now.toUtc());
    expect(firstDose.occurredAt, now.toUtc());
    expect(firstDose.scheduledAt, now.add(const Duration(hours: 8)).toUtc());
    final firstEvent = repository.items
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(firstEvent.scheduledAt, isNull);
    expect(firstEvent.actualTakenAt, now.toUtc());
    expect(repository.items, hasLength(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'first consume anchors the schedule to actual time, not the setup plan',
      (tester) async {
    final now = DateTime(2026, 12, 11, 9);
    final notificationAt = DateTime(2026, 12, 11, 15);
    final plannedAt = DateTime(2026, 12, 11, 8);
    final nextDueAt = now.add(const Duration(hours: 8));
    final subject = TimelineItem(
      id: 'med-root-configured-no-entry',
      type: TimelineItemType.activity,
      text: 'داروی با برنامه اولیه',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: notificationAt,
      scheduledAt: plannedAt,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
    );
    final repository = _MemoryTimelineRepository([subject]);
    final scheduler = _FakeReminderScheduler();

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'configured-first-dose-entry',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            reminderScheduler: scheduler,
            recordMedicationConsumption:
                RecordMedicationConsumption(repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
    await tester.pumpAndSettle();
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    expect(find.byKey(const Key('follow-up-occurrence-value')), findsOneWidget);
    expect(find.text('افزودن زمان'), findsNothing);
    expect(find.text('زمان برنامه‌ریزی‌شده مصرف'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('follow-up-scheduled-at-summary')))
          .data,
      isNotEmpty,
    );
    final reminderSection = find.byKey(const Key('follow-up-reminder'));
    final editorScroll = find
        .descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      reminderSection,
      200,
      scrollable: editorScroll,
    );
    await tester.pumpAndSettle();
    expect(reminderSection, findsOneWidget);
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final firstDose = repository.items.singleWhere(
      (item) =>
          item.parentId == subject.id && item.isMedicationConsumptionReminder,
    );
    expect(firstDose.actualTakenAt, now.toUtc());
    final firstEvent = repository.items
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    // A setup plan must not classify the first actual dose as early or late.
    expect(firstEvent.scheduledAt, isNull);
    expect(firstEvent.actualTakenAt, now.toUtc());
    expect(firstDose.scheduledAt, nextDueAt.toUtc());
    expect(firstDose.reminderAt, nextDueAt.toUtc());
    expect(
        await repository.findById(subject.id).then((item) => item?.reminderAt),
        nextDueAt.toUtc());
    expect(scheduler.scheduleCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a notification cancellation failure after atomic edit keeps the saved edit successful',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime(2026, 12, 18, 8);
      final nextDue = now.add(const Duration(hours: 8));
      final subject = TimelineItem(
        id: 'd054-post-save-root',
        type: TimelineItemType.activity,
        text: 'داروی آزمایشی',
        createdAt: now,
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        reminderAt: nextDue,
        medicationName: 'داروی آزمایشی',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.floatingFromLastConsumption,
      );
      final active = TimelineItem(
        id: 'd054-post-save-active',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور دارو',
        createdAt: now,
        reminderAt: nextDue,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'داروی آزمایشی',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.floatingFromLastConsumption,
        scheduledAt: nextDue,
        actualTakenAt: now,
      );
      final event = TimelineItem(
        id: 'd054-post-save-event',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: now,
        occurredAt: now,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        medicationName: 'داروی آزمایشی',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        scheduledAt: now,
        actualTakenAt: now,
        medicationScheduleSourceId: active.id,
      );
      final repository = _MemoryTimelineRepository([subject, active, event]);
      final scheduler = _FakeReminderScheduler()..failCancellation = true;

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectDetail(
              subject: subject,
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'unused-post-save-edit',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              reminderScheduler: scheduler,
              recordMedicationConsumption:
                  RecordMedicationConsumption(repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final actionsButton = find.byKey(
        const Key('medication-consumption-actions-d054-post-save-event'),
      );
      await tester.ensureVisible(actionsButton);
      await tester.tap(actionsButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ویرایش').last);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('medication-consumption-edit-amount-menu')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('ویرایش مقدار مصرف').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('medication-consumption-edit-amount')),
        '2',
      );
      await tester.tap(find.text('تأیید').last);
      await tester.pumpAndSettle();
      await tester
          .tap(find.byKey(const Key('medication-consumption-edit-save')));
      await tester.pumpAndSettle();

      final savedEvent = await repository.findById(event.id);
      final savedActive = await repository.findById(active.id);
      expect(savedEvent, isNotNull);
      expect(savedEvent!.id, event.id);
      expect(savedEvent.medicationAmount, 2);
      expect(savedActive!.actualTakenAt, now.toUtc());
      expect(savedActive.scheduledAt, nextDue.toUtc());
      expect(scheduler.cancelledId, subject.id);
      expect(scheduler.scheduleCalls, 1);
      expect(scheduler.scheduledItem?.id, active.id);
      expect(
        find.text(
          'سابقه ویرایش شد؛ اطلاعات ذخیره شدند، اما همگام‌سازی اعلان نیاز به بررسی دارد.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('ویرایش سابقه مصرف انجام نشد؛ اطلاعات قبلی حفظ شدند.'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
      'subject Edit synchronizes medication details and preserves dose history',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 11, 15);
    final plannedAt = DateTime(2026, 12, 11, 8);
    final takenAt = DateTime(2026, 12, 11, 9);
    final root = TimelineItem(
      id: 'med-root-edit',
      type: TimelineItemType.activity,
      text: 'داروی اصلی',
      createdAt: DateTime(2026, 12, 10, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: null,
      medicationName: 'داروی قدیمی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
    );
    final dose = TimelineItem(
      id: 'med-dose-edit',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: takenAt,
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: DateTime(2026, 12, 11, 17),
      medicationName: 'داروی قدیمی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      // Deliberately stale registration-time anchor: editing to fixed-from-first
      // must replace it with the first actual "مصرف کردم" event timestamp.
      medicationScheduleAnchorAt: DateTime(2026, 12, 10, 8),
      scheduledAt: plannedAt,
      actualTakenAt: takenAt,
      medicationConsumptionHistory: [
        MedicationConsumptionRecord(
          id: 'med-history-edit-1',
          scheduledAt: plannedAt,
          actualTakenAt: takenAt,
          medicationName: 'داروی قدیمی',
          medicationAmount: 1,
          medicationUnit: 'قرص',
        ),
      ],
    );
    final repository = _MemoryTimelineRepository([root, dose]);
    final scheduler = _FakeReminderScheduler();

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: root,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused-dose',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            reminderScheduler: scheduler,
            recordMedicationConsumption:
                RecordMedicationConsumption(repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final elapsedFinder =
        find.byKey(const Key('follow-up-elapsed-med-dose-edit'));
    final followUpElapsed = tester.widget<Text>(elapsedFinder);
    expect(
      followUpElapsed.style?.color,
      Theme.of(tester.element(elapsedFinder)).colorScheme.onSurfaceVariant,
    );

    await tester.tap(
      find.byKey(const Key('tracked-subject-card-actions')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش موضوع').last);
    await tester.pumpAndSettle();

    final reminderPick = find.byKey(
      const Key('tracked-subject-edit-reminder'),
    );
    await tester.scrollUntilVisible(
      reminderPick,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(reminderPick, findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-edit-reminder-clear')),
        findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-edit-reminder-recurrence')),
        findsNothing);

    await _enterMedicationValue(
      tester,
      rowMenuKey: 'tracked-subject-edit-medication-name-menu-button',
      customLabel: 'ویرایش نام دارو',
      inputKey: 'tracked-subject-edit-medication-name',
      value: 'داروی جدید',
    );
    await _enterMedicationValue(
      tester,
      rowMenuKey: 'tracked-subject-edit-medication-amount-menu-button',
      customLabel: 'ویرایش مقدار مصرف',
      inputKey: 'tracked-subject-edit-medication-amount',
      value: '2',
    );
    final medicationUnit = find.byKey(
      const Key('tracked-subject-edit-medication-unit'),
    );
    await tester.ensureVisible(medicationUnit);
    await tester.pumpAndSettle();
    await tester.tap(medicationUnit);
    await tester.pumpAndSettle();
    await tester.tap(find.text('واحد دیگر / ورود دستی').last);
    await tester.pumpAndSettle();
    await _enterMedicationValue(
      tester,
      rowMenuKey: 'tracked-subject-edit-medication-custom-unit-menu-button',
      customLabel: 'ویرایش واحد دلخواه',
      inputKey: 'tracked-subject-edit-medication-custom-unit',
      value: 'قطره',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    final scheduleMode = find.byKey(
      const Key('tracked-subject-edit-medication-schedule-mode'),
    );
    await tester.scrollUntilVisible(
      scheduleMode,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(scheduleMode);
    await tester.pumpAndSettle();
    await tester.tap(find.text('فاصله ثابت از اولین مصرف واقعی').last);
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    final clearReminder =
        find.byKey(const Key('tracked-subject-edit-reminder-clear'));
    await tester.ensureVisible(clearReminder);
    await tester.pumpAndSettle();
    await tester.tap(clearReminder);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-edit-reminder-clear')),
        findsNothing);
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('tracked-subject-edit-scroll')),
      const Offset(0, -1200),
    );
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('tracked-subject-edit-confirm'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final updatedRoot = await repository.findById(root.id);
    final updatedDose = await repository.findById(dose.id);
    expect(updatedRoot?.medicationName, 'داروی جدید');
    expect(updatedRoot?.medicationScheduleMode,
        MedicationScheduleMode.fixedFromFirstConsumption);
    expect(updatedRoot?.medicationAmount, 2);
    expect(updatedRoot?.medicationUnit, 'قطره');
    expect(updatedRoot?.reminderAt, isNull);
    expect(updatedDose?.medicationName, 'داروی جدید');
    expect(updatedDose?.medicationAmount, 2);
    expect(updatedDose?.medicationUnit, 'قطره');
    expect(updatedDose?.scheduledAt, DateTime(2026, 12, 11, 17));
    expect(updatedDose?.scheduledAt?.isUtc, isFalse);
    // The existing latest Actual remains a legacy local value because it
    // was not edited; the newly recalculated first-consumption anchor is UTC.
    expect(updatedDose?.actualTakenAt, takenAt);
    expect(updatedDose?.actualTakenAt?.isUtc, isFalse);
    expect(updatedDose?.medicationScheduleAnchorAt, takenAt.toUtc());
    expect(updatedDose?.medicationScheduleAnchorAt?.isUtc, isTrue);
    expect(updatedDose?.reminderAt, isNull);
    final preservedDoseEvent = repository.items
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(preservedDoseEvent.medicationUnit, 'قرص');
    expect(scheduler.cancelledId, dose.id);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Detail records the first actual dose when no medication schedule exists',
      (tester) async {
    final now = DateTime(2026, 12, 13, 9);
    final subject = TimelineItem(
      id: 'med-detail-no-schedule',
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
    final repository = _MemoryTimelineRepository([subject]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'detail-no-schedule-dose',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            recordMedicationConsumption:
                RecordMedicationConsumption(repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
    await tester.pumpAndSettle();
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final dose = repository.items.singleWhere((item) =>
        item.parentId == subject.id && item.isMedicationConsumptionReminder);
    expect(dose.actualTakenAt, now.toUtc());
    final doseEvent = repository.items
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(doseEvent.actualTakenAt, now.toUtc());
    expect(doseEvent.scheduledAt, isNull);
    expect(dose.scheduledAt, isNull);
    expect(dose.reminderAt, isNull);
    expect(find.text('ثبت اولین مصرف دارو انجام نشد. اطلاعات قبلی حفظ شد.'),
        findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'detail timeline does not classify the first real dose against its setup plan',
    (tester) async {
      final now = DateTime(2026, 12, 13, 9);
      final plannedAt = now.add(const Duration(hours: 2));
      final subject = TimelineItem(
        id: 'med-detail-first-dose-baseline',
        type: TimelineItemType.activity,
        text: 'داروی نمونه',
        createdAt: now,
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.fixedFromFirstConsumption,
      );
      final event = TimelineItem(
        id: 'med-detail-first-dose-event',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: now,
        occurredAt: now,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        actualTakenAt: now,
        scheduledAt: plannedAt,
        medicationScheduleSourceId: subject.id,
      );
      final repository = _MemoryTimelineRepository([subject, event]);

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectDetail(
              subject: subject,
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'unused-dose',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              recordMedicationConsumption:
                  RecordMedicationConsumption(repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(Key('tracked-subject-medication-history-card-${event.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(Key('tracked-subject-medication-timing-${event.id}')),
        findsNothing,
      );
      expect(find.textContaining('زودتر از موعد'), findsNothing);
      expect(find.textContaining('دیرتر از موعد'), findsNothing);
      expect(find.textContaining('برنامه اولیه (صرفاً سابقه)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'D-054 edit dialog is RTL and usable in both Light and Dark themes',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final theme in <ThemeData>[
        YadNegarTheme.light(),
        YadNegarTheme.dark(),
      ]) {
        final suffix = theme.brightness.name;
        final now = DateTime(2026, 12, 19, 8);
        final nextDue = now.add(const Duration(hours: 8));
        final subject = TimelineItem(
          id: 'd054-ui-root-$suffix',
          type: TimelineItemType.activity,
          text: 'داروی آزمون رابط',
          createdAt: now,
          subjectType: TrackedSubjectType.medicationReminder,
          reminderKind: TimelineReminderKind.medicationConsumption,
          reminderAt: nextDue,
          medicationName: 'داروی آزمون رابط',
        );
        final active = TimelineItem(
          id: 'd054-ui-active-$suffix',
          parentId: subject.id,
          type: TimelineItemType.activity,
          text: 'یادآور دارو',
          createdAt: now,
          reminderAt: nextDue,
          reminderKind: TimelineReminderKind.medicationConsumption,
          medicationName: 'داروی آزمون رابط',
          medicationInterval: const Duration(hours: 8),
          medicationScheduleMode:
              MedicationScheduleMode.floatingFromLastConsumption,
          scheduledAt: nextDue,
          actualTakenAt: now,
        );
        final event = TimelineItem(
          id: 'd054-ui-event-$suffix',
          parentId: subject.id,
          type: TimelineItemType.activity,
          text: 'مصرف دارو',
          createdAt: now,
          occurredAt: now,
          reminderKind: TimelineReminderKind.medicationConsumptionEvent,
          medicationName: 'داروی آزمون رابط',
          medicationAmount: 1,
          medicationUnit: 'قرص',
          scheduledAt: now,
          actualTakenAt: now,
          medicationScheduleSourceId: active.id,
        );
        final repository = _MemoryTimelineRepository([
          subject,
          active,
          event,
        ]);
        final scheduler = _FakeReminderScheduler();

        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey<String>('d054-ui-$suffix'),
            theme: theme,
            builder: (context, child) => Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            ),
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: TrackedSubjectDetail(
                subject: subject,
                loadFollowUps: LoadTimelineFollowUps(repository: repository),
                addFollowUp: AddTimelineFollowUp(
                  repository: repository,
                  clock: () => now,
                  idGenerator: () => 'unused-d054-ui-$suffix',
                ),
                editTimelineItem: EditTimelineItem(repository: repository),
                reminderScheduler: scheduler,
                recordMedicationConsumption:
                    RecordMedicationConsumption(repository),
                clock: () => now,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final actionsButton = find.byKey(
          Key('medication-consumption-actions-${event.id}'),
        );
        await tester.ensureVisible(actionsButton);
        await tester.tap(actionsButton);
        await tester.pumpAndSettle();
        await tester.tap(find.text('ویرایش').last);
        await tester.pumpAndSettle();

        final dialogTitle = find.text('ویرایش سابقه مصرف دارو');
        expect(dialogTitle, findsOneWidget);
        final dialogContext = tester.element(dialogTitle);
        expect(Directionality.of(dialogContext), TextDirection.rtl);
        expect(Theme.of(dialogContext).brightness, theme.brightness);
        expect(
          find.byKey(
            const Key('medication-consumption-edit-scheduled-pick'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('medication-consumption-edit-actual-pick')),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const Key('medication-consumption-edit-amount-value'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const Key('medication-consumption-edit-unit-value'),
          ),
          findsOneWidget,
        );

        // Cancelling a nested value editor must leave the occurrence draft
        // untouched; the same row can then be edited and replaced in place.
        await tester.tap(
          find.byKey(
            const Key('medication-consumption-edit-amount-menu'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('ویرایش مقدار مصرف').last);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('medication-consumption-edit-amount')),
          '999',
        );
        await tester.tap(find.text('لغو').last);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Semantics>(
                find.byKey(
                  const Key('medication-consumption-edit-amount-value'),
                ),
              )
              .properties
              .label,
          'مقدار مصرف: 1',
        );

        await tester.tap(
          find.byKey(
            const Key('medication-consumption-edit-amount-menu'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('ویرایش مقدار مصرف').last);
        await tester.pumpAndSettle();
        // Arabic-Indic digits and decimal separator must use the same domain parser.
        await tester.enterText(
          find.byKey(const Key('medication-consumption-edit-amount')),
          '٢٫٥',
        );
        await tester.tap(find.text('تأیید').last);
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('medication-consumption-edit-unit-menu')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('ویرایش واحد مصرف').last);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('medication-consumption-edit-unit')),
          'میلی‌لیتر',
        );
        await tester.tap(find.text('تأیید').last);
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<Semantics>(
                find.byKey(
                  const Key('medication-consumption-edit-amount-value'),
                ),
              )
              .properties
              .label,
          'مقدار مصرف: ٢٫٥',
        );
        expect(
          tester
              .widget<Semantics>(
                find.byKey(
                  const Key('medication-consumption-edit-unit-value'),
                ),
              )
              .properties
              .label,
          'واحد مصرف: میلی‌لیتر',
        );
        final saveButton = find.byKey(
          const Key('medication-consumption-edit-save'),
        );
        await tester.ensureVisible(saveButton);
        await tester.tap(saveButton);
        await tester.pumpAndSettle();

        final saved = await repository.findById(event.id);
        expect(saved, isNotNull);
        expect(saved!.id, event.id);
        expect(saved.medicationAmount, 2.5);
        expect(saved.medicationUnit, 'میلی‌لیتر');
        expect(
          repository.items.where((item) => item.isMedicationConsumptionEvent),
          hasLength(1),
        );
        expect(scheduler.scheduleCalls, 1);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
      'each medication consumption row exposes independent delete and preserves sibling events',
      (tester) async {
    final now = DateTime(2026, 12, 20, 18);
    final firstTaken = DateTime(2026, 12, 20, 8, 5);
    final latestTaken = DateTime(2026, 12, 20, 16, 10);
    final subject = TimelineItem(
      id: 'med-delete-ui-root',
      type: TimelineItemType.activity,
      text: 'داروی آزمایش حذف',
      createdAt: DateTime(2026, 12, 1),
      subjectType: TrackedSubjectType.medicationReminder,
    );
    final active = TimelineItem(
      id: 'med-delete-ui-active',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: DateTime(2026, 12, 1),
      reminderAt: latestTaken.add(const Duration(hours: 8)),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      medicationNotificationsEnabled: true,
      scheduledAt: latestTaken.add(const Duration(hours: 8)),
      actualTakenAt: latestTaken,
    );
    final firstEvent = TimelineItem(
      id: 'med-delete-ui-first',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: firstTaken,
      occurredAt: firstTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      scheduledAt: firstTaken.subtract(const Duration(minutes: 5)),
      actualTakenAt: firstTaken,
      medicationScheduleSourceId: active.id,
    );
    final latestEvent = TimelineItem(
      id: 'med-delete-ui-latest',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: latestTaken,
      occurredAt: latestTaken,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      scheduledAt: latestTaken.subtract(const Duration(minutes: 5)),
      actualTakenAt: latestTaken,
      medicationScheduleSourceId: active.id,
    );
    final repository = _MemoryTimelineRepository([
      subject,
      active,
      firstEvent,
      latestEvent,
    ]);
    final scheduler = _FakeReminderScheduler();

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused-med-delete-ui',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            reminderScheduler: scheduler,
            recordMedicationConsumption:
                RecordMedicationConsumption(repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final latestCard = find.byKey(
      Key('tracked-subject-medication-history-card-${latestEvent.id}'),
    );
    await tester.ensureVisible(latestCard);
    await tester.longPress(latestCard);
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuItem<String>), findsNWidgets(2));
    expect(find.text('ویرایش'), findsOneWidget);
    expect(find.text('حذف'), findsOneWidget);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    final actions =
        find.byKey(Key('medication-consumption-actions-${latestEvent.id}'));
    await tester.ensureVisible(actions);
    await tester.tap(actions);
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuItem<String>), findsNWidgets(2));
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    final confirm = find
        .byKey(Key('medication-consumption-delete-confirm-${latestEvent.id}'));
    expect(confirm, findsOneWidget);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(await repository.findById(latestEvent.id), isNull);
    expect(await repository.findById(firstEvent.id), isNotNull);
    final updatedActive = await repository.findById(active.id);
    expect(updatedActive?.actualTakenAt, firstTaken);
    expect(
        updatedActive?.scheduledAt, firstTaken.add(const Duration(hours: 8)));
    final updatedSubject = await repository.findById(subject.id);
    expect(updatedSubject?.actualTakenAt, firstTaken);
    expect(
        updatedSubject?.scheduledAt, firstTaken.add(const Duration(hours: 8)));
    expect(scheduler.scheduledItem?.id, active.id);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'interval medication setup does not invent a first planned dose before actual consumption',
      (
    tester,
  ) async {
    final now = DateTime(2026, 12, 20, 8);
    final subject = TimelineItem(
      id: 'medication-no-first-dose-anchor',
      type: TimelineItemType.activity,
      text: 'داروی آزمایش',
      createdAt: DateTime(2026, 12, 1),
      subjectType: TrackedSubjectType.medicationReminder,
      medicationName: 'داروی آزمایش',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
    );
    final repository = _MemoryTimelineRepository([subject]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: FollowUpEditorScreen(
              subject: subject,
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'medication-first-schedule',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              initialType: TimelineItemType.activity,
              initialReminderKind: TimelineReminderKind.medicationConsumption,
              embeddedInSheet: true,
              clock: () => now,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final plannedValue = tester.widget<Semantics>(
      find.byKey(const Key('follow-up-scheduled-at-value')),
    );
    expect(plannedValue.properties.label, 'زمان نوبت: تعیین نشده است');

    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final saved = await repository.findById('medication-first-schedule');
    expect(saved, isNotNull);
    expect(saved!.scheduledAt, isNull);
    expect(saved.actualTakenAt, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'daily clock medication setup derives only the next configured clock time',
      (
    tester,
  ) async {
    final now = DateTime(2026, 12, 20, 8);
    final subject = TimelineItem(
      id: 'medication-daily-clock-setup',
      type: TimelineItemType.activity,
      text: 'داروی روزانه',
      createdAt: DateTime(2026, 12, 1),
      subjectType: TrackedSubjectType.medicationReminder,
      medicationName: 'داروی روزانه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const <int>[9 * 60, 21 * 60],
    );
    final repository = _MemoryTimelineRepository([subject]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: FollowUpEditorScreen(
              subject: subject,
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'medication-daily-schedule',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              initialType: TimelineItemType.activity,
              initialReminderKind: TimelineReminderKind.medicationConsumption,
              embeddedInSheet: true,
              clock: () => now,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final saved = await repository.findById('medication-daily-schedule');
    expect(saved, isNotNull);
    expect(saved!.scheduledAt, DateTime(2026, 12, 20, 9));
    expect(saved.actualTakenAt, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'deleting the only medication event clears the visible next dose without stale subject fallback',
    (tester) async {
      final now = DateTime(2026, 12, 20, 9);
      final firstTaken = DateTime(2026, 12, 20, 8);
      final nextDue = DateTime(2026, 12, 20, 16);
      final subject = TimelineItem(
        id: 'med-clear-mirror-subject',
        type: TimelineItemType.activity,
        text: 'داروی بدون سابقه',
        createdAt: DateTime(2026, 12, 1),
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.fixedFromFirstConsumption,
        medicationScheduleAnchorAt: firstTaken,
        medicationNotificationsEnabled: true,
        scheduledAt: nextDue,
        actualTakenAt: firstTaken,
        reminderAt: nextDue,
      );
      final active = TimelineItem(
        id: 'med-clear-mirror-active',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور دارو',
        createdAt: DateTime(2026, 12, 1),
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'نمونه',
        medicationInterval: const Duration(hours: 8),
        medicationScheduleMode:
            MedicationScheduleMode.fixedFromFirstConsumption,
        medicationScheduleAnchorAt: firstTaken,
        medicationNotificationsEnabled: true,
        scheduledAt: nextDue,
        actualTakenAt: firstTaken,
        reminderAt: nextDue,
      );
      final event = TimelineItem(
        id: 'med-clear-mirror-event',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'مصرف دارو',
        createdAt: firstTaken,
        occurredAt: firstTaken,
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        scheduledAt: firstTaken,
        actualTakenAt: firstTaken,
        medicationScheduleSourceId: active.id,
      );
      final repository = _MemoryTimelineRepository([subject, active, event]);
      final scheduler = _FakeReminderScheduler();

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectDetail(
              subject: subject,
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'unused-clear-mirror',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              reminderScheduler: scheduler,
              recordMedicationConsumption:
                  RecordMedicationConsumption(repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('tracked-subject-medication-next-dose-card')),
        findsOneWidget,
      );
      final actions = find.byKey(
        Key('medication-consumption-actions-${event.id}'),
      );
      await tester.ensureVisible(actions);
      await tester.tap(actions);
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف').last);
      await tester.pumpAndSettle();
      final confirm = find.byKey(
        Key('medication-consumption-delete-confirm-${event.id}'),
      );
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      final clearedActive = await repository.findById(active.id);
      final clearedSubject = await repository.findById(subject.id);
      expect(clearedActive?.actualTakenAt, isNull);
      expect(clearedActive?.scheduledAt, isNull);
      expect(clearedActive?.medicationScheduleAnchorAt, isNull);
      expect(clearedSubject?.actualTakenAt, isNull);
      expect(clearedSubject?.scheduledAt, isNull);
      expect(clearedSubject?.medicationScheduleAnchorAt, isNull);
      expect(
        find.byKey(const Key('tracked-subject-medication-next-dose-card')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
