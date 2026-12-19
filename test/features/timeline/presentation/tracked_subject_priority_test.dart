import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_priority_badge.dart';
import 'package:yadnegar/theme/app_theme.dart';

void main() {
  testWidgets('edit persists the selected root subject priority', (tester) async {
    final subject = _subject();
    final repository = _MemoryRepository(subject);
    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: subject,
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final priority = find.byKey(const Key('tracked-subject-edit-priority'));
    await tester.scrollUntilVisible(
      priority,
      240,
      scrollable: find.descendant(
        of: find.byKey(const Key('tracked-subject-edit-scroll')),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.tap(priority);
    await tester.pumpAndSettle();
    await tester.tap(find.text('P2 — مهم و نزدیک').last);
    await tester.pumpAndSettle();

    final save = find.byKey(const Key('tracked-subject-edit-confirm'));
    await tester.scrollUntilVisible(
      save,
      240,
      scrollable: find.descendant(
        of: find.byKey(const Key('tracked-subject-edit-scroll')),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(repository.item.priority, TrackedSubjectPriority.p2);
    expect(repository.item.rootSubjectPriority, TrackedSubjectPriority.p2);
    expect(tester.takeException(), isNull);
  });


  testWidgets('medication edit hides priority while preserving legacy stored value', (tester) async {
    final medication = TimelineItem(
      id: 'medication-edit-priority',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: DateTime(2026, 12, 16, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      priority: TrackedSubjectPriority.p2,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.floatingFromLastConsumption,
    );
    final repository = _MemoryRepository(medication);
    await tester.pumpWidget(MaterialApp(
      home: TrackedSubjectEditScreen(
        subject: medication,
        editTimelineItem: EditTimelineItem(repository: repository),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-edit-priority')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('editing medication schedule fields clears legacy root priority', () async {
    final medicationRoot = TimelineItem(
      id: 'priority-medication-root',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: DateTime(2026, 12, 16, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      priority: TrackedSubjectPriority.p2,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.floatingFromLastConsumption,
    );
    final repository = _MemoryRepository(medicationRoot);

    final updated = await EditTimelineItem(repository: repository).update(
      id: medicationRoot.id,
      text: 'یادآور داروی ویرایش‌شده',
      replaceMedication: true,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 12),
      medicationScheduleMode: MedicationScheduleMode.floatingFromLastConsumption,
    );

    expect(updated.reminderKind, TimelineReminderKind.medicationConsumption);
    expect(updated.medicationInterval, const Duration(hours: 12));
    // Medication reminders are priority-free, including legacy records.
    // Editing schedule fields must not preserve stale P1-P4 metadata.
    expect(updated.priority, isNull);
    expect(updated.rootSubjectPriority, isNull);
  });

  test('waiting-for-response child state never owns or changes root priority', () async {
    final root = _subject(priority: TrackedSubjectPriority.p1);
    final child = TimelineItem(
      id: 'waiting-child',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'در انتظار پاسخ',
      createdAt: DateTime(2026, 12, 16, 9),
      reminderKind: TimelineReminderKind.standard,
      followUpStatus: TimelineFollowUpStatus.open,
    );
    final repository = _MemoryRepository(child);

    final updatedChild = await EditTimelineItem(repository: repository).update(
      id: child.id,
      text: child.text,
      replaceFollowUpStatus: true,
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
    );

    expect(updatedChild.isWaitingForResponse, isTrue);
    expect(updatedChild.rootSubjectPriority, isNull);
    expect(root.rootSubjectPriority, TrackedSubjectPriority.p1);
  });

  testWidgets('detail displays root priority using the shared badge', (tester) async {
    final subject = _subject(priority: TrackedSubjectPriority.p1);
    final repository = _MemoryRepository(subject);
    await tester.pumpWidget(
      MaterialApp(
        theme: YadNegarTheme.light(),
        home: TrackedSubjectDetail(
          subject: subject,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => DateTime(2026, 12, 16, 10),
            idGenerator: () => 'follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-priority-p1')), findsOneWidget);
    expect(find.text('P1 • فوری و بحرانی'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('medication detail does not display subject priority', (tester) async {
    final medication = TimelineItem(
      id: 'medication-detail-priority',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: DateTime(2026, 12, 16, 8),
      subjectType: TrackedSubjectType.medicationReminder,
      priority: TrackedSubjectPriority.p1,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      medicationScheduleMode: MedicationScheduleMode.floatingFromLastConsumption,
    );
    final repository = _MemoryRepository(medication);
    await tester.pumpWidget(MaterialApp(
      theme: YadNegarTheme.light(),
      home: TrackedSubjectDetail(
        subject: medication,
        loadFollowUps: LoadTimelineFollowUps(repository: repository),
        addFollowUp: AddTimelineFollowUp(
          repository: repository,
          clock: () => DateTime(2026, 12, 16, 10),
          idGenerator: () => 'medication-follow-up',
        ),
        editTimelineItem: EditTimelineItem(repository: repository),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-priority-p1')), findsNothing);
    expect(find.text('P1 • فوری و بحرانی'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared priority badge uses semantic colors in Light and Dark themes',
      (tester) async {
    for (final entry in <(ThemeData, Color)>[
      (YadNegarTheme.light(), YadNegarPriorityColors.light.p1),
      (YadNegarTheme.dark(), YadNegarPriorityColors.dark.p1),
    ]) {
      final isDark = entry.$1.brightness == Brightness.dark;
      await tester.pumpWidget(
        MaterialApp(
          theme: YadNegarTheme.light(),
          darkTheme: YadNegarTheme.dark(),
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          home: const Scaffold(
            body: Center(
              child: TrackedSubjectPriorityBadge(
                priority: TrackedSubjectPriority.p1,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final badgeWidget = tester.widget<DecoratedBox>(
        find.byKey(const Key('tracked-subject-priority-p1')),
      );
      final decoration = badgeWidget.decoration as BoxDecoration;
      expect(decoration.color, entry.$2.withValues(alpha: 0.10));
      expect(decoration.border!.top.color, entry.$2.withValues(alpha: 0.42));
    }
  });
}

TimelineItem _subject({TrackedSubjectPriority priority = TrackedSubjectPriority.p3}) {
  return TimelineItem(
    id: 'priority-root',
    type: TimelineItemType.activity,
    text: 'موضوع نمونه',
    createdAt: DateTime(2026, 12, 16, 9),
    subjectType: TrackedSubjectType.followUp,
    priority: priority,
  );
}

class _MemoryRepository implements TimelineRepository {
  _MemoryRepository(this.item);

  TimelineItem item;

  @override
  Future<bool> deleteById(String id) async => false;

  @override
  Future<TimelineItem?> findById(String id) async =>
      item.id == id ? item : null;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => <TimelineItem>[item];

  @override
  Future<void> upsert(TimelineItem value) async => item = value;
}
