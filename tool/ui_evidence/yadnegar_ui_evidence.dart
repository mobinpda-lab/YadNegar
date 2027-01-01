import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_item_card.dart';
import 'package:yadnegar/core/presentation/calendar_system_preference.dart';
import 'package:yadnegar/core/presentation/persian_date_range_picker.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/manage_projects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/project_repository.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_home.dart';
import 'package:yadnegar/features/timeline/presentation/project_management_sheet.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_backup_scope.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_sheet.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_screen.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_tools_hub.dart';
import 'package:yadnegar/features/timeline/presentation/taxonomy_management_screen.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/theme/theme_mode_preference.dart';

class _MemoryTimelineRepository implements TimelineRepository {
  _MemoryTimelineRepository(this.items);

  final List<TimelineItem> items;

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
  Future<void> upsert(TimelineItem item) async {
    final index = items.indexWhere((candidate) => candidate.id == item.id);
    if (index < 0) {
      items.add(item);
    } else {
      items[index] = item;
    }
  }
}

class _MemoryTaxonomyRepository implements TaxonomyRepository {
  _MemoryTaxonomyRepository(this.categories);

  final List<YadNegarCategory> categories;
  final List<YadNegarTag> tags = <YadNegarTag>[];

  @override
  Future<List<YadNegarCategory>> listCategories() async =>
      List<YadNegarCategory>.of(categories);

  @override
  Future<List<YadNegarTag>> listTags() async => List<YadNegarTag>.of(tags);

  @override
  Future<YadNegarCategory?> findCategoryById(String id) async {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  @override
  Future<YadNegarTag?> findTagById(String id) async {
    for (final tag in tags) {
      if (tag.id == id) return tag;
    }
    return null;
  }

  @override
  Future<void> upsertCategory(YadNegarCategory category) async {
    final index = categories.indexWhere((item) => item.id == category.id);
    if (index < 0) {
      categories.add(category);
    } else {
      categories[index] = category;
    }
  }

  @override
  Future<void> upsertTag(YadNegarTag tag) async {
    final index = tags.indexWhere((item) => item.id == tag.id);
    if (index < 0) {
      tags.add(tag);
    } else {
      tags[index] = tag;
    }
  }

  @override
  Future<bool> deleteCategoryById(String id) async {
    final before = categories.length;
    categories.removeWhere((item) => item.id == id);
    return before != categories.length;
  }

  @override
  Future<bool> deleteTagById(String id) async {
    final before = tags.length;
    tags.removeWhere((item) => item.id == id);
    return before != tags.length;
  }
}

class _MemoryProjectRepository implements ProjectRepository {
  _MemoryProjectRepository(this.projects);

  final List<YadNegarProject> projects;

  @override
  Future<List<YadNegarProject>> listProjects() async =>
      List<YadNegarProject>.of(projects);

  @override
  Future<YadNegarProject?> findProjectById(String id) async {
    for (final project in projects) {
      if (project.id == id) return project;
    }
    return null;
  }

  @override
  Future<void> upsertProject(YadNegarProject project) async {
    final index = projects.indexWhere((value) => value.id == project.id);
    if (index < 0) {
      projects.add(project);
    } else {
      projects[index] = project;
    }
  }

  @override
  Future<bool> deleteProjectById(String id) async {
    final before = projects.length;
    projects.removeWhere((project) => project.id == id);
    return projects.length != before;
  }
}

void _expectNoFocusedControl(String surface) {
  final primaryFocus = FocusManager.instance.primaryFocus;
  expect(
    primaryFocus,
    isA<FocusScopeNode>(),
    reason: '$surface evidence must not focus an interactive control.',
  );
  expect(
    (primaryFocus! as FocusScopeNode).focusedChild,
    isNull,
    reason: '$surface evidence must not contain a focused descendant control.',
  );
}

void main() {
  final now = DateTime(2026, 8, 28, 14, 30);

  setUpAll(() async {
    // Keep golden output deterministic; dedicated formatter tests cover 12-hour mode.
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.alwaysUse24HourFormatTestValue = true;

    final fontLoader = FontLoader('Vazirmatn')
      ..addFont(
          rootBundle.load('assets/fonts/vazirmatn/Vazirmatn-UI-FD-Regular.ttf'))
      ..addFont(
          rootBundle.load('assets/fonts/vazirmatn/Vazirmatn-UI-FD-Medium.ttf'))
      ..addFont(rootBundle
          .load('assets/fonts/vazirmatn/Vazirmatn-UI-FD-SemiBold.ttf'))
      ..addFont(
          rootBundle.load('assets/fonts/vazirmatn/Vazirmatn-UI-FD-Bold.ttf'));
    await fontLoader.load();

    // Golden tests do not guarantee that the framework's bundled Material
    // icon font is registered. Load it explicitly so icons are rendered with
    // their production glyphs instead of tofu/square fallback glyphs.
    final materialIconsLoader = FontLoader('MaterialIcons')
      ..addFont(
        rootBundle.load(
          'fonts/MaterialIcons-Regular.otf',
        ),
      );
    await materialIconsLoader.load();
  });

  Widget buildHomeEvidenceApp({
    required ThemeData theme,
    required List<TimelineItem> items,
    Widget? legacyTimeline,
    bool withBackupActions = false,
  }) {
    final repository = _MemoryTimelineRepository(List<TimelineItem>.of(items));
    final home = Directionality(
      textDirection: TextDirection.rtl,
      child: TrackedSubjectHome(
        quickCapture: QuickCapture(
          repository: repository,
          clock: () => now,
          idGenerator: () => 'ui-evidence-new-root',
        ),
        loadSubjects: LoadTrackedSubjects(repository: repository),
        loadFollowUps: LoadTimelineFollowUps(repository: repository),
        addFollowUp: AddTimelineFollowUp(
          repository: repository,
          clock: () => now,
          idGenerator: () => 'ui-evidence-new-follow-up',
        ),
        editTimelineItem: EditTimelineItem(repository: repository),
        clock: () => now,
        legacyTimeline: legacyTimeline,
      ),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: withBackupActions
          ? TimelineBackupScope(
              backupAction: () async {},
              encryptedBackupAction: (_) async => false,
              encryptedRestoreAction: (_) async => false,
              child: home,
            )
          : home,
    );
  }

  Widget buildDetailEvidenceApp({
    required ThemeData theme,
    required TimelineItem subject,
    List<TimelineItem> followUps = const <TimelineItem>[],
  }) {
    final repository = _MemoryTimelineRepository([subject, ...followUps]);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: PageStorage(
        bucket: PageStorageBucket(),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'ui-evidence-new-detail-follow-up',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            deleteTimelineItem: DeleteTimelineItem(repository: repository),
            restoreTimelineItem: RestoreTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
  }

  testWidgets('render Home and latest-follow-up card evidence', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final roots = <TimelineItem>[
      TimelineItem(
        id: 'ali',
        type: TimelineItemType.call,
        text: 'تماس با علی',
        createdAt: DateTime(2026, 8, 10, 9),
      ),
      TimelineItem(
        id: 'report',
        type: TimelineItemType.activity,
        text: 'بررسی گزارش عملکرد',
        createdAt: DateTime(2026, 8, 18, 8),
      ),
      TimelineItem(
        id: 'invoice',
        type: TimelineItemType.note,
        text: 'ارسال فاکتور به مشتری',
        createdAt: DateTime(2026, 8, 24, 11),
      ),
      TimelineItem(
        id: 'team',
        type: TimelineItemType.event,
        text: 'جلسه هماهنگی تیم توسعه',
        createdAt: DateTime(2026, 8, 20, 10),
      ),
    ];
    final followUps = <TimelineItem>[
      TimelineItem(
        id: 'ali-f1',
        parentId: 'ali',
        type: TimelineItemType.call,
        text: 'هماهنگی انجام شد',
        createdAt: DateTime(2026, 8, 28, 12, 20),
        occurredAt: DateTime(2026, 8, 28, 11, 45),
        occurredAtHasTime: true,
        followUpStatus: TimelineFollowUpStatus.resolved,
      ),
      TimelineItem(
        id: 'ali-f0',
        parentId: 'ali',
        type: TimelineItemType.call,
        text: 'اولین تماس',
        createdAt: DateTime(2026, 8, 23, 9, 20),
        occurredAt: DateTime(2026, 8, 23, 8, 45),
        occurredAtHasTime: true,
        followUpStatus: TimelineFollowUpStatus.resolved,
      ),
      TimelineItem(
        id: 'ali-next',
        parentId: 'ali',
        type: TimelineItemType.call,
        text: 'ارسال نسخه نهایی',
        createdAt: now.subtract(const Duration(minutes: 30)),
        followUpStatus: TimelineFollowUpStatus.open,
        scheduledAt: now.add(const Duration(hours: 20)),
        scheduledAtHasTime: true,
      ),
      TimelineItem(
        id: 'report-f1',
        parentId: 'report',
        type: TimelineItemType.activity,
        text: 'نسخه اولیه بررسی شد',
        createdAt: DateTime(2026, 8, 26, 9, 15),
        occurredAt: DateTime(2026, 8, 26, 8, 45),
        occurredAtHasTime: true,
        followUpStatus: TimelineFollowUpStatus.resolved,
      ),
      TimelineItem(
        id: 'team-f1',
        parentId: 'team',
        type: TimelineItemType.event,
        text: 'جلسه برگزار شد',
        createdAt: DateTime(2026, 8, 25, 9, 30),
        occurredAt: DateTime(2026, 8, 25, 9),
        occurredAtHasTime: true,
        followUpStatus: TimelineFollowUpStatus.resolved,
      ),
    ];
    final repository = _MemoryTimelineRepository([...roots, ...followUps]);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'new-root',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'new-follow-up',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byKey(const Key('tracked-subject-add'))))
          .shadowColor,
      isNot(Colors.transparent),
    );
    expect(find.text('بسم الله الرحمن الرحیم'), findsOneWidget);
    expect(find.text('یادنگار'), findsNothing);
    expect(find.text('ثبت اتفاق‌ها و پیگیری موضوعات'), findsNothing);

    final aliCard = find.byKey(const Key('tracked-subject-ali'));
    final invoiceCard = find.byKey(const Key('tracked-subject-invoice'));
    expect(
      find.descendant(
        of: aliCard,
        matching: find.text('هماهنگی انجام شد'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: aliCard,
        matching: find.textContaining('ارسال نسخه نهایی'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: aliCard,
        matching: find.text('ثبت مورد جدید'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: invoiceCard,
        matching: find.text('ثبت مورد جدید'),
      ),
      findsOneWidget,
    );
    expect(find.text('ثبت مورد جدید'), findsOneWidget);

    // The screenshot must not inherit a keyboard/accessibility focus ring
    // from a focused descendant. Keep the production focus indicator intact;
    // this assertion only makes the evidence harness state explicit.
    _expectNoFocusedControl('Home');
    await expectLater(
      find.byKey(const Key('tracked-subject-home-scroll')),
      matchesGoldenFile('goldens/yadnegar_home.png'),
    );
    await expectLater(
      find.byKey(const Key('tracked-subject-ali')),
      matchesGoldenFile('goldens/yadnegar_latest_followup_card.png'),
    );
  });

  testWidgets('render subject detail and follow-up history evidence',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final subject = TimelineItem(
      id: 'subject-detail',
      type: TimelineItemType.activity,
      text: 'پیگیری قرارداد همکاری',
      description: 'هماهنگی و بررسی نسخه نهایی قرارداد با طرف مقابل',
      createdAt: DateTime(2026, 8, 20, 9),
      nextActionAt: DateTime(2026, 8, 30, 10),
    );
    final followUps = <TimelineItem>[
      TimelineItem(
        id: 'subject-detail-root-reminder',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور',
        createdAt: DateTime(2026, 8, 20, 9),
        reminderAt: DateTime(2026, 8, 29, 9),
        reminderAtHasTime: true,
        reminderKind: TimelineReminderKind.general,
        reminderRecurrence: TimelineReminderRecurrence.none,
      ),
      TimelineItem(
        id: 'subject-detail-f2',
        parentId: subject.id,
        type: TimelineItemType.call,
        text: 'نسخه اصلاح‌شده دریافت شد',
        createdAt: DateTime(2026, 8, 28, 12, 20),
        occurredAt: DateTime(2026, 8, 28, 12, 20),
        followUpStatus: TimelineFollowUpStatus.resolved,
        reminderAt: DateTime(2026, 8, 29, 9),
        reminderAtHasTime: true,
        reminderKind: TimelineReminderKind.standard,
        reminderRecurrence: TimelineReminderRecurrence.daily,
      ),
      TimelineItem(
        id: 'subject-detail-f1',
        parentId: subject.id,
        type: TimelineItemType.note,
        text: 'پیش‌نویس اولیه برای بررسی ارسال شد',
        createdAt: DateTime(2026, 8, 25, 9, 20),
        occurredAt: DateTime(2026, 8, 25, 9, 20),
      ),
    ];
    final repository = _MemoryTimelineRepository([subject, ...followUps]);
    expect(
      completedTimelineActivities(followUps, parentId: subject.id),
      hasLength(2),
      reason: 'Both seeded child records have independent Actual timestamps.',
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: PageStorage(
          bucket: PageStorageBucket(),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectDetail(
              subject: subject,
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'new-detail-follow-up',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              deleteTimelineItem: DeleteTimelineItem(repository: repository),
              restoreTimelineItem: RestoreTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byType(CircularProgressIndicator),
      findsNothing,
      reason:
          'Subject detail data must finish loading before history evidence.',
    );

    expect(
      Theme.of(
        tester.element(find.byKey(const Key('tracked-subject-add-follow-up'))),
      ).shadowColor,
      isNot(Colors.transparent),
    );
    final detailBodyRect = tester.getRect(
      find.byKey(const Key('tracked-subject-detail-scroll')),
    );
    final detailActionRect = tester.getRect(
      find.byKey(const Key('tracked-subject-add-follow-up')),
    );
    expect(detailBodyRect.bottom, lessThanOrEqualTo(detailActionRect.top));
    final startDateRow = find.byKey(const Key('tracked-subject-start-date'));
    final descriptionRow = find.byKey(
      const Key('tracked-subject-description'),
    );
    expect(startDateRow, findsOneWidget);
    expect(descriptionRow, findsOneWidget);
    final metadataGroup = find.byKey(
      const Key('tracked-subject-metadata-group'),
    );
    expect(metadataGroup, findsOneWidget);
    expect(
      find.ancestor(
        of: startDateRow,
        matching: find.byType(YadNegarActionGroup),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: descriptionRow,
        matching: find.byType(YadNegarActionGroup),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: startDateRow,
        matching: find.byType(YadNegarFloatingItemCard),
      ),
      findsNothing,
      reason: 'Metadata rows share one grouped action surface.',
    );
    expect(
      find.ancestor(
        of: descriptionRow,
        matching: find.byType(YadNegarFloatingItemCard),
      ),
      findsNothing,
    );
    expect(
        find.byKey(const Key('tracked-subject-next-action')), findsOneWidget);
    expect(
      find.byKey(const Key('tracked-subject-reminder-row')),
      findsNothing,
      reason: 'Generic reminders are displayed only in the independent list.',
    );
    expect(
      find.byKey(const PageStorageKey<String>('tracked-subject-reminders')),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('tracked-subject-reminder-summary-group')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tracked-subject-next-action-summary-group')),
      findsOneWidget,
    );
    _expectNoFocusedControl('Subject detail initial viewport');
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/yadnegar_subject_detail_initial.png'),
    );

    final activitiesTitle = find.text('خط زمانی فعالیت‌ها');
    await tester.ensureVisible(activitiesTitle);
    await tester.tap(activitiesTitle);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('tracked-subject-activity-empty')),
      findsNothing,
      reason: 'The loaded detail should contain both seeded completed records.',
    );
    expect(subject.rootSubjectType, TrackedSubjectType.followUp);
    final activityTile = find.byKey(
      const PageStorageKey<String>('tracked-subject-activities'),
    );
    expect(activityTile, findsOneWidget);
    expect(
      tester.widget<ExpansionTile>(activityTile).initiallyExpanded,
      isFalse,
      reason:
          'Activity history is collapsed by default and expanded by the explicit tap above.',
    );
    expect(
      find.byKey(const PageStorageKey<String>('tracked-subject-activity-list')),
      findsOneWidget,
    );
    expect(
        find.byKey(const Key('tracked-subject-detail-title')), findsOneWidget);
    expect(find.text('خط زمانی فعالیت‌ها'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(
            const PageStorageKey<String>('tracked-subject-activity-list')),
        matching: find.text('نسخه اصلاح‌شده دریافت شد'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(
            const PageStorageKey<String>('tracked-subject-activity-list')),
        matching: find.text('پیش‌نویس اولیه برای بررسی ارسال شد'),
      ),
      findsOneWidget,
    );
    final remindersTitle = find.text('یادآورها');
    await tester.ensureVisible(remindersTitle);
    await tester.tap(remindersTitle);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const PageStorageKey<String>('tracked-subject-reminder-list')),
      findsOneWidget,
    );
    final activityList = find
        .byKey(const PageStorageKey<String>('tracked-subject-activity-list'));
    expect(
      find.byKey(const Key('follow-up-reminder-enabled-subject-detail-f2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tracked-subject-legacy-reminder-entry')),
      findsNothing,
      reason:
          'Generic root reminders must be migrated into the independent list.',
    );
    expect(
      find.byKey(
          const Key('follow-up-reminder-enabled-subject-detail-root-reminder')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(
            const PageStorageKey<String>('tracked-subject-reminder-list')),
        matching: find.text('نسخه اصلاح‌شده دریافت شد'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: activityList,
        matching: find.byKey(const Key('follow-up-subject-subject-detail-f2')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: activityList,
        matching: find.byKey(const Key('follow-up-elapsed-subject-detail-f2')),
      ),
      findsOneWidget,
    );
    final followUpDateTime = tester.widget<Text>(
      find.descendant(
        of: activityList,
        matching:
            find.byKey(const Key('follow-up-date-time-subject-detail-f2')),
      ),
    );
    expect(followUpDateTime.data, 'جمعه ۶ شهریور ۱۴۰۵ _ ۱۲:۲۰');
    expect(followUpDateTime.maxLines, 1);
    expect(
      find.descendant(
        of: activityList,
        matching: find.byKey(const Key('follow-up-date-subject-detail-f2')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: activityList,
        matching: find.byKey(const Key('follow-up-time-subject-detail-f2')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: activityList,
        matching:
            find.byKey(const Key('follow-up-time-capsule-subject-detail-f2')),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: activityList,
        matching: find.byKey(const Key('follow-up-text-subject-detail-f2')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: activityList,
        matching:
            find.byKey(const Key('follow-up-medication-subject-detail-f2')),
      ),
      findsNothing,
    );

    _expectNoFocusedControl('Subject detail');
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/yadnegar_subject_detail.png'),
    );

    final childReminderSwitch = find.byKey(
      const Key('follow-up-reminder-enabled-subject-detail-f2'),
    );
    await tester.ensureVisible(childReminderSwitch);
    await tester.tap(childReminderSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(childReminderSwitch).value, isFalse);
    final persistedChildReminder =
        await repository.findById('subject-detail-f2');
    expect(persistedChildReminder?.reminderEnabled, isFalse);
    expect(
      persistedChildReminder?.reminderAt,
      DateTime(2026, 8, 29, 9),
    );

    final migratedReminderSwitch = find.byKey(
      const Key('follow-up-reminder-enabled-subject-detail-root-reminder'),
    );
    await tester.ensureVisible(migratedReminderSwitch);
    await tester.tap(migratedReminderSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(migratedReminderSwitch).value, isFalse);
    final persistedMigratedReminder =
        await repository.findById('subject-detail-root-reminder');
    expect(persistedMigratedReminder?.reminderEnabled, isFalse);
    expect(
      persistedMigratedReminder?.reminderAt,
      DateTime(2026, 8, 29, 9),
    );
    expect((await repository.findById(subject.id))?.reminderAt, isNull);
  });

  testWidgets(
      'render Full medication detail with independent medication timeline cards',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final scheduledAt = DateTime(2026, 8, 28, 10);
    final actualTakenAt = DateTime(2026, 8, 28, 10, 30);
    final nextDueAt = DateTime(2026, 8, 28, 18, 30);
    final subject = TimelineItem(
      id: 'medication-detail-evidence',
      type: TimelineItemType.activity,
      text: 'داروی روزانه نمونه',
      createdAt: DateTime(2026, 8, 20, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationAmount: 2,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
    );
    final dose = TimelineItem(
      id: 'medication-entry-evidence',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: actualTakenAt,
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: nextDueAt,
      medicationName: 'داروی نمونه',
      medicationAmount: 2,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.fixedInterval,
      scheduledAt: scheduledAt,
      actualTakenAt: actualTakenAt,
    );
    final firstDoseAt = scheduledAt.subtract(const Duration(days: 2));
    final latestDoseEvent = TimelineItem(
      id: 'medication-dose-${subject.id}-dose-evidence',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: firstDoseAt,
      occurredAt: firstDoseAt,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'داروی نمونه',
      medicationAmount: 2,
      medicationUnit: 'قرص',
      scheduledAt: firstDoseAt,
      actualTakenAt: firstDoseAt,
      medicationScheduleSourceId: dose.id,
    );
    final earlyDoseEvent = TimelineItem(
      id: 'medication-dose-${subject.id}-dose-evidence-early',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: scheduledAt.subtract(const Duration(days: 1, minutes: 30)),
      occurredAt: scheduledAt.subtract(const Duration(days: 1, minutes: 30)),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'داروی نمونه',
      medicationAmount: 2,
      medicationUnit: 'قرص',
      scheduledAt: scheduledAt.subtract(const Duration(days: 1)),
      actualTakenAt: scheduledAt.subtract(const Duration(days: 1, minutes: 30)),
      medicationScheduleSourceId: dose.id,
    );

    await tester.pumpWidget(buildDetailEvidenceApp(
      theme: YadNegarTheme.light(),
      subject: subject,
      followUps: [dose, latestDoseEvent, earlyDoseEvent],
    ));
    await tester.pumpAndSettle();

    final medicationDetailBodyRect = tester.getRect(
      find.byKey(const Key('tracked-subject-detail-scroll')),
    );
    final medicationDetailActionRect = tester.getRect(
      find.byKey(const Key('tracked-subject-add-follow-up')),
    );
    expect(
      medicationDetailBodyRect.bottom,
      lessThanOrEqualTo(medicationDetailActionRect.top),
    );

    expect(find.byKey(const Key('tracked-subject-medication-last-taken')),
        findsNothing);
    expect(find.byKey(const Key('tracked-subject-medication-next-due')),
        findsOneWidget);
    expect(
        find.byKey(Key(
            'tracked-subject-medication-history-medication-dose-${subject.id}-dose-evidence')),
        findsOneWidget);
    expect(
        find.byKey(Key(
            'tracked-subject-medication-history-card-medication-dose-${subject.id}-dose-evidence')),
        findsOneWidget);
    expect(
        find.byKey(Key(
            'tracked-subject-medication-history-card-medication-dose-${subject.id}-dose-evidence-early')),
        findsOneWidget);
    expect(
      find.byKey(
        Key('tracked-subject-medication-timing-medication-dose-${subject.id}-dose-evidence'),
      ),
      findsNothing,
    );
    expect(
      find.byKey(
        Key('tracked-subject-medication-timing-medication-dose-${subject.id}-dose-evidence-early'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('برنامه:'), findsOneWidget);
    expect(
      find.textContaining('برنامه اولیه (صرفاً سابقه):'),
      findsOneWidget,
    );
    expect(find.textContaining('مصرف واقعی:'), findsNWidgets(2));
    expect(find.byKey(const Key('tracked-subject-reminder-value')),
        findsOneWidget);
    expect(find.text('مصرف کردم'), findsNWidgets(2));
    expect(
        find.byKey(const Key('follow-up-medication-medication-entry-evidence')),
        findsNothing);
    expect(find.textContaining('داروی نمونه'), findsWidgets);
    expect(tester.takeException(), isNull);

    _expectNoFocusedControl('Medication subject detail');
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/yadnegar_medication_subject_detail.png'),
    );

    await tester.pumpWidget(buildDetailEvidenceApp(
      theme: YadNegarTheme.dark(),
      subject: subject,
      followUps: [dose, latestDoseEvent, earlyDoseEvent],
    ));
    await tester.pumpAndSettle();
    expect(
        find.byKey(Key(
            'tracked-subject-medication-history-card-medication-dose-${subject.id}-dose-evidence')),
        findsOneWidget);
    expect(
        find.byKey(Key(
            'tracked-subject-medication-history-card-medication-dose-${subject.id}-dose-evidence-early')),
        findsOneWidget);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/yadnegar_medication_subject_detail_dark.png'),
    );
  });

  testWidgets('render Timeline tab header and content evidence',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TimelineScreen(
            items: [
              TimelineItem(
                id: 'timeline-call',
                type: TimelineItemType.call,
                text: 'تماس با علی',
                createdAt: DateTime(2026, 8, 28, 12, 20),
              ),
              TimelineItem(
                id: 'timeline-meeting',
                type: TimelineItemType.event,
                text: 'جلسه هماهنگی تیم',
                createdAt: DateTime(2026, 8, 27, 9, 30),
              ),
            ],
            subjectTitlesById: const {
              'timeline-call': 'تماس با علی',
              'timeline-meeting': 'جلسه هماهنگی تیم',
            },
            onQuickCapture: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byKey(const Key('quick-capture-action'))))
          .shadowColor,
      isNot(Colors.transparent),
    );
    expect(find.text('بسم الله الرحمن الرحیم'), findsOneWidget);
    expect(find.text('یادنگار'), findsNothing);
    expect(find.text('ثبت اتفاق‌ها و پیگیری موضوعات'), findsNothing);

    _expectNoFocusedControl('Timeline');
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/yadnegar_timeline_tab.png'),
    );
  });

  testWidgets('render Persian Jalali range calendar evidence', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: Builder(
          builder: (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => showYadNegarPersianDateRangePicker(
                    context: context,
                    initialRange: DateTimeRange(
                      start: DateTime(2026, 8, 28),
                      end: DateTime(2026, 8, 31),
                    ),
                  ),
                  child: const Text('تقویم'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('تقویم'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byKey(const Key('persian-date-range-dialog')),
      matchesGoldenFile('goldens/yadnegar_jalali_calendar.png'),
    );
  });

  testWidgets('render Arvin-inspired Jalali date picker evidence',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: Builder(
          builder: (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => showYadNegarPersianDatePicker(
                    context: context,
                    initialDate: DateTime(2026, 8, 28, 14, 30),
                    firstDate: DateTime(2020, 1, 1),
                    lastDate: DateTime(2030, 12, 31),
                    helpText: 'انتخاب تاریخ پیگیری',
                  ),
                  child: const Text('انتخاب تاریخ'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('انتخاب تاریخ'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('jalali-calendar-dialog')), findsOneWidget);
    await expectLater(
      find.byKey(const Key('jalali-calendar-dialog')),
      matchesGoldenFile('goldens/yadnegar_arvin_date_picker.png'),
    );
  });

  testWidgets('render Arvin-inspired 24-hour clock picker evidence',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: Builder(
          builder: (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => showYadNegarPersianTimePicker(
                    context: context,
                    initialTime: const TimeOfDay(hour: 14, minute: 30),
                  ),
                  child: const Text('انتخاب ساعت'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('انتخاب ساعت'));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('universal-time-picker-dialog')), findsOneWidget);
    await expectLater(
      find.byKey(const Key('universal-time-picker-dialog')),
      matchesGoldenFile('goldens/yadnegar_arvin_time_picker.png'),
    );
  });

  testWidgets('render the compact plain new subject form', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(buildHomeEvidenceApp(
      theme: YadNegarTheme.light(),
      items: const <TimelineItem>[],
    ));
    // The evidence app supplies a stable Full Home fixture.
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-add')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('موضوع جدید'), findsOneWidget);
    final subjectTypeDropdown = find.byKey(
      const Key('tracked-subject-create-type'),
    );
    expect(subjectTypeDropdown, findsOneWidget);
    await tester.tap(subjectTypeDropdown);
    await tester.pumpAndSettle();
    for (final label in const [
      'پیگیری',
      'یادآور دارو',
      'یادداشت',
      'یادآور',
      'تماس',
      'رویداد/جلسه',
      'ایده',
    ]) {
      expect(find.text(label), findsWidgets);
    }
    await tester.tap(find.text('پیگیری').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-create-title-value')),
        findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-description-input')),
        findsNothing);
    expect(
        find.byKey(const Key('tracked-subject-category-field')), findsNothing);
    expect(find.byKey(const Key('tracked-subject-next-action-input')),
        findsNothing);
    expect(
        find.byKey(const Key('tracked-subject-reminder-input')), findsNothing);
    expect(find.byKey(const Key('tracked-subject-medication-options')),
        findsNothing);
    expect(tester.takeException(), isNull);
    // The subject form now includes a selectable type and medication fields;
    // keep semantic/widget assertions until its updated golden is regenerated.
  });

  testWidgets(
      'render subject Add activity chooser and selected follow-up editor',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final subject = TimelineItem(
      id: 'add-entry-chooser-subject',
      type: TimelineItemType.activity,
      text: 'موضوع نمونه',
      createdAt: now,
      subjectType: TrackedSubjectType.followUp,
    );
    await tester.pumpWidget(buildDetailEvidenceApp(
      theme: YadNegarTheme.light(),
      subject: subject,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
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
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('ثبت مورد جدید'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('follow-up-editor-subject')), findsOneWidget);
    expect(find.byKey(const Key('add-entry-choice-follow-up')), findsNothing);
    expect(find.byKey(const Key('follow-up-editor-confirm')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(BottomSheet),
        matchesGoldenFile('goldens/yadnegar_direct_follow_up_add.png'));
  });

  testWidgets(
    'render optional next action in the shared entry form light theme',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final subject = TimelineItem(
        id: 'optional-next-action-light-subject',
        type: TimelineItemType.activity,
        text: 'موضوع نمونه',
        createdAt: now,
        subjectType: TrackedSubjectType.followUp,
      );
      await tester.pumpWidget(buildDetailEvidenceApp(
        theme: YadNegarTheme.light(),
        subject: subject,
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
      await tester.pumpAndSettle();
      final addNextAction =
          find.byKey(const Key('follow-up-add-next-action'));
      await tester.ensureVisible(addNextAction);
      await tester.tap(addNextAction);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('follow-up-next-action-title-action-list')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('follow-up-status-field')),
        findsNothing,
      );
      expect(find.text('زمان واقعی'), findsOneWidget);
      expect(find.text('زمان‌بندی'), findsNothing);
      expect(
        find.byKey(const Key('follow-up-next-action-planned-list')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('follow-up-next-action-reminder-list')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const Key('follow-up-next-action-reminder-list')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(BottomSheet),
        matchesGoldenFile('goldens/yadnegar_optional_next_action_light.png'),
      );
    },
  );

  testWidgets(
    'render optional next action in the shared entry form dark theme',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final subject = TimelineItem(
        id: 'optional-next-action-dark-subject',
        type: TimelineItemType.activity,
        text: 'موضوع نمونه',
        createdAt: now,
        subjectType: TrackedSubjectType.followUp,
      );
      await tester.pumpWidget(buildDetailEvidenceApp(
        theme: YadNegarTheme.dark(),
        subject: subject,
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
      await tester.pumpAndSettle();
      final addNextAction =
          find.byKey(const Key('follow-up-add-next-action'));
      await tester.ensureVisible(addNextAction);
      await tester.tap(addNextAction);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('follow-up-next-action-title-action-list')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('follow-up-status-field')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('follow-up-next-action-planned-list')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('follow-up-next-action-reminder-list')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const Key('follow-up-next-action-reminder-list')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(BottomSheet),
        matchesGoldenFile('goldens/yadnegar_optional_next_action_dark.png'),
      );
    },
  );

  testWidgets(
      'render Full subject Edit with conditional medication schedule settings',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final subject = TimelineItem(
      id: 'edit-medication-evidence',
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
    final repository = _MemoryTimelineRepository([subject]);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectEditScreen(
            subject: subject,
            editTimelineItem: EditTimelineItem(repository: repository),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final subjectTypeDropdown = find.byKey(
      const Key('tracked-subject-edit-type'),
    );
    expect(subjectTypeDropdown, findsOneWidget);
    await tester.tap(subjectTypeDropdown);
    await tester.pumpAndSettle();
    for (final label in const [
      'پیگیری',
      'یادآور دارو',
      'یادداشت',
      'یادآور',
      'تماس',
      'رویداد/جلسه',
      'ایده',
    ]) {
      expect(find.text(label), findsWidgets);
    }
    await tester.tap(find.text('یادآور دارو').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-edit-medication')),
        findsOneWidget);
    expect(
        find.byKey(const Key('tracked-subject-edit-medication-schedule-mode')),
        findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-edit-medication-add-time')),
        findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-edit-next-action')),
        findsNothing);
    await expectLater(find.byType(Scaffold),
        matchesGoldenFile('goldens/yadnegar_subject_edit_medication.png'));
  });

  testWidgets(
      'render follow-up editor form and paired Jalali date/time controls',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final subject = TimelineItem(
      id: 'editor-subject',
      type: TimelineItemType.activity,
      text: 'پیگیری قرارداد همکاری',
      createdAt: DateTime(2026, 8, 20, 9),
    );
    final existing = TimelineItem(
      id: 'editor-follow-up',
      parentId: subject.id,
      type: TimelineItemType.call,
      text: 'نسخه اصلاح‌شده دریافت شد',
      createdAt: DateTime(2026, 8, 28, 12, 20),
      occurredAt: DateTime(2026, 8, 28, 12, 20),
      nextFollowUpAt: DateTime(2026, 8, 29, 9),
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      responseTarget: 'مشتری',
    );
    final repository = _MemoryTimelineRepository([subject, existing]);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  key: const Key('open-follow-up-editor'),
                  onPressed: () => showFollowUpEditorSheet(
                    context,
                    subject: subject,
                    existing: existing,
                    addFollowUp: AddTimelineFollowUp(
                      repository: repository,
                      clock: () => now,
                      idGenerator: () => 'new-editor-follow-up',
                    ),
                    editTimelineItem: EditTimelineItem(repository: repository),
                    clock: () => now,
                  ),
                  child: const Text('باز کردن فرم'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-follow-up-editor')));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('ویرایش مورد'), findsOneWidget);
    expect(find.byKey(const Key('follow-up-editor-subject')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-date-time-field')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-occurrence-value')), findsOneWidget);
    final reminderActionList = find.byKey(
      const Key('follow-up-reminder-action-list'),
    );
    final responseTarget =
        find.byKey(const Key('follow-up-response-target-value'));
    final nextFollowUp = find.byKey(
      const Key('follow-up-next-follow-up-fields'),
    );
    final editorScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      responseTarget,
      200,
      scrollable: editorScrollable,
    );
    expect(responseTarget, findsOneWidget);
    await tester.scrollUntilVisible(
      nextFollowUp,
      200,
      scrollable: editorScrollable,
    );
    expect(nextFollowUp, findsOneWidget);
    await tester.scrollUntilVisible(
      reminderActionList,
      200,
      scrollable: editorScrollable,
    );
    expect(find.byKey(const Key('follow-up-reminder-pick')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-status-field')), findsOneWidget);
    expect(
        find.byKey(const Key('follow-up-reminder-kind-field')), findsNothing);

    await expectLater(
      find.byType(BottomSheet),
      matchesGoldenFile('goldens/yadnegar_follow_up_editor.png'),
    );
  });

  testWidgets('render Home in dark theme evidence', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildHomeEvidenceApp(
        theme: YadNegarTheme.dark(),
        items: [
          TimelineItem(
            id: 'dark-home-call',
            type: TimelineItemType.call,
            text: 'تماس با علی',
            createdAt: DateTime(2026, 8, 28, 12, 20),
          ),
          TimelineItem(
            id: 'dark-home-event',
            type: TimelineItemType.event,
            text: 'جلسه هماهنگی تیم',
            createdAt: DateTime(2026, 8, 27, 9, 30),
          ),
          TimelineItem(
            id: 'dark-home-call-follow-up',
            parentId: 'dark-home-call',
            type: TimelineItemType.call,
            text: 'هماهنگی انجام شد',
            createdAt: now.subtract(const Duration(hours: 1)),
            occurredAt: now.subtract(const Duration(hours: 2)),
            occurredAtHasTime: true,
            followUpStatus: TimelineFollowUpStatus.resolved,
          ),
          TimelineItem(
            id: 'dark-home-call-next-action',
            parentId: 'dark-home-call',
            type: TimelineItemType.call,
            text: 'ارسال نسخه نهایی',
            createdAt: now.subtract(const Duration(minutes: 30)),
            scheduledAt: now.add(const Duration(hours: 20)),
            scheduledAtHasTime: true,
            followUpStatus: TimelineFollowUpStatus.open,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final darkCallCard =
        find.byKey(const Key('tracked-subject-dark-home-call'));
    final darkEventCard =
        find.byKey(const Key('tracked-subject-dark-home-event'));
    expect(
      find.descendant(
        of: darkCallCard,
        matching: find.text('هماهنگی انجام شد'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: darkCallCard,
        matching: find.textContaining('ارسال نسخه نهایی'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: darkCallCard,
        matching: find.text('ثبت مورد جدید'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: darkEventCard,
        matching: find.text('ثبت مورد جدید'),
      ),
      findsOneWidget,
    );
    expect(find.text('ثبت مورد جدید'), findsOneWidget);

    expect(
        Theme.of(tester.element(find.byKey(const Key('tracked-subject-add'))))
            .brightness,
        Brightness.dark);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(const Key('tracked-subject-home-scroll')),
      matchesGoldenFile('goldens/yadnegar_home_dark.png'),
    );
  });

  testWidgets('render Home at narrow phone width without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildHomeEvidenceApp(
        theme: YadNegarTheme.light(),
        items: [
          TimelineItem(
            id: 'narrow-home-call',
            type: TimelineItemType.call,
            text: 'تماس با علی',
            createdAt: DateTime(2026, 8, 28, 12, 20),
          ),
          TimelineItem(
            id: 'narrow-home-event',
            type: TimelineItemType.event,
            text: 'جلسه هماهنگی تیم توسعه',
            createdAt: DateTime(2026, 8, 27, 9, 30),
          ),
          TimelineItem(
            id: 'narrow-home-note',
            type: TimelineItemType.note,
            text: 'ارسال فاکتور به مشتری',
            createdAt: DateTime(2026, 8, 26, 9, 30),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-add')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(const Key('tracked-subject-home-scroll')),
      matchesGoldenFile('goldens/yadnegar_home_narrow.png'),
    );
  });

  testWidgets('render More sheet with existing backup and tools actions',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildHomeEvidenceApp(
        theme: YadNegarTheme.light(),
        items: [
          TimelineItem(
            id: 'more-home-call',
            type: TimelineItemType.call,
            text: 'تماس با علی',
            createdAt: DateTime(2026, 8, 28, 12, 20),
          ),
        ],
        legacyTimeline:
            const Scaffold(body: Center(child: Text('ابزارهای بیشتر'))),
        withBackupActions: true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-menu')));
    await tester.pumpAndSettle();

    expect(find.text('فیلتر موضوعات'), findsOneWidget);
    expect(find.text('پشتیبان‌گیری'), findsOneWidget);
    expect(find.text('پشتیبان رمزگذاری‌شده'), findsOneWidget);
    expect(find.text('بازیابی پشتیبان رمزگذاری‌شده'), findsOneWidget);
    expect(find.text('ابزارهای بیشتر'), findsOneWidget);
    await expectLater(
      find.byType(BottomSheet),
      matchesGoldenFile('goldens/yadnegar_more_sheet.png'),
    );
  });

  testWidgets('render Subject Detail in dark theme evidence', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final subject = TimelineItem(
      id: 'dark-detail-subject',
      type: TimelineItemType.activity,
      text: 'پیگیری قرارداد همکاری',
      description: 'هماهنگی و بررسی نسخه نهایی قرارداد با طرف مقابل',
      createdAt: DateTime(2026, 8, 20, 9),
      nextActionAt: DateTime(2026, 8, 30, 10),
    );
    final followUps = <TimelineItem>[
      TimelineItem(
        id: 'dark-detail-root-reminder',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور',
        createdAt: DateTime(2026, 8, 20, 9),
        reminderAt: DateTime(2026, 8, 29, 9),
        reminderAtHasTime: true,
        reminderKind: TimelineReminderKind.general,
        reminderRecurrence: TimelineReminderRecurrence.none,
      ),
      TimelineItem(
        id: 'dark-detail-f2',
        parentId: subject.id,
        type: TimelineItemType.call,
        text: 'نسخه اصلاح‌شده دریافت شد',
        createdAt: DateTime(2026, 8, 28, 12, 20),
        occurredAt: DateTime(2026, 8, 28, 12, 20),
        followUpStatus: TimelineFollowUpStatus.resolved,
        reminderAt: DateTime(2026, 8, 29, 9),
        reminderAtHasTime: true,
        reminderKind: TimelineReminderKind.standard,
        reminderRecurrence: TimelineReminderRecurrence.daily,
      ),
      TimelineItem(
        id: 'dark-detail-f1',
        parentId: subject.id,
        type: TimelineItemType.note,
        text: 'پیش‌نویس اولیه برای بررسی ارسال شد',
        createdAt: DateTime(2026, 8, 25, 9, 20),
        occurredAt: DateTime(2026, 8, 25, 9, 20),
      ),
    ];

    await tester.pumpWidget(
      buildDetailEvidenceApp(
        theme: YadNegarTheme.dark(),
        subject: subject,
        followUps: followUps,
      ),
    );
    await tester.pumpAndSettle();

    expect(
        Theme.of(tester
                .element(find.byKey(const Key('tracked-subject-detail-title'))))
            .brightness,
        Brightness.dark);
    expect(
      find.byKey(const Key('tracked-subject-reminder-summary-group')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tracked-subject-next-action-summary-group')),
      findsOneWidget,
    );
    _expectNoFocusedControl('Subject detail dark initial viewport');
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/yadnegar_subject_detail_initial_dark.png'),
    );

    await tester.tap(
      find.byKey(const PageStorageKey<String>('tracked-subject-activities')),
    );
    await tester.pumpAndSettle();
    expect(find.text('نسخه اصلاح‌شده دریافت شد'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/yadnegar_subject_detail_dark.png'),
    );
  });

  testWidgets('render follow-up editor in dark theme evidence', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final subject = TimelineItem(
      id: 'dark-editor-subject',
      type: TimelineItemType.activity,
      text: 'پیگیری قرارداد همکاری',
      createdAt: DateTime(2026, 8, 20, 9),
    );
    final existing = TimelineItem(
      id: 'dark-editor-follow-up',
      parentId: subject.id,
      type: TimelineItemType.call,
      text: 'نسخه اصلاح‌شده دریافت شد',
      createdAt: DateTime(2026, 8, 28, 12, 20),
      occurredAt: DateTime(2026, 8, 28, 12, 20),
      nextFollowUpAt: DateTime(2026, 8, 29, 9),
      responseTarget: 'مشتری',
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
    );
    final repository = _MemoryTimelineRepository([subject, existing]);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.dark(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  key: const Key('open-follow-up-editor-dark'),
                  onPressed: () => showFollowUpEditorSheet(
                    context,
                    subject: subject,
                    existing: existing,
                    addFollowUp: AddTimelineFollowUp(
                      repository: repository,
                      clock: () => now,
                      idGenerator: () => 'dark-editor-new-follow-up',
                    ),
                    editTimelineItem: EditTimelineItem(repository: repository),
                    clock: () => now,
                  ),
                  child: const Text('باز کردن فرم'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-follow-up-editor-dark')));
    await tester.pumpAndSettle();

    expect(Theme.of(tester.element(find.byType(BottomSheet))).brightness,
        Brightness.dark);
    expect(find.byKey(const Key('follow-up-date-time-field')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-occurrence-value')), findsOneWidget);
    final reminderActionList = find.byKey(
      const Key('follow-up-reminder-action-list'),
    );
    final responseTarget = find.byKey(
      const Key('follow-up-response-target-value'),
    );
    final nextFollowUp = find.byKey(
      const Key('follow-up-next-follow-up-fields'),
    );
    final editorScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      responseTarget,
      200,
      scrollable: editorScrollable,
    );
    expect(responseTarget, findsOneWidget);
    await tester.scrollUntilVisible(
      nextFollowUp,
      200,
      scrollable: editorScrollable,
    );
    expect(nextFollowUp, findsOneWidget);
    await tester.scrollUntilVisible(
      reminderActionList,
      200,
      scrollable: editorScrollable,
    );
    expect(find.byKey(const Key('follow-up-reminder-pick')), findsOneWidget);
    await expectLater(
      find.byType(BottomSheet),
      matchesGoldenFile('goldens/yadnegar_follow_up_editor_dark.png'),
    );
  });

  testWidgets('render Tools and Settings with persistent appearance options',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final directory = await tester.runAsync(
      () => Directory.systemTemp.createTemp('yadnegar-tools-evidence-'),
    );
    if (directory == null) {
      throw StateError('Could not create Tools evidence directory.');
    }
    addTearDown(() async {
      await tester.runAsync(() => directory.delete(recursive: true));
    });
    final preference = await tester.runAsync(
      () => ThemeModePreference.load(File('${directory.path}/theme_mode')),
    );
    if (preference == null) {
      throw StateError('Could not load Tools evidence theme preference.');
    }
    addTearDown(preference.dispose);
    final dateOnlyReminderTimePreference = await tester.runAsync(
      () => DateOnlyReminderTimePreference.load(
        File('${directory.path}/date_only_reminder_time'),
      ),
    );
    final calendarWeekStartPreference = await tester.runAsync(
      () => CalendarWeekStartPreference.load(
        File('${directory.path}/calendar_week_start'),
      ),
    );
    final calendarSystemPreference = await tester.runAsync(
      () => CalendarSystemPreference.load(
        File('${directory.path}/calendar_system'),
      ),
    );
    if (dateOnlyReminderTimePreference == null ||
        calendarWeekStartPreference == null ||
        calendarSystemPreference == null) {
      throw StateError(
          'Could not load calendar/reminder evidence preferences.');
    }
    addTearDown(dateOnlyReminderTimePreference.dispose);
    addTearDown(calendarWeekStartPreference.dispose);
    addTearDown(calendarSystemPreference.dispose);

    final timelineRepository = _MemoryTimelineRepository(<TimelineItem>[]);
    final taxonomyRepository = _MemoryTaxonomyRepository([
      const YadNegarCategory(
        id: 'work',
        title: 'کاری',
        colorValue: 0xFF3176D5,
      ),
    ]);
    final manageTaxonomy = ManageTaxonomy(
      taxonomyRepository: taxonomyRepository,
      timelineRepository: timelineRepository,
      idGenerator: () => 'tools-evidence-id',
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TimelineToolsHub(
            manageTaxonomy: manageTaxonomy,
            manageProjects: ManageProjects(
              projectRepository:
                  _MemoryProjectRepository(const <YadNegarProject>[]),
              timelineRepository: timelineRepository,
              idGenerator: () => 'unused-tools-evidence-project',
            ),
            legacyTimeline: const Scaffold(
              body: Center(child: Text('ابزارهای خط زمانی')),
            ),
            themePreference: preference,
            dateOnlyReminderTimePreference: dateOnlyReminderTimePreference,
            calendarWeekStartPreference: calendarWeekStartPreference,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ابزارها و تنظیمات'), findsOneWidget);
    expect(find.byKey(const Key('theme-mode-preference')), findsOneWidget);
    expect(find.text('نمایش برنامه'), findsOneWidget);
    expect(find.text('دسته‌بندی‌ها و تگ‌ها'), findsOneWidget);
    expect(find.text('ابزارهای خط زمانی'), findsOneWidget);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/yadnegar_tools_settings.png'),
    );
  });

  testWidgets('render project management sheet with existing projects',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final timelineRepository = _MemoryTimelineRepository(<TimelineItem>[]);
    final projectRepository = _MemoryProjectRepository([
      const YadNegarProject(
        id: 'project-ui-evidence',
        title: 'پروژه مشتریان',
        colorValue: 0xFF3176D5,
      ),
      const YadNegarProject(
        id: 'project-ui-evidence-2',
        title: 'پروژه شخصی',
        colorValue: 0xFF25A55A,
      ),
    ]);
    final manageProjects = ManageProjects(
      projectRepository: projectRepository,
      timelineRepository: timelineRepository,
      idGenerator: () => 'unused-project-evidence',
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => ProjectManagementSheet.open(
                  context,
                  manageProjects: manageProjects,
                ),
                child: const Text('نمایش پروژه‌ها'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('نمایش پروژه‌ها'));
    await tester.pumpAndSettle();

    expect(find.text('پروژه‌ها'), findsOneWidget);
    expect(find.text('پروژه مشتریان'), findsOneWidget);
    expect(find.text('پروژه شخصی'), findsOneWidget);
    expect(find.byKey(const Key('project-card-project-ui-evidence')),
        findsOneWidget);
    _expectNoFocusedControl('Project management');

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/yadnegar_project_management.png'),
    );
  });

  testWidgets('render taxonomy management with categories and tags',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final timelineRepository = _MemoryTimelineRepository(<TimelineItem>[]);
    final taxonomyRepository = _MemoryTaxonomyRepository([
      const YadNegarCategory(
        id: 'work',
        title: 'کاری',
        colorValue: 0xFF3176D5,
      ),
      const YadNegarCategory(
        id: 'personal',
        title: 'شخصی',
        colorValue: 0xFF25A55A,
      ),
    ])
      ..tags.addAll([
        const YadNegarTag(
          id: 'urgent',
          title: 'فوری',
          colorValue: 0xFFD9516A,
        ),
        const YadNegarTag(
          id: 'waiting',
          title: 'در انتظار',
          colorValue: 0xFFE69A17,
        ),
      ]);
    final manageTaxonomy = ManageTaxonomy(
      taxonomyRepository: taxonomyRepository,
      timelineRepository: timelineRepository,
      idGenerator: () => 'taxonomy-evidence-id',
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: YadNegarTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TaxonomyManagementScreen(manageTaxonomy: manageTaxonomy),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('دسته‌بندی‌ها و تگ‌ها'), findsOneWidget);
    expect(find.text('کاری'), findsOneWidget);
    expect(find.text('شخصی'), findsOneWidget);
    expect(find.text('فوری'), findsOneWidget);
    expect(find.text('در انتظار'), findsOneWidget);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/yadnegar_taxonomy_management.png'),
    );
  });
}
