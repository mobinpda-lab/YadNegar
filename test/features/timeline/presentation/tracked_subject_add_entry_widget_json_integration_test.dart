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
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';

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
    'Add Entry UI writes all seven selected types to the real JSON file repository',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final directory = await Directory.systemTemp.createTemp(
        'yadnegar-add-entry-widget-json-',
      );
      addTearDown(() => directory.delete(recursive: true));

      final file = File('${directory.path}/timeline.json');
      final repository = JsonFileTimelineRepository(file);
      final now = DateTime(2026, 12, 9, 9, 15);
      final subject = TimelineItem(
        id: 'subject-widget-json',
        type: TimelineItemType.activity,
        text: 'موضوع ثبت واقعی',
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
                idGenerator: () => 'widget-json-entry-${nextId++}',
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
        String title,
        TimelineItemType type,
        TimelineReminderKind reminderKind,
      })>[
        (
          choice: 'note',
          title: 'یادداشت',
          type: TimelineItemType.note,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'followUp',
          title: 'پیگیری',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'reminder',
          title: 'یادآور',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.general,
        ),
        (
          choice: 'medicationReminder',
          title: 'یادآور دارو',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.medicationConsumption,
        ),
        (
          choice: 'call',
          title: 'تماس',
          type: TimelineItemType.call,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'event',
          title: 'رویداد',
          type: TimelineItemType.event,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          choice: 'idea',
          title: 'ایده',
          type: TimelineItemType.idea,
          reminderKind: TimelineReminderKind.standard,
        ),
      ];

      for (final entryCase in cases) {
        await tester.tap(
          find.byKey(const Key('tracked-subject-add-follow-up')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(Key('add-entry-choice-${entryCase.choice}')),
        );
        await tester.pumpAndSettle();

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

        await tester.tap(
          find.byKey(const Key('follow-up-editor-confirm')),
        );
        await tester.pumpAndSettle();

        final reopenedRepository = JsonFileTimelineRepository(file);
        final persistedItems = await reopenedRepository.listNewestFirst();
        final saved = persistedItems.singleWhere(
          (item) =>
              item.parentId == subject.id &&
              item.type == entryCase.type &&
              item.reminderKind == entryCase.reminderKind &&
              item.text == entryCase.title,
        );

        expect(saved.parentId, subject.id);
        expect(saved.type, entryCase.type);
        expect(saved.reminderKind, entryCase.reminderKind);
        expect(saved.occurredAt, now);

        final hasReminder =
            entryCase.reminderKind == TimelineReminderKind.general ||
            entryCase.reminderKind ==
                TimelineReminderKind.medicationConsumption;
        expect(saved.reminderAt, hasReminder ? now : isNull);

        if (entryCase.reminderKind ==
            TimelineReminderKind.medicationConsumption) {
          expect(saved.medicationName, 'نمونه');
          expect(saved.medicationAmount, 1);
          expect(saved.medicationUnit, 'قرص');
          expect(saved.medicationInterval, const Duration(hours: 8));
          expect(saved.scheduledAt, now);
        }
      }

      final afterRestart = await JsonFileTimelineRepository(file)
          .listNewestFirst();
      final savedEntries = afterRestart
          .where((item) => item.parentId == subject.id)
          .toList(growable: false);
      expect(savedEntries, hasLength(cases.length));
      expect(
        savedEntries.map((item) => item.type).toSet(),
        {
          TimelineItemType.note,
          TimelineItemType.activity,
          TimelineItemType.call,
          TimelineItemType.event,
          TimelineItemType.idea,
        },
      );
      expect(scheduler.scheduledIds, hasLength(2));
      expect(scheduler.cancelledIds, isEmpty);
    },
  );
}
