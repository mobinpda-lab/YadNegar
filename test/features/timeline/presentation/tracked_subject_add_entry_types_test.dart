import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';

class _FileBackedTimelineRepository implements TimelineRepository {
  _FileBackedTimelineRepository(this.tester, File file)
      : _delegate = JsonFileTimelineRepository(file);

  final WidgetTester tester;
  final JsonFileTimelineRepository _delegate;

  @override
  Future<bool> deleteById(String id) async =>
      await tester.runAsync(() => _delegate.deleteById(id)) ?? false;

  @override
  Future<TimelineItem?> findById(String id) async =>
      await tester.runAsync<TimelineItem?>(() => _delegate.findById(id));

  @override
  Future<List<TimelineItem>> listNewestFirst() async =>
      await tester.runAsync(() => _delegate.listNewestFirst()) ??
      const <TimelineItem>[];

  @override
  Future<void> upsert(TimelineItem item) async {
    await tester.runAsync(() => _delegate.upsert(item));
  }
}

class _RecordingReminderScheduler implements TimelineReminderScheduler {
  final List<String> scheduledIds = <String>[];
  final List<String> cancelledIds = <String>[];

  @override
  Future<TimelineReminderScheduleResult> schedule(TimelineItem item) async {
    scheduledIds.add(item.id);
    return TimelineReminderScheduleResult.scheduled;
  }

  @override
  Future<void> cancel(String timelineItemId) async {
    cancelledIds.add(timelineItemId);
  }

  @override
  Future<void> reconcile(Iterable<TimelineItem> items) async {}
}

void main() {
  testWidgets(
    'Add Entry persists each selected type and reopens it with the matching editor',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime(2026, 12, 8, 20, 30);
      final tempDirectory = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('yadnegar_add_entry_ui_'),
      ))!;
      addTearDown(() async {
        await tester.runAsync(() async {
          if (await tempDirectory.exists()) await tempDirectory.delete(recursive: true);
        });
      });
      final storageFile = File('${tempDirectory.path}/timeline.json');
      final repository = _FileBackedTimelineRepository(tester, storageFile);
      final subject = TimelineItem(
        id: 'subject-entry-types',
        type: TimelineItemType.activity,
        text: 'موضوع آزمایشی',
        createdAt: now,
      );
      await repository.upsert(subject);
      final scheduler = _RecordingReminderScheduler();
      var nextId = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectDetail(
              subject: subject,
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'entry-${nextId++}',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              deleteTimelineItem: DeleteTimelineItem(repository: repository),
              restoreTimelineItem: RestoreTimelineItem(repository: repository),
              reminderScheduler: scheduler,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      const cases = <({
        String choice,
        String formTitle,
        String dateLabel,
        String timeLabel,
        String defaultText,
        TimelineItemType type,
        TimelineReminderKind reminderKind,
      })>[
        (
          choice: 'note',
          formTitle: 'ثبت یادداشت',
          dateLabel: 'تاریخ ثبت',
          timeLabel: 'ساعت ثبت',
          defaultText: 'یادداشت',
          type: TimelineItemType.note,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'followUp',
          formTitle: 'ثبت پیگیری',
          dateLabel: 'تاریخ پیگیری',
          timeLabel: 'ساعت پیگیری',
          defaultText: 'پیگیری',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'reminder',
          formTitle: 'ثبت یادآور',
          dateLabel: 'تاریخ ثبت',
          timeLabel: 'ساعت ثبت',
          defaultText: 'یادآور',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.general,
        ),
        (
          choice: 'medicationReminder',
          formTitle: 'ثبت یادآور دارو',
          dateLabel: 'تاریخ ثبت',
          timeLabel: 'ساعت ثبت',
          defaultText: 'یادآور دارو',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.medicationConsumption,
        ),
        (
          choice: 'call',
          formTitle: 'ثبت تماس',
          dateLabel: 'تاریخ تماس',
          timeLabel: 'ساعت تماس',
          defaultText: 'تماس',
          type: TimelineItemType.call,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'event',
          formTitle: 'ثبت رویداد / جلسه',
          dateLabel: 'تاریخ رویداد',
          timeLabel: 'ساعت رویداد',
          defaultText: 'رویداد',
          type: TimelineItemType.event,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'idea',
          formTitle: 'ثبت ایده',
          dateLabel: 'تاریخ ثبت',
          timeLabel: 'ساعت ثبت',
          defaultText: 'ایده',
          type: TimelineItemType.idea,
          reminderKind: TimelineReminderKind.standard,
        ),
      ];

      for (final entryCase in cases) {
        await tester.tap(find.byKey(const Key('tracked-subject-add-follow-up')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(Key('add-entry-choice-${entryCase.choice}')),
        );
        await tester.pumpAndSettle();

        expect(find.text(entryCase.formTitle), findsOneWidget);
        expect(find.byKey(const Key('follow-up-date-field')), findsOneWidget);
        expect(find.byKey(const Key('follow-up-time-field')), findsOneWidget);
        expect(find.text(entryCase.dateLabel), findsOneWidget);
        expect(find.text(entryCase.timeLabel), findsOneWidget);

        if (entryCase.choice == 'medicationReminder') {
          await tester.enterText(
            find.byKey(const Key('medication-name')),
            'نمونه',
          );
          await tester.enterText(
            find.byKey(const Key('medication-amount')),
            '1',
          );
          await tester.enterText(
            find.byKey(const Key('medication-unit')),
            'قرص',
          );
          await tester.tap(find.byKey(const Key('medication-interval')));
          await tester.pumpAndSettle();
          await tester.tap(find.text('8 ساعت').last);
          await tester.pumpAndSettle();
        }

        if (entryCase.choice == 'reminder') {
          expect(find.text('ثبت یادآور'), findsOneWidget);
          expect(find.byKey(const Key('follow-up-reminder-kind-field')), findsNothing);
          expect(find.byKey(const Key('follow-up-status-field')), findsNothing);
          expect(
            find.textContaining('۱۴۰۵/۰۹/۱۷'),
            findsWidgets,
          );
        }

        await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
        await tester.pumpAndSettle();

        final saved = (await _FileBackedTimelineRepository(tester, storageFile).listNewestFirst()).singleWhere(
          (item) =>
              item.parentId == subject.id &&
              item.text == entryCase.defaultText &&
              item.type == entryCase.type &&
              item.reminderKind == entryCase.reminderKind,
        );
        final reopenedSaved = await _FileBackedTimelineRepository(tester, storageFile).findById(saved.id);
        expect(reopenedSaved, isNotNull);
        expect(reopenedSaved!.parentId, subject.id);
        expect(reopenedSaved.type, entryCase.type);
        expect(reopenedSaved.reminderKind, entryCase.reminderKind);
        expect(saved.occurredAt, now);
        expect(
          saved.reminderAt,
          entryCase.reminderKind == TimelineReminderKind.general ||
                  entryCase.reminderKind ==
                      TimelineReminderKind.medicationConsumption
              ? now
              : isNull,
        );

        await tester.tap(find.byKey(Key('follow-up-${saved.id}')));
        await tester.pumpAndSettle();
        expect(find.text('ویرایش ${entryCase.formTitle.substring(4)}'), findsOneWidget);
        expect(find.byKey(const Key('follow-up-editor-confirm')), findsOneWidget);

        if (entryCase.choice == 'reminder') {
          expect(find.byKey(const Key('follow-up-reminder-kind-field')), findsNothing);
          expect(find.byKey(const Key('follow-up-status-field')), findsNothing);
        }

        if (entryCase.choice == 'reminder' ||
            entryCase.choice == 'medicationReminder') {
          final clearReminderButton =
              find.byKey(const Key('follow-up-reminder-clear'));
          await tester.ensureVisible(clearReminderButton);
          await tester.pumpAndSettle();
          await tester.tap(clearReminderButton);
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<Text>(
                  find.byKey(const Key('follow-up-reminder-value')),
                )
                .data,
            'یادآوری تعیین نشده است',
          );
        }

        await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
        await tester.pumpAndSettle();

        final persisted = (await _FileBackedTimelineRepository(tester, storageFile).findById(saved.id))!;
        expect(persisted.type, entryCase.type);
        expect(persisted.reminderKind, entryCase.reminderKind);
        if (entryCase.choice == 'reminder' ||
            entryCase.choice == 'medicationReminder') {
          expect(persisted.reminderAt, isNull);
          expect(persisted.occurredAt, saved.occurredAt);
          expect(scheduler.cancelledIds, contains(saved.id));
        }
        if (entryCase.choice == 'medicationReminder') {
          expect(persisted.scheduledAt, saved.scheduledAt);
        }
      }

      final reminder = (await _FileBackedTimelineRepository(tester, storageFile).findById('entry-2'))!;
      await tester.tap(find.byKey(Key('follow-up-actions-${reminder.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('follow-up-delete-confirm')), findsOneWidget);
      await tester.tap(find.byKey(const Key('follow-up-delete-confirm')));
      await tester.pumpAndSettle();
      expect(await _FileBackedTimelineRepository(tester, storageFile).findById(reminder.id), isNull);
      expect(find.text('رکورد حذف شد.'), findsOneWidget);

      await tester.tap(find.text('بازگردانی'));
      await tester.pumpAndSettle();
      expect(await _FileBackedTimelineRepository(tester, storageFile).findById(reminder.id), isNotNull);
      expect(scheduler.cancelledIds, contains(reminder.id));
      // The reminder was scheduled once, then explicitly cleared during
      // editing. Undo restores the record without recreating its notification.
      expect(scheduler.scheduledIds.where((id) => id == reminder.id), hasLength(1));
      expect(scheduler.cancelledIds, contains(reminder.id));
    },
  );


  testWidgets(
    'editing a legacy entry with no occurredAt preserves the blank value and independent reminder',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime(2026, 12, 8, 20, 30);
      final reminderAt = now.add(const Duration(days: 1));
      final tempDirectory = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('yadnegar_legacy_entry_ui_'),
      ))!;
      addTearDown(() async {
        await tester.runAsync(() async {
          if (await tempDirectory.exists()) await tempDirectory.delete(recursive: true);
        });
      });
      final storageFile = File('${tempDirectory.path}/timeline.json');
      final repository = _FileBackedTimelineRepository(tester, storageFile);
      final subject = TimelineItem(
        id: 'subject-legacy-empty-date',
        type: TimelineItemType.activity,
        text: 'موضوع قدیمی',
        createdAt: now,
      );
      final legacyEntry = TimelineItem(
        id: 'legacy-empty-date',
        parentId: subject.id,
        type: TimelineItemType.activity,
        text: 'یادآور قدیمی',
        createdAt: now.subtract(const Duration(days: 4)),
        occurredAt: null,
        reminderAt: reminderAt,
        reminderKind: TimelineReminderKind.general,
      );
      await repository.upsert(subject);
      await repository.upsert(legacyEntry);
      final scheduler = _RecordingReminderScheduler();

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectDetail(
              subject: subject,
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => now,
                idGenerator: () => 'unused',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              deleteTimelineItem: DeleteTimelineItem(repository: repository),
              restoreTimelineItem: RestoreTimelineItem(repository: repository),
              reminderScheduler: scheduler,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('follow-up-legacy-empty-date')));
      await tester.pumpAndSettle();

      expect(find.text('بدون تاریخ'), findsOneWidget);
      expect(find.text('بدون ساعت'), findsOneWidget);
      expect(find.byKey(const Key('follow-up-reminder-clear')), findsOneWidget);

      final confirm = find.byKey(const Key('follow-up-editor-confirm'));
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      final persisted = (await _FileBackedTimelineRepository(tester, storageFile).findById(legacyEntry.id))!;
      expect(persisted.occurredAt, isNull);
      expect(persisted.reminderAt, reminderAt);
      expect(scheduler.scheduledIds, contains(legacyEntry.id));
      expect(scheduler.cancelledIds, isNot(contains(legacyEntry.id)));
    },
  );
}
