import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';

class _WidgetAsyncFileRepository implements TimelineRepository {
  _WidgetAsyncFileRepository(this.tester, this.delegate);

  final WidgetTester tester;
  final JsonFileTimelineRepository delegate;

  @override
  Future<void> upsert(TimelineItem item) async {
    await tester.runAsync(() => delegate.upsert(item));
  }

  @override
  Future<TimelineItem?> findById(String id) async {
    return tester.runAsync(() => delegate.findById(id)).then((value) => value);
  }

  @override
  Future<List<TimelineItem>> listNewestFirst() async {
    return (await tester.runAsync(delegate.listNewestFirst))!;
  }

  @override
  Future<bool> deleteById(String id) async {
    return (await tester.runAsync(() => delegate.deleteById(id)))!;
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
    'Add Entry writes every selected type to JSON and preserves it after repository reopen and edit',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final directory = (await tester.runAsync(
        () => Directory.systemTemp.createTemp(
          'yadnegar-add-entry-integration-',
        ),
      ))!;
      addTearDown(() async {
        await tester.runAsync(() => directory.delete(recursive: true));
      });

      final file = File('${directory.path}/timeline.json');
      final diskRepository = JsonFileTimelineRepository(file);
      final repository = _WidgetAsyncFileRepository(tester, diskRepository);
      final now = DateTime(2026, 12, 8, 20, 30);
      final subject = TimelineItem(
        id: 'subject-file-integration',
        type: TimelineItemType.activity,
        text: 'موضوع ذخیره‌سازی واقعی',
        createdAt: now,
      );
      await tester.runAsync(() => diskRepository.upsert(subject));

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
                idGenerator: () => 'file-entry-${nextId++}',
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
        String defaultText,
        TimelineItemType type,
        TimelineReminderKind reminderKind,
      })>[
        (
          choice: 'note',
          formTitle: 'ثبت یادداشت',
          defaultText: 'یادداشت',
          type: TimelineItemType.note,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'followUp',
          formTitle: 'ثبت پیگیری',
          defaultText: 'پیگیری',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'reminder',
          formTitle: 'ثبت یادآور',
          defaultText: 'یادآور',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.general,
        ),
        (
          choice: 'medicationReminder',
          formTitle: 'ثبت یادآور دارو',
          defaultText: 'یادآور دارو',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.medicationConsumption,
        ),
        (
          choice: 'call',
          formTitle: 'ثبت تماس',
          defaultText: 'تماس',
          type: TimelineItemType.call,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'event',
          formTitle: 'ثبت رویداد / جلسه',
          defaultText: 'رویداد',
          type: TimelineItemType.event,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'idea',
          formTitle: 'ثبت ایده',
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

        await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
        await tester.pumpAndSettle();

        final saved = (await tester.runAsync(
          () => JsonFileTimelineRepository(file).listNewestFirst(),
        ))!
            .singleWhere(
          (item) =>
              item.parentId == subject.id &&
              item.text == entryCase.defaultText &&
              item.type == entryCase.type &&
              item.reminderKind == entryCase.reminderKind,
        );
        expect(saved.occurredAt, now);
        expect(saved.reminderAt, entryCase.reminderKind == TimelineReminderKind.general ||
                entryCase.reminderKind == TimelineReminderKind.medicationConsumption
            ? now
            : isNull);

        await tester.tap(find.byKey(Key('follow-up-${saved.id}')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('follow-up-title-input')),
          '${entryCase.defaultText} ویرایش‌شده',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
        await tester.pumpAndSettle();

        final reopened = JsonFileTimelineRepository(file);
        final persisted = (await tester.runAsync(
          () => reopened.findById(saved.id),
        ))!;
        expect(persisted, isNotNull);
        expect(persisted!.parentId, subject.id);
        expect(persisted.type, entryCase.type);
        expect(persisted.reminderKind, entryCase.reminderKind);
        expect(persisted.text, '${entryCase.defaultText} ویرایش‌شده');
        expect(persisted.occurredAt, now);
      }

      // Simulate closing the UI and reopening the app's repository from disk.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      final reopenedDiskRepository = JsonFileTimelineRepository(file);
      final reopenedRepository = _WidgetAsyncFileRepository(
        tester,
        reopenedDiskRepository,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectDetail(
              subject: subject,
              loadFollowUps: LoadTimelineFollowUps(
                repository: reopenedRepository,
              ),
              addFollowUp: AddTimelineFollowUp(
                repository: reopenedRepository,
                clock: () => now,
                idGenerator: () => 'file-entry-${nextId++}',
              ),
              editTimelineItem: EditTimelineItem(
                repository: reopenedRepository,
              ),
              deleteTimelineItem: DeleteTimelineItem(
                repository: reopenedRepository,
              ),
              restoreTimelineItem: RestoreTimelineItem(
                repository: reopenedRepository,
              ),
              reminderScheduler: scheduler,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final afterRestart = (await tester.runAsync(
        () => JsonFileTimelineRepository(file).listNewestFirst(),
      ))!;
      final persistedEntries = afterRestart
          .where((item) => item.parentId == subject.id)
          .toList(growable: false);
      expect(persistedEntries, hasLength(cases.length));
      for (final entryCase in cases) {
        expect(
          persistedEntries.where(
            (item) =>
                item.type == entryCase.type &&
                item.reminderKind == entryCase.reminderKind &&
                item.text == '${entryCase.defaultText} ویرایش‌شده',
          ),
          hasLength(1),
        );
      }

      final note = persistedEntries.singleWhere(
        (item) => item.type == TimelineItemType.note,
      );
      await tester.tap(find.byKey(Key('follow-up-actions-${note.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('follow-up-delete-confirm')), findsOneWidget);
      await tester.tap(find.byKey(const Key('follow-up-delete-confirm')));
      await tester.pumpAndSettle();
      expect(
        await tester.runAsync(
          () => JsonFileTimelineRepository(file).findById(note.id),
        ),
        isNull,
      );

      await tester.tap(find.text('بازگردانی'));
      await tester.pumpAndSettle();
      final restored = await tester.runAsync(
        () => JsonFileTimelineRepository(file).findById(note.id),
      );
      expect(restored, isNotNull);
      expect(restored!.type, TimelineItemType.note);
      expect(restored.parentId, subject.id);
      expect(restored.text, 'یادداشت ویرایش‌شده');
    },
  );
}
