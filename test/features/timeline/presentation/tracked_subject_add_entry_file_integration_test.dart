import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test(
    'Add Entry use cases persist all seven types through SQLite, including edit, delete and restore',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'yadnegar-add-entry-sqlite-integration-',
      );
      addTearDown(() => directory.delete(recursive: true));

      final databasePath = '${directory.path}/timeline.sqlite3';
      var repository = SqliteTimelineRepository(
        databasePath: databasePath,
        databaseFactory: databaseFactoryFfi,
      );
      await repository.initialize();
      addTearDown(() async => repository.close());
      final now = DateTime(2026, 12, 8, 20, 30);
      final subject = TimelineItem(
        id: 'subject-json-integration',
        type: TimelineItemType.activity,
        text: 'موضوع ذخیره‌سازی واقعی',
        createdAt: now,
      );
      await repository.upsert(subject);

      var nextId = 0;
      final add = AddTimelineFollowUp(
        repository: repository,
        clock: () => now,
        idGenerator: () => 'sqlite-entry-${nextId++}',
      );
      final edit = EditTimelineItem(repository: repository);
      final delete = DeleteTimelineItem(repository: repository);
      final restore = RestoreTimelineItem(repository: repository);

      const cases = <({
        String title,
        TimelineItemType type,
        TimelineReminderKind reminderKind,
      })>[
        (
          title: 'یادداشت',
          type: TimelineItemType.note,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          title: 'پیگیری',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          title: 'یادآور',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.general,
        ),
        (
          title: 'مصرف کردم',
          type: TimelineItemType.activity,
          reminderKind: TimelineReminderKind.medicationConsumption,
        ),
        (
          title: 'تماس',
          type: TimelineItemType.call,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          title: 'رویداد',
          type: TimelineItemType.event,
          reminderKind: TimelineReminderKind.standard,
        ),
        (
          title: 'ایده',
          type: TimelineItemType.idea,
          reminderKind: TimelineReminderKind.standard,
        ),
      ];

      final savedIds = <String>[];
      for (final entryCase in cases) {
        final isReminder =
            entryCase.reminderKind == TimelineReminderKind.general ||
                entryCase.reminderKind ==
                    TimelineReminderKind.medicationConsumption;
        final saved = await add.add(
          subject: subject,
          type: entryCase.type,
          reminderKind: entryCase.reminderKind,
          reminderAt: isReminder ? now : null,
          medicationName: entryCase.reminderKind ==
                  TimelineReminderKind.medicationConsumption
              ? 'نمونه'
              : null,
          medicationAmount: entryCase.reminderKind ==
                  TimelineReminderKind.medicationConsumption
              ? 1
              : null,
          medicationUnit: entryCase.reminderKind ==
                  TimelineReminderKind.medicationConsumption
              ? 'قرص'
              : null,
          medicationInterval: entryCase.reminderKind ==
                  TimelineReminderKind.medicationConsumption
              ? const Duration(hours: 8)
              : null,
          scheduledAt: entryCase.reminderKind ==
                  TimelineReminderKind.medicationConsumption
              ? now
              : null,
        );
        savedIds.add(saved.id);

        final persisted = await repository.findById(saved.id);
        expect(persisted, isNotNull);
        expect(persisted!.parentId, subject.id);
        expect(persisted.type, entryCase.type);
        expect(persisted.reminderKind, entryCase.reminderKind);
        expect(persisted.text, entryCase.title);
        expect(persisted.occurredAt, now.toUtc());
        expect(persisted.reminderAt, isReminder ? now : isNull);

        final updated = await edit.update(
          id: saved.id,
          text: '${entryCase.title} ویرایش‌شده',
          replaceOccurredAt: true,
          occurredAt: now,
          replaceReminderAt: true,
          reminderAt: isReminder ? now : null,
        );
        expect(updated.id, saved.id);
        expect(updated.type, entryCase.type);
        expect(updated.reminderKind, entryCase.reminderKind);

        final afterEdit = await repository.findById(saved.id);
        expect(afterEdit, isNotNull);
        expect(afterEdit!.parentId, subject.id);
        expect(afterEdit.type, entryCase.type);
        expect(afterEdit.reminderKind, entryCase.reminderKind);
        expect(afterEdit.text, '${entryCase.title} ویرایش‌شده');
        expect(afterEdit.occurredAt, now.toUtc());
        expect(afterEdit.reminderAt, isReminder ? now : isNull);
        if (entryCase.reminderKind ==
            TimelineReminderKind.medicationConsumption) {
          expect(afterEdit.medicationName, 'نمونه');
          expect(afterEdit.medicationAmount, 1);
          expect(afterEdit.medicationUnit, 'قرص');
          expect(afterEdit.medicationInterval, const Duration(hours: 8));
          expect(afterEdit.scheduledAt, now);
        }
      }

      // Close and reopen SQLite after all seven writes and edits.
      await repository.close();
      repository = SqliteTimelineRepository(
        databasePath: databasePath,
        databaseFactory: databaseFactoryFfi,
      );
      await repository.initialize();
      final afterRestart = await repository.listNewestFirst();
      expect(
        afterRestart.where((item) => item.parentId == subject.id),
        hasLength(cases.length),
      );
      expect(savedIds.toSet(), hasLength(cases.length));

      final note = afterRestart.singleWhere(
        (item) => item.type == TimelineItemType.note,
      );
      expect(await delete.delete(id: note.id), isTrue);
      expect(await repository.findById(note.id), isNull);

      expect(await restore.restore(note), isTrue);
      final restored = await repository.findById(note.id);
      expect(restored, isNotNull);
      expect(restored!.parentId, subject.id);
      expect(restored.type, TimelineItemType.note);
      expect(restored.text, 'یادداشت ویرایش‌شده');
    },
  );
}
