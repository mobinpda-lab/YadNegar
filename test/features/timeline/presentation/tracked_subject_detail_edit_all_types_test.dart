import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';

void main() {
  for (final scenario in <({String name, TimelineItemType itemType, TrackedSubjectType subjectType})>[
    (name: 'contact', itemType: TimelineItemType.call, subjectType: TrackedSubjectType.contact),
    (name: 'event', itemType: TimelineItemType.event, subjectType: TrackedSubjectType.eventMeeting),
  ]) {
    testWidgets('${scenario.name} subject can be edited from its detail page', (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final occurredAt = DateTime(2026, 12, 20, 10, 30);
      final original = TimelineItem(
        id: 'root-${scenario.name}',
        type: scenario.itemType,
        text: 'عنوان اولیه',
        subjectType: scenario.subjectType,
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

      final editAction = find.byKey(const Key('tracked-subject-edit'));
      expect(editAction, findsOneWidget);
      await tester.tap(editAction);
      await tester.pumpAndSettle();

      expect(find.text(scenario.name == 'contact' ? 'ویرایش تماس' : 'ویرایش رویداد'), findsOneWidget);
      expect(find.byKey(const Key('tracked-subject-edit-title')), findsOneWidget);
      expect(find.byKey(const Key('tracked-subject-edit-occurrence-input')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('tracked-subject-edit-title')),
        'عنوان اصلاح‌شده',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      final save = find.byKey(const Key('tracked-subject-edit-confirm'));
      await tester.scrollUntilVisible(
        save,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(save);
      await tester.pumpAndSettle();

      final saved = await repository.findById(original.id);
      expect(saved, isNotNull);
      expect(saved!.text, 'عنوان اصلاح‌شده');
      expect(saved.rootSubjectType, scenario.subjectType);
      expect(saved.occurredAt, occurredAt);
      expect(find.byKey(const Key('tracked-subject-detail-title')), findsOneWidget);
      expect(find.text('عنوان اصلاح‌شده'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

class _MemoryRepository implements TimelineRepository {
  _MemoryRepository(this.item);

  TimelineItem item;

  @override
  Future<bool> deleteById(String id) async => false;

  @override
  Future<TimelineItem?> findById(String id) async => item.id == id ? item : null;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => <TimelineItem>[item];

  @override
  Future<void> upsert(TimelineItem value) async {
    if (value.id == item.id) item = value;
  }
}
