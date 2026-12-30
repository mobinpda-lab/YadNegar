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
      Future<void> pumpUiTransition() async {
        print('[AddEntrySQLiteWidget] pumpUiTransition:start');
        // TrackedSubjectDetail owns a periodic relative-time refresh timer.
        // pumpAndSettle would keep advancing fake time until the periodic timer
        // fires forever; a bounded transition pump is deterministic here.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        print('[AddEntrySQLiteWidget] pumpUiTransition:done');
      }

      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      print('[AddEntrySQLiteWidget] temp-dir:start');
      final directory = await Directory.systemTemp.createTemp(
        'yadnegar-add-entry-widget-sqlite-',
      );
      print('[AddEntrySQLiteWidget] temp-dir:done');
      addTearDown(() => directory.delete(recursive: true));

      final databasePath = '${directory.path}/yadnegar.sqlite3';
      final legacyJsonFile = File('${directory.path}/timeline.json');
      SqliteTimelineRepository openRepository() => SqliteTimelineRepository(
            databasePath: databasePath,
            legacyJsonFile: legacyJsonFile,
            databaseFactory: databaseFactoryFfiNoIsolate,
          );

      var print('[AddEntrySQLiteWidget] reopen-repository:start');
      repository = openRepository();
      addTearDown(() => repository.close());
      print('[AddEntrySQLiteWidget] sqlite-initialize:start');
      await repository.initialize();
      print('[AddEntrySQLiteWidget] sqlite-initialize:done');

      final now = DateTime(2026, 12, 29, 10, 30);
      final subject = TimelineItem(
        id: 'sqlite-widget-add-entry-subject',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'موضوع آزمون رابط SQLite',
        createdAt: now.toUtc(),
      );
      print('[AddEntrySQLiteWidget] sqlite-upsert:start');
      await repository.upsert(subject);
      print('[AddEntrySQLiteWidget] sqlite-upsert:done');

      print('[AddEntrySQLiteWidget] pumpWidget:start');
      print('[AddEntrySQLiteWidget] pumpWidget:start');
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
      await pumpUiTransition();
      print('[AddEntrySQLiteWidget] after-pump-transition');

      print('[AddEntrySQLiteWidget] tap:start');
      print('[AddEntrySQLiteWidget] tap-add:start');
      await tester.tap(
        find.byKey(const Key('tracked-subject-add-follow-up')),
      );
      await pumpUiTransition();

      print('[AddEntrySQLiteWidget] chooser-visible');
      print('[AddEntrySQLiteWidget] chooser-visible');
      expect(find.text('انتخاب نوع ثبت'), findsOneWidget);
      print('[AddEntrySQLiteWidget] tap-note:start');
      await tester.tap(find.byKey(const Key('add-entry-choice-note')));
      await pumpUiTransition();

      print('[AddEntrySQLiteWidget] editor-visible');
      print('[AddEntrySQLiteWidget] editor-visible');
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byKey(const Key('follow-up-editor-confirm')), findsOneWidget);
      print('[AddEntrySQLiteWidget] tap-save:start');
      await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
      await pumpUiTransition();

      print('[AddEntrySQLiteWidget] find-created:start');
      print('[AddEntrySQLiteWidget] find-created:start');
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
      print('[AddEntrySQLiteWidget] dispose-widget:start');
      print('[AddEntrySQLiteWidget] dispose-widget:start');
      await tester.pumpWidget(const SizedBox.shrink());
      print('[AddEntrySQLiteWidget] dispose-widget:done');
      print('[AddEntrySQLiteWidget] dispose-widget:done');
      print('[AddEntrySQLiteWidget] sqlite-close:start');
      await repository.close();
      print('[AddEntrySQLiteWidget] sqlite-close:done');
      repository = openRepository();
      await repository.initialize();

      print('[AddEntrySQLiteWidget] find-reloaded:start');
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
