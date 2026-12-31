import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_screen.dart';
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
    final nextActionSemantics = tester.widget<Semantics>(
      find.byKey(const Key('tracked-subject-edit-next-action-value')),
    );
    expect(
      nextActionSemantics.properties.label,
      startsWith('تاریخ اقدام بعدی: '),
    );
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
    expect(find.text('پیشنهادهای سریع'), findsNothing);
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
      'تاریخ اقدام بعدی: افزودن تاریخ اقدام بعدی',
    );
    expect(find.text('افزودن تاریخ اقدام بعدی'), findsOneWidget);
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
      await tester
          .ensureVisible(find.byKey(const Key('universal-time-cancel')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('universal-time-cancel')));
      await tester.pumpAndSettle();

      final summary = tester.widget<Semantics>(
        find.byKey(const Key('tracked-subject-edit-next-action-value')),
      );
      expect(
        summary.properties.label,
        'تاریخ اقدام بعدی: افزودن تاریخ اقدام بعدی',
      );
      expect(find.text('افزودن تاریخ اقدام بعدی'), findsOneWidget);
      expect(repository.item.nextActionAt, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'independent reminder presets use the planned time without a root reminder field',
    (tester) async {
      final plannedAt = DateTime(2026, 8, 30, 10);
      final original = TimelineItem(
        id: 'contact-reminder-anchor',
        type: TimelineItemType.call,
        subjectType: TrackedSubjectType.contact,
        text: 'تماس برنامه‌ریزی‌شده',
        createdAt: DateTime(2026, 8, 28, 7),
        occurredAt: plannedAt,
        occurredAtHasTime: true,
      );
      final repository = _MemoryRepository(original);

      await tester.pumpWidget(
        MaterialApp(
          home: FollowUpEditorScreen(
            subject: original,
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => DateTime(2026, 8, 28, 8),
              idGenerator: () => 'independent-reminder-preset',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            initialEntryKind: TimelineEntryKind.followUp,
            initialLifecycle: TimelineEntryLifecycle.nextAction,
            initialReminderKind: TimelineReminderKind.general,
            initialScheduledAt: plannedAt,
            clock: () => DateTime(2026, 8, 28, 8),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final reminderRow = find.byKey(
        const Key('follow-up-reminder-pick'),
      );
      await tester.ensureVisible(reminderRow);
      await tester.pumpAndSettle();
      await tester.tap(reminderRow);
      await tester.pumpAndSettle();

      expect(find.text('هم‌زمان با موعد'), findsOneWidget);
      expect(find.text('۱۵ دقیقه قبل'), findsOneWidget);
      expect(find.text('۱ ساعت قبل'), findsOneWidget);
      expect(find.text('۱ روز قبل'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('event time uses the same state-morphing action row',
      (tester) async {
    final original = TimelineItem(
      id: 'event-1',
      type: TimelineItemType.event,
      subjectType: TrackedSubjectType.eventMeeting,
      text: 'جلسه',
      createdAt: DateTime(2026, 8, 28, 8),
      occurredAt: DateTime(2026, 8, 29, 10),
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

    final row = find.byKey(const Key('tracked-subject-edit-occurrence'));
    await tester.scrollUntilVisible(
      row,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(row, findsOneWidget);
    expect(find.text('افزودن زمان رویداد'), findsNothing);
    expect(find.textContaining('۱۴۰۵'), findsWidgets);
    expect(
      find.byKey(const Key('tracked-subject-edit-occurrence-clear')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tracked-subject-edit-occurrence-input')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const Key('tracked-subject-edit-occurrence-clear')),
    );
    await tester.pumpAndSettle();

    final emptyValue = tester.widget<Semantics>(
      find.byKey(const Key('tracked-subject-edit-occurrence-value')),
    );
    expect(
      emptyValue.properties.label,
      'زمان تماس / رویداد: افزودن زمان رویداد',
    );
    expect(find.text('افزودن زمان رویداد'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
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
