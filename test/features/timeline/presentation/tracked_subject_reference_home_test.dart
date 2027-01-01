import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_home.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/theme/app_theme.dart';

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
      if (item.id == id) {
        return item;
      }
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

void main() {
  test('Home card headings are specific to each topic type', () {
    expect(
      trackedSubjectHomeTitleLabel(TrackedSubjectType.followUp),
      'عنوان موضوع',
    );
    expect(
      trackedSubjectHomeTitleLabel(TrackedSubjectType.medicationReminder),
      'عنوان دارو',
    );
    expect(
      trackedSubjectHomeTitleLabel(TrackedSubjectType.contact),
      'عنوان تماس',
    );
    expect(
      trackedSubjectHomeTitleLabel(TrackedSubjectType.eventMeeting),
      'عنوان جلسه',
    );
    expect(
      trackedSubjectHomeTitleLabel(TrackedSubjectType.note),
      'عنوان یادداشت',
    );
    expect(
      trackedSubjectHomeTitleLabel(TrackedSubjectType.reminder),
      'عنوان یادآور',
    );
    expect(
      trackedSubjectHomeTitleLabel(TrackedSubjectType.idea),
      'عنوان ایده',
    );
  });

  testWidgets('D-038 keeps subject metadata on detail, not the Full Home card',
      (tester) async {
    final now = DateTime(2026, 12, 12, 10);
    final subject = TimelineItem(
      id: 'medication-subject',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      text: 'داروی روزانه',
      description: 'شرح کامل و خصوصی موضوع',
      createdAt: now.subtract(const Duration(days: 2)),
      nextActionAt: now.add(const Duration(days: 2)),
      medicationName: 'داروی نمونه',
      occurredAt: now.add(const Duration(days: 1)),
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final actualAt = now.subtract(const Duration(hours: 1));
    final consumption = TimelineItem(
      id: 'medication-consumption',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: actualAt,
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      actualTakenAt: actualAt,
      // Simulate the incorrectly persisted first-dose plan from an older
      // build; Home must recognize the active schedule anchor as baseline.
      scheduledAt: actualAt.subtract(const Duration(minutes: 30)),
    );
    final activeReminder = TimelineItem(
      id: 'medication-active-reminder',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'داروی روزانه',
      createdAt: now.subtract(const Duration(days: 2)),
      reminderKind: TimelineReminderKind.medicationConsumption,
      actualTakenAt: actualAt,
      scheduledAt: actualAt.add(const Duration(hours: 8)),
      reminderAt: actualAt.add(const Duration(hours: 8)),
      medicationScheduleMode: MedicationScheduleMode.fixedFromFirstConsumption,
      medicationScheduleAnchorAt: actualAt,
      medicationInterval: const Duration(hours: 8),
    );
    final repository =
        _MemoryTimelineRepository([subject, consumption, activeReminder]);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'new-root'),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'new-entry'),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final homeCard =
        find.byKey(const Key('tracked-subject-medication-subject'));
    expect(homeCard, findsOneWidget);
    expect(find.text('۱ موضوع'), findsOneWidget);
    expect(find.text('۱ مورد'), findsNothing);
    final typeIconFinder = find.byKey(
      const Key('tracked-subject-type-icon-medication-subject'),
    );
    expect(typeIconFinder, findsOneWidget);
    final typeIcon = tester.widget<Icon>(typeIconFinder);
    expect(typeIcon.size, 16);
    expect(typeIcon.color, isNotNull);
    expect(
      typeIcon.color!.a,
      equals(1.0),
      reason: 'The type icon must remain visibly colored, not washed out.',
    );
    final cardTopLeft = tester.getTopLeft(homeCard);
    final actionsTopLeft = tester.getTopLeft(
      find.byKey(const Key('tracked-subject-actions-medication-subject')),
    );
    expect(actionsTopLeft.dx - cardTopLeft.dx, lessThan(20));
    final cardBottom = tester.getBottomLeft(homeCard).dy;
    final actionsBottom = tester
        .getBottomLeft(
          find.byKey(const Key('tracked-subject-actions-medication-subject')),
        )
        .dy;
    expect(cardBottom - actionsBottom, lessThan(20));
    final title = tester.widget<Text>(find.byKey(
      const Key('tracked-subject-title-medication-subject'),
    ));
    expect(title.maxLines, 1);
    expect(title.softWrap, isFalse);
    expect(
      find.byKey(
        const Key('tracked-subject-title-label-medication-subject'),
      ),
      findsOneWidget,
    );
    expect(find.text('عنوان دارو'), findsOneWidget);
    expect(
      find.byKey(
        const Key('tracked-subject-category-label-medication-subject'),
      ),
      findsNothing,
    );
    expect(
      find.byKey(const Key('tracked-subject-actions-medication-subject')),
      findsOneWidget,
    );
    expect(
        find.byKey(const Key('tracked-subject-priority-dot-p3')), findsNothing);
    expect(find.text('داروی روزانه'), findsOneWidget);
    expect(
      find.byKey(
        const Key('tracked-subject-planned-date-time-medication-subject'),
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        const PersianDateTimeFormatter()
            .formatFullDateTime(subject.occurredAt!),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: homeCard, matching: find.byType(CircleAvatar)),
      findsNothing,
      reason: 'Subject type icons are intentionally removed from Home cards.',
    );
    expect(find.text('مصرف کردم'), findsOneWidget);
    expect(
      find.byKey(
        const Key('tracked-subject-medication-planned-medication-subject'),
      ),
      findsNothing,
      reason: 'Missing planned time must not reserve or render an empty row.',
    );
    expect(find.textContaining('زمان برنامه‌ریزی‌شده:'), findsNothing);
    expect(find.textContaining('مصرف واقعی:'), findsOneWidget);
    final latestLabelBottom = tester
        .getBottomLeft(find.byKey(
            const Key('tracked-subject-latest-label-medication-subject')))
        .dy;
    final actualDateTop = tester
        .getTopLeft(find.byKey(
            const Key('tracked-subject-latest-date-time-medication-subject')))
        .dy;
    expect(
      actualDateTop - latestLabelBottom,
      lessThan(4),
      reason: 'No vertical gap is reserved for an absent planned-time row.',
    );
    final homeTiming = tester.widget<Text>(
      find.byKey(const Key(
          'tracked-subject-medication-timing-home-medication-subject')),
    );
    expect(homeTiming.data, 'وضعیت زمان‌بندی نامشخص',
        reason: 'The first actual dose is the baseline, not an early dose.');
    final homeTimingPill = tester.widget<DecoratedBox>(
      find.byKey(const Key(
          'tracked-subject-medication-timing-pill-home-medication-subject')),
    );
    expect(
      (homeTimingPill.decoration as BoxDecoration).border,
      isNull,
      reason: 'An unclassified first dose must not show an early/late warning.',
    );
    expect(find.text('شرح کامل و خصوصی موضوع'), findsNothing);
    expect(find.textContaining('نام دارو:'), findsNothing);
    expect(find.textContaining('میزان مصرف:'), findsNothing);
    expect(find.textContaining('برنامه مصرف:'), findsNothing);
    expect(find.textContaining('اقدام بعدی'), findsNothing);
    expect(
      find.byKey(
        const Key('tracked-subject-category-label-medication-subject'),
      ),
      findsNothing,
    );
    expect(find.textContaining('یادآور:'), findsNothing);

    // Tap the subject title, not the nested time capsule whose action records a follow-up.
    await tester.tap(find.byKey(
      const Key('tracked-subject-title-medication-subject'),
    ));
    await tester.pumpAndSettle();

    expect(
        find.byKey(const Key('tracked-subject-detail-title')), findsOneWidget);
    expect(find.text('شرح کامل و خصوصی موضوع'), findsOneWidget);
    expect(
      tester
          .widget<Semantics>(
            find.byKey(const Key('tracked-subject-medication-name-value')),
          )
          .properties
          .label,
      'نام دارو: داروی نمونه',
    );
    expect(
      find.byKey(const Key('tracked-subject-medication-name-value')),
      findsOneWidget,
    );
    expect(find.text('داروی نمونه'), findsOneWidget);
    expect(
      tester
          .widget<Semantics>(
            find.byKey(const Key('tracked-subject-medication-dose-value')),
          )
          .properties
          .label,
      'مقدار مصرف: 1 قرص',
    );
    expect(
      find.byKey(const Key('tracked-subject-medication-dose-value')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Semantics>(
            find.byKey(const Key('tracked-subject-medication-interval-value')),
          )
          .properties
          .label,
      'برنامه مصرف: هر 8 ساعت',
    );
    expect(
      find.byKey(const Key('tracked-subject-medication-interval-value')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('tracked-subject-next-action-value')),
        findsNothing,
        reason:
            'D-045 treats medication next dose as the only next-action display for medication subjects.');
    expect(find.byKey(const Key('tracked-subject-reminder-value')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'reference Home stays usable at 320px and keeps latest date-time together',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final root = TimelineItem(
      id: 'ali',
      type: TimelineItemType.call,
      subjectType: TrackedSubjectType.followUp,
      text: 'تماس با علی',
      createdAt: DateTime(2026, 8, 20, 9),
      nextActionAt: DateTime(2026, 8, 29, 10),
      reminderAt: DateTime(2026, 8, 29, 9),
    );
    final followUp = TimelineItem(
      id: 'ali-follow-1',
      parentId: root.id,
      type: root.type,
      text: 'هماهنگی انجام شد',
      createdAt: DateTime(2026, 8, 28, 12, 20),
      occurredAt: DateTime(2026, 8, 28, 12, 20),
    );
    final repository = _MemoryTimelineRepository([root, followUp]);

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
            timeline: const Scaffold(key: Key('home-timeline-destination')),
            legacyTimeline:
                const Scaffold(key: Key('home-legacy-tools-destination')),
            clock: () => DateTime(2026, 8, 28, 14),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('یادنگار'), findsNothing);
    expect(find.text('بسم الله الرحمن الرحیم'), findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-bismillah')), findsOneWidget);
    expect(find.text('ثبت اتفاق‌ها و پیگیری موضوعات'), findsNothing);
    expect(find.byKey(const Key('tracked-subject-search')), findsOneWidget);
    expect(
        find.byKey(const Key('tracked-subject-priority-filter')), findsNothing);
    expect(find.byKey(const Key('tracked-subject-stats')), findsNothing);
    expect(find.text('جمعه ۶ شهریور ۱۴۰۵ _ ۱۴:۰۰'), findsOneWidget);
    final homeDateTitle = tester.widget<Text>(
      find.byKey(const Key('tracked-subject-section-title')),
    );
    expect(homeDateTitle.style?.color, YadNegarBrandColors.homeHeader);
    expect(find.text('موضوعات'), findsNothing,
        reason: 'Home is a single-column content view, not a bottom tab.');
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byKey(const Key('tracked-subject-bottom-navigation')),
        findsNothing);
    expect(find.byKey(const Key('tracked-subject-add')), findsOneWidget,
        reason:
            'Removing tab navigation must not remove the primary add action.');
    expect(
        find.byKey(const Key('tracked-subject-timeline-menu')), findsNothing);
    expect(find.text('تماس با علی'), findsOneWidget);
    expect(
      find.byKey(const Key('tracked-subject-planned-date-time-ali')),
      findsNothing,
    );
    expect(
        find.byKey(const Key('tracked-subject-priority-dot-p2')), findsNothing);
    expect(find.byKey(const Key('tracked-subject-priority-p2')), findsNothing);
    expect(
      find.ancestor(
        of: find.byKey(const Key('tracked-subject-ali')),
        matching: find.byType(Card),
      ),
      findsOneWidget,
      reason:
          'Every full-app subject row must use the same outlined card as Simple.',
    );
    expect(
      tester
          .getTopLeft(find.byKey(const Key('tracked-subject-section-title')))
          .dy,
      lessThan(560),
      reason:
          'The Events list should start early enough to keep the home screen content-first.',
    );
    expect(find.byKey(const Key('today-center')), findsNothing);
    expect(find.byKey(const Key('today-center-noNextAction')), findsNothing);
    expect(find.text('خط زمانی'), findsNothing);
    expect(find.text('بیشتر'), findsNothing);
    expect(find.text('تقویم'), findsNothing);

    expect(find.text('هماهنگی انجام شد'), findsOneWidget);
    expect(
      find.text('جمعه ۶ شهریور ۱۴۰۵ _ ۱۲:۲۰'),
      findsOneWidget,
    );
    expect(find.textContaining('آخرین ثبت:'), findsNothing);
    expect(find.textContaining('یادآور:'), findsNothing);
    expect(find.textContaining('اقدام بعدی:'), findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-next-action-ali')),
        findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-reminder-ali')), findsNothing);
    expect(find.text('در حال پیگیری'), findsNothing);
    expect(find.text('۱ پیگیری'), findsNothing);
    expect(
      find.byKey(const Key('tracked-subject-relative-ali')),
      findsOneWidget,
    );
    expect(find.textContaining('۱۴۰۵/۰۶/۰۶ - ۱۲:۲۰'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('tracked-subject-menu')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('tracked-subject-timeline-menu')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tracked-subject-timeline-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-timeline-destination')), findsOneWidget);
    Navigator.of(
            tester.element(find.byKey(const Key('home-timeline-destination'))))
        .pop();
    await tester.pumpAndSettle();

    final homeScaffold = tester.widget<Scaffold>(
      find
          .ancestor(
            of: find.byKey(const Key('tracked-subject-home-scroll')),
            matching: find.byType(Scaffold),
          )
          .first,
    );
    expect(homeScaffold.bottomNavigationBar, isNull);
    expect(find.byKey(const Key('tracked-subject-bottom-navigation-container')),
        findsNothing);
    await tester.tap(find.byKey(const Key('tracked-subject-menu')));
    await tester.pumpAndSettle();
    expect(find.text('مدیریت پروژه‌ها'), findsNothing);
    expect(find.text('ابزارهای بیشتر'), findsOneWidget);
    await tester.ensureVisible(find.text('ابزارهای بیشتر'));
    await tester.tap(find.text('ابزارهای بیشتر'));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('home-legacy-tools-destination')), findsOneWidget);
  });

  testWidgets(
      'undated subject stays visible, searchable and has no invented action date',
      (tester) async {
    final subject = TimelineItem(
      id: 'undated-subject',
      type: TimelineItemType.activity,
      text: 'پیگیری پرونده بدون موعد',
      createdAt: DateTime(2026, 8, 20, 9),
    );
    final repository = _MemoryTimelineRepository([subject]);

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
            timeline: const Scaffold(key: Key('home-timeline-destination')),
            legacyTimeline:
                const Scaffold(key: Key('home-legacy-tools-destination')),
            clock: () => DateTime(2026, 8, 28, 14),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-undated-subject')),
        findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-next-action-undated-subject')),
        findsNothing);
    expect(find.byKey(const Key('tracked-subject-last-undated-subject')),
        findsNothing);
    expect(find.text('پیگیری پرونده بدون موعد'), findsOneWidget);
    expect(
      find.byKey(
        const Key('tracked-subject-planned-date-time-undated-subject'),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('tracked-subject-menu')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(
            const Key('tracked-subject-filter-next-action-noNextAction')),
        findsOneWidget);
    final noNextActionFilter = find
        .byKey(const Key('tracked-subject-filter-next-action-noNextAction'));
    await tester.ensureVisible(noNextActionFilter);
    await tester.pumpAndSettle();
    await tester.tap(noNextActionFilter);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-undated-subject')),
        findsOneWidget);
    expect(find.byKey(const Key('today-center')), findsNothing);

    await tester.enterText(
      find.byKey(const Key('tracked-subject-search')),
      'پرونده بدون موعد',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-undated-subject')),
        findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-next-action-undated-subject')),
        findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Home remains single-column with no bottom navigation while scrolling',
      (tester) async {
    final subjects = List<TimelineItem>.generate(
      24,
      (index) => TimelineItem(
        id: 'scroll-subject-$index',
        type: TimelineItemType.note,
        text: 'موضوع شماره $index',
        createdAt: DateTime(2026, 8, 20 + index, 9),
      ),
    );
    final repository = _MemoryTimelineRepository(subjects);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => DateTime(2026, 9, 20),
              idGenerator: () => 'new-subject',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => DateTime(2026, 9, 20),
              idGenerator: () => 'new-follow-up',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final homeScaffold = tester.widget<Scaffold>(
      find
          .ancestor(
            of: find.byKey(const Key('tracked-subject-home-scroll')),
            matching: find.byType(Scaffold),
          )
          .first,
    );
    expect(homeScaffold.bottomNavigationBar, isNull);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byKey(const Key('tracked-subject-bottom-navigation-container')),
        findsNothing);

    final homeScrollView = find.byKey(
      const Key('tracked-subject-home-scroll'),
    );
    final scrollableFinder = find.descendant(
      of: homeScrollView,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    expect(scrollableFinder, findsOneWidget);
    final scrollable = tester.state<ScrollableState>(scrollableFinder);
    expect(scrollable.position.maxScrollExtent, greaterThan(100));

    final scrollCompletion = scrollable.position.animateTo(
      100,
      duration: const Duration(milliseconds: 240),
      curve: Curves.linear,
    );
    await tester.pumpAndSettle();
    await scrollCompletion;
    expect(homeScaffold.bottomNavigationBar, isNull);
    expect(
        find.byKey(const Key('tracked-subject-timeline-menu')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home has no bottom navigation with Android system inset',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    tester.view.viewInsets = FakeViewPadding.zero;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetViewInsets);

    final repository = _MemoryTimelineRepository(<TimelineItem>[]);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => DateTime(2026, 9, 20),
              idGenerator: () => 'new-subject',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => DateTime(2026, 9, 20),
              idGenerator: () => 'new-follow-up',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(
      find
          .ancestor(
            of: find.byKey(const Key('tracked-subject-home-scroll')),
            matching: find.byType(Scaffold),
          )
          .first,
    );
    expect(scaffold.bottomNavigationBar, isNull);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('موضوعات'), findsNothing);
    expect(find.text('خط زمانی'), findsNothing);
    expect(find.text('بیشتر'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Home add creates one plain follow-up subject without advanced options',
      (tester) async {
    final repository = _MemoryTimelineRepository(<TimelineItem>[]);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => DateTime(2026, 12, 11, 10),
              idGenerator: () => 'new-subject',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => DateTime(2026, 12, 11, 10),
              idGenerator: () => 'new-follow-up',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tracked-subject-add')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('موضوع جدید'), findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-create-title-value')),
        findsOneWidget);
    expect(
        find.byKey(const Key('tracked-subject-create-type')), findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-create-medication-name')),
        findsNothing);
    expect(
        find.byKey(const Key('tracked-subject-category-field')), findsNothing);
    expect(
        find.byKey(const Key('tracked-subject-reminder-input')), findsNothing);

    final createDialogScroll = find
        .descendant(
          of: find.byKey(
            const Key('tracked-subject-create-dialog-scroll'),
          ),
          matching: find.byType(Scrollable),
        )
        .first;
    final titleMenu = find.byKey(
      const Key('tracked-subject-create-title-menu'),
    );
    await tester.scrollUntilVisible(
      titleMenu,
      120,
      scrollable: createDialogScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(titleMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان موضوع').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tracked-subject-input')),
      'تماس با پزشک',
    );
    await tester.tap(
      find.byKey(const Key('tracked-subject-input-confirm')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-save')));
    await tester.pumpAndSettle();

    expect(repository.items, hasLength(1));
    expect(repository.items.single.text, 'تماس با پزشک');
    expect(
        repository.items.single.rootSubjectType, TrackedSubjectType.followUp);
    expect(repository.items.single.reminderKind, TimelineReminderKind.standard);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Topics filter uses the root subject type, not child entry types',
      (tester) async {
    final now = DateTime(2026, 12, 11, 10);
    final note = TimelineItem(
      id: 'note-root',
      type: TimelineItemType.note,
      text: 'یادداشت اصلی',
      createdAt: now,
      subjectType: TrackedSubjectType.note,
    );
    final followUp = TimelineItem(
      id: 'follow-root',
      type: TimelineItemType.activity,
      text: 'موضوع پیگیری',
      createdAt: now,
      subjectType: TrackedSubjectType.followUp,
    );
    final childNote = TimelineItem(
      id: 'child-note',
      parentId: followUp.id,
      type: TimelineItemType.note,
      text: 'یادداشت داخل پیگیری',
      createdAt: now,
    );
    final repository = _MemoryTimelineRepository([note, followUp, childNote]);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'new'),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'new-entry'),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-note-root')), findsOneWidget);
    expect(
        find.byKey(const Key('tracked-subject-follow-root')), findsOneWidget);

    expect(find.byKey(const Key('tracked-subject-type-filter')), findsNothing);
    await tester.tap(find.byKey(const Key('tracked-subject-menu')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('tracked-subject-type-filter-note')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-note-root')), findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-follow-root')), findsNothing);
    expect(find.text('یادداشت داخل پیگیری'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'D-041 exposes card actions and reuses confirmed subject deletion',
      (tester) async {
    final now = DateTime(2026, 12, 12, 10);
    final subject = TimelineItem(
      id: 'menu-subject',
      type: TimelineItemType.note,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع قابل حذف',
      createdAt: now,
    );
    final repository = _MemoryTimelineRepository([subject]);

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
            deleteTimelineItem: DeleteTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
        find.byKey(const Key('tracked-subject-menu-subject')), findsOneWidget);
    await tester
        .tap(find.byKey(const Key('tracked-subject-actions-menu-subject')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('tracked-subject-action-edit')), findsOneWidget);
    expect(
        find.byKey(const Key('tracked-subject-action-delete')), findsOneWidget);

    await tester.tap(find.byKey(const Key('tracked-subject-action-delete')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-delete-warning')),
        findsOneWidget);
    expect(await repository.findById('menu-subject'), isNotNull);

    await tester.tap(find.text('انصراف').last);
    await tester.pumpAndSettle();
    expect(await repository.findById('menu-subject'), isNotNull);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester
        .tap(find.byKey(const Key('tracked-subject-actions-menu-subject')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-action-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-delete-confirm')));
    await tester.pumpAndSettle();

    expect(await repository.findById('menu-subject'), isNull);
  });

  testWidgets(
      'creating a medication subject selects type and synchronizes its title and name',
      (tester) async {
    final repository = _MemoryTimelineRepository(<TimelineItem>[]);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => DateTime(2026, 12, 12, 10),
              idGenerator: () => 'new-medication-subject',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => DateTime(2026, 12, 12, 10),
              idGenerator: () => 'new-medication-follow-up',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-add')));
    await tester.pumpAndSettle();

    final medicationType = find.byKey(
      const Key('tracked-subject-create-type'),
    );
    await tester.tap(medicationType);
    await tester.pumpAndSettle();
    await tester.tap(find.text('یادآور دارو').last);
    await tester.pumpAndSettle();

    final scheduleMode = find.byKey(
      const Key('tracked-subject-create-medication-schedule-mode'),
    );
    await tester.ensureVisible(scheduleMode);
    await tester.pumpAndSettle();
    expect(
      find.text('فاصله ثابت از اولین مصرف واقعی'),
      findsOneWidget,
      reason:
          'New medication subjects default to the first actual dose anchor.',
    );

    Future<void> editCreateRow({
      required String menuKey,
      required String actionLabel,
      required String inputKey,
      required String confirmKey,
      required String value,
    }) async {
      final menu = find.byKey(Key(menuKey));
      final createDialogScroll = find
          .descendant(
            of: find.byKey(
              const Key('tracked-subject-create-dialog-scroll'),
            ),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        menu,
        120,
        scrollable: createDialogScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text(actionLabel).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(Key(inputKey)), value);
      await tester.tap(find.byKey(Key(confirmKey)));
      await tester.pumpAndSettle();
    }

    final title = find.byKey(const Key('tracked-subject-create-title-value'));
    final nameValue = find.byKey(
      const Key('tracked-subject-create-medication-name-value'),
    );
    final intervalValue = find.byKey(
      const Key('tracked-subject-create-medication-interval-value'),
    );
    final createDialogScroll = find
        .descendant(
          of: find.byKey(
            const Key('tracked-subject-create-dialog-scroll'),
          ),
          matching: find.byType(Scrollable),
        )
        .first;
    expect(intervalValue, findsOneWidget);

    final titleMenu = find.byKey(
      const Key('tracked-subject-create-title-menu'),
    );
    await tester.scrollUntilVisible(
      titleMenu,
      120,
      scrollable: createDialogScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(titleMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان موضوع').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tracked-subject-input')),
      'مقدار لغوشده',
    );
    await tester.tap(
      find.byKey(const Key('tracked-subject-input-cancel')),
    );
    await tester.pumpAndSettle();
    expect(find.text('مقدار لغوشده'), findsNothing);

    await editCreateRow(
      menuKey: 'tracked-subject-create-title-menu',
      actionLabel: 'ویرایش عنوان موضوع',
      inputKey: 'tracked-subject-input',
      confirmKey: 'tracked-subject-input-confirm',
      value: 'داروی آزمایشی',
    );
    expect(nameValue, findsOneWidget);
    expect(find.text('داروی آزمایشی'), findsWidgets);

    await editCreateRow(
      menuKey: 'tracked-subject-create-medication-name-menu',
      actionLabel: 'ویرایش نام دارو',
      inputKey: 'tracked-subject-create-medication-name',
      confirmKey: 'tracked-subject-create-medication-name-confirm',
      value: 'نام ویرایش‌شده دارو',
    );
    expect(find.text('نام ویرایش‌شده دارو'), findsWidgets);
    expect(title, findsOneWidget);

    await editCreateRow(
      menuKey: 'tracked-subject-create-medication-amount-menu',
      actionLabel: 'ویرایش مقدار مصرف',
      inputKey: 'tracked-subject-create-medication-amount',
      confirmKey: 'tracked-subject-create-medication-amount-confirm',
      value: '۲',
    );
    await editCreateRow(
      menuKey: 'tracked-subject-create-medication-interval-menu',
      actionLabel: 'ویرایش فاصله مصرف',
      inputKey: 'tracked-subject-create-medication-interval',
      confirmKey: 'tracked-subject-create-medication-interval-confirm',
      value: '۸',
    );

    await tester.tap(find.byKey(const Key('tracked-subject-save')));
    await tester.pumpAndSettle();

    expect(repository.items, hasLength(1));
    expect(repository.items.single.text, 'نام ویرایش‌شده دارو');
    expect(repository.items.single.rootSubjectType,
        TrackedSubjectType.medicationReminder);
    expect(repository.items.single.medicationName, 'نام ویرایش‌شده دارو');
    expect(repository.items.single.medicationAmount, 2);
    expect(repository.items.single.medicationUnit, 'قرص');
    expect(
        repository.items.single.medicationInterval, const Duration(hours: 8));
    expect(repository.items.single.medicationScheduleMode,
        MedicationScheduleMode.fixedFromFirstConsumption);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'Home keeps Recorded separate from Actual and respects date-only Actual precision',
      (tester) async {
    final now = DateTime(2026, 12, 12, 10);
    final recordedAt = now.subtract(const Duration(hours: 3));
    final actualDateOnly = DateTime(2026, 12, 10);
    final recordedOnlySubject = TimelineItem(
      id: 'recorded-only-subject',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع ثبت‌شده',
      createdAt: now.subtract(const Duration(days: 4)),
      occurredAt: now.subtract(const Duration(days: 4)),
    );
    final recordedOnlyEvent = TimelineItem(
      id: 'recorded-only-event',
      parentId: recordedOnlySubject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری بدون زمان وقوع',
      createdAt: recordedAt,
      occurredAt: null,
    );
    final dateOnlySubject = TimelineItem(
      id: 'date-only-subject',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع تاریخ‌تنها',
      createdAt: now.subtract(const Duration(days: 5)),
      occurredAt: now.subtract(const Duration(days: 5)),
    );
    final dateOnlyEvent = TimelineItem(
      id: 'date-only-event',
      parentId: dateOnlySubject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری تاریخ‌تنها',
      createdAt: now.add(const Duration(days: 1)),
      occurredAt: actualDateOnly,
      occurredAtHasTime: false,
    );
    final repository = _MemoryTimelineRepository([
      recordedOnlySubject,
      recordedOnlyEvent,
      dateOnlySubject,
      dateOnlyEvent,
    ]);

    await tester.pumpWidget(
      MaterialApp(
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
              idGenerator: () => 'new-entry',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final homeScroll = find
        .descendant(
          of: find.byKey(const Key('tracked-subject-home-scroll')),
          matching: find.byType(Scrollable),
        )
        .first;
    final recordedOnlyLatest = find.byKey(const Key(
      'tracked-subject-latest-date-time-recorded-only-subject',
    ));
    expect(
      recordedOnlyLatest,
      findsNothing,
      reason:
          'A child Created/Recorded timestamp must not masquerade as Actual.',
    );
    final recordedOnlyPlanned = find.byKey(const Key(
      'tracked-subject-planned-date-time-recorded-only-subject',
    ));
    await tester.scrollUntilVisible(recordedOnlyPlanned, 120,
        scrollable: homeScroll);
    final plannedText = tester.widget<Text>(recordedOnlyPlanned);
    expect(
      plannedText.data,
      const PersianDateTimeFormatter()
          .formatFullDateTime(recordedOnlySubject.occurredAt!),
    );

    final dateOnlyTextFinder = find.byKey(const Key(
      'tracked-subject-latest-date-time-date-only-subject',
    ));
    await tester.scrollUntilVisible(dateOnlyTextFinder, 120,
        scrollable: homeScroll);
    final dateOnlyText = tester.widget<Text>(dateOnlyTextFinder);
    expect(
      dateOnlyText.data,
      const PersianDateTimeFormatter().formatDate(actualDateOnly),
    );
  });
}
