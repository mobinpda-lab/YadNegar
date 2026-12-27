import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_archive_screen.dart';

void main() {
  testWidgets('restores an archived subject and re-schedules its reminders',
      (tester) async {
    final archivedAt = DateTime(2026, 12, 27, 9);
    final subject = TimelineItem(
      id: 'archived-subject',
      type: TimelineItemType.activity,
      text: 'موضوع بایگانی‌شده',
      createdAt: DateTime(2026, 12, 26),
      subjectType: TrackedSubjectType.reminder,
      reminderAt: DateTime(2026, 12, 28, 8),
      archivedAt: archivedAt,
    );
    final followUp = TimelineItem(
      id: 'archived-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری دارای یادآور',
      createdAt: DateTime(2026, 12, 26, 10),
      reminderAt: DateTime(2026, 12, 28, 9),
    );
    final repository = _ArchiveRepository([subject, followUp]);
    final scheduler = _RecordingReminderScheduler();

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectArchiveScreen(
          loadSubjects: LoadTrackedSubjects(repository: repository),
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          reminderScheduler: scheduler,
          dateTimeFormatter: const PersianDateTimeFormatter(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('موضوع بایگانی‌شده'), findsOneWidget);
    expect(find.textContaining('بایگانی‌شده در'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('tracked-subject-restore-archived-subject')),
    );
    await tester.pumpAndSettle();

    expect(repository.items.first.isArchived, isFalse);
    expect(await repository.listArchivedSubjects(), isEmpty);
    expect(
      scheduler.scheduledIds,
      containsAll(<String>[subject.id, followUp.id]),
    );
    expect(find.text('موضوع به فهرست فعال بازگردانده شد.'), findsOneWidget);
  });
}

class _ArchiveRepository
    implements TimelineRepository, ArchivableTimelineRepository {
  _ArchiveRepository(this.items);

  final List<TimelineItem> items;

  @override
  Future<bool> archiveSubject(String id, DateTime archivedAt) async {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0 ||
        !items[index].isTrackedSubject ||
        items[index].isArchived) {
      return false;
    }
    items[index] = items[index].withArchiveState(archivedAt);
    return true;
  }

  @override
  Future<bool> restoreSubject(String id) async {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0 || !items[index].isArchived) return false;
    items[index] = items[index].withArchiveState(null);
    return true;
  }

  @override
  Future<List<TimelineItem>> listArchivedSubjects() async =>
      items.where((item) => item.isArchived).toList(growable: false);

  @override
  Future<bool> deleteById(String id) async => false;

  @override
  Future<TimelineItem?> findById(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<TimelineItem>> listNewestFirst() async =>
      List<TimelineItem>.of(items);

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

class _RecordingReminderScheduler implements TimelineReminderScheduler {
  final List<String> scheduledIds = <String>[];

  @override
  Future<TimelineReminderScheduleResult> schedule(TimelineItem item) async {
    scheduledIds.add(item.id);
    return TimelineReminderScheduleResult.scheduled;
  }

  @override
  Future<void> cancel(String timelineItemId) async {}

  @override
  Future<void> reconcile(Iterable<TimelineItem> items) async {}
}
Formatted 1 file (1 changed) in 0.17 seconds.
