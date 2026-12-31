import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/manage_subject_checklist.dart';
import 'package:yadnegar/features/timeline/domain/timeline_checklist_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/subject_checklist_section.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';

void main() {
  late _MemoryChecklistRepository repository;
  late TimelineItem subject;

  setUp(() async {
    repository = _MemoryChecklistRepository();
    subject = TimelineItem(
      id: 'checklist-ui-subject',
      type: TimelineItemType.note,
      text: 'آماده‌سازی سفر',
      createdAt: DateTime.utc(2026, 12, 31, 8),
    );
    await repository.upsert(subject);
  });

  testWidgets(
    'adds, checks, edits and deletes checklist items in the subject section',
    (tester) async {
      final manager = ManageSubjectChecklist(
        repository: repository,
        clock: () => DateTime.utc(2026, 12, 31, 9),
        idGenerator: () => 'checklist-ui-item',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: SubjectChecklistSection(
                  subject: subject,
                  manageChecklist: manager,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('چک‌لیست کار'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('subject-checklist-add')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('subject-checklist-item-editor')),
        'گذرنامه را بررسی کن',
      );
      await tester.tap(find.byKey(const Key('subject-checklist-item-save')));
      await tester.pumpAndSettle();

      var items = await repository.listChecklistItems(subject.id);
      expect(items, hasLength(1));
      expect(items.single.text, 'گذرنامه را بررسی کن');
      expect(items.single.isCompleted, isFalse);

      await tester.tap(
        find.byKey(const Key('subject-checklist-check-checklist-ui-item')),
      );
      await tester.pumpAndSettle();
      items = await repository.listChecklistItems(subject.id);
      expect(items.single.isCompleted, isTrue);
      expect(items.single.completedAt, DateTime.utc(2026, 12, 31, 9));

      await tester.tap(
        find.byKey(const Key('subject-checklist-edit-checklist-ui-item')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('subject-checklist-item-editor')),
        'گذرنامه و مدارک را بررسی کن',
      );
      await tester.tap(find.byKey(const Key('subject-checklist-item-save')));
      await tester.pumpAndSettle();
      items = await repository.listChecklistItems(subject.id);
      expect(items.single.id, 'checklist-ui-item');
      expect(items.single.text, 'گذرنامه و مدارک را بررسی کن');
      expect(items.single.isCompleted, isTrue);

      await tester.tap(
        find.byKey(const Key('subject-checklist-delete-checklist-ui-item')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
      await tester.pumpAndSettle();
      expect(await repository.listChecklistItems(subject.id), isEmpty);
      expect(
        (await repository.listNewestFirst()).map((item) => item.id),
        [subject.id],
      );
    },
  );

  testWidgets(
    'TrackedSubjectDetail exposes generic checklist for ordinary subjects but not medication',
    (tester) async {
      await repository.createChecklistItem(
        TimelineChecklistItem(
          id: 'detail-checklist-item',
          subjectId: subject.id,
          text: 'بررسی نسخه نهایی',
          position: 0,
          createdAt: DateTime.utc(2026, 12, 31, 8, 5),
        ),
      );

      Future<void> pumpDetail(TimelineItem value) async {
        await repository.upsert(value);
        await tester.pumpWidget(
          MaterialApp(
            home: TrackedSubjectDetail(
              key: ValueKey<String>(value.id),
              subject: value,
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => DateTime.utc(2026, 12, 31, 9),
                idGenerator: () => 'detail-checklist-item-new',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpDetail(subject);
      expect(find.text('چک‌لیست کار'), findsOneWidget);
      expect(find.text('0 از 1 مورد انجام شده'), findsOneWidget);
      await tester.ensureVisible(find.text('چک‌لیست کار'));
      await tester.tap(find.text('چک‌لیست کار'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('subject-checklist-add')),
      );
      expect(find.byKey(const Key('subject-checklist-add')), findsOneWidget);

      final medication = TimelineItem(
        id: 'checklist-ui-medication',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: DateTime.utc(2026, 12, 31, 10),
        subjectType: TrackedSubjectType.medicationReminder,
      );
      await pumpDetail(medication);
      expect(find.text('چک‌لیست کار'), findsNothing);
      expect(find.byKey(const Key('subject-checklist-add')), findsNothing);
    },
  );
}

class _MemoryChecklistRepository implements ChecklistTimelineRepository {
  final Map<String, TimelineItem> _items = <String, TimelineItem>{};
  final List<TimelineChecklistItem> _checklistItems = <TimelineChecklistItem>[];

  @override
  Future<void> upsert(TimelineItem item) async {
    _items[item.id] = item;
  }

  @override
  Future<TimelineItem?> findById(String id) async => _items[id];

  @override
  Future<List<TimelineItem>> listNewestFirst() async {
    final items = _items.values.toList()
      ..sort((left, right) => right.createdAt.compareTo(left.createdAt));
    return List<TimelineItem>.unmodifiable(items);
  }

  @override
  Future<bool> deleteById(String id) async {
    final removed = _items.remove(id);
    if (removed == null) return false;
    _checklistItems.removeWhere((item) => item.subjectId == id);
    return true;
  }

  @override
  Future<List<TimelineChecklistItem>> listChecklistItems(
    String subjectId,
  ) async {
    final items =
        _checklistItems.where((item) => item.subjectId == subjectId).toList()
          ..sort((left, right) {
            final position = left.position.compareTo(right.position);
            if (position != 0) return position;
            final created = left.createdAt.compareTo(right.createdAt);
            return created != 0 ? created : left.id.compareTo(right.id);
          });
    return List<TimelineChecklistItem>.unmodifiable(items);
  }

  @override
  Future<TimelineChecklistItem> createChecklistItem(
    TimelineChecklistItem item,
  ) async {
    final subject = _items[item.subjectId];
    if (subject == null || !subject.isTrackedSubject) {
      throw ArgumentError.value(item.subjectId, 'item.subjectId');
    }
    if (subject.rootSubjectType == TrackedSubjectType.medicationReminder) {
      throw ArgumentError.value(item.subjectId, 'item.subjectId');
    }
    if (_checklistItems.any((candidate) => candidate.id == item.id)) {
      throw StateError('Checklist item ID already exists: ${item.id}');
    }
    final nextPosition = _checklistItems
            .where((candidate) => candidate.subjectId == item.subjectId)
            .fold<int>(
              -1,
              (current, candidate) =>
                  candidate.position > current ? candidate.position : current,
            ) +
        1;
    final created = item.copyWith(position: nextPosition);
    _checklistItems.add(created);
    return created;
  }

  @override
  Future<TimelineChecklistItem> updateChecklistItem(
    TimelineChecklistItem item,
  ) async {
    final index = _checklistItems.indexWhere(
      (candidate) => candidate.id == item.id,
    );
    if (index < 0) {
      throw StateError('Checklist item no longer exists: ${item.id}');
    }
    final previous = _checklistItems[index];
    if (previous.subjectId != item.subjectId ||
        previous.createdAt != item.createdAt) {
      throw const FormatException(
        'Checklist updates cannot change identity, owner or creation time.',
      );
    }
    _checklistItems[index] = item;
    return item;
  }

  @override
  Future<bool> setChecklistItemCompleted(
    String id, {
    required bool completed,
    DateTime? completedAt,
  }) async {
    final index = _checklistItems.indexWhere((item) => item.id == id);
    if (index < 0) return false;
    final current = _checklistItems[index];
    if (current.isCompleted == completed) return true;
    if (completed && completedAt == null) {
      throw ArgumentError.notNull('completedAt');
    }
    _checklistItems[index] = current.copyWith(
      isCompleted: completed,
      completedAt: completed ? completedAt!.toUtc() : null,
      clearCompletedAt: !completed,
    );
    return true;
  }

  @override
  Future<bool> deleteChecklistItem(String id) async {
    final before = _checklistItems.length;
    _checklistItems.removeWhere((item) => item.id == id);
    return _checklistItems.length != before;
  }

  @override
  Future<void> reorderChecklistItems(
    String subjectId,
    List<String> orderedIds,
  ) async {
    final current =
        _checklistItems.where((item) => item.subjectId == subjectId).toList();
    final expectedIds = current.map((item) => item.id).toSet();
    final receivedIds = orderedIds.toSet();
    if (receivedIds.length != orderedIds.length ||
        receivedIds.length != expectedIds.length ||
        !receivedIds.containsAll(expectedIds)) {
      throw const FormatException(
        'Checklist reorder must contain every current item exactly once.',
      );
    }
    for (var index = 0; index < orderedIds.length; index++) {
      final itemIndex = _checklistItems.indexWhere(
        (item) => item.id == orderedIds[index],
      );
      _checklistItems[itemIndex] =
          _checklistItems[itemIndex].copyWith(position: index);
    }
  }
}
