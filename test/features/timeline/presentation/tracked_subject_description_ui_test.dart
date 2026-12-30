import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';

void main() {
  testWidgets(
      'detail keeps the subject title in the app bar without duplicating it in the summary',
      (tester) async {
    final subject = _subject(description: 'شرح کوتاه');
    final repository = _MemoryRepository(<TimelineItem>[subject]);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: subject,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => DateTime(2026, 8, 28, 12),
            idGenerator: () => 'follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
        find.byKey(const Key('tracked-subject-detail-title')), findsOneWidget);
    expect(find.text('پیگیری قرارداد'), findsOneWidget);
    expect(
        find.byKey(const Key('tracked-subject-description')), findsOneWidget);
  });

  testWidgets('detail renders tracked-task description', (tester) async {
    final subject = _subject(description: 'خلاصه قرارداد و نکات تماس بعدی');
    final repository = _MemoryRepository(<TimelineItem>[subject]);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: subject,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => DateTime(2026, 8, 28, 12),
            idGenerator: () => 'follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
        find.byKey(const Key('tracked-subject-description')), findsOneWidget);
    expect(find.text('خلاصه قرارداد و نکات تماس بعدی'), findsOneWidget);
  });

  testWidgets('edit screen exposes existing optional description',
      (tester) async {
    final subject = _subject(description: 'شرح قبلی');
    final repository = _MemoryRepository(<TimelineItem>[subject]);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: subject,
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );

    final descriptionRow = find.byKey(
      const Key('tracked-subject-edit-description'),
    );
    final descriptionValue = tester.widget<Semantics>(
      find.byKey(const Key('tracked-subject-edit-description-value')),
    );
    expect(descriptionValue.properties.label, 'توضیحات: شرح قبلی');

    await tester.tap(descriptionRow);
    await tester.pumpAndSettle();
    await tester.tap(find.text('انتخاب سفارشی').last);
    await tester.pumpAndSettle();
    final editor = find.byKey(
      const Key('tracked-subject-edit-description-dialog-input'),
    );
    expect(tester.widget<TextFormField>(editor).initialValue, 'شرح قبلی');
  });
  testWidgets('detail labels a missing Actual timestamp as Recorded time',
      (tester) async {
    final subject = _subject();
    final recordedAt = DateTime(2026, 8, 28, 12);
    final followUp = TimelineItem(
      id: 'recorded-only-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری بدون زمان وقوع',
      createdAt: recordedAt,
      occurredAt: null,
      followUpStatus: TimelineFollowUpStatus.resolved,
    );
    final repository = _MemoryRepository(<TimelineItem>[subject, followUp]);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: subject,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => recordedAt,
            idGenerator: () => 'new-follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          clock: () => recordedAt.add(const Duration(hours: 1)),
        ),
      ),
    );
    final activitiesController = ExpansibleController();
    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: subject,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => recordedAt,
            idGenerator: () => 'new-follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          activitiesExpansionController: activitiesController,
          clock: () => recordedAt.add(const Duration(hours: 1)),
        ),
      ),
    );
    activitiesController.expand();
    await tester.pumpAndSettle();
    expect(activitiesController.isExpanded, isTrue);

    final date = tester.widget<Text>(
      find.byKey(const Key('follow-up-date-time-recorded-only-follow-up')),
    );
    expect(date.data, startsWith('ثبت: '));
    final elapsed = tester.widget<Text>(
      find.byKey(const Key('follow-up-elapsed-recorded-only-follow-up')),
    );
    expect(elapsed.data, startsWith('از ثبت: '));
  });
}

TimelineItem _subject({String? description}) {
  return TimelineItem(
    id: 'subject',
    type: TimelineItemType.activity,
    text: 'پیگیری قرارداد',
    description: description,
    createdAt: DateTime(2026, 8, 28, 10),
  );
}

class _MemoryRepository implements TimelineRepository {
  _MemoryRepository(List<TimelineItem> items)
      : items = <TimelineItem>[...items];

  final List<TimelineItem> items;

  @override
  Future<bool> deleteById(String id) async {
    final before = items.length;
    items.removeWhere((item) => item.id == id);
    return items.length != before;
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
  Future<List<TimelineItem>> listNewestFirst() async =>
      <TimelineItem>[...items];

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
