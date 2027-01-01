import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_screen.dart';

void main() {
  const subjectTypes = <TrackedSubjectType>[
    TrackedSubjectType.followUp,
    TrackedSubjectType.note,
    TrackedSubjectType.reminder,
    TrackedSubjectType.contact,
    TrackedSubjectType.eventMeeting,
    TrackedSubjectType.idea,
  ];

  for (final subjectType in subjectTypes) {
    testWidgets(
      '${subjectType.name} completed activities use the shared entry form',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final now = DateTime(2026, 12, 23, 12);
        final subject = TimelineItem(
          id: 'root-${subjectType.name}',
          type: subjectType.defaultEntryType,
          text: 'موضوع ${subjectType.name}',
          subjectType: subjectType,
          reminderKind: subjectType.defaultReminderKind,
          createdAt: now.subtract(const Duration(days: 1)),
        );
        final repository = _MemoryRepository(subject);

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
                  idGenerator: () => 'child-${subjectType.name}',
                ),
                editTimelineItem: EditTimelineItem(repository: repository),
                clock: () => now,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('tracked-subject-add-follow-up')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(
          find.byKey(const Key('follow-up-entry-lifecycle-field')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('follow-up-entry-kind-field')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('follow-up-medication-summary')),
          findsNothing,
          reason:
              'Medication-only details must never appear in non-medication entries.',
        );
        expect(
          find.byKey(const Key('follow-up-status-field')),
          findsNothing,
          reason: 'New completed activities have no follow-up status selector.',
        );
        expect(
          find.byKey(const Key('follow-up-reminder')),
          findsNothing,
          reason: 'New completed activities do not own reminders.',
        );
        expect(
          find.byKey(const Key('follow-up-occurrence-action-list')),
          findsOneWidget,
        );
        expect(find.text('زمان واقعی'), findsOneWidget);
        expect(find.text('زمان‌بندی'), findsNothing);
        expect(
          find.byKey(const Key('follow-up-scheduled-action-list')),
          findsNothing,
        );

        final save = find.byKey(const Key('follow-up-editor-confirm'));
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();

        final saved = await repository.findById('child-${subjectType.name}');
        expect(saved, isNotNull);
        expect(saved!.parentId, subject.id);
        expect(saved.followUpStatus, TimelineFollowUpStatus.open);
        expect(saved.createdAt, now.toUtc());
        expect(saved.occurredAt, now.toUtc());
        expect(saved.occurredAtHasTime, isTrue);
        expect(
          saved.effectiveEntryKind,
          timelineEntryKindForItemType(subjectType.defaultEntryType),
        );
        expect(saved.reminderKind, TimelineReminderKind.standard);
        expect(saved.reminderAt, isNull);
        expect(saved.reminderEnabled, isFalse);
        expect(saved.scheduledAt, isNull);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'new shared activity discards a prefilled reminder value',
    (tester) async {
      final now = DateTime(2026, 12, 23, 12);
      final subject = TimelineItem(
        id: 'prefilled-reminder-root',
        type: TimelineItemType.activity,
        text: 'موضوع دارای مقدار اولیه یادآور',
        createdAt: now,
      );
      final repository = _MemoryRepository(subject);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FollowUpEditorScreen(
              subject: subject,
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'prefilled-reminder-child',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              initialEntryKind: TimelineEntryKind.followUp,
              initialLifecycle: TimelineEntryLifecycle.completedActivity,
              initialScheduledAt: now.add(const Duration(days: 1)),
              initialReminderAt: now.add(const Duration(days: 2)),
              initialReminderEnabled: true,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('follow-up-reminder-action-list')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('follow-up-status-field')),
        findsNothing,
      );
      final save = find.byKey(const Key('follow-up-editor-confirm'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      final saved = await repository.findById('prefilled-reminder-child');
      expect(saved, isNotNull);
      expect(saved!.actualAt, now.toUtc());
      expect(saved.plannedAt, isNull);
      expect(saved.scheduledAtHasTime, isFalse);
      expect(saved.reminderAt, isNull);
      expect(saved.reminderEnabled, isFalse);
      expect(saved.reminderRecurrence, TimelineReminderRecurrence.none);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('medication dose events never expose generic follow-up controls',
      (tester) async {
    final now = DateTime(2026, 12, 23, 12);
    final subject = TimelineItem(
      id: 'medication-event-root',
      type: TimelineItemType.activity,
      text: 'دارو',
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'دارو',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      createdAt: now.subtract(const Duration(days: 1)),
    );
    final doseEvent = TimelineItem(
      id: 'medication-dose-event',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'دارو',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      scheduledAt: now,
      actualTakenAt: now,
      occurredAt: now,
      createdAt: now,
    );
    final repository = _MemoryRepository(subject);

    await tester.pumpWidget(
      MaterialApp(
        home: FollowUpEditorScreen(
          subject: subject,
          existing: doseEvent,
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => now,
            idGenerator: () => 'unused-dose-event',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          initialType: TimelineItemType.activity,
          initialReminderKind: TimelineReminderKind.medicationConsumptionEvent,
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('follow-up-status-field')), findsNothing);
    expect(find.byKey(const Key('follow-up-reminder')), findsNothing);
    expect(find.byKey(const Key('follow-up-date-time-field')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('medication schedule setup shows medication-only details',
      (tester) async {
    final now = DateTime(2026, 12, 23, 12);
    final subject = TimelineItem(
      id: 'medication-summary-root',
      type: TimelineItemType.activity,
      text: 'دارو',
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی آزمون',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      createdAt: now,
    );
    final repository = _MemoryRepository(subject);

    await tester.pumpWidget(
      MaterialApp(
        home: FollowUpEditorScreen(
          subject: subject,
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => now,
            idGenerator: () => 'unused-medication-summary',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          initialType: TimelineItemType.activity,
          initialReminderKind: TimelineReminderKind.medicationConsumption,
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('follow-up-medication-summary')),
      findsOneWidget,
    );
    expect(find.textContaining('داروی آزمون'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('medication consumption confirmation keeps its dedicated flow',
      (tester) async {
    final now = DateTime(2026, 12, 23, 12);
    final subject = TimelineItem(
      id: 'medication-root',
      type: TimelineItemType.activity,
      text: 'دارو',
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'دارو',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      createdAt: now.subtract(const Duration(days: 1)),
    );
    final repository = _MemoryRepository(subject);
    await tester.pumpWidget(
      MaterialApp(
        home: FollowUpEditorScreen(
          subject: subject,
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => now,
            idGenerator: () => 'unused-medication-child',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          initialType: TimelineItemType.activity,
          initialReminderKind: TimelineReminderKind.medicationConsumption,
          medicationConsumptionConfirmation: true,
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ثبت مصرف دارو'), findsOneWidget);
    expect(find.byKey(const Key('follow-up-medication-summary')), findsNothing);
    expect(find.byKey(const Key('follow-up-status-field')), findsNothing);
    expect(find.byKey(const Key('follow-up-scheduled-at-summary')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'scheduled date-time keeps a newly chosen date uncommitted when clock is cancelled',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime(2026, 12, 23, 12);
      final subject = TimelineItem(
        id: 'scheduled-time-empty-root',
        type: TimelineItemType.activity,
        text: 'دارو',
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'دارو',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        createdAt: now,
      );
      final repository = _MemoryRepository(subject);

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: FollowUpEditorScreen(
              subject: subject,
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'unused-scheduled-time',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              initialType: TimelineItemType.activity,
              initialReminderKind: TimelineReminderKind.medicationConsumption,
              initialScheduledAt: null,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scheduledDateTimeField =
          find.byKey(const Key('follow-up-scheduled-date-time-field'));
      await tester.ensureVisible(scheduledDateTimeField);
      await tester.tap(scheduledDateTimeField);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('follow-up-scheduled-at-custom-picker')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('jalali-date-confirm')), findsOneWidget);
      await tester.tap(find.byKey(const Key('jalali-date-confirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('universal-time-picker-dialog')),
          findsOneWidget);
      await tester
          .ensureVisible(find.byKey(const Key('universal-time-cancel')));
      await tester.tap(find.byKey(const Key('universal-time-cancel')));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Semantics>(
              find.byKey(const Key('follow-up-scheduled-at-value')),
            )
            .properties
            .label,
        'زمان نوبت: تعیین نشده است',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'scheduled date-time cancellation keeps the existing value when clock is cancelled',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime(2026, 12, 23, 12);
      final scheduledAt = DateTime(2026, 12, 24, 9, 15);
      final subject = TimelineItem(
        id: 'scheduled-time-existing-root',
        type: TimelineItemType.activity,
        text: 'دارو',
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'دارو',
        medicationAmount: 1,
        medicationUnit: 'قرص',
        medicationInterval: const Duration(hours: 8),
        createdAt: now,
      );
      final repository = _MemoryRepository(subject);

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: FollowUpEditorScreen(
              subject: subject,
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'unused-scheduled-time-existing',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              initialType: TimelineItemType.activity,
              initialReminderKind: TimelineReminderKind.medicationConsumption,
              initialScheduledAt: scheduledAt,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scheduledDateTimeField =
          find.byKey(const Key('follow-up-scheduled-date-time-field'));
      await tester.ensureVisible(scheduledDateTimeField);
      await tester.tap(scheduledDateTimeField);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('follow-up-scheduled-at-custom-picker')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('jalali-day-8')));
      await tester.tap(find.byKey(const ValueKey('jalali-date-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('universal-time-picker-dialog')),
          findsOneWidget);
      final before = tester
          .widget<Semantics>(
            find.byKey(const Key('follow-up-scheduled-at-value')),
          )
          .properties
          .label;

      await tester
          .ensureVisible(find.byKey(const Key('universal-time-cancel')));
      await tester.tap(find.byKey(const Key('universal-time-cancel')));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Semantics>(
              find.byKey(const Key('follow-up-scheduled-at-value')),
            )
            .properties
            .label,
        before,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
      'editing completed activity keeps status and legacy reminder independent',
      (tester) async {
    final now = DateTime(2026, 12, 23, 12);
    final subject = TimelineItem(
      id: 'status-conditional-root',
      type: TimelineItemType.activity,
      text: 'پیگیری قرارداد',
      createdAt: now,
    );
    final existing = TimelineItem(
      id: 'status-conditional-child',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری ثبت‌شده',
      createdAt: now.subtract(const Duration(hours: 1)),
      occurredAt: now.subtract(const Duration(minutes: 30)),
      reminderAt: now.add(const Duration(days: 2)),
      reminderEnabled: true,
      reminderRecurrence: TimelineReminderRecurrence.weekly,
    );
    final repository = _MemoryRepository(subject);
    await repository.upsert(existing);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FollowUpEditorScreen(
            subject: subject,
            existing: existing,
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'status-conditional-child',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
            initialNextFollowUpAt: now.add(const Duration(days: 1)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final editorScroll = find.byType(Scrollable).first;
    final statusField = find.byKey(const Key('follow-up-status-field'));
    await tester.scrollUntilVisible(
      statusField,
      160,
      scrollable: editorScroll,
    );
    expect(statusField, findsOneWidget);
    expect(find.byKey(const Key('follow-up-response-target')), findsNothing);
    expect(
        find.byKey(const Key('follow-up-next-follow-up-fields')), findsNothing);
    final reminderSection =
        find.byKey(const Key('follow-up-reminder-action-list'));
    final reminderValue = find.byKey(const Key('follow-up-reminder-value'));
    expect(reminderSection, findsOneWidget);
    expect(reminderValue, findsOneWidget);
    final initialReminderLabel =
        tester.widget<Semantics>(reminderValue).properties.label;
    final reminderToggle = find.byKey(const Key('follow-up-reminder-enabled'));
    expect(reminderToggle, findsOneWidget);
    expect(tester.widget<SwitchListTile>(reminderToggle).value, isTrue);
    await tester.scrollUntilVisible(
      reminderToggle,
      420,
      scrollable: editorScroll,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(reminderToggle);
    await tester.pumpAndSettle();
    await tester.tap(reminderToggle);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(reminderToggle).value, isFalse);
    expect(
      find.text('زمان یادآور حفظ می‌شود؛ اعلان ارسال نمی‌شود'),
      findsOneWidget,
    );

    Future<void> chooseStatus(String label) async {
      await tester.ensureVisible(statusField);
      await tester.pumpAndSettle();
      await tester.tap(statusField);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await chooseStatus('منتظر پاسخ');
    final responseTarget =
        find.byKey(const Key('follow-up-response-target-value'));
    await tester.scrollUntilVisible(
      responseTarget,
      160,
      scrollable: editorScroll,
    );
    expect(responseTarget, findsOneWidget);
    expect(
      tester.widget<Semantics>(responseTarget).properties.label,
      'شخص / محیط پاسخ: افزودن شخص یا سازمان',
    );

    final responseTargetMenu = find.byKey(
      const Key('follow-up-response-target-menu'),
    );
    await tester.ensureVisible(responseTargetMenu);
    await tester.pumpAndSettle();
    await tester.tap(responseTargetMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش مقصد پاسخ').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('follow-up-response-target')),
      'مقدار لغوشده',
    );
    await tester.tap(
      find.byKey(const Key('follow-up-response-target-cancel')),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Semantics>(responseTarget).properties.label,
      'شخص / محیط پاسخ: افزودن شخص یا سازمان',
    );

    final responseTargetMenuAfterCancel = find.byKey(
      const Key('follow-up-response-target-menu'),
    );
    await tester.ensureVisible(responseTargetMenuAfterCancel);
    await tester.pumpAndSettle();
    await tester.tap(responseTargetMenuAfterCancel);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش مقصد پاسخ').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('follow-up-response-target')),
      'سازمان نمونه',
    );
    await tester.tap(
      find.byKey(const Key('follow-up-response-target-confirm')),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Semantics>(responseTarget).properties.label,
      'شخص / محیط پاسخ: سازمان نمونه',
    );

    final nextFollowUp =
        find.byKey(const Key('follow-up-next-follow-up-fields'));
    await tester.ensureVisible(nextFollowUp);
    await tester.pumpAndSettle();
    expect(nextFollowUp, findsOneWidget);
    expect(reminderSection, findsOneWidget);
    expect(
      tester.widget<Semantics>(reminderValue).properties.label,
      initialReminderLabel,
    );
    expect(tester.widget<SwitchListTile>(reminderToggle).value, isFalse);

    await chooseStatus('نیازمند پیگیری مجدد');
    expect(responseTarget, findsNothing);
    await tester.scrollUntilVisible(
      nextFollowUp,
      160,
      scrollable: editorScroll,
    );
    expect(nextFollowUp, findsOneWidget);
    await tester.scrollUntilVisible(
      reminderSection,
      160,
      scrollable: editorScroll,
    );
    expect(reminderSection, findsOneWidget);
    expect(
      tester.widget<Semantics>(reminderValue).properties.label,
      initialReminderLabel,
    );
    expect(tester.widget<SwitchListTile>(reminderToggle).value, isFalse);

    await chooseStatus('به نتیجه رسیده');
    expect(find.byKey(const Key('follow-up-response-target')), findsNothing);
    expect(
        find.byKey(const Key('follow-up-next-follow-up-fields')), findsNothing);
    await tester.scrollUntilVisible(
      reminderSection,
      160,
      scrollable: editorScroll,
    );
    expect(reminderSection, findsOneWidget);
    expect(
      tester.widget<Semantics>(reminderValue).properties.label,
      initialReminderLabel,
    );
    expect(tester.widget<SwitchListTile>(reminderToggle).value, isFalse);
    expect(tester.takeException(), isNull);
  });
}

class _MemoryRepository implements TimelineRepository {
  _MemoryRepository(TimelineItem subject) {
    _items[subject.id] = subject;
  }

  final Map<String, TimelineItem> _items = <String, TimelineItem>{};

  @override
  Future<bool> deleteById(String id) async => _items.remove(id) != null;

  @override
  Future<TimelineItem?> findById(String id) async => _items[id];

  @override
  Future<List<TimelineItem>> listNewestFirst() async {
    final result = _items.values.toList()
      ..sort((left, right) => right.timelineAt.compareTo(left.timelineAt));
    return result;
  }

  @override
  Future<void> upsert(TimelineItem item) async {
    _items[item.id] = item;
  }
}
