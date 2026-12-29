import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';

void main() {
  sqfliteFfiInit();

  test(
    'Add Entry child created by the use case persists through SQLite restart and backup restore',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'yadnegar-add-entry-sqlite-',
      );
      addTearDown(() => directory.delete(recursive: true));

      final databasePath = '${directory.path}/yadnegar.sqlite3';
      final legacyJsonFile = File('${directory.path}/timeline.json');
      SqliteTimelineRepository openRepository() => SqliteTimelineRepository(
            databasePath: databasePath,
            legacyJsonFile: legacyJsonFile,
            databaseFactory: databaseFactoryFfi,
          );

      var repository = openRepository();
      addTearDown(() => repository.close());
      await repository.initialize();
      print('ADD_ENTRY_TRACE: widget repository initialized');

      final now = DateTime(2026, 12, 29, 10, 30);
      final subject = TimelineItem(
        id: 'sqlite-add-entry-subject',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'موضوع آزمون SQLite',
        createdAt: now,
      );
      await repository.upsert(subject);

      final addFollowUp = AddTimelineFollowUp(
        repository: repository,
        clock: () => now,
        idGenerator: () => 'sqlite-add-entry-note',
      );
      final created = await addFollowUp.add(
        subject: subject,
        type: TimelineItemType.note,
        text: '',
      );

      expect(created.parentId, subject.id);
      expect(created.type, TimelineItemType.note);
      expect(created.reminderKind, TimelineReminderKind.standard);
      expect(created.text, 'یادداشت');
      expect(created.occurredAt, now.toUtc());

      final saved = await repository.findById(created.id);
      expect(saved, isNotNull);
      expect(saved!.parentId, subject.id);
      expect(saved.type, TimelineItemType.note);
      expect(saved.text, 'یادداشت');
      expect(saved.occurredAt, now.toUtc());
      expect(await legacyJsonFile.exists(), isFalse);

      await repository.close();
      repository = openRepository();
      await repository.initialize();
      final reloaded = await repository.findById(created.id);
      expect(reloaded, isNotNull);
      expect(reloaded!.parentId, subject.id);
      expect(reloaded.type, TimelineItemType.note);
      expect(reloaded.reminderKind, TimelineReminderKind.standard);
      expect(reloaded.text, 'یادداشت');
      expect(reloaded.occurredAt, now.toUtc());

      final backupBytes = await repository.readValidatedSnapshotBytes();
      final restoredRepository = SqliteTimelineRepository(
        databasePath: '${directory.path}/restored.sqlite3',
        legacyJsonFile: File('${directory.path}/restored-legacy.json'),
        databaseFactory: databaseFactoryFfi,
      );
      addTearDown(() => restoredRepository.close());
      await restoredRepository.initialize();
      await restoredRepository.restoreValidatedSnapshotBytes(backupBytes);

      final restored = await restoredRepository.findById(created.id);
      expect(restored, isNotNull);
      expect(restored!.parentId, subject.id);
      expect(restored.type, TimelineItemType.note);
      expect(restored.reminderKind, TimelineReminderKind.standard);
      expect(restored.text, 'یادداشت');
      expect(restored.occurredAt, now.toUtc());
    },
  );

  testWidgets(
    'Add Entry chooser and editor persist through the actual SQLite repository and restart',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final directory = await Directory.systemTemp.createTemp(
        'yadnegar-add-entry-widget-sqlite-',
      );
      addTearDown(() => directory.delete(recursive: true));

      final databasePath = '${directory.path}/yadnegar.sqlite3';
      final legacyJsonFile = File('${directory.path}/timeline.json');
      SqliteTimelineRepository openRepository() => SqliteTimelineRepository(
            databasePath: databasePath,
            legacyJsonFile: legacyJsonFile,
            databaseFactory: databaseFactoryFfi,
          );

      var repository = openRepository();
      addTearDown(() => repository.close());
      await repository.initialize();

      final now = DateTime(2026, 12, 29, 10, 30);
      final subject = TimelineItem(
        id: 'sqlite-widget-add-entry-subject',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'موضوع آزمون رابط SQLite',
        createdAt: now.toUtc(),
      );
      await repository.upsert(subject);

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
                idGenerator: () => 'sqlite-widget-add-entry-note',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle(timeout: const Duration(seconds: 5));
      print('ADD_ENTRY_TRACE: detail settled');

      await tester.tap(
        find.byKey(const Key('tracked-subject-add-follow-up')),
      );
      await tester.pumpAndSettle(timeout: const Duration(seconds: 5));
      print('ADD_ENTRY_TRACE: chooser settled');

      expect(find.text('انتخاب نوع ثبت'), findsOneWidget);
      await tester.tap(find.byKey(const Key('add-entry-choice-note')));
      await tester.pumpAndSettle(timeout: const Duration(seconds: 5));
      print('ADD_ENTRY_TRACE: editor settled');

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byKey(const Key('follow-up-editor-confirm')), findsOneWidget);
      await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
      await tester.pumpAndSettle(timeout: const Duration(seconds: 5));
      print('ADD_ENTRY_TRACE: confirm settled');

      final created = await repository.findById(
        'sqlite-widget-add-entry-note',
      );
      expect(created, isNotNull);
      expect(created!.parentId, subject.id);
      expect(created.type, TimelineItemType.note);
      expect(created.reminderKind, TimelineReminderKind.standard);
      expect(created.text, 'یادداشت');
      expect(created.occurredAt, now.toUtc());

      // Close the widget before closing its repository, then reopen the real
      // SQLite database to prove the user-driven flow survives process restart.
      print('ADD_ENTRY_TRACE: created record verified; closing widget');
      await tester.pumpWidget(const SizedBox.shrink());
      print('ADD_ENTRY_TRACE: widget closed; closing repository');
      await repository.close();
      print('ADD_ENTRY_TRACE: repository closed; reopening');
      repository = openRepository();
      await repository.initialize();
      print('ADD_ENTRY_TRACE: repository reopened');

      final reloaded = await repository.findById(
        'sqlite-widget-add-entry-note',
      );
      expect(reloaded, isNotNull);
      expect(reloaded!.parentId, subject.id);
      expect(reloaded.type, TimelineItemType.note);
      expect(reloaded.reminderKind, TimelineReminderKind.standard);
      expect(reloaded.text, 'یادداشت');
      expect(reloaded.occurredAt, now.toUtc());
      expect(await legacyJsonFile.exists(), isFalse);
    },
  );
}
