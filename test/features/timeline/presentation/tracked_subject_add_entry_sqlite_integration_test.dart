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
      SqliteTimelineRepository openRepository() => SqliteTimelineRepository(
            databasePath: databasePath,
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
        debugPrint('[AddEntrySQLiteWidget] pump:start');
        // TrackedSubjectDetail owns a periodic relative-time refresh timer.
        // pumpAndSettle would keep advancing fake time until the periodic timer
        // fires forever; a bounded transition pump is deterministic here.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        debugPrint('[AddEntrySQLiteWidget] pump:done');
      }

      debugPrint('[AddEntrySQLiteWidget] viewport:start');
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      debugPrint('[AddEntrySQLiteWidget] temp-dir:start');
      // testWidgets runs in a fake-async zone. File-system futures need the
      // real async event loop or createTemp never completes and the test
      // stalls before SQLite initialization.
      final directory = await tester.runAsync(
        () => Directory.systemTemp.createTemp(
          'yadnegar-add-entry-widget-sqlite-',
        ),
      );
      if (directory == null) {
        throw StateError('Could not create the SQLite widget-test directory.');
      }
      debugPrint('[AddEntrySQLiteWidget] temp-dir:done');
      addTearDown(() async {
        await tester.runAsync(() => directory.delete(recursive: true));
      });

      final databasePath = '${directory.path}/yadnegar.sqlite3';
      SqliteTimelineRepository openRepository() => SqliteTimelineRepository(
            databasePath: databasePath,
            databaseFactory: databaseFactoryFfiNoIsolate,
          );

      var repository = openRepository();
      addTearDown(() => repository.close());
      debugPrint('[AddEntrySQLiteWidget] sqlite-initialize:start');
      await tester.runAsync(repository.initialize);
      debugPrint('[AddEntrySQLiteWidget] sqlite-initialize:done');

      final now = DateTime(2026, 12, 29, 10, 30);
      final subject = TimelineItem(
        id: 'sqlite-widget-add-entry-subject',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'موضوع آزمون رابط SQLite',
        createdAt: now.toUtc(),
      );
      debugPrint('[AddEntrySQLiteWidget] sqlite-upsert:start');
      await tester.runAsync(() => repository.upsert(subject));
      debugPrint('[AddEntrySQLiteWidget] sqlite-upsert:done');

      debugPrint('[AddEntrySQLiteWidget] pumpWidget:start');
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
      debugPrint('[AddEntrySQLiteWidget] pumpWidget:done');
      await pumpUiTransition();

      debugPrint('[AddEntrySQLiteWidget] tap-add:start');
      await tester.tap(
        find.byKey(const Key('tracked-subject-add-follow-up')),
      );
      debugPrint('[AddEntrySQLiteWidget] tap-add:done');
      await pumpUiTransition();

      debugPrint('[AddEntrySQLiteWidget] shared-form-visible');
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(
        find.byKey(const Key('follow-up-entry-lifecycle-field')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('follow-up-entry-kind-field')),
        findsOneWidget,
      );
      debugPrint('[AddEntrySQLiteWidget] select-note:start');
      await tester.tap(find.byKey(const Key('follow-up-entry-kind-field')));
      await pumpUiTransition();
      await tester.tap(find.text('یادداشت').last);
      await pumpUiTransition();
      await tester.ensureVisible(
        find.byKey(const Key('follow-up-description-input')),
      );
      await tester.enterText(
        find.byKey(const Key('follow-up-description-input')),
        'شرح یادداشت SQLite',
      );

      expect(find.byKey(const Key('follow-up-editor-confirm')), findsOneWidget);
      debugPrint('[AddEntrySQLiteWidget] tap-save:start');
      await tester.tap(find.byKey(const Key('follow-up-editor-confirm')));
      debugPrint('[AddEntrySQLiteWidget] tap-save:done');
      await pumpUiTransition();

      debugPrint('[AddEntrySQLiteWidget] find-created:start');
      final created = await tester.runAsync(() => repository.findById(
            'sqlite-widget-add-entry-note',
          ));
      debugPrint('[AddEntrySQLiteWidget] find-created:done');
      expect(created, isNotNull);
      expect(created!.parentId, subject.id);
      expect(created.type, TimelineItemType.note);
      expect(created.reminderKind, TimelineReminderKind.standard);
      expect(created.text, 'یادداشت');
      expect(created.description, 'شرح یادداشت SQLite');
      expect(created.effectiveEntryKind, TimelineEntryKind.note);
      expect(created.occurredAt, now.toUtc());
      expect(created.occurredAtHasTime, isTrue);
      expect(created.scheduledAt, isNull);

      // Close the widget before closing its repository, then reopen the real
      // SQLite database to prove the user-driven flow survives process restart.
      debugPrint('[AddEntrySQLiteWidget] dispose-widget:start');
      await tester.pumpWidget(const SizedBox.shrink());
      debugPrint('[AddEntrySQLiteWidget] dispose-widget:done');
      debugPrint('[AddEntrySQLiteWidget] sqlite-close:start');
      await tester.runAsync(repository.close);
      debugPrint('[AddEntrySQLiteWidget] sqlite-close:done');
      repository = openRepository();
      debugPrint('[AddEntrySQLiteWidget] sqlite-reopen:start');
      await tester.runAsync(repository.initialize);
      debugPrint('[AddEntrySQLiteWidget] sqlite-reopen:done');

      debugPrint('[AddEntrySQLiteWidget] find-reloaded:start');
      final reloaded = await tester.runAsync(() => repository.findById(
            'sqlite-widget-add-entry-note',
          ));
      debugPrint('[AddEntrySQLiteWidget] find-reloaded:done');
      expect(reloaded, isNotNull);
      expect(reloaded!.parentId, subject.id);
      expect(reloaded.type, TimelineItemType.note);
      expect(reloaded.reminderKind, TimelineReminderKind.standard);
      expect(reloaded.text, 'یادداشت');
      expect(reloaded.occurredAt, DateTime(now.year, now.month, now.day));
      expect(reloaded.occurredAtHasTime, isFalse);
    },
  );
}
