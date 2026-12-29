import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  testWidgets(
    'Add Entry chooser persists selected child through SQLite, restart and backup restore',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final directory = await Directory.systemTemp.createTemp(
        'yadnegar-add-entry-sqlite-widget-',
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
      final editTimelineItem = EditTimelineItem(repository: repository);

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectDetail(
              subject: subject,
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: addFollowUp,
              editTimelineItem: editTimelineItem,
              deleteTimelineItem: DeleteTimelineItem(repository: repository),
              restoreTimelineItem: RestoreTimelineItem(repository: repository),
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('tracked-subject-add-follow-up')),
      );
      await tester.pumpAndSettle();

      expect(find.text('انتخاب نوع ثبت'), findsOneWidget);
      expect(find.byKey(const Key('add-entry-choice-note')), findsOneWidget);
      await tester.tap(find.byKey(const Key('add-entry-choice-note')));
      await tester.pumpAndSettle();

      expect(find.text('ثبت یادداشت'), findsOneWidget);
      expect(find.byKey(const Key('follow-up-editor-confirm')), findsOneWidget);
      await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
      await tester.pumpAndSettle();

      final saved = await repository.findById('sqlite-add-entry-note');
      expect(saved, isNotNull);
      expect(saved!.parentId, subject.id);
      expect(saved.type, TimelineItemType.note);
      expect(saved.reminderKind, TimelineReminderKind.standard);
      expect(saved.text, 'یادداشت');
      expect(saved.occurredAt, now.toUtc());
      expect(await legacyJsonFile.exists(), isFalse);

      // Close the widget and the first repository to simulate a cold restart.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await repository.close();

      repository = openRepository();
      await repository.initialize();
      final reloaded = await repository.findById('sqlite-add-entry-note');
      expect(reloaded, isNotNull);
      expect(reloaded!.parentId, subject.id);
      expect(reloaded.type, TimelineItemType.note);
      expect(reloaded.text, 'یادداشت');
      expect(reloaded.occurredAt, now.toUtc());

      final backupBytes = await repository.readValidatedSnapshotBytes();
      final restoredRepository = SqliteTimelineRepository(
        databasePath: '${directory.path}/restored.sqlite3',
        legacyJsonFile: File('${directory.path}/restored-legacy.json'),
        databaseFactory: databaseFactoryFfi,
      );
      addTearDown(restoredRepository.close);
      await restoredRepository.initialize();
      await restoredRepository.restoreValidatedSnapshotBytes(backupBytes);

      final restored =
          await restoredRepository.findById('sqlite-add-entry-note');
      expect(restored, isNotNull);
      expect(restored!.parentId, subject.id);
      expect(restored.type, TimelineItemType.note);
      expect(restored.reminderKind, TimelineReminderKind.standard);
      expect(restored.text, 'یادداشت');
      expect(restored.occurredAt, now.toUtc());
    },
  );
}
