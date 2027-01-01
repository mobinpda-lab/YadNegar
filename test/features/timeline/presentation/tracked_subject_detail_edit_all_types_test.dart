import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_screen.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';

void main() {
  const scenarios = <({
    String name,
    String editTitle,
    TimelineItemType itemType,
    TrackedSubjectType subjectType,
    TimelineReminderKind reminderKind,
  })>[
    (
      name: 'follow-up',
      editTitle: 'ویرایش موضوع',
      itemType: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      reminderKind: TimelineReminderKind.standard,
    ),
    (
      name: 'note',
      editTitle: 'ویرایش یادداشت',
      itemType: TimelineItemType.note,
      subjectType: TrackedSubjectType.note,
      reminderKind: TimelineReminderKind.standard,
    ),
    (
      name: 'reminder',
      editTitle: 'ویرایش یادآور',
      itemType: TimelineItemType.activity,
      subjectType: TrackedSubjectType.reminder,
      reminderKind: TimelineReminderKind.general,
    ),
    (
      name: 'contact',
      editTitle: 'ویرایش تماس',
      itemType: TimelineItemType.call,
      subjectType: TrackedSubjectType.contact,
      reminderKind: TimelineReminderKind.standard,
    ),
    (
      name: 'event',
      editTitle: 'ویرایش رویداد',
      itemType: TimelineItemType.event,
      subjectType: TrackedSubjectType.eventMeeting,
      reminderKind: TimelineReminderKind.standard,
    ),
    (
      name: 'idea',
      editTitle: 'ویرایش ایده',
      itemType: TimelineItemType.idea,
      subjectType: TrackedSubjectType.idea,
      reminderKind: TimelineReminderKind.standard,
    ),
  ];

  for (final scenario in scenarios) {
    testWidgets('${scenario.name} subject can be edited from its detail page',
        (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final occurredAt = scenario.subjectType == TrackedSubjectType.contact ||
              scenario.subjectType == TrackedSubjectType.eventMeeting
          ? DateTime(2026, 12, 20, 10, 30)
          : null;
      final original = TimelineItem(
        id: 'root-${scenario.name}',
        type: scenario.itemType,
        text: 'عنوان اولیه',
        subjectType: scenario.subjectType,
        reminderKind: scenario.reminderKind,
        occurredAt: occurredAt,
        createdAt: DateTime(2026, 12, 19, 9),
      );
      final repository = _MemoryRepository(original);

      await tester.pumpWidget(
        MaterialApp(
          home: TrackedSubjectDetail(
            subject: original,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => DateTime(2026, 12, 23, 12),
              idGenerator: () => 'follow-up-${scenario.name}',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('tracked-subject-card-actions')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('ویرایش موضوع').last);
      await tester.pumpAndSettle();

      expect(find.text(scenario.editTitle), findsOneWidget);
      expect(
          find.byKey(const Key('tracked-subject-edit-title')), findsOneWidget);
      final occurrenceRow =
          find.byKey(const Key('tracked-subject-edit-occurrence'));
      if (occurredAt == null) {
        expect(occurrenceRow, findsNothing);
      } else {
        expect(occurrenceRow, findsOneWidget);
        expect(
          find.byKey(const Key('tracked-subject-edit-occurrence-value')),
          findsOneWidget,
        );
      }
      await tester.tap(
        find.byKey(const Key('tracked-subject-edit-title')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('انتخاب سفارشی').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('tracked-subject-edit-title-dialog-input')),
        'عنوان اصلاح‌شده',
      );
      await tester.tap(find.text('تأیید').last);
      await tester.pumpAndSettle();

      final save = find.byKey(const Key('tracked-subject-edit-confirm'));
      final editScroll = find
          .descendant(
            of: find.byType(TrackedSubjectEditScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        save,
        200,
        scrollable: editScroll,
      );
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();

      final saved = await repository.findById(original.id);
      expect(saved, isNotNull);
      expect(saved!.text, 'عنوان اصلاح‌شده');
      expect(saved.type, scenario.itemType);
      expect(saved.rootSubjectType, scenario.subjectType);
      expect(saved.occurredAt, occurredAt);
      expect(find.byKey(const Key('tracked-subject-detail-title')),
          findsOneWidget);
      expect(find.text('عنوان اصلاح‌شده'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'detail date presets preserve selected time and honor configured week '
      'start', (tester) async {
    final now = DateTime(2026, 12, 25, 10);
    final original = TimelineItem(
      id: 'quick-date-subject',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'پیگیری قرارداد',
      createdAt: DateTime(2026, 12, 20, 9),
      nextActionAt: DateTime(2026, 12, 25, 16, 30),
      nextActionAtHasTime: true,
    );
    final repository = _MemoryRepository(original);
    final independentReminder = TimelineItem(
      id: 'quick-date-independent-reminder',
      parentId: original.id,
      type: TimelineItemType.activity,
      text: 'یادآور',
      createdAt: DateTime(2026, 12, 24, 8),
      reminderAt: DateTime(2026, 12, 26, 8, 45),
      reminderAtHasTime: true,
      reminderKind: TimelineReminderKind.general,
    );
    await repository.upsert(independentReminder);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: original,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => now,
            idGenerator: () => 'quick-date-follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final nextActionPresets =
        find.byKey(const Key('tracked-subject-next-action-presets'));
    await tester.ensureVisible(nextActionPresets);
    await tester.tap(find.byKey(const Key('tracked-subject-next-action')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('tracked-subject-next-action-preset-tomorrow')),
    );
    await tester.pumpAndSettle();

    expect(repository.item.nextActionAt, DateTime(2026, 12, 26, 16, 30));
    expect(repository.item.nextActionAtHasTime, isTrue);

    // Generic reminders are independent child entries, never a root field.
    expect(repository.item.reminderAt, isNull);
    expect(
      (await repository.findById(independentReminder.id))?.reminderAt,
      DateTime(2026, 12, 26, 8, 45),
    );
    expect(
      find.byKey(
        Key('tracked-subject-reminder-value-${repository.item.id}'),
      ),
      findsNothing,
      reason:
          'Generic reminders are only shown in the independent reminder list.',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'topic-relative reminder presets belong to an independent next-action reminder',
    (tester) async {
      final now = DateTime(2026, 12, 26, 10);
      final plannedAt = DateTime(2026, 12, 30, 14, 30);
      final subject = TimelineItem(
        id: 'topic-relative-reminder',
        type: TimelineItemType.event,
        subjectType: TrackedSubjectType.eventMeeting,
        text: 'جلسه قرارداد',
        createdAt: DateTime(2026, 12, 20, 9),
        occurredAt: plannedAt,
        occurredAtHasTime: true,
      );
      final repository = _MemoryRepository(subject);

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: FollowUpEditorScreen(
              subject: subject,
              initialType: TimelineItemType.event,
              initialEntryKind: TimelineEntryKind.meeting,
              initialLifecycle: TimelineEntryLifecycle.nextAction,
              initialScheduledAt: plannedAt,
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'topic-relative-reminder-follow-up',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final reminderRow = find.byKey(const Key('follow-up-reminder-pick'));
      final editorScroll = find
          .descendant(
            of: find.byType(FollowUpEditorScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        reminderRow,
        140,
        scrollable: editorScroll,
      );
      await tester.tap(reminderRow);
      await tester.pumpAndSettle();

      final beforeOneHour = find.byKey(
        const Key('follow-up-reminder-preset-before-1-hour'),
      );
      expect(beforeOneHour, findsOneWidget);
      await tester.tap(beforeOneHour);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('follow-up-reminder-recurrence')),
        findsOneWidget,
      );
      final recurrenceRow =
          find.byKey(const Key('follow-up-reminder-recurrence'));
      await tester.scrollUntilVisible(
        recurrenceRow,
        140,
        scrollable: editorScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(recurrenceRow);
      await tester.pumpAndSettle();
      await tester.tap(find.text('هفتگی').last);
      await tester.pumpAndSettle();

      final save = find.byKey(const Key('follow-up-editor-confirm'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      final saved = await repository.findById(
        'topic-relative-reminder-follow-up',
      );
      expect(saved, isNotNull);
      expect(saved!.parentId, subject.id);
      expect(saved.scheduledAt, plannedAt);
      expect(saved.reminderAt, DateTime(2026, 12, 30, 13, 30));
      expect(saved.reminderEnabled, isTrue);
      expect(saved.reminderRecurrence, TimelineReminderRecurrence.weekly);
      expect(saved.actualAt, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'multiple generic reminders keep independent identities and enabled state',
    (tester) async {
      final now = DateTime(2026, 12, 25, 10);
      final subject = TimelineItem(
        id: 'multiple-reminders-subject',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'موضوع چند یادآور',
        createdAt: DateTime(2026, 12, 20, 9),
      );
      final firstReminder = TimelineItem(
        id: 'multiple-reminders-first',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور اول',
        createdAt: DateTime(2026, 12, 21, 9),
        reminderAt: DateTime(2026, 12, 26, 8),
        reminderKind: TimelineReminderKind.general,
      );
      final secondReminder = TimelineItem(
        id: 'multiple-reminders-second',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور دوم',
        createdAt: DateTime(2026, 12, 22, 9),
        reminderAt: DateTime(2026, 12, 27, 9),
        reminderKind: TimelineReminderKind.general,
      );
      final repository = _MemoryRepository(subject);
      await repository.upsert(firstReminder);
      await repository.upsert(secondReminder);

      await tester.pumpWidget(
        MaterialApp(
          home: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'unused-reminder-id',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sectionTitles = tester
          .widgetList<ExpansionTile>(find.byType(ExpansionTile))
          .map((tile) => (tile.title as Text).data)
          .toList();
      expect(sectionTitles, <String?>[
        'خط زمانی فعالیت‌ها',
        'یادآورها',
        'اقدامات بعدی',
      ]);

      final remindersTile = find.byKey(
        const PageStorageKey<String>('tracked-subject-reminders'),
      );
      await tester.ensureVisible(remindersTile);
      await tester.tap(remindersTile);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('follow-up-multiple-reminders-first')),
          findsOneWidget);
      expect(find.byKey(const Key('follow-up-multiple-reminders-second')),
          findsOneWidget);
      expect(
        find.byKey(
            const Key('follow-up-reminder-enabled-multiple-reminders-first')),
        findsOneWidget,
      );
      expect(
        find.byKey(
            const Key('follow-up-reminder-enabled-multiple-reminders-second')),
        findsOneWidget,
      );

      final firstReminderSwitch = find.byKey(
        const Key('follow-up-reminder-enabled-multiple-reminders-first'),
      );
      await tester.ensureVisible(firstReminderSwitch);
      await tester.pumpAndSettle();
      await tester.tap(firstReminderSwitch);
      await tester.pumpAndSettle();

      expect(
        (await repository.findById(firstReminder.id))?.reminderEnabled,
        isFalse,
      );
      expect(
        (await repository.findById(secondReminder.id))?.reminderEnabled,
        isTrue,
      );
      expect(repository.item.reminderAt, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty next-action and reminder rows remain date-only',
      (tester) async {
    final now = DateTime(2026, 12, 25, 10);
    final original = TimelineItem(
      id: 'empty-quick-date-subject',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع بدون زمان',
      createdAt: DateTime(2026, 12, 20, 9),
    );
    final repository = _MemoryRepository(original);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: original,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => now,
            idGenerator: () => 'empty-quick-date-follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Semantics>(
            find.byKey(const Key('tracked-subject-next-action')),
          )
          .properties
          .label,
      'اقدام بعدی: افزودن اقدام بعدی',
    );
    expect(
      find.byKey(const PageStorageKey<String>('tracked-subject-reminders')),
      findsOneWidget,
    );
    final remindersTile = find.byKey(
      const PageStorageKey<String>('tracked-subject-reminders'),
    );
    await tester.ensureVisible(remindersTile);
    await tester.tap(remindersTile);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('tracked-subject-reminder-empty')),
      findsOneWidget,
    );

    final nextActionPresets =
        find.byKey(const Key('tracked-subject-next-action-presets'));
    await tester.ensureVisible(nextActionPresets);
    await tester.tap(find.byKey(const Key('tracked-subject-next-action')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('tracked-subject-next-action-preset-today')),
    );
    await tester.pumpAndSettle();

    expect(repository.item.nextActionAt, DateTime(2026, 12, 25));
    expect(repository.item.nextActionAtHasTime, isFalse);
    expect(repository.item.reminderAt, isNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'custom date selection opens the shared Jalali calendar from detail',
      (tester) async {
    final now = DateTime(2026, 12, 25, 10);
    final original = TimelineItem(
      id: 'custom-date-subject',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع انتخاب سفارشی',
      createdAt: DateTime(2026, 12, 20, 9),
    );
    final repository = _MemoryRepository(original);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: original,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => now,
            idGenerator: () => 'custom-date-follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final row = find.byKey(const Key('tracked-subject-next-action'));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخ و ساعت را انتخاب کنید').last);
    await tester.pumpAndSettle();

    expect(find.text('انتخاب تاریخ'), findsOneWidget);
    expect(find.byType(TrackedSubjectEditScreen), findsNothing);
    expect(repository.item.nextActionAt, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('date preset menu fits a narrow screen without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 12, 25, 10);
    final original = TimelineItem(
      id: 'narrow-date-preset-subject',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع صفحه باریک',
      createdAt: DateTime(2026, 12, 20, 9),
    );
    final repository = _MemoryRepository(original);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: original,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => now,
            idGenerator: () => 'narrow-date-preset-follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final row = find.byKey(const Key('tracked-subject-next-action'));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(find.text('هفته بعد'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('category preset exposes retry after a load failure',
      (tester) async {
    final original = TimelineItem(
      id: 'category-retry-subject',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع دسته‌بندی',
      createdAt: DateTime(2026, 12, 20, 9),
    );
    final repository = _MemoryRepository(original);
    const category = YadNegarCategory(
      id: 'work',
      title: 'کار',
      colorValue: 0xFF4169A1,
    );
    final taxonomyRepository = _MemoryTaxonomyRepository(
      [category],
      failCategoryList: true,
    );
    final manageTaxonomy = ManageTaxonomy(
      taxonomyRepository: taxonomyRepository,
      timelineRepository: repository,
      idGenerator: () => 'generated-taxonomy-id',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: original,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => DateTime(2026, 12, 25, 10),
            idGenerator: () => 'category-retry-follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          manageTaxonomy: manageTaxonomy,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final categoryRow =
        find.byKey(const Key('tracked-subject-detail-category'));
    expect(find.textContaining('بارگذاری ناموفق'), findsOneWidget);
    await tester.ensureVisible(categoryRow);
    await tester.tap(categoryRow);
    await tester.pumpAndSettle();
    expect(find.text('تلاش دوباره'), findsOneWidget);

    taxonomyRepository.failCategoryList = false;
    await tester.tap(find.text('تلاش دوباره'));
    await tester.pumpAndSettle();

    await tester.tap(categoryRow);
    await tester.pumpAndSettle();
    expect(find.text('کار'), findsOneWidget);
    await tester.tap(find.text('کار').last);
    await tester.pumpAndSettle();

    expect(repository.item.categoryId, 'work');
    expect(tester.takeException(), isNull);
  });

  testWidgets('category row opens quick presets and persists the selection',
      (tester) async {
    final original = TimelineItem(
      id: 'category-preset-subject',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع دسته‌بندی',
      createdAt: DateTime(2026, 12, 20, 9),
    );
    final repository = _MemoryRepository(original);
    const category = YadNegarCategory(
      id: 'personal',
      title: 'کارهای شخصی',
      colorValue: 0xFF4169A1,
    );
    final taxonomyRepository = _MemoryTaxonomyRepository([category]);
    final manageTaxonomy = ManageTaxonomy(
      taxonomyRepository: taxonomyRepository,
      timelineRepository: repository,
      idGenerator: () => 'generated-taxonomy-id',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: original,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => DateTime(2026, 12, 25, 10),
            idGenerator: () => 'category-preset-follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          manageTaxonomy: manageTaxonomy,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final categoryRow =
        find.byKey(const Key('tracked-subject-detail-category'));
    expect(categoryRow, findsOneWidget);
    expect(find.text('انتخاب دسته‌بندی'), findsOneWidget);

    await tester.ensureVisible(categoryRow);
    await tester.tap(categoryRow);
    await tester.pumpAndSettle();
    expect(find.text('کارهای شخصی'), findsOneWidget);

    await tester.tap(find.text('کارهای شخصی').last);
    await tester.pumpAndSettle();

    expect(repository.item.categoryId, 'personal');
    expect(find.text('کارهای شخصی'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'detail summaries show globally-nearest reminders and actions with exact ties',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime(2026, 12, 25, 10);
      final subject = TimelineItem(
        id: 'summary-root',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'موضوع خلاصه',
        createdAt: now.subtract(const Duration(days: 1)),
        nextActionAt: now.add(const Duration(hours: 6)),
        nextActionAtHasTime: true,
      );
      final repository = _MemoryRepository(subject);
      final reminders = <TimelineItem>[
        TimelineItem(
          id: 'reminder-tie-1',
          parentId: subject.id,
          type: TimelineItemType.activity,
          text: 'یادآور نزدیک اول',
          createdAt: now.subtract(const Duration(hours: 1)),
          reminderAt: now.add(const Duration(hours: 2)),
          reminderAtHasTime: true,
          reminderKind: TimelineReminderKind.general,
        ),
        TimelineItem(
          id: 'reminder-tie-2',
          parentId: subject.id,
          type: TimelineItemType.call,
          text: 'یادآور نزدیک دوم',
          createdAt: now.subtract(const Duration(hours: 1)),
          reminderAt: now.add(const Duration(hours: 2)),
          reminderAtHasTime: true,
          reminderKind: TimelineReminderKind.standard,
        ),
        TimelineItem(
          id: 'reminder-later',
          parentId: subject.id,
          type: TimelineItemType.note,
          text: 'یادآور دورتر',
          createdAt: now.subtract(const Duration(hours: 1)),
          reminderAt: now.add(const Duration(hours: 3)),
          reminderAtHasTime: true,
          reminderKind: TimelineReminderKind.general,
        ),
        TimelineItem(
          id: 'reminder-disabled',
          parentId: subject.id,
          type: TimelineItemType.activity,
          text: 'یادآور غیرفعال',
          createdAt: now.subtract(const Duration(hours: 1)),
          reminderAt: now.add(const Duration(hours: 1)),
          reminderAtHasTime: true,
          reminderEnabled: false,
          reminderKind: TimelineReminderKind.general,
        ),
        TimelineItem(
          id: 'reminder-medication',
          parentId: subject.id,
          type: TimelineItemType.activity,
          text: 'یادآور دارو',
          createdAt: now.subtract(const Duration(hours: 1)),
          reminderAt: now.add(const Duration(hours: 1)),
          reminderAtHasTime: true,
          reminderKind: TimelineReminderKind.medicationConsumption,
        ),
      ];
      final actions = <TimelineItem>[
        TimelineItem(
          id: 'action-tie-1',
          parentId: subject.id,
          type: TimelineItemType.activity,
          text: 'اقدام نزدیک اول',
          createdAt: now.subtract(const Duration(hours: 1)),
          followUpStatus: TimelineFollowUpStatus.open,
          scheduledAt: now.add(const Duration(hours: 1)),
          scheduledAtHasTime: true,
        ),
        TimelineItem(
          id: 'action-tie-2',
          parentId: subject.id,
          type: TimelineItemType.call,
          text: 'اقدام نزدیک دوم',
          createdAt: now.subtract(const Duration(hours: 1)),
          followUpStatus: TimelineFollowUpStatus.open,
          scheduledAt: now.add(const Duration(hours: 1)),
          scheduledAtHasTime: true,
        ),
        TimelineItem(
          id: 'action-later',
          parentId: subject.id,
          type: TimelineItemType.note,
          text: 'اقدام دورتر',
          createdAt: now.subtract(const Duration(hours: 1)),
          followUpStatus: TimelineFollowUpStatus.open,
          scheduledAt: now.add(const Duration(hours: 3)),
          scheduledAtHasTime: true,
        ),
        TimelineItem(
          id: 'action-overdue',
          parentId: subject.id,
          type: TimelineItemType.activity,
          text: 'اقدام عقب‌افتاده',
          createdAt: now.subtract(const Duration(hours: 2)),
          followUpStatus: TimelineFollowUpStatus.open,
          scheduledAt: now.subtract(const Duration(hours: 1)),
          scheduledAtHasTime: true,
        ),
        TimelineItem(
          id: 'action-cancelled',
          parentId: subject.id,
          type: TimelineItemType.activity,
          text: 'اقدام لغوشده',
          createdAt: now.subtract(const Duration(hours: 1)),
          followUpStatus: TimelineFollowUpStatus.cancelled,
          scheduledAt: now.add(const Duration(minutes: 15)),
          scheduledAtHasTime: true,
        ),
        TimelineItem(
          id: 'action-completed',
          parentId: subject.id,
          type: TimelineItemType.call,
          text: 'اقدام تکمیل‌شده',
          createdAt: now.subtract(const Duration(hours: 2)),
          followUpStatus: TimelineFollowUpStatus.resolved,
          scheduledAt: now.add(const Duration(minutes: 30)),
          scheduledAtHasTime: true,
          occurredAt: now.subtract(const Duration(minutes: 30)),
          occurredAtHasTime: true,
        ),
      ];
      for (final item in [...reminders, ...actions]) {
        await repository.upsert(item);
      }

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
                idGenerator: () => 'summary-new-item',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final reminderGroup =
          find.byKey(const Key('tracked-subject-reminder-summary-group'));
      final nextActionGroup =
          find.byKey(const Key('tracked-subject-next-action-summary-group'));
      expect(reminderGroup, findsOneWidget);
      expect(nextActionGroup, findsOneWidget);
      expect(
        tester.getTopLeft(reminderGroup).dy,
        lessThan(tester.getTopLeft(nextActionGroup).dy),
      );

      expect(find.text('یادآور نزدیک اول'), findsOneWidget);
      expect(find.text('یادآور نزدیک دوم'), findsOneWidget);
      expect(find.text('یادآور دورتر'), findsNothing);
      expect(find.text('یادآور غیرفعال'), findsNothing);
      expect(find.text('یادآور دارو'), findsNothing);

      expect(find.text('اقدام نزدیک اول'), findsOneWidget);
      expect(find.text('اقدام نزدیک دوم'), findsOneWidget);
      expect(find.text('اقدام دورتر'), findsNothing);
      expect(find.text('اقدام عقب‌افتاده'), findsNothing);
      expect(find.text('اقدام تکمیل‌شده'), findsNothing);
      expect(find.text('اقدام لغوشده'), findsNothing);

      final nextActionsList = find.byKey(
        const PageStorageKey<String>('tracked-subject-next-actions'),
      );
      await tester.ensureVisible(nextActionsList);
      await tester.tap(nextActionsList);
      await tester.pumpAndSettle();
      expect(find.text('اقدام عقب‌افتاده'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

}

class _MemoryTaxonomyRepository implements TaxonomyRepository {
  _MemoryTaxonomyRepository(
    this.categories, {
    this.failCategoryList = false,
  });

  final List<YadNegarCategory> categories;
  final List<YadNegarTag> tags = [];
  bool failCategoryList;

  @override
  Future<List<YadNegarCategory>> listCategories() async {
    if (failCategoryList) throw StateError('Category load failed.');
    return categories;
  }

  @override
  Future<List<YadNegarTag>> listTags() async => tags;

  @override
  Future<YadNegarCategory?> findCategoryById(String id) async {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  @override
  Future<YadNegarTag?> findTagById(String id) async => null;

  @override
  Future<void> upsertCategory(YadNegarCategory category) async {
    final index = categories.indexWhere((value) => value.id == category.id);
    if (index < 0) {
      categories.add(category);
    } else {
      categories[index] = category;
    }
  }

  @override
  Future<void> upsertTag(YadNegarTag tag) async {
    tags.add(tag);
  }

  @override
  Future<bool> deleteCategoryById(String id) async {
    final previousLength = categories.length;
    categories.removeWhere((value) => value.id == id);
    return categories.length != previousLength;
  }

  @override
  Future<bool> deleteTagById(String id) async {
    final previousLength = tags.length;
    tags.removeWhere((value) => value.id == id);
    return tags.length != previousLength;
  }
}

class _MemoryRepository implements TimelineRepository {
  _MemoryRepository(this.item) : items = <TimelineItem>[item];

  TimelineItem item;
  final List<TimelineItem> items;

  @override
  Future<bool> deleteById(String id) async {
    final previousLength = items.length;
    items.removeWhere((value) => value.id == id);
    return items.length != previousLength;
  }

  @override
  Future<TimelineItem?> findById(String id) async {
    for (final value in items) {
      if (value.id == id) return value;
    }
    return null;
  }

  @override
  Future<List<TimelineItem>> listNewestFirst() async =>
      items.toList(growable: false)
        ..sort((left, right) => right.timelineAt.compareTo(left.timelineAt));

  @override
  Future<void> upsert(TimelineItem value) async {
    final index = items.indexWhere((existing) => existing.id == value.id);
    if (index < 0) {
      items.add(value);
    } else {
      items[index] = value;
    }
    if (value.id == item.id) item = value;
  }
}
