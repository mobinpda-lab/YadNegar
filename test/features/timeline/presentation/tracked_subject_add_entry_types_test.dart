import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_screen.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';

class _MemoryTimelineRepository implements AtomicTimelinePairRepository {
  _MemoryTimelineRepository(TimelineItem subject) {
    items[subject.id] = subject;
  }

  final Map<String, TimelineItem> items = <String, TimelineItem>{};

  @override
  Future<bool> deleteById(String id) async => items.remove(id) != null;

  @override
  Future<TimelineItem?> findById(String id) async => items[id];

  @override
  Future<List<TimelineItem>> listNewestFirst() async {
    final result = items.values.toList()
      ..sort((left, right) => right.timelineAt.compareTo(left.timelineAt));
    return result;
  }

  @override
  Future<void> upsert(TimelineItem item) async {
    items[item.id] = item;
  }

  @override
  Future<void> upsertPair(TimelineItem first, TimelineItem second) async {
    if (first.id == second.id ||
        items.containsKey(first.id) ||
        items.containsKey(second.id)) {
      throw StateError('Duplicate Timeline entry.');
    }
    items[first.id] = first;
    items[second.id] = second;
  }
}

class _RecordingReminderScheduler implements TimelineReminderScheduler {
  final List<String> scheduledIds = <String>[];
  final List<String> cancelledIds = <String>[];

  @override
  Future<TimelineReminderScheduleResult> schedule(TimelineItem item) async {
    scheduledIds.add(item.id);
    return TimelineReminderScheduleResult.scheduled;
  }

  @override
  Future<void> cancel(String timelineItemId) async {
    cancelledIds.add(timelineItemId);
  }

  @override
  Future<void> reconcile(Iterable<TimelineItem> items) async {}
}

void main() {
  testWidgets(
    'subject Add opens the shared lifecycle/type form and persists description',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final now = DateTime(2026, 12, 8, 20, 30);
      final subject = TimelineItem(
        id: 'subject-entry-types',
        type: TimelineItemType.activity,
        text: 'موضوع آزمایشی',
        createdAt: now,
        subjectType: TrackedSubjectType.followUp,
      );
      final repository = _MemoryTimelineRepository(subject);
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
                idGenerator: () => 'entry-1',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              deleteTimelineItem: DeleteTimelineItem(repository: repository),
              restoreTimelineItem: RestoreTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('ثبت مورد جدید'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('follow-up-entry-lifecycle-field')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('follow-up-entry-kind-field')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('follow-up-description-input')),
        findsOneWidget,
      );
      final editorScroll = find
          .descendant(
            of: find.byType(FollowUpEditorScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.byKey(const Key('follow-up-occurrence-action-list')),
        140,
        scrollable: editorScroll,
      );
      expect(find.byKey(const Key('follow-up-occurrence-action-list')),
          findsOneWidget);
      expect(find.byKey(const Key('follow-up-scheduled-action-list')),
          findsNothing);

      final entryKindField = find.byKey(
        const Key('follow-up-entry-kind-field'),
      );
      await tester.ensureVisible(entryKindField);
      await tester.pumpAndSettle();
      await tester.tap(entryKindField);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('follow-up-entry-kind-value')),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey('follow-up-entry-kind-preset-followUp'),
        ),
        findsOneWidget,
      );
      for (final label in const [
        'تماس',
        'جلسه',
        'مراجعه',
        'ارسال مدارک',
        'دریافت مدارک',
        'پرداخت',
        'یادداشت',
        'سایر موارد',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      await tester.tap(find.text('پرداخت').last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('follow-up-description-input')),
      );
      await tester.enterText(
        find.byKey(const Key('follow-up-description-input')),
        'شرح پرداخت آزمایشی',
      );
      await tester
          .ensureVisible(find.byKey(const Key('follow-up-editor-confirm')));
      await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
      await tester.pumpAndSettle();

      final saved = repository.items.values
          .singleWhere((item) => item.parentId == subject.id);
      expect(saved.text, 'پرداخت');
      expect(saved.description, 'شرح پرداخت آزمایشی');
      expect(saved.parentId, subject.id);
      expect(saved.type, TimelineItemType.activity);
      expect(saved.effectiveEntryKind, TimelineEntryKind.payment);
      expect(saved.reminderKind, TimelineReminderKind.standard);
      expect(saved.occurredAt, now.toUtc());
      expect(saved.occurredAtHasTime, isTrue);
      expect(saved.scheduledAt, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'next action lifecycle stores Planned time and leaves Actual empty',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final now = DateTime(2026, 12, 8, 20, 30);
      final subject = TimelineItem(
        id: 'subject-next-action',
        type: TimelineItemType.activity,
        text: 'موضوع اقدام',
        createdAt: now,
      );
      final repository = _MemoryTimelineRepository(subject);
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
                idGenerator: () => 'next-action-1',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('follow-up-entry-kind-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تماس').last);
      await tester.pumpAndSettle();

      await tester
          .tap(find.byKey(const Key('follow-up-entry-lifecycle-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('اقدام بعدی').last);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('follow-up-occurrence-action-list')),
        findsNothing,
      );
      final editorScroll = find
          .descendant(
            of: find.byType(FollowUpEditorScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.byKey(const Key('follow-up-scheduled-action-list')),
        140,
        scrollable: editorScroll,
      );
      expect(
        find.byKey(const Key('follow-up-scheduled-action-list')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key('follow-up-scheduled-date-time-field')),
      );
      await tester.pumpAndSettle();
      final tomorrowPreset = find.textContaining('فردا');
      expect(tomorrowPreset, findsOneWidget);
      await tester.tap(tomorrowPreset);
      await tester.pumpAndSettle();

      await tester
          .ensureVisible(find.byKey(const Key('follow-up-editor-confirm')));
      await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
      await tester.pumpAndSettle();

      final saved = repository.items.values
          .singleWhere((item) => item.parentId == subject.id);
      expect(saved.text, 'تماس');
      expect(saved.type, TimelineItemType.call);
      expect(saved.effectiveEntryKind, TimelineEntryKind.call);
      expect(saved.occurredAt, isNull);
      expect(saved.occurredAtHasTime, isFalse);
      expect(saved.scheduledAt, isNotNull);
      expect(saved.scheduledAtHasTime, isTrue);
      expect(saved.reminderAt, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'editing a legacy entry with no occurredAt preserves the blank value and independent reminder',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime(2026, 12, 8, 20, 30);
      final reminderAt = now.add(const Duration(days: 1));
      final subject = TimelineItem(
        id: 'subject-legacy-empty-date',
        type: TimelineItemType.activity,
        text: 'موضوع قدیمی',
        createdAt: now,
      );
      final legacyEntry = TimelineItem(
        id: 'legacy-empty-date',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور قدیمی',
        createdAt: now.subtract(const Duration(days: 4)),
        occurredAt: null,
        reminderAt: reminderAt,
        reminderKind: TimelineReminderKind.general,
      );
      final repository = _MemoryTimelineRepository(subject)
        ..items[legacyEntry.id] = legacyEntry;
      final scheduler = _RecordingReminderScheduler();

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
              deleteTimelineItem: DeleteTimelineItem(repository: repository),
              restoreTimelineItem: RestoreTimelineItem(repository: repository),
              reminderScheduler: scheduler,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final remindersTile = find.byKey(
        const PageStorageKey<String>('tracked-subject-reminders'),
      );
      await tester.ensureVisible(remindersTile);
      await tester.tap(remindersTile);
      await tester.pumpAndSettle();
      final legacyReminderEntry =
          find.byKey(const Key('follow-up-legacy-empty-date'));
      await tester.scrollUntilVisible(
        legacyReminderEntry,
        140,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(legacyReminderEntry);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('follow-up-occurrence-action-list')),
        findsNothing,
      );
      expect(find.byKey(const Key('follow-up-reminder')), findsOneWidget);
      final editorScroll = find
          .descendant(
            of: find.byType(FollowUpEditorScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      final reminderClear = find.byKey(const Key('follow-up-reminder-clear'));
      await tester.scrollUntilVisible(
        reminderClear,
        160,
        scrollable: editorScroll,
      );
      expect(reminderClear, findsOneWidget);

      final confirm = find.byKey(const Key('follow-up-editor-confirm'));
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      final persisted = repository.items[legacyEntry.id]!;
      expect(persisted.occurredAt, isNull);
      expect(persisted.reminderAt, reminderAt);
      expect(scheduler.scheduledIds, contains(legacyEntry.id));
      expect(scheduler.cancelledIds, isNot(contains(legacyEntry.id)));
    },
  );
  testWidgets(
    'completed activity can atomically add an optional independent next action',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final now = DateTime(2026, 12, 8, 20, 30);
      final subject = TimelineItem(
        id: 'subject-activity-next-action-pair',
        type: TimelineItemType.activity,
        text: 'موضوع جفتی',
        createdAt: now,
      );
      final repository = _MemoryTimelineRepository(subject);
      var id = 0;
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
                idGenerator: () => 'pair-entry-${++id}',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              deleteTimelineItem: DeleteTimelineItem(repository: repository),
              restoreTimelineItem: RestoreTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
      await tester.pumpAndSettle();

      expect(
          find.byKey(const Key('follow-up-add-next-action')), findsOneWidget);
      expect(find.byKey(const Key('follow-up-next-action-title-input')),
          findsNothing);
      expect(find.byKey(const Key('follow-up-reminder')), findsNothing);
      expect(
        find.byKey(const Key('follow-up-status-field')),
        findsNothing,
      );
      final addNextAction = find.byKey(const Key('follow-up-add-next-action'));
      await tester.ensureVisible(addNextAction);
      await tester.tap(addNextAction);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('follow-up-next-action-title-value')),
        findsOneWidget,
      );
      final titleMenu =
          find.byKey(const Key('follow-up-next-action-title-menu'));
      await tester.ensureVisible(titleMenu);
      await tester.tap(titleMenu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ویرایش عنوان اقدام بعدی').last);
      await tester.pumpAndSettle();
      final titleInput =
          find.byKey(const Key('follow-up-next-action-title-input'));
      expect(titleInput, findsOneWidget);
      await tester.enterText(titleInput, 'تماس برای دریافت پاسخ');
      await tester.tap(
        find.byKey(const Key('follow-up-next-action-title-confirm')),
      );
      await tester.pumpAndSettle();

      final editorScroll = find
          .descendant(
            of: find.byType(FollowUpEditorScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      final plannedField = find.byKey(
        const Key('follow-up-scheduled-date-time-field'),
      );
      await tester.scrollUntilVisible(plannedField, 140,
          scrollable: editorScroll);
      await tester.tap(plannedField);
      await tester.pumpAndSettle();
      final tomorrow = find.textContaining('فردا');
      expect(tomorrow, findsOneWidget);
      await tester.tap(tomorrow);
      await tester.pumpAndSettle();

      final reminderRow = find.byKey(
        const Key('follow-up-reminder-pick'),
      );
      await tester.scrollUntilVisible(
        reminderRow,
        140,
        scrollable: editorScroll,
      );
      await tester.ensureVisible(reminderRow);
      await tester.pumpAndSettle();
      await tester.tap(reminderRow);
      await tester.pumpAndSettle();
      final oneHourBefore = find.text('۱ ساعت قبل');
      expect(oneHourBefore, findsOneWidget);
      await tester.tap(oneHourBefore);
      await tester.pumpAndSettle();

      final confirm = find.byKey(const Key('follow-up-editor-confirm'));
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      final children = repository.items.values
          .where((item) => item.parentId == subject.id)
          .toList(growable: false);
      expect(children, hasLength(2));
      final activity = children.singleWhere((item) => item.actualAt != null);
      final nextAction = children.singleWhere((item) => item.actualAt == null);
      expect(activity.actualAt, now.toUtc());
      expect(activity.reminderAt, isNull);
      expect(nextAction.text, 'تماس برای دریافت پاسخ');
      expect(nextAction.scheduledAt, isNotNull);
      expect(
        nextAction.reminderAt,
        nextAction.scheduledAt!.subtract(const Duration(hours: 1)),
      );
      expect(nextAction.reminderEnabled, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'switching a new entry lifecycle clears optional action timing state',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime(2026, 12, 8, 20, 30);
      final subject = TimelineItem(
        id: 'lifecycle-switch-subject',
        type: TimelineItemType.activity,
        text: 'موضوع تغییر چرخه',
        createdAt: now,
      );
      final repository = _MemoryTimelineRepository(subject);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FollowUpEditorScreen(
              subject: subject,
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'lifecycle-switch-child',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              initialEntryKind: TimelineEntryKind.followUp,
              initialLifecycle: TimelineEntryLifecycle.completedActivity,
              initialScheduledAt: now.add(const Duration(days: 1)),
              initialReminderAt: now.add(const Duration(hours: 2)),
              initialReminderEnabled: true,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addNextAction =
          find.byKey(const Key('follow-up-add-next-action'));
      await tester.ensureVisible(addNextAction);
      await tester.tap(addNextAction);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('follow-up-next-action-planned-list')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('follow-up-next-action-reminder-list')),
        findsOneWidget,
      );

      final lifecycleField =
          find.byKey(const Key('follow-up-entry-lifecycle-field'));
      await tester.ensureVisible(lifecycleField);
      await tester.tap(lifecycleField);
      await tester.pumpAndSettle();
      await tester.tap(find.text('اقدام بعدی').last);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('follow-up-next-action-title-action-list')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('follow-up-next-action-planned-list')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('follow-up-scheduled-action-list')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('follow-up-reminder-action-list')),
        findsOneWidget,
      );
      expect(find.text('تعیین نشده است'), findsOneWidget);
      expect(find.text('یادآوری تعیین نشده است'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'optional next action cannot be saved without a title',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime(2026, 12, 8, 20, 30);
      final subject = TimelineItem(
        id: 'blank-next-action-subject',
        type: TimelineItemType.activity,
        text: 'موضوع بدون اقدام',
        createdAt: now,
      );
      final repository = _MemoryTimelineRepository(subject);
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
                idGenerator: () => 'blank-next-action',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
      await tester.pumpAndSettle();
      final addNextAction = find.byKey(const Key('follow-up-add-next-action'));
      await tester.ensureVisible(addNextAction);
      await tester.tap(addNextAction);
      await tester.pumpAndSettle();

      final confirm = find.byKey(const Key('follow-up-editor-confirm'));
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(
        repository.items.values.where((item) => item.parentId == subject.id),
        isEmpty,
      );
      expect(find.text('ذخیره اطلاعات انجام نشد.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('note subject Add opens the shared form with note preselected',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 8, 20, 30);
    final subject = TimelineItem(
      id: 'note-subject',
      type: TimelineItemType.activity,
      text: 'یادداشت اصلی',
      createdAt: now,
      subjectType: TrackedSubjectType.note,
    );
    final repository = _MemoryTimelineRepository(subject);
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
              idGenerator: () => 'note-entry',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            deleteTimelineItem: DeleteTimelineItem(repository: repository),
            restoreTimelineItem: RestoreTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('follow-up-entry-lifecycle-field')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('follow-up-entry-kind-field')),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('follow-up-occurrence-action-list')),
      140,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.byKey(const Key('follow-up-occurrence-action-list')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('follow-up-status-field')),
      findsNothing,
      reason: 'New completed activities have no follow-up status selector.',
    );
    expect(
      find.byKey(const Key('follow-up-reminder')),
      findsNothing,
      reason: 'A completed activity does not have a reminder control.',
    );

    await tester
        .ensureVisible(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();
    final saved = repository.items.values
        .singleWhere((item) => item.parentId == subject.id);
    expect(saved.type, TimelineItemType.note);
    expect(saved.effectiveEntryKind, TimelineEntryKind.note);
    expect(saved.text, 'یادداشت');
    expect(saved.parentId, subject.id);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'medication detail keeps ordinary follow-up separate from consumption',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 25, 20, 30);
    final subject = TimelineItem(
      id: 'medication-subject-actions',
      type: TimelineItemType.activity,
      text: 'داروی نمونه',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
    );
    final repository = _MemoryTimelineRepository(subject);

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
              idGenerator: () => 'ordinary-follow-up',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('tracked-subject-edit-action')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tracked-subject-add-follow-up')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tracked-subject-add-ordinary-follow-up')),
      findsOneWidget,
    );
    expect(
      tester
          .getSize(find.byKey(const Key('tracked-subject-edit-action')))
          .width,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester
          .getSize(find.byKey(const Key('tracked-subject-edit-action')))
          .height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester
          .getSize(find.byKey(const Key('tracked-subject-add-follow-up')))
          .height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester
          .getSize(
            find.byKey(const Key('tracked-subject-add-ordinary-follow-up')),
          )
          .height,
      greaterThanOrEqualTo(48),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.byKey(const Key('tracked-subject-add-ordinary-follow-up')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('follow-up-editor-confirm')), findsOneWidget);
    await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
    await tester.pumpAndSettle();

    final saved = repository.items.values
        .singleWhere((item) => item.parentId == subject.id);
    expect(saved.isFollowUp, isTrue);
    expect(saved.reminderKind, TimelineReminderKind.standard);
    expect(saved.isMedicationConsumptionEvent, isFalse);
    expect(tester.takeException(), isNull);
  });
}
