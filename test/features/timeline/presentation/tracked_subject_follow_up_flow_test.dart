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
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';

class _MemoryTimelineRepository implements TimelineRepository {
  _MemoryTimelineRepository(this.items);

  final List<TimelineItem> items;

  @override
  Future<bool> deleteById(String id) async {
    if (!items.any((item) => item.id == id)) return false;
    final idsToDelete = <String>{id};
    var changed = true;
    while (changed) {
      changed = false;
      for (final item in items) {
        if (item.parentId != null &&
            idsToDelete.contains(item.parentId) &&
            idsToDelete.add(item.id)) {
          changed = true;
        }
      }
    }
    items.removeWhere((item) => idsToDelete.contains(item.id));
    return true;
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
    if (index == -1) {
      items.add(item);
    } else {
      items[index] = item;
    }
  }
}

void main() {
  testWidgets('tracked task supports blank-default capture and safe editing',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final root = TimelineItem(
      id: 'car',
      type: TimelineItemType.activity,
      text: 'سرویس خودرو',
      createdAt: DateTime(2026, 8, 27, 8),
      nextActionAt: DateTime(2026, 8, 30, 11, 30),
    );
    final existingFollowUp = TimelineItem(
      id: 'car-f1',
      parentId: root.id,
      type: root.type,
      text: 'بررسی روغن انجام شد',
      createdAt: DateTime(2026, 8, 28, 9, 15),
      occurredAt: DateTime(2026, 8, 28, 9, 15),
    );
    final repository = _MemoryTimelineRepository([root, existingFollowUp]);
    final edit = EditTimelineItem(repository: repository);
    var generatedId = 0;
    final now = DateTime(2026, 8, 28, 11, 30);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'root-${generatedId++}',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'follow-${generatedId++}',
            ),
            editTimelineItem: edit,
            deleteTimelineItem: DeleteTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final rootCard = find.byKey(const Key('tracked-subject-car'));
    await tester.drag(
      find.byKey(const Key('tracked-subject-home-scroll')),
      const Offset(0, -520),
    );
    await tester.pumpAndSettle();
    expect(rootCard, findsOneWidget);
    expect(find.text('۱ پیگیری'), findsNothing);
    expect(
        find.byKey(const Key('tracked-subject-relative-car')), findsOneWidget);
    final latestDateTime = tester.widget<Text>(
      find.byKey(const Key('tracked-subject-latest-date-time-car')),
    );
    expect(latestDateTime.data, 'جمعه ۶ شهریور ۱۴۰۵ _ ۰۹:۱۵');
    expect(latestDateTime.maxLines, 1);

    await tester.tap(rootCard);
    await tester.pumpAndSettle();

    // The two detail timelines are independently collapsed by default.
    expect(
        find.byKey(const PageStorageKey<String>('tracked-subject-activities')),
        findsOneWidget);
    expect(
        find.byKey(
            const PageStorageKey<String>('tracked-subject-next-actions')),
        findsOneWidget);
    expect(find.byKey(const Key('follow-up-car-f1')), findsNothing);
    await tester.tap(
      find.byKey(const PageStorageKey<String>('tracked-subject-activities')),
    );
    await tester.pumpAndSettle();

    expect(find.text('بررسی روغن انجام شد'), findsOneWidget);
    // Date and time are separate visual elements in the current Timeline row.
    expect(find.text('جمعه ۶ شهریور ۱۴۰۵ _ ۰۹:۱۵'), findsWidgets);
    expect(find.text('تا اقدام بعدی: ۲ روز مانده'), findsOneWidget);
    // D-038 replaced the old vertical marker with a unified subject-detail card.
    // Assert the current card contract instead of requiring the removed marker.
    expect(find.byKey(const Key('follow-up-car-f1')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-elapsed-car-f1')), findsOneWidget);

    await tester.longPress(find.byKey(const Key('follow-up-car-f1')));
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuItem<String>), findsNWidgets(2));
    expect(find.text('ویرایش'), findsOneWidget);
    expect(find.text('حذف'), findsOneWidget);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
    await tester.pumpAndSettle();

    // Both the detail action and Home swipe open the same lifecycle-aware
    // form; the current subject is already selected.
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(
      find.byKey(const Key('follow-up-entry-lifecycle-field')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('follow-up-entry-kind-field')),
      findsOneWidget,
    );
    expect(find.text('ثبت مورد'), findsOneWidget);
    expect(
      find.byKey(const Key('tracked-subject-detail-title')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('follow-up-editor-subject')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const Key('follow-up-editor-subject')),
          )
          .data,
      root.text,
    );
    expect(
      find.byKey(const Key('follow-up-scheduled-action-list')),
      findsNothing,
      reason: 'A completed activity does not inherit the root nextActionAt.',
    );

    final confirmButton = find.byKey(const Key('follow-up-editor-confirm'));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const Key('follow-up-text-follow-0')),
              matching: find.byType(Text),
            ),
          )
          .data,
      'پیگیری',
    );
    expect(find.byKey(const Key('follow-up-elapsed-car-f1')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-elapsed-follow-0')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-subject-follow-0')), findsOneWidget);
    final combinedDateTime = tester.widget<Text>(
      find.byKey(const Key('follow-up-date-time-follow-0')),
    );
    expect(combinedDateTime.data, 'جمعه ۶ شهریور ۱۴۰۵ _ ۱۱:۳۰');
    expect(combinedDateTime.maxLines, 1);
    expect(find.byKey(const Key('follow-up-date-follow-0')), findsOneWidget);
    expect(find.byKey(const Key('follow-up-time-follow-0')), findsOneWidget);
    expect(
        find.byKey(const Key('follow-up-time-capsule-follow-0')), findsNothing);
    expect(find.byKey(const Key('follow-up-text-follow-0')), findsOneWidget);
    final followUpCard = find.ancestor(
      of: find.byKey(const Key('follow-up-text-follow-0')),
      matching: find.byType(Card),
    );
    expect(followUpCard, findsOneWidget);
    expect(
      find.descendant(
        of: followUpCard,
        matching: find.byKey(const Key('follow-up-elapsed-follow-0')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: followUpCard,
        matching: find.byKey(const Key('follow-up-date-time-follow-0')),
      ),
      findsOneWidget,
    );

    final newFollowUp =
        repository.items.singleWhere((item) => item.id == 'follow-0');
    expect(newFollowUp.parentId, root.id);
    expect(newFollowUp.text, 'پیگیری');
    expect(newFollowUp.createdAt, now.toUtc());
    expect(
      newFollowUp.occurredAt,
      now.toUtc(),
    );
    expect(newFollowUp.occurredAtHasTime, isTrue);
    expect(newFollowUp.scheduledAt, isNull);
    final persistedRoot = repository.items.singleWhere(
      (item) => item.id == root.id,
    );
    expect(persistedRoot.nextActionAt, root.nextActionAt);
    expect(persistedRoot.nextActionAtHasTime, isTrue);

    await tester.tap(find.byKey(const Key('follow-up-follow-0')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('follow-up-title-input')),
      'تماس با تعمیرگاه',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final editConfirmButton = find.byKey(const Key('follow-up-editor-confirm'));
    await tester.pumpAndSettle();
    await tester.tap(editConfirmButton);
    await tester.pumpAndSettle();

    final editedFollowUp =
        repository.items.singleWhere((item) => item.id == 'follow-0');
    expect(editedFollowUp.text, 'تماس با تعمیرگاه');
    expect(editedFollowUp.parentId, root.id);
    expect(repository.items.where((item) => item.parentId == root.id),
        hasLength(2));

    await tester.tap(find.byKey(const Key('tracked-subject-card-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش موضوع').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('tracked-subject-edit-title')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('انتخاب سفارشی').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tracked-subject-edit-title-dialog-input')),
      'سرویس دوره‌ای خودرو',
    );
    await tester.tap(find.text('تأیید').last);
    await tester.pumpAndSettle();
    final subjectSave = find.byKey(const Key('tracked-subject-edit-confirm'));
    await tester.ensureVisible(subjectSave);
    await tester.tap(subjectSave);
    await tester.pumpAndSettle();

    expect(find.text('سرویس دوره‌ای خودرو'), findsWidgets);
    expect(repository.items.where((item) => item.parentId == root.id),
        hasLength(2));
  });

  testWidgets(
    'Home card shows only globally nearest future actions and never reminders',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final now = DateTime(2026, 12, 30, 10);
      final root = TimelineItem(
        id: 'home-projection',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'موضوع کارت خانه',
        createdAt: now.subtract(const Duration(days: 5)),
        nextActionAt: now.add(const Duration(days: 3)),
      );
      final completed = TimelineItem(
        id: 'home-projection-completed',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'آخرین فعالیت واقعی',
        createdAt: now.subtract(const Duration(days: 1)),
        occurredAt: now.subtract(const Duration(days: 1)),
      );
      final nearestCall = TimelineItem(
        id: 'home-projection-nearest-call',
        parentId: root.id,
        type: TimelineItemType.call,
        text: 'تماس آینده',
        createdAt: now,
        scheduledAt: now.add(const Duration(hours: 2)),
      );
      final tiedMeeting = TimelineItem(
        id: 'home-projection-tied-meeting',
        parentId: root.id,
        type: TimelineItemType.event,
        text: 'جلسه هم‌زمان',
        createdAt: now,
        scheduledAt: now.add(const Duration(hours: 2)),
      );
      final laterAction = TimelineItem(
        id: 'home-projection-later',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'ارسال مدارک دیرتر',
        createdAt: now,
        scheduledAt: now.add(const Duration(days: 1)),
      );
      final overdueAction = TimelineItem(
        id: 'home-projection-overdue',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'اقدام عقب‌افتاده',
        createdAt: now,
        scheduledAt: now.subtract(const Duration(hours: 1)),
      );
      final reminder = TimelineItem(
        id: 'home-projection-reminder',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'یادآور مستقل',
        createdAt: now,
        reminderAt: now.add(const Duration(hours: 1)),
        reminderKind: TimelineReminderKind.general,
      );
      final repository = _MemoryTimelineRepository([
        root,
        completed,
        nearestCall,
        tiedMeeting,
        laterAction,
        overdueAction,
        reminder,
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectHome(
              quickCapture: QuickCapture(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'home-projection-new-root',
              ),
              loadSubjects: LoadTrackedSubjects(repository: repository),
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'home-projection-new-entry',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              deleteTimelineItem: DeleteTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tracked-subject-swipe-home-projection')),
          findsOneWidget);
      expect(
        find.byKey(
            const Key('tracked-subject-next-action-label-home-projection')),
        findsOneWidget,
      );
      expect(find.textContaining('تماس آینده'), findsOneWidget);
      final nearestActionText =
          tester.widget<Text>(find.textContaining('تماس آینده'));
      expect(nearestActionText.maxLines, 1);
      expect(nearestActionText.softWrap, isFalse);
      final typeIcon = tester.widget<Icon>(
        find.byKey(const Key('tracked-subject-type-icon-home-projection')),
      );
      expect(typeIcon.size, 16);
      final cardFinder = find.byKey(
        const Key('tracked-subject-home-projection'),
      );
      final iconPosition = tester.getTopLeft(
        find.byKey(const Key('tracked-subject-type-icon-home-projection')),
      );
      final cardPosition = tester.getTopLeft(cardFinder);
      expect(iconPosition.dx, lessThanOrEqualTo(cardPosition.dx + 12));
      expect(iconPosition.dy, lessThanOrEqualTo(cardPosition.dy + 12));
      final actionFinder = find.byKey(
        const Key('tracked-subject-actions-home-projection'),
      );
      expect(actionFinder, findsOneWidget);
      expect(
        tester.getTopLeft(actionFinder).dy,
        greaterThan(iconPosition.dy),
        reason: 'Card actions stay below the top-left subject-type icon.',
      );
      expect(find.textContaining('جلسه هم‌زمان'), findsOneWidget);
      expect(find.text('ارسال مدارک دیرتر'), findsNothing);
      expect(find.text('اقدام عقب‌افتاده'), findsNothing);
      expect(find.text('یادآور مستقل'), findsNothing);
      expect(
        find.byKey(const Key('tracked-subject-next-action-home-projection')),
        findsNothing,
        reason: 'The legacy root fallback is hidden while child actions exist.',
      );
      expect(find.text('آخرین فعالیت واقعی'), findsOneWidget);
    },
  );

  testWidgets(
    'detail separates activities, actions and reminders; completion preserves identity and plan',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final now = DateTime(2026, 12, 30, 10);
      final root = TimelineItem(
        id: 'projection-root',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'موضوع آزمون تفکیک',
        createdAt: now.subtract(const Duration(days: 5)),
        nextActionAt: now.add(const Duration(minutes: 15)),
      );
      final completed = TimelineItem(
        id: 'projection-completed',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'تماس انجام‌شده',
        createdAt: now.subtract(const Duration(hours: 3)),
        occurredAt: now.subtract(const Duration(hours: 2)),
      );
      final futureAction = TimelineItem(
        id: 'projection-future-action',
        parentId: root.id,
        type: TimelineItemType.call,
        text: 'تماس آینده',
        createdAt: now,
        scheduledAt: now.add(const Duration(hours: 2)),
      );
      final tiedAction = TimelineItem(
        id: 'projection-tied-action',
        parentId: root.id,
        type: TimelineItemType.event,
        text: 'جلسه هم‌زمان',
        createdAt: now,
        scheduledAt: now.add(const Duration(hours: 2)),
      );
      final laterAction = TimelineItem(
        id: 'projection-later-action',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'ارسال مدارک دیرتر',
        createdAt: now,
        scheduledAt: now.add(const Duration(days: 1)),
      );
      final overdueAction = TimelineItem(
        id: 'projection-overdue-action',
        parentId: root.id,
        type: TimelineItemType.event,
        text: 'اقدام عقب‌افتاده',
        createdAt: now,
        scheduledAt: now.subtract(const Duration(days: 1)),
      );
      final cancelledAction = TimelineItem(
        id: 'projection-cancelled-action',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'اقدام لغوشده',
        createdAt: now,
        scheduledAt: now.subtract(const Duration(hours: 1)),
        followUpStatus: TimelineFollowUpStatus.cancelled,
      );
      final reminder = TimelineItem(
        id: 'projection-reminder',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'یادآور مستقل',
        createdAt: now,
        reminderAt: now.add(const Duration(hours: 1)),
        reminderKind: TimelineReminderKind.general,
      );
      final tiedReminder = TimelineItem(
        id: 'projection-reminder-tied',
        parentId: root.id,
        type: TimelineItemType.call,
        text: 'یادآور تماس هم‌زمان',
        createdAt: now,
        reminderAt: now.add(const Duration(hours: 1)),
        reminderKind: TimelineReminderKind.general,
      );
      final laterReminder = TimelineItem(
        id: 'projection-reminder-later',
        parentId: root.id,
        type: TimelineItemType.event,
        text: 'یادآور دورتر',
        createdAt: now,
        reminderAt: now.add(const Duration(days: 1)),
        reminderKind: TimelineReminderKind.general,
      );
      final repository = _MemoryTimelineRepository([
        root,
        completed,
        futureAction,
        tiedAction,
        laterAction,
        overdueAction,
        cancelledAction,
        reminder,
        tiedReminder,
        laterReminder,
      ]);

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
                idGenerator: () => 'projection-new',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              deleteTimelineItem: DeleteTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final activitiesTile = find
          .byKey(const PageStorageKey<String>('tracked-subject-activities'));
      final actionsTile = find.byKey(
        const PageStorageKey<String>('tracked-subject-next-actions'),
      );
      final remindersTile =
          find.byKey(const PageStorageKey<String>('tracked-subject-reminders'));
      expect(activitiesTile, findsOneWidget);
      expect(actionsTile, findsOneWidget);
      expect(remindersTile, findsOneWidget);
      expect(find.byKey(const Key('follow-up-projection-completed')),
          findsNothing);
      expect(find.byKey(const Key('follow-up-projection-future-action')),
          findsNothing);

      await tester.tap(actionsTile);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('follow-up-projection-future-action')),
          findsOneWidget);
      expect(find.byKey(const Key('follow-up-projection-overdue-action')),
          findsOneWidget);
      expect(find.byKey(const Key('follow-up-projection-cancelled-action')),
          findsOneWidget);
      expect(find.byKey(const Key('follow-up-projection-tied-action')),
          findsOneWidget);
      expect(find.byKey(const Key('follow-up-projection-later-action')),
          findsOneWidget);
      expect(find.byKey(const Key('follow-up-projection-completed')),
          findsNothing);
      expect(find.text('عقب‌افتاده'), findsOneWidget);
      expect(find.textContaining('تماس آینده'), findsNWidgets(2));
      expect(find.textContaining('جلسه هم‌زمان'), findsNWidgets(2));
      expect(
        find.byKey(const Key('tracked-subject-next-action')),
        findsOneWidget,
      );
      expect(find.text('یادآور مستقل'), findsOneWidget);
      expect(find.text('یادآور تماس هم‌زمان'), findsOneWidget);
      expect(find.text('یادآور دورتر'), findsNothing);

      await tester.tap(activitiesTile);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('follow-up-projection-completed')),
          findsOneWidget);
      expect(find.byKey(const Key('follow-up-projection-future-action')),
          findsOneWidget);

      await tester.scrollUntilVisible(
        remindersTile,
        160,
        scrollable: find
            .descendant(
              of: find.byType(TrackedSubjectDetail),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(remindersTile);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('follow-up-projection-reminder')),
          findsOneWidget);
      expect(find.byKey(const Key('follow-up-projection-reminder-tied')),
          findsOneWidget);
      expect(find.byKey(const Key('follow-up-projection-reminder-later')),
          findsOneWidget);
      expect(find.text('یادآور مستقل'), findsNWidgets(2));
      expect(find.text('یادآور تماس هم‌زمان'), findsNWidgets(2));
      expect(find.text('یادآور دورتر'), findsOneWidget);

      final plannedAt = futureAction.scheduledAt;
      await tester.tap(
        find.byKey(const Key('follow-up-actions-projection-future-action')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('انجام شد'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('next-action-completion-confirm')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('next-action-completion-confirm')),
      );
      await tester.pumpAndSettle();

      final saved = await repository.findById(futureAction.id);
      expect(saved, isNotNull);
      expect(saved!.id, futureAction.id);
      expect(saved.occurredAt, now.toUtc());
      expect(saved.scheduledAt, plannedAt);
      expect(saved.reminderAt, futureAction.reminderAt);
      expect(find.byKey(const Key('follow-up-projection-future-action')),
          findsOneWidget);
      expect(
        find.descendant(
          of: activitiesTile,
          matching: find.byKey(const Key('follow-up-projection-future-action')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: actionsTile,
          matching: find.byKey(const Key('follow-up-projection-future-action')),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
      'subject deletion confirms and removes subject with linked follow-ups',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final now = DateTime(2026, 12, 12, 10);
    final root = TimelineItem(
      id: 'delete-root',
      type: TimelineItemType.note,
      text: 'موضوع برای حذف',
      createdAt: now,
    );
    final followUp = TimelineItem(
      id: 'delete-follow-up',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'پیگیری وابسته',
      createdAt: now.add(const Duration(minutes: 5)),
    );
    final repository = _MemoryTimelineRepository([root, followUp]);
    var generatedId = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'new-root-${generatedId++}',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'new-follow-${generatedId++}',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            deleteTimelineItem: DeleteTimelineItem(repository: repository),
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tracked-subject-delete-root')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-card-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف موضوع').last);
    await tester.pumpAndSettle();

    expect(find.text('حذف کامل موضوع؟'), findsOneWidget);
    final warning = tester
        .widget<Text>(find.byKey(const Key('tracked-subject-delete-warning')));
    expect(warning.data, contains('پیگیری وابسته'));

    await tester.tap(find.byKey(const Key('tracked-subject-delete-confirm')));
    await tester.pumpAndSettle();

    expect(repository.items, isEmpty);
    expect(find.byKey(const Key('tracked-subject-delete-root')), findsNothing);
    expect(find.byKey(const Key('tracked-subject-delete')), findsNothing);
  });
  testWidgets(
    'both swipe directions require confirmation before completing a next action',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final now = DateTime(2026, 12, 31, 14, 0);
      final plannedAt = DateTime(2027, 1, 2, 10);
      final root = TimelineItem(
        id: 'swipe-root',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'آمادگی برای جراحی',
        createdAt: now.subtract(const Duration(days: 2)),
      );
      final action = TimelineItem(
        id: 'swipe-action',
        parentId: root.id,
        type: TimelineItemType.activity,
        text: 'تماس با پزشک',
        createdAt: now.subtract(const Duration(hours: 1)),
        scheduledAt: plannedAt,
        description: 'نتیجه اولیه',
      );
      final repository = _MemoryTimelineRepository([root, action]);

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

      final actionsTile = find.byKey(
        const PageStorageKey<String>('tracked-subject-next-actions'),
      );
      await tester.tap(actionsTile);
      await tester.pumpAndSettle();

      final swipe = find.byKey(const Key('next-action-swipe-swipe-action'));
      expect(swipe, findsOneWidget);

      await tester.fling(swipe, const Offset(-600, 0), 1200);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.byKey(const Key('next-action-completion-actual-at')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('next-action-completion-result')),
        findsOneWidget,
      );
      expect((await repository.findById(action.id))!.actualAt, isNull);

      await tester.tap(
        find.byKey(const Key('next-action-completion-cancel')),
      );
      await tester.pumpAndSettle();
      expect((await repository.findById(action.id))!.actualAt, isNull);
      expect(swipe, findsOneWidget);

      await tester.fling(swipe, const Offset(600, 0), 1200);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('next-action-completion-result')),
          matching: find.byType(EditableText),
        ),
        'تماس انجام شد؛ پاسخ دریافت شد',
      );
      await tester.tap(
        find.byKey(const Key('next-action-completion-confirm')),
      );
      await tester.pumpAndSettle();

      final updated = (await repository.findById(action.id))!;
      expect(updated.id, action.id);
      expect(updated.plannedAt, plannedAt);
      expect(updated.actualAt, now.toUtc());
      expect(updated.description, 'تماس انجام شد؛ پاسخ دریافت شد');
      expect(
        find.byKey(const Key('next-action-swipe-swipe-action')),
        findsNothing,
      );

      await tester.tap(
        find.byKey(const PageStorageKey<String>('tracked-subject-activities')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('follow-up-swipe-action')), findsOneWidget);
    },
  );
}
