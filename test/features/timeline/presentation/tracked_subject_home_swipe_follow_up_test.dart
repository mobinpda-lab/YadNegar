import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_home.dart';

void main() {
  testWidgets(
      'Home shows Bismillah and both swipe directions open the same shared entry form',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final root = TimelineItem(
      id: 'root-1',
      type: TimelineItemType.activity,
      text: 'کار پروژه',
      description: 'شرح کار',
      projectId: 'project-1',
      createdAt: DateTime(2026, 8, 28, 9),
    );
    final repository = _MemoryTimelineRepository(<TimelineItem>[root]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => DateTime(2026, 8, 28, 14),
              idGenerator: () => 'new-root',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => DateTime(2026, 8, 28, 14),
              idGenerator: () => 'new-follow',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => DateTime(2026, 8, 28, 14),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-bismillah')), findsOneWidget);
    expect(find.text('بسم الله الرحمن الرحیم'), findsOneWidget);
    final hamburger = find.byKey(const Key('tracked-subject-menu'));
    expect(hamburger, findsOneWidget);
    expect(
      tester.getCenter(hamburger).dx,
      greaterThan(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
      ),
      reason: 'The hamburger menu must remain at the top-right in RTL.',
    );
    final firstFollowUpAction = find.byKey(
      const Key('tracked-subject-add-first-follow-up-root-1'),
    );
    expect(firstFollowUpAction, findsOneWidget);
    expect(
      tester.getSize(firstFollowUpAction).width,
      greaterThanOrEqualTo(48),
      reason: 'The primary Home action must meet the 48dp touch-target width.',
    );
    expect(
      tester.getSize(firstFollowUpAction).height,
      greaterThanOrEqualTo(48),
      reason: 'The primary Home action must meet the 48dp touch-target height.',
    );
    expect(
      tester.getTopRight(firstFollowUpAction).dx,
      greaterThan(
          tester.view.physicalSize.width / tester.view.devicePixelRatio / 2),
      reason:
          'The primary follow-up action must sit on the physical right side in RTL.',
    );

    final swipe = find.byKey(const Key('tracked-subject-swipe-root-1'));
    expect(swipe, findsOneWidget);

    final dismissible = tester.widget<Dismissible>(swipe);
    final background = dismissible.background! as Container;
    final backgroundRow = background.child! as Row;
    final backgroundLabel = backgroundRow.children.whereType<Text>().single;
    expect(backgroundLabel.data, 'ثبت مورد جدید');

    final secondaryBackground = dismissible.secondaryBackground! as Container;
    final secondaryRow = secondaryBackground.child! as Row;
    final secondaryLabel = secondaryRow.children.whereType<Text>().single;
    expect(secondaryLabel.data, 'ثبت مورد جدید');

    await tester.drag(swipe, const Offset(-320, 0));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byKey(const Key('follow-up-editor-subject')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-entry-lifecycle-field')),
        findsOneWidget);
    expect(find.byKey(const Key('follow-up-entry-kind-field')), findsOneWidget);
    expect(find.text('کار پروژه'), findsWidgets);
    await tester.tap(find.byKey(const Key('follow-up-editor-cancel')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-root-1')), findsOneWidget);
    expect(
        repository.items.where((item) => item.isTrackedSubject), hasLength(1));

    await tester.drag(find.byKey(const Key('tracked-subject-swipe-root-1')),
        const Offset(320, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('follow-up-editor-subject')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-entry-lifecycle-field')),
        findsOneWidget);
    expect(find.byKey(const Key('follow-up-entry-kind-field')), findsOneWidget);
    expect(find.text('کار پروژه'), findsWidgets);
  });

  testWidgets(
      'Home displays the active medication reminder from its dose entry',
      (tester) async {
    final now = DateTime(2026, 12, 11, 14);
    final root = TimelineItem(
      id: 'med-display-root',
      type: TimelineItemType.activity,
      text: 'داروی روزانه',
      createdAt: DateTime(2026, 12, 10, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: null,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final activeReminder = TimelineItem(
      id: 'med-display-entry',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime(2026, 12, 11, 8),
      reminderAt: DateTime(2026, 12, 11, 15),
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: DateTime(2026, 12, 11, 16),
      actualTakenAt: DateTime(2026, 12, 11, 8),
    );
    final repository =
        _MemoryTimelineRepository(<TimelineItem>[root, activeReminder]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused-root',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused-entry',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final elapsedFinder = find.descendant(
      of: find.byKey(const Key('tracked-subject-relative-med-display-root')),
      matching: find.byType(Text),
    );
    final elapsedLabel = tester.widget<Text>(elapsedFinder);
    expect(
      elapsedLabel.style?.color,
      Theme.of(tester.element(elapsedFinder)).colorScheme.onSurfaceVariant,
    );

    // D-038 keeps the Home card concise; medication metadata belongs to Detail.
    expect(find.byKey(const Key('tracked-subject-reminder-med-display-root')),
        findsNothing);
    expect(find.byKey(const Key('tracked-subject-last-med-display-root')),
        findsNothing);
    // D-038 keeps subject text on Detail; the visible date row opens Detail.
    await tester
        .tap(find.byKey(const Key('tracked-subject-title-med-display-root')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-reminder-value')),
        findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-medication-last-taken')),
        findsNothing);
    expect(find.byKey(const Key('tracked-subject-medication-next-due')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'medication Home swipe records on the existing reminder without creating another',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 11, 14);
    final root = TimelineItem(
      id: 'med-root',
      type: TimelineItemType.activity,
      text: 'داروی روزانه',
      createdAt: DateTime(2026, 12, 10, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final reminder = TimelineItem(
      id: 'med-entry',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime(2026, 12, 11, 8),
      reminderAt: null,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: DateTime(2026, 12, 11, 8),
      actualTakenAt: DateTime(2026, 12, 11, 8, 15),
    );
    final repository =
        _MemoryTimelineRepository(<TimelineItem>[root, reminder]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused-root',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'duplicate-med-entry',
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

    final swipe = find.byKey(const Key('tracked-subject-swipe-med-root'));
    expect(swipe, findsOneWidget);
    final dismissible = tester.widget<Dismissible>(swipe);
    final background = dismissible.background! as Container;
    final backgroundRow = background.child! as Row;
    expect(backgroundRow.children.whereType<Text>().single.data, 'مصرف کردم');

    await tester.drag(swipe, const Offset(-320, 0));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('follow-up-editor-title')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-editor-confirm')), findsOneWidget);
    expect(
      (await repository.findById('med-entry'))?.actualTakenAt,
      DateTime(2026, 12, 11, 8, 15),
      reason: 'Opening the confirmation sheet must not record a dose.',
    );
    await tester.tap(find.byKey(const Key('follow-up-editor-cancel')));
    await tester.pumpAndSettle();
    expect(
      (await repository.findById('med-entry'))?.medicationConsumptionHistory,
      isEmpty,
    );

    await tester.drag(swipe, const Offset(-320, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('follow-up-editor-title')), findsOneWidget);
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final updated = await repository.findById('med-entry');
    expect(updated, isNotNull);
    expect(updated!.actualTakenAt, now.toUtc());
    expect(updated.scheduledAt, DateTime(2026, 12, 11, 22).toUtc());
    expect(updated.reminderAt, isNull);
    expect((await repository.findById(root.id))?.reminderAt, isNull);
    expect(updated.medicationConsumptionHistory, isEmpty);
    final recordedEvent = repository.items
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(recordedEvent.actualTakenAt, now.toUtc());
    expect(recordedEvent.medicationScheduleSourceId, 'med-entry');
    expect(await repository.findById('duplicate-med-entry'), isNull);
    expect(
      repository.items.where(
        (item) =>
            item.parentId == root.id && item.isMedicationConsumptionReminder,
      ),
      hasLength(1),
    );
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('مصرف دارو ثبت شد.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Home opens medication confirmation and automatically records the first dose',
      (tester) async {
    final now = DateTime(2026, 12, 11, 9);
    final root = TimelineItem(
      id: 'med-root-no-entry',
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
    final repository = _MemoryTimelineRepository(<TimelineItem>[root]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused-root',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'home-first-dose-entry',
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

    expect(find.text('مصرف کردم'), findsOneWidget);
    expect(find.text('تنظیم نوبت اول'), findsNothing);
    await tester.tap(
      find.byKey(
          const Key('tracked-subject-add-first-follow-up-med-root-no-entry')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    expect(find.byKey(const Key('follow-up-date-time-field')), findsOneWidget);
    expect(repository.items, hasLength(1));

    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final firstDose = repository.items.singleWhere(
      (item) =>
          item.parentId == root.id && item.isMedicationConsumptionReminder,
    );
    expect(firstDose.id, 'home-first-dose-entry');
    expect(firstDose.text, 'مصرف کردم');
    expect(firstDose.actualTakenAt, now.toUtc());
    expect(firstDose.scheduledAt, now.add(const Duration(hours: 8)).toUtc());
    final firstEvent = repository.items
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(firstEvent.scheduledAt, isNull);
    expect(firstEvent.actualTakenAt, now.toUtc());
    expect(firstEvent.medicationScheduleSourceId, firstDose.id);
    expect(repository.items, hasLength(3));
    expect(find.text('تنظیم نوبت اول'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Home records the first actual dose when no medication schedule exists',
      (tester) async {
    final now = DateTime(2026, 12, 13, 9);
    final root = TimelineItem(
      id: 'med-root-no-schedule-home',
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
    final repository = _MemoryTimelineRepository(<TimelineItem>[root]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'unused'),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'home-no-schedule-dose'),
            editTimelineItem: EditTimelineItem(repository: repository),
            recordMedicationConsumption:
                RecordMedicationConsumption(repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key(
        'tracked-subject-add-first-follow-up-med-root-no-schedule-home')));
    await tester.pumpAndSettle();
    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final dose = repository.items.singleWhere((item) =>
        item.parentId == root.id && item.isMedicationConsumptionReminder);
    expect(dose.actualTakenAt, now.toUtc());
    final doseEvent = repository.items
        .singleWhere((item) => item.isMedicationConsumptionEvent);
    expect(doseEvent.actualTakenAt, now.toUtc());
    expect(doseEvent.scheduledAt, isNull);
    expect(doseEvent.medicationScheduleSourceId, dose.id);
    expect(dose.scheduledAt, isNull);
    expect(dose.reminderAt, isNull);
    expect(find.text('ثبت اولین مصرف دارو انجام نشد. اطلاعات قبلی حفظ شد.'),
        findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _MemoryTimelineRepository
    implements TimelineRepository, AtomicFirstMedicationConsumptionRepository {
  _MemoryTimelineRepository(this.items);

  final List<TimelineItem> items;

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
    if (items.any((candidate) => candidate.id == event.id)) {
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
    return before != items.length;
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
    final index = items.indexWhere((candidate) => candidate.id == id);
    if (index < 0) return null;
    final updated = update(items[index]);
    items[index] = updated;
    return updated;
  }

  @override
  Future<void> upsert(TimelineItem item) async {
    final index = items.indexWhere((candidate) => candidate.id == item.id);
    if (index < 0) {
      items.add(item);
    } else {
      items[index] = item;
    }
  }
}
Formatted 1 file (1 changed) in 0.17 seconds.
