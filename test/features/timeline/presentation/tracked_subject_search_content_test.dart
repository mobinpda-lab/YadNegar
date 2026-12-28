import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_home.dart';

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

void main() {
  testWidgets(
    'tracked-task search covers title description and follow-up text',
    (tester) async {
      final titleRoot = TimelineItem(
        id: 'title-root',
        type: TimelineItemType.call,
        text: 'تماس با علی',
        description: 'هماهنگی عادی',
        createdAt: DateTime(2026, 8, 26, 9),
      );
      final descriptionRoot = TimelineItem(
        id: 'description-root',
        type: TimelineItemType.activity,
        text: 'پرونده قرارداد',
        description: 'تحویل نسخه نهایی به مدیریت',
        createdAt: DateTime(2026, 8, 25, 9),
      );
      final followUpRoot = TimelineItem(
        id: 'follow-up-root',
        type: TimelineItemType.activity,
        text: 'امور مالی',
        createdAt: DateTime(2026, 8, 24, 9),
      );
      final followUp = TimelineItem(
        id: 'follow-up-child',
        parentId: followUpRoot.id,
        type: followUpRoot.type,
        text: 'صحبت با حسابدار درباره فاکتور',
        createdAt: DateTime(2026, 8, 28, 10),
      );
      final unrelatedRoot = TimelineItem(
        id: 'unrelated-root',
        type: TimelineItemType.note,
        text: 'خرید لوازم دفتر',
        createdAt: DateTime(2026, 8, 23, 9),
      );
      final archivedRoot = TimelineItem(
        id: 'archived-root',
        type: TimelineItemType.note,
        text: 'موضوع بایگانی‌شده',
        createdAt: DateTime(2026, 8, 22, 9),
      ).withArchiveState(DateTime(2026, 8, 28, 12));
      final archivedFollowUp = TimelineItem(
        id: 'archived-follow-up',
        parentId: archivedRoot.id,
        type: TimelineItemType.activity,
        text: 'یادداشت قدیمی بایگانی',
        createdAt: DateTime(2026, 8, 27, 9),
      );
      final repository = _MemoryTimelineRepository([
        titleRoot,
        descriptionRoot,
        followUpRoot,
        followUp,
        unrelatedRoot,
        archivedRoot,
        archivedFollowUp,
      ]);
      DateTime clock() => DateTime(2026, 8, 28, 14);

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectHome(
              quickCapture: QuickCapture(
                repository: repository,
                clock: clock,
                idGenerator: () => 'new-root',
              ),
              loadSubjects: LoadTrackedSubjects(repository: repository),
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: clock,
                idGenerator: () => 'new-follow-up',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              clock: clock,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final search = find.byKey(const Key('tracked-subject-search'));
      final homeList = find.byKey(const Key('tracked-subject-home-scroll'));
      expect(find.text('۴ موضوع'), findsOneWidget);
      // Subject-type filtering is intentionally available only in the hamburger menu.
      expect(
          find.byKey(const Key('tracked-subject-type-filter')), findsNothing);

      Future<void> expectVisibleResult(String query, Key key) async {
        await tester.enterText(search, query);
        await tester.pump();
        await tester.drag(homeList, const Offset(0, -520));
        await tester.pumpAndSettle();
        final result = find.byKey(key);
        expect(find.text('۱ موضوع'), findsOneWidget);
        expect(result, findsOneWidget);

        // Return Home to the top so the persistent search field is mounted
        // before the next query. Today Center makes the list tall enough for
        // lazy ListView children to be disposed when scrolled down.
        await tester.drag(homeList, const Offset(0, 520));
        await tester.pumpAndSettle();
        expect(search, findsOneWidget);
      }

      await expectVisibleResult('علی', const Key('tracked-subject-title-root'));
      expect(find.byKey(const Key('tracked-subject-description-root')),
          findsNothing);
      expect(find.byKey(const Key('tracked-subject-follow-up-root')),
          findsNothing);

      await expectVisibleResult(
          'نسخه نهایی', const Key('tracked-subject-description-root'));
      expect(find.byKey(const Key('tracked-subject-title-root')), findsNothing);
      expect(find.byKey(const Key('tracked-subject-unrelated-root')),
          findsNothing);

      await expectVisibleResult(
          'حسابدار', const Key('tracked-subject-follow-up-root'));
      expect(find.byKey(const Key('tracked-subject-description-root')),
          findsNothing);
      expect(find.byKey(const Key('tracked-subject-unrelated-root')),
          findsNothing);

      await expectVisibleResult(
          'بایگانی‌شده', const Key('tracked-subject-title-archived-root'));
      expect(
        find.byKey(const Key('tracked-subject-archived-label-archived-root')),
        findsOneWidget,
      );
      await expectVisibleResult(
          'یادداشت قدیمی', const Key('tracked-subject-title-archived-root'));

      await tester.tap(find.byKey(const Key('tracked-subject-search-clear')));
      await tester.pump();
      expect(find.text('۴ موضوع'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
      'subject type filter applies to root subjects and show-all clears every filter',
      (tester) async {
    final followUp = TimelineItem(
      id: 'filter-follow-up',
      type: TimelineItemType.activity,
      text: 'پیگیری قرارداد',
      createdAt: DateTime(2026, 12, 12, 9),
      subjectType: TrackedSubjectType.followUp,
    );
    final contact = TimelineItem(
      id: 'filter-contact',
      type: TimelineItemType.call,
      text: 'تماس با دفتر',
      createdAt: DateTime(2026, 12, 12, 10),
      subjectType: TrackedSubjectType.contact,
    );
    final repository = _MemoryTimelineRepository([followUp, contact]);
    DateTime clock() => DateTime(2026, 12, 12, 14);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TrackedSubjectHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: clock,
              idGenerator: () => 'unused-root',
            ),
            loadSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: clock,
              idGenerator: () => 'unused-follow-up',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: clock,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('۲ موضوع'), findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-type-filter')), findsNothing);

    await tester.tap(find.byKey(const Key('tracked-subject-menu')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('tracked-subject-type-filter-contact')),
      findsOneWidget,
    );
    final contactFilter =
        find.byKey(const Key('tracked-subject-type-filter-contact'));
    await tester.ensureVisible(contactFilter);
    await tester.pumpAndSettle();
    await tester.tap(contactFilter);
    await tester.pumpAndSettle();

    expect(find.text('۱ موضوع'), findsOneWidget);
    expect(
      find.byKey(const Key('tracked-subject-filter-contact')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tracked-subject-filter-follow-up')),
      findsNothing,
    );
    expect(find.text('عنوان تماس'), findsOneWidget);
    expect(find.text('عنوان موضوع'), findsNothing);

    await tester.tap(find.byKey(const Key('tracked-subject-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-filter-clear')));
    await tester.pumpAndSettle();

    expect(find.text('۲ موضوع'), findsOneWidget);
    expect(
      find.byKey(const Key('tracked-subject-filter-contact')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tracked-subject-filter-follow-up')),
      findsOneWidget,
    );
    expect(find.text('عنوان تماس'), findsOneWidget);
    expect(find.text('عنوان موضوع'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
