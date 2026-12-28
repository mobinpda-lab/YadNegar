import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';

void main() {
  testWidgets('task edit shows, edits and clears next action in place',
      (tester) async {
    final original = TimelineItem(
      id: 'root-1',
      type: TimelineItemType.activity,
      text: 'کار امروز',
      createdAt: DateTime(2026, 8, 28),
      nextActionAt: DateTime(2026, 8, 29, 9, 30),
    );
    final repository = _MemoryRepository(original);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: original,
          editTimelineItem: EditTimelineItem(repository: repository),
          clock: () => DateTime(2026, 8, 28, 8),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final nextActionRow =
        find.byKey(const Key('tracked-subject-edit-next-action'));
    await tester.scrollUntilVisible(
      nextActionRow,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(nextActionRow, findsOneWidget);
    expect(find.textContaining('۱۴۰۵'), findsWidgets);
    expect(find.text('افزودن اقدام بعدی'), findsNothing);

    // Reopening a filled row exposes the same custom picker. Cancelling its
    // clock step must preserve the previously selected date and time.
    await tester.tap(nextActionRow);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('tracked-subject-edit-next-action-custom-picker')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('jalali-date-confirm')), findsOneWidget);
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('universal-time-picker-dialog')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('universal-time-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-cancel')));
    await tester.pumpAndSettle();
    expect(find.textContaining('۰۹:۳۰'), findsOneWidget);

    // Clear is independent from the contextual menu and returns the same
    // content slot to its action-first empty state.
    await tester.tap(find.byKey(const Key('tracked-subject-edit-next-action')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('tracked-subject-edit-next-action-custom-picker')),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('jalali-date-clear')));
    await tester.tap(find.byKey(const Key('jalali-date-clear')));
    await tester.pumpAndSettle();

    final emptyNextActionSemantics = tester.widget<Semantics>(
      find.byKey(const Key('tracked-subject-edit-next-action-value')),
    );
    expect(
      emptyNextActionSemantics.properties.label,
      'اقدام بعدی: افزودن اقدام بعدی',
    );
    expect(find.text('افزودن اقدام بعدی'), findsOneWidget);
    expect(find.byKey(const Key('tracked-subject-edit-next-action-clear')),
        findsNothing);

    final save = find.byKey(const Key('tracked-subject-edit-confirm'));
    await tester.drag(
      find.byKey(const Key('tracked-subject-edit-scroll')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(repository.item.nextActionAt, isNull);
    expect(repository.item.id, original.id);
    expect(repository.item.text, original.text);
  });

  testWidgets(
    'cancelling the custom picker after choosing a date keeps missing next action unset',
    (tester) async {
      final original = TimelineItem(
        id: 'root-empty-next-action',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'کار بدون اقدام بعدی',
        createdAt: DateTime(2026, 8, 28),
      );
      final repository = _MemoryRepository(original);

      await tester.pumpWidget(
        MaterialApp(
          home: TrackedSubjectEditScreen(
            subject: original,
            editTimelineItem: EditTimelineItem(repository: repository),
            clock: () => DateTime(2026, 8, 28, 8),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final nextActionRow =
          find.byKey(const Key('tracked-subject-edit-next-action'));
      await tester.scrollUntilVisible(
        nextActionRow,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(nextActionRow);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(
          const Key('tracked-subject-edit-next-action-custom-picker'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('jalali-date-confirm')), findsOneWidget);

      await tester.tap(find.byKey(const Key('jalali-date-confirm')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('universal-time-picker-dialog')),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byKey(const Key('universal-time-cancel')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('universal-time-cancel')));
      await tester.pumpAndSettle();

      final summary = tester.widget<Semantics>(
        find.byKey(const Key('tracked-subject-edit-next-action-value')),
      );
      expect(
        summary.properties.label,
        'اقدام بعدی: افزودن اقدام بعدی',
      );
      expect(find.text('افزودن اقدام بعدی'), findsOneWidget);
      expect(repository.item.nextActionAt, isNull);
      expect(tester.takeException(), isNull);
    },
  );
}

class _MemoryRepository implements TimelineRepository {
  _MemoryRepository(this.item);

  TimelineItem item;

  @override
  Future<bool> deleteById(String id) async => false;

  @override
  Future<TimelineItem?> findById(String id) async =>
      id == item.id ? item : null;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => <TimelineItem>[item];

  @override
  Future<void> upsert(TimelineItem value) async {
    item = value;
  }
}
