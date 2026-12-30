import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

class _MemoryTimelineRepository
    implements
        TimelineRepository,
        AtomicMedicationConsumptionRepository,
        AtomicMedicationConsumptionEditRepository,
        AtomicMedicationConsumptionDeleteRepository {
  TimelineItem? item;
  TimelineItem? subject;
  final List<TimelineItem> events = <TimelineItem>[];

  @override
  Future<bool> deleteById(String id) async {
    if (item?.id == id) {
      item = null;
      return true;
    }
    final before = events.length;
    events.removeWhere((event) => event.id == id);
    return events.length != before;
  }

  @override
  Future<TimelineItem?> findById(String id) async {
    if (item?.id == id) return item;
    for (final event in events) {
      if (event.id == id) return event;
    }
    return null;
  }

  @override
  Future<List<TimelineItem>> listNewestFirst() async {
    final all = <TimelineItem>[if (item != null) item!, ...events]
      ..sort((left, right) => right.timelineAt.compareTo(left.timelineAt));
    return all;
  }

  @override
  Future<TimelineItem?> updateById(
    String id,
    TimelineItem Function(TimelineItem current) update,
  ) async {
    if (item?.id == id) {
      item = update(item!);
      return item;
    }
    final index = events.indexWhere((event) => event.id == id);
    if (index < 0) return null;
    events[index] = update(events[index]);
    return events[index];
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
    final active = item;
    if (active == null) throw StateError('Missing active reminder.');
    final index = events.indexWhere((candidate) => candidate.id == eventId);
    if (index < 0) throw StateError('Missing consumption event.');
    final updatedEvent = updateEvent(events[index]);
    final updatedEvents = events
        .where((candidate) =>
            candidate.isMedicationConsumptionEvent &&
            candidate.medicationScheduleSourceId == active.id)
        .map((candidate) => candidate.id == eventId ? updatedEvent : candidate)
        .toList(growable: false);
    final updatedActive = updateActiveReminder(active, updatedEvents);
    events[index] = updatedEvent;
    item = updatedActive;
    return updatedEvent;
  }

  @override
  Future<TimelineItem> deleteMedicationConsumptionRecord({
    required String eventId,
    required TimelineItem Function(
      TimelineItem current,
      List<TimelineItem> remainingEvents,
    ) updateActiveReminder,
    required TimelineItem Function(
      TimelineItem current,
      TimelineItem activeReminder,
    ) updateSubject,
  }) async {
    final active = item;
    final root = subject;
    if (active == null || root == null) {
      throw StateError('Missing active reminder or subject.');
    }
    final index = events.indexWhere((event) => event.id == eventId);
    if (index < 0) throw StateError('Missing consumption event.');
    final selected = events[index];
    if (!selected.isMedicationConsumptionEvent ||
        selected.parentId != root.id ||
        selected.medicationScheduleSourceId != active.id) {
      throw StateError('Invalid medication consumption event relationship.');
    }
    final remaining = events
        .where((event) =>
            event.isMedicationConsumptionEvent &&
            event.medicationScheduleSourceId == active.id &&
            event.id != eventId)
        .toList(growable: false);
    // Compute every derived value before mutating the fake store, matching the
    // production repository's atomic commit-on-success contract.
    final updatedActive = updateActiveReminder(active, remaining);
    final updatedRoot = updateSubject(root, updatedActive);
    events.removeAt(index);
    item = updatedActive;
    subject = updatedRoot;
    return updatedActive;
  }

  @override
  Future<TimelineItem> recordMedicationConsumption({
    required String reminderId,
    required DateTime actualTakenAt,
    required TimelineItem Function(TimelineItem current, DateTime actualTakenAt)
        finalize,
    required TimelineItem Function(TimelineItem current, DateTime actualTakenAt)
        createEvent,
  }) async {
    final current = item;
    if (current == null || current.id != reminderId) {
      throw StateError('Medication reminder "$reminderId" was not found.');
    }
    final event = createEvent(current, actualTakenAt);
    if (events.any((existing) => existing.id == event.id)) return current;
    final updated = finalize(current, actualTakenAt);
    item = updated;
    events.add(event);
    return updated;
  }

  @override
  Future<void> upsert(TimelineItem value) async {
    if (item?.id == value.id || item == null) {
      item = value;
      return;
    }
    final index = events.indexWhere((event) => event.id == value.id);
    if (index < 0) {
      events.add(value);
    } else {
      events[index] = value;
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  setUpAll(tzdata.initializeTimeZones);

  test('uses the injected clock when actual consumption time is omitted',
      () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime(2026, 12, 27, 8);
    final actual = DateTime(2026, 12, 27, 8, 7, 30);
    final reminder = TimelineItem(
      id: 'med-injected-clock',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: planned,
      reminderAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: planned,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(
      repository,
      clock: () => actual,
    )(reminder: reminder);

    expect(updated.actualTakenAt, actual.toUtc());
    expect(updated.actualTakenAt!.isUtc, isTrue);
    expect(updated.scheduledAt, actual.add(const Duration(hours: 8)).toUtc());
    expect(updated.scheduledAt!.isUtc, isTrue);
    expect(repository.events, hasLength(1));
    expect(repository.events.single.actualTakenAt, actual.toUtc());
    expect(repository.events.single.actualTakenAt!.isUtc, isTrue);
    expect(repository.events.single.createdAt, actual.toUtc());
    expect(repository.events.single.createdAt.isUtc, isTrue);
  });

  test(
      'daily consumption preserves event timezone and advances the next dose in that zone',
      () async {
    final repository = _MemoryTimelineRepository();
    final actualAt = DateTime.utc(2026, 12, 11, 5);
    final reminder = TimelineItem(
      id: 'med-preserve-event-zone',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: DateTime.utc(2026, 12, 10, 5),
      timeZoneId: 'Asia/Tehran',
      reminderAt: DateTime(2026, 12, 11, 8),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [8 * 60, 14 * 60, 22 * 60],
      scheduledAt: DateTime(2026, 12, 11, 8),
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(
      repository,
      clock: () => actualAt,
    )(reminder: reminder);

    expect(updated.timeZoneId, 'Asia/Tehran');
    expect(updated.scheduledAt?.day, 11);
    expect(updated.scheduledAt?.hour, 14);
    expect(updated.reminderAt?.hour, 14);
    expect(repository.events, hasLength(1));
    expect(repository.events.single.timeZoneId, 'Asia/Tehran');
    expect(repository.events.single.scheduledAt, reminder.scheduledAt);
  });

  test('explicit actual consumption time takes precedence over injected clock',
      () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime(2026, 12, 27, 8);
    final explicitActual = DateTime(2026, 12, 27, 8, 12);
    final clockValue = DateTime(2026, 12, 27, 9);
    final reminder = TimelineItem(
      id: 'med-explicit-clock-precedence',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: planned,
      reminderAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationInterval: const Duration(hours: 8),
      scheduledAt: planned,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(
      repository,
      clock: () => clockValue,
    )(reminder: reminder, actualTakenAt: explicitActual);

    expect(updated.actualTakenAt, explicitActual.toUtc());
    expect(updated.actualTakenAt!.isUtc, isTrue);
    expect(repository.events.single.actualTakenAt, explicitActual.toUtc());
    expect(repository.events.single.actualTakenAt!.isUtc, isTrue);
    expect(repository.events.single.createdAt, explicitActual.toUtc());
    expect(repository.events.single.createdAt.isUtc, isTrue);
  });
  test(
      'D-054 rejects amount without unit and unit without amount before persistence',
      () async {
    final repository = _MemoryTimelineRepository();
    final actualAt = DateTime(2026, 12, 14, 8);
    final event = TimelineItem(
      id: 'd054-amount-unit-pair',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: actualAt,
      occurredAt: actualAt,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      actualTakenAt: actualAt,
      medicationScheduleSourceId: 'active-reminder',
      parentId: 'subject',
    );
    final recorder = RecordMedicationConsumption(repository);

    await expectLater(
      recorder.updateConsumptionRecord(
        event: event,
        scheduledAt: null,
        actualTakenAt: actualAt,
        medicationAmount: 2,
        medicationUnit: null,
      ),
      throwsArgumentError,
    );
    await expectLater(
      recorder.updateConsumptionRecord(
        event: event,
        scheduledAt: null,
        actualTakenAt: actualAt,
        medicationAmount: null,
        medicationUnit: 'قرص',
      ),
      throwsArgumentError,
    );

    expect(repository.events, isEmpty);
    expect(repository.item, isNull);
  });

  test(
      'editing one consumption updates the same event and recalculates the active schedule',
      () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime(2026, 12, 14, 8);
    final activeDue = DateTime(2026, 12, 14, 16);
    final reminder = TimelineItem(
      id: 'med-edit-history',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: planned,
      timeZoneId: 'Asia/Tehran',
      reminderAt: activeDue,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      scheduledAt: activeDue,
      actualTakenAt: DateTime(2026, 12, 14, 16, 2),
    );
    final event = TimelineItem(
      id: 'medication-dose-subject-dose-first',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: planned,
      timeZoneId: 'Asia/Tehran',
      occurredAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      scheduledAt: planned,
      actualTakenAt: DateTime(2026, 12, 14, 8, 5),
      medicationScheduleSourceId: reminder.id,
    );
    final sibling = TimelineItem(
      id: 'medication-dose-subject-dose-second',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: activeDue,
      timeZoneId: 'Asia/Tehran',
      occurredAt: activeDue,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'نمونه',
      scheduledAt: activeDue,
      actualTakenAt: DateTime(2026, 12, 14, 16, 2),
      medicationScheduleSourceId: reminder.id,
    );
    repository.item = reminder;
    repository.events.addAll([event, sibling]);
    final editedAt = DateTime(2026, 12, 14, 8, 30);

    final updated =
        await RecordMedicationConsumption(repository).updateConsumptionRecord(
      event: event,
      scheduledAt: DateTime(2026, 12, 14, 8, 15),
      actualTakenAt: editedAt,
      medicationAmount: 2,
      medicationUnit: 'قرص',
    );

    expect(updated.actualTakenAt, editedAt.toUtc());
    expect(updated.timeZoneId, 'Asia/Tehran');
    expect(updated.actualTakenAt!.isUtc, isTrue);
    expect(updated.scheduledAt, DateTime(2026, 12, 14, 8, 15));
    expect(updated.medicationAmount, 2);
    expect(updated.medicationUnit, 'قرص');
    expect(repository.events[0].actualTakenAt, editedAt.toUtc());
    expect(repository.events[0].timeZoneId, 'Asia/Tehran');
    expect(repository.events[0].actualTakenAt!.isUtc, isTrue);
    expect(repository.events[0].occurredAt!.isUtc, isTrue);
    expect(repository.events[0].createdAt, event.createdAt);
    expect(repository.events[0].createdAt.isUtc, isFalse);
    expect(repository.events[0].scheduledAt, DateTime(2026, 12, 14, 8, 15));
    expect(repository.events[0].medicationAmount, 2);
    expect(repository.events[0].medicationUnit, 'قرص');
    expect(repository.events[1].actualTakenAt, sibling.actualTakenAt);
    expect(repository.item!.actualTakenAt, sibling.actualTakenAt);
    expect(repository.item!.timeZoneId, 'Asia/Tehran');
    expect(repository.item!.scheduledAt, DateTime(2026, 12, 15, 0, 2));
    expect(repository.item!.reminderAt, DateTime(2026, 12, 15, 0, 2));
  });

  test(
      'anchors next due to actual consumption and preserves the consumed dose time in history',
      () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final taken = DateTime(2026, 9, 7, 9, 17);
    final reminder = TimelineItem(
      id: 'med-1',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduled,
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: scheduled,
    );

    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    expect(updated.scheduledAt, DateTime(2026, 9, 7, 17, 17).toUtc());
    expect(updated.actualTakenAt, taken.toUtc());
    expect(updated.reminderAt, taken.add(const Duration(hours: 8)).toUtc());
    expect(updated.medicationNextDueAt,
        taken.add(const Duration(hours: 8)).toUtc());
    expect(repository.item?.id, 'med-1');
    expect(repository.events, hasLength(1));
    expect(repository.events.single.scheduledAt, scheduled);
    expect(repository.events.single.actualTakenAt, taken.toUtc());
    expect(repository.events.single.medicationAmount, 1);
    expect(repository.events.single.medicationUnit, 'قرص');
  });

  test('dose history keeps planned schedule independent from notification time',
      () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final notification = DateTime(2026, 9, 7, 7, 45);
    final taken = DateTime(2026, 9, 7, 9, 17);
    final reminder = TimelineItem(
      id: 'med-distinct-times',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduled,
      reminderAt: notification,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: scheduled,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    expect(repository.events.single.scheduledAt, scheduled);
    expect(repository.events.single.actualTakenAt, taken.toUtc());
    expect(updated.scheduledAt, DateTime(2026, 9, 7, 17, 17).toUtc());
    expect(updated.reminderAt, DateTime(2026, 9, 7, 17, 17).toUtc());
  });

  test(
      'does not invent a planned dose time from notification or actual consumption',
      () async {
    final repository = _MemoryTimelineRepository();
    final notification = DateTime(2026, 9, 7, 8);
    final taken = DateTime(2026, 9, 7, 9);
    final reminder = TimelineItem(
      id: 'med-unknown-scheduled-time',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: notification,
      reminderAt: notification,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: null,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    expect(updated.actualTakenAt, taken.toUtc());
    expect(repository.events.single.scheduledAt, isNull);
    expect(repository.events.single.actualTakenAt, taken.toUtc());
  });

  test(
      'daily clock schedule selects the next configured time after actual consumption',
      () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final taken = DateTime(2026, 9, 7, 14, 10);
    final reminder = TimelineItem(
      id: 'med-daily',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: scheduled,
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [480, 840, 1320],
      scheduledAt: scheduled,
    );
    repository.item = reminder;
    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );
    expect(updated.reminderAt, DateTime(2026, 9, 7, 22));
    expect(updated.scheduledAt, DateTime(2026, 9, 7, 22));
    expect(updated.scheduledAt!.isUtc, isFalse);
    expect(updated.actualTakenAt, taken.toUtc());
    expect(updated.actualTakenAt!.isUtc, isTrue);
    expect(updated.medicationScheduleMode, MedicationScheduleMode.dailyTimes);
    expect(updated.medicationDailyTimesMinutes, [480, 840, 1320]);
    expect(repository.events.single.scheduledAt, scheduled);
  });

  test('scheduled dose advances even when notification reminders are disabled',
      () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final taken = DateTime(2026, 9, 7, 9);
    final reminder = TimelineItem(
      id: 'med-no-notification',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: scheduled,
      reminderAt: null,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      scheduledAt: scheduled,
    );
    repository.item = reminder;
    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );
    expect(updated.scheduledAt, DateTime(2026, 9, 7, 17).toUtc());
    expect(updated.reminderAt, isNull);
    expect(updated.actualTakenAt, taken.toUtc());
    expect(repository.events.single.scheduledAt, scheduled);
  });

  test('same consumption timestamp is idempotent', () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final reminder = TimelineItem(
      id: 'med-idempotent',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduled,
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 6),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      scheduledAt: scheduled,
    );
    final taken = DateTime(2026, 9, 7, 8, 30);

    final recorder = RecordMedicationConsumption(repository);
    repository.item = reminder;
    final first = await recorder(reminder: reminder, actualTakenAt: taken);
    final second = await recorder(reminder: first, actualTakenAt: taken);

    expect(repository.events, hasLength(1));
    expect(second.reminderAt, taken.add(const Duration(hours: 6)).toUtc());
  });

  test(
      'appends to the latest stored history even when the caller holds a stale reminder',
      () async {
    final repository = _MemoryTimelineRepository();
    final scheduled = DateTime(2026, 9, 7, 8);
    final reminder = TimelineItem(
      id: 'med-stale',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduled,
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationInterval: const Duration(hours: 6),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      scheduledAt: scheduled,
    );
    repository.item = reminder;
    final recorder = RecordMedicationConsumption(repository);

    final firstTaken = DateTime(2026, 9, 7, 8, 30);
    await recorder(reminder: reminder, actualTakenAt: firstTaken);
    final secondTaken = DateTime(2026, 9, 7, 9);
    final second =
        await recorder(reminder: reminder, actualTakenAt: secondTaken);

    expect(repository.events, hasLength(2));
    expect(repository.events.map((record) => record.actualTakenAt), <DateTime>[
      firstTaken.toUtc(),
      secondTaken.toUtc(),
    ]);
    expect(
        second.reminderAt, secondTaken.add(const Duration(hours: 6)).toUtc());
  });

  test('keeps one active reminder while preserving every consumption event',
      () async {
    final repository = _MemoryTimelineRepository();
    final reminder = TimelineItem(
      id: 'med-1',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: DateTime(2026, 9, 7, 8),
      reminderAt: DateTime(2026, 9, 7, 8),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationInterval: const Duration(hours: 6),
    );

    repository.item = reminder;
    await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: DateTime(2026, 9, 7, 8, 30),
    );

    await RecordMedicationConsumption(repository)(
      reminder: repository.item!,
      actualTakenAt: DateTime(2026, 9, 7, 9),
    );

    expect(
        (await repository.listNewestFirst())
            .where((item) => item.isMedicationConsumptionReminder),
        hasLength(1));
    expect(repository.events, hasLength(2));
    expect(repository.item!.actualTakenAt, DateTime(2026, 9, 7, 9).toUtc());
    expect(repository.events, hasLength(2));
    expect(repository.events.map((record) => record.actualTakenAt), <DateTime>[
      DateTime(2026, 9, 7, 8, 30).toUtc(),
      DateTime(2026, 9, 7, 9).toUtc(),
    ]);
  });

  test(
      'records medication details from latest stored reminder, not stale UI state',
      () async {
    final repository = _MemoryTimelineRepository();
    final oldScheduled = DateTime(2026, 9, 7, 8);
    final currentScheduled = DateTime(2026, 9, 7, 10);
    final staleReminder = TimelineItem(
      id: 'med-edited',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'یادآور قدیمی',
      createdAt: oldScheduled,
      reminderAt: oldScheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی قدیمی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: oldScheduled,
    );
    repository.item = TimelineItem(
      id: staleReminder.id,
      parentId: staleReminder.parentId,
      type: staleReminder.type,
      text: 'یادآور ویرایش‌شده',
      createdAt: staleReminder.createdAt,
      reminderAt: currentScheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی جدید',
      medicationAmount: 2,
      medicationUnit: 'کپسول',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: currentScheduled,
    );

    final taken = DateTime(2026, 9, 7, 10, 5);
    final updated = await RecordMedicationConsumption(repository)(
      reminder: staleReminder,
      actualTakenAt: taken,
    );

    expect(updated.actualTakenAt, taken.toUtc());
    final event = repository.events.single;
    expect(event.scheduledAt, currentScheduled);
    expect(event.medicationName, 'داروی جدید');
    expect(event.medicationAmount, 2);
    expect(event.medicationUnit, 'کپسول');
  });

  test('concurrent medication consumption appends both events atomically',
      () async {
    final directory = await Directory.systemTemp.createTemp(
      'yadnegar-medication-concurrent-',
    );
    addTearDown(() async => directory.delete(recursive: true));
    final databasePath = '${directory.path}/timeline.sqlite3';
    final firstRepository = SqliteTimelineRepository(
      databasePath: databasePath,
      databaseFactory: databaseFactoryFfi,
    );
    final secondRepository = SqliteTimelineRepository(
      databasePath: databasePath,
      databaseFactory: databaseFactoryFfi,
    );
    await firstRepository.initialize();
    await secondRepository.initialize();
    addTearDown(firstRepository.close);
    addTearDown(secondRepository.close);
    final scheduled = DateTime.utc(2026, 9, 7, 8);
    final interval = const Duration(hours: 6);
    await firstRepository.upsert(TimelineItem(
      id: 'subject',
      type: TimelineItemType.activity,
      text: 'داروی آزمایشی',
      createdAt: scheduled,
      subjectType: TrackedSubjectType.medicationReminder,
    ));
    final reminder = TimelineItem(
      id: 'med-concurrent',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduled,
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: interval,
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      scheduledAt: scheduled,
    );
    await firstRepository.upsert(reminder);

    final firstTaken = DateTime.utc(2026, 9, 7, 8, 30);
    final secondTaken = DateTime.utc(2026, 9, 7, 9);
    await Future.wait([
      RecordMedicationConsumption(firstRepository)(
        reminder: reminder,
        actualTakenAt: firstTaken,
      ),
      RecordMedicationConsumption(secondRepository)(
        reminder: reminder,
        actualTakenAt: secondTaken,
      ),
    ]);

    final stored = await firstRepository.findById(reminder.id);
    expect(stored, isNotNull);
    final storedReminder = stored!;
    final storedEvents = (await firstRepository.listNewestFirst())
        .where((item) => item.isMedicationConsumptionEvent)
        .toList();
    expect(storedEvents, hasLength(2));
    expect(
      storedEvents.map((record) => record.actualTakenAt).toSet(),
      <DateTime>{firstTaken, secondTaken},
    );
    expect(
      storedReminder.reminderAt,
      storedReminder.actualTakenAt!.add(interval),
    );
  });

  test('recording consumption does not recreate a reminder the user cleared',
      () async {
    final repository = _MemoryTimelineRepository();
    final createdAt = DateTime(2026, 12, 8, 8);
    final takenAt = DateTime(2026, 12, 8, 10, 15);
    final reminder = TimelineItem(
      id: 'med-reminder-disabled',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: createdAt,
      reminderAt: null,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: null,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: takenAt,
    );

    expect(updated.actualTakenAt, takenAt.toUtc());
    expect(updated.reminderAt, isNull);
    expect(updated.scheduledAt, takenAt.add(const Duration(hours: 8)).toUtc());
    expect(updated.medicationNextDueAt,
        takenAt.add(const Duration(hours: 8)).toUtc());
    expect(repository.events, hasLength(1));
  });

  test('persists actual consumption when fixed-interval schedule is incomplete',
      () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime(2026, 12, 13, 8);
    final taken = DateTime(2026, 12, 13, 9, 12);
    final reminder = TimelineItem(
      id: 'med-incomplete-fixed-schedule',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'داروی نمونه',
      createdAt: planned,
      reminderAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      medicationInterval: null,
      scheduledAt: planned,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    expect(updated.actualTakenAt, taken.toUtc());
    expect(repository.events, hasLength(1));
    expect(repository.events.single.actualTakenAt, taken.toUtc());
    expect(repository.events.single.scheduledAt, planned);
    expect(updated.scheduledAt, isNull);
    expect(updated.reminderAt, isNull);
    expect(updated.medicationNextDueAt, isNull);
    expect(repository.events, hasLength(1));
  });

  test(
      'persists actual consumption when daily schedule has no configured times',
      () async {
    final repository = _MemoryTimelineRepository();
    final taken = DateTime(2026, 12, 13, 9, 12);
    final reminder = TimelineItem(
      id: 'med-incomplete-daily-schedule',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'داروی نمونه',
      createdAt: taken,
      reminderAt: null,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const <int>[],
      scheduledAt: null,
    );
    repository.item = reminder;

    final updated = await RecordMedicationConsumption(repository)(
      reminder: reminder,
      actualTakenAt: taken,
    );

    expect(updated.actualTakenAt, taken.toUtc());
    expect(repository.events, hasLength(1));
    expect(repository.events.single.actualTakenAt, taken.toUtc());
    expect(repository.events.single.scheduledAt, isNull);
    expect(updated.scheduledAt, isNull);
    expect(updated.reminderAt, isNull);
    expect(updated.medicationNextDueAt, isNull);
  });

  test('fixed-from-first anchors only on first actual dose and never drifts',
      () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime(2026, 12, 13, 8);
    final firstTaken = DateTime(2026, 12, 13, 8, 37);
    final reminder = TimelineItem(
      id: 'fixed-first-dose',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: planned,
      reminderAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      scheduledAt: planned,
    );
    repository.item = reminder;
    final recorder = RecordMedicationConsumption(repository);

    final first = await recorder(reminder: reminder, actualTakenAt: firstTaken);
    expect(
      repository.events.single.scheduledAt,
      planned,
      reason:
          'Preserve the planned time as history; Home suppresses first-dose timing comparison.',
    );
    expect(first.medicationScheduleAnchorAt, firstTaken.toUtc());
    expect(first.scheduledAt, DateTime(2026, 12, 13, 16, 37).toUtc());

    final lateTaken = DateTime(2026, 12, 13, 17);
    final second = await recorder(reminder: first, actualTakenAt: lateTaken);
    expect(second.medicationScheduleAnchorAt, firstTaken.toUtc());
    expect(second.scheduledAt, DateTime(2026, 12, 14, 0, 37).toUtc());
    expect(repository.events, hasLength(2));
  });

  test('new floating mode advances from every latest actual dose', () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime(2026, 12, 13, 8);
    final reminder = TimelineItem(
      id: 'floating-dose',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: planned,
      reminderAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      scheduledAt: planned,
    );
    repository.item = reminder;
    final recorder = RecordMedicationConsumption(repository);

    final firstTaken = DateTime(2026, 12, 13, 9);
    final first = await recorder(reminder: reminder, actualTakenAt: firstTaken);
    expect(first.medicationScheduleAnchorAt, isNull);
    expect(first.scheduledAt, DateTime(2026, 12, 13, 17).toUtc());

    final secondTaken = DateTime(2026, 12, 13, 18, 15);
    final second = await recorder(reminder: first, actualTakenAt: secondTaken);
    expect(second.medicationScheduleAnchorAt, isNull);
    expect(second.scheduledAt, DateTime(2026, 12, 14, 2, 15).toUtc());
  });

  test(
      'first actual dose is the anchor, not an early dose against setup schedule',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('yadnegar-first-dose-');
    addTearDown(() async => directory.delete(recursive: true));
    final repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/timeline.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    addTearDown(repository.close);
    final planned = DateTime(2026, 12, 21, 10);
    final actual = DateTime(2026, 12, 21, 10, 5);
    final subject = TimelineItem(
      id: 'first-dose-subject',
      type: TimelineItemType.activity,
      text: 'داروی الف',
      createdAt: planned,
      timeZoneId: 'Asia/Tehran',
      subjectType: TrackedSubjectType.medicationReminder,
      medicationName: 'داروی الف',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      // An unset mode must resolve to the default first-actual-dose anchor.
      scheduledAt: planned,
    );
    await repository.upsert(subject);
    final addFollowUp = AddTimelineFollowUp(
      repository: repository,
      clock: () => actual,
      idGenerator: () => 'first-dose-reminder',
    );

    final active =
        await RecordMedicationConsumption(repository).recordFirstDose(
      addFollowUp: addFollowUp,
      subject: subject,
      actualTakenAt: actual,
    );
    final items = await repository.listNewestFirst();
    final event =
        items.singleWhere((item) => item.isMedicationConsumptionEvent);

    expect(active.effectiveMedicationScheduleMode,
        MedicationScheduleMode.fixedFromFirstConsumption);
    expect(active.timeZoneId, 'Asia/Tehran');
    expect(event.timeZoneId, 'Asia/Tehran');
    expect(event.scheduledAt, isNull);
    expect(event.createdAt.isUtc, isTrue);
    expect(event.occurredAt!.isUtc, isTrue);
    expect(event.actualTakenAt, actual.toUtc());
    expect(event.actualTakenAt!.isUtc, isTrue);
    expect(active.medicationScheduleAnchorAt, actual.toUtc());
    expect(active.medicationScheduleAnchorAt!.isUtc, isTrue);
    expect(active.scheduledAt, actual.add(const Duration(hours: 8)).toUtc());
    expect(active.scheduledAt!.isUtc, isTrue);
    expect(active.actualTakenAt, actual.toUtc());
    expect(active.actualTakenAt!.isUtc, isTrue);
  });
  test('deleting one dose preserves the active reminder timezone', () async {
    final repository = _MemoryTimelineRepository();
    final planned = DateTime.utc(2026, 12, 14, 8);
    final reminder = TimelineItem(
      id: 'med-delete-zone',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: planned,
      timeZoneId: 'Asia/Tehran',
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      scheduledAt: planned,
      actualTakenAt: DateTime.utc(2026, 12, 14, 16),
    );
    final deleted = TimelineItem(
      id: 'med-delete-zone-dose-1',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: planned,
      timeZoneId: 'Asia/Tehran',
      occurredAt: planned,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      scheduledAt: planned,
      actualTakenAt: planned,
      medicationScheduleSourceId: reminder.id,
    );
    final retained = TimelineItem(
      id: 'med-delete-zone-dose-2',
      parentId: 'subject',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: DateTime.utc(2026, 12, 14, 16),
      timeZoneId: 'Asia/Tehran',
      occurredAt: DateTime.utc(2026, 12, 14, 16),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      scheduledAt: DateTime.utc(2026, 12, 14, 16),
      actualTakenAt: DateTime.utc(2026, 12, 14, 16),
      medicationScheduleSourceId: reminder.id,
    );
    repository.item = reminder;
    repository.subject = TimelineItem(
      id: 'subject',
      type: TimelineItemType.activity,
      text: 'داروی نمونه',
      createdAt: planned,
      timeZoneId: 'Asia/Tehran',
      subjectType: TrackedSubjectType.medicationReminder,
    );
    repository.events.addAll([deleted, retained]);

    final updated =
        await RecordMedicationConsumption(repository).deleteConsumptionRecord(
      event: deleted,
      now: DateTime.utc(2026, 12, 14, 17),
    );

    expect(updated.timeZoneId, 'Asia/Tehran');
    expect(updated.actualTakenAt, retained.actualTakenAt);
    expect(updated.scheduledAt, DateTime.utc(2026, 12, 15, 0));
    expect(repository.events, [retained]);
    expect(repository.events.single.timeZoneId, 'Asia/Tehran');
    expect(repository.subject!.timeZoneId, 'Asia/Tehran');
    expect(repository.subject!.scheduledAt, updated.scheduledAt);
  });
}
