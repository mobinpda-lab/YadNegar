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
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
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

      final directory = (await tester.runAsync(
        () => Directory.systemTemp.createTemp(
          'yadnegar-add-entry-sqlite-widget-',
        ),
      ))!;
      addTearDown(() async {
        await tester.runAsync(() => directory.delete(recursive: true));
      });

      final databasePath = '${directory.path}/yadnegar.sqlite3';
      final legacyJsonFile = File('${directory.path}/timeline.json');
      SqliteTimelineRepository openRepository() => SqliteTimelineRepository(
            databasePath: databasePath,
            legacyJsonFile: legacyJsonFile,
            databaseFactory: databaseFactoryFfi,
          );

      var repository = openRepository();
      addTearDown(() async {
        await tester.runAsync(() => repository.close());
      });
      await tester.runAsync(() => repository.initialize());

      final now = DateTime(2026, 12, 29, 10, 30);
      final subject = TimelineItem(
        id: 'sqlite-add-entry-subject',
        type: TimelineItemType.activity,
        subjectType: TrackedSubjectType.followUp,
        text: 'موضوع آزمون SQLite',
        createdAt: now,
      );
      await tester.runAsync(() => repository.upsert(subject));

      final displayRepository = _MemoryTimelineRepository(subject);
      final sqliteWriter = _DeferredSqliteWriteRepository(tester, repository);
      final addFollowUp = AddTimelineFollowUp(
        repository: sqliteWriter,
        clock: () => now,
        idGenerator: () => 'sqlite-add-entry-note',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TrackedSubjectDetail(
              subject: subject,
              loadFollowUps:
                  LoadTimelineFollowUps(repository: displayRepository),
              addFollowUp: addFollowUp,
              editTimelineItem: EditTimelineItem(repository: displayRepository),
              deleteTimelineItem:
                  DeleteTimelineItem(repository: displayRepository),
              restoreTimelineItem:
                  RestoreTimelineItem(repository: displayRepository),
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
      await sqliteWriter.flush();

      final saved = await tester.runAsync<TimelineItem?>(
        () => repository.findById('sqlite-add-entry-note'),
      );
      expect(saved, isNotNull);
      expect(saved!.parentId, subject.id);
      expect(saved.type, TimelineItemType.note);
      expect(saved.reminderKind, TimelineReminderKind.standard);
      expect(saved.text, 'یادداشت');
      expect(saved.occurredAt, now.toUtc());
      expect(
        await tester.runAsync<bool>(() => legacyJsonFile.exists()),
        isFalse,
      );

      // Close the widget and the first repository to simulate a cold restart.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(() => repository.close());

      repository = openRepository();
      await tester.runAsync(() => repository.initialize());
      final reloaded = await tester.runAsync<TimelineItem?>(
        () => repository.findById('sqlite-add-entry-note'),
      );
      expect(reloaded, isNotNull);
      expect(reloaded!.parentId, subject.id);
      expect(reloaded.type, TimelineItemType.note);
      expect(reloaded.text, 'یادداشت');
      expect(reloaded.occurredAt, now.toUtc());

      final backupBytes = (await tester.runAsync<List<int>>(
        () => repository.readValidatedSnapshotBytes(),
      ))!;
      final restoredRepository = SqliteTimelineRepository(
        databasePath: '${directory.path}/restored.sqlite3',
        legacyJsonFile: File('${directory.path}/restored-legacy.json'),
        databaseFactory: databaseFactoryFfi,
      );
      addTearDown(() async {
        await tester.runAsync(() => restoredRepository.close());
      });
      await tester.runAsync(() => restoredRepository.initialize());
      await tester.runAsync(
        () => restoredRepository.restoreValidatedSnapshotBytes(backupBytes),
      );

      final restored = await tester.runAsync<TimelineItem?>(
        () => restoredRepository.findById('sqlite-add-entry-note'),
      );
      expect(restored, isNotNull);
      expect(restored!.parentId, subject.id);
      expect(restored.type, TimelineItemType.note);
      expect(restored.reminderKind, TimelineReminderKind.standard);
      expect(restored.text, 'یادداشت');
      expect(restored.occurredAt, now.toUtc());
    },
  );
}

class _MemoryTimelineRepository implements TimelineRepository {
  _MemoryTimelineRepository(TimelineItem root) : _items = [root];

  final List<TimelineItem> _items;

  @override
  Future<void> upsert(TimelineItem item) async {
    final index = _items.indexWhere((candidate) => candidate.id == item.id);
    if (index == -1) {
      _items.add(item);
    } else {
      _items[index] = item;
    }
  }

  @override
  Future<TimelineItem?> findById(String id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<TimelineItem>> listNewestFirst() async =>
      List<TimelineItem>.unmodifiable(_items);

  @override
  Future<bool> deleteById(String id) async {
    final before = _items.length;
    _items.removeWhere((item) => item.id == id);
    return _items.length != before;
  }
}
class _DeferredSqliteWriteRepository implements TimelineRepository {
  _DeferredSqliteWriteRepository(this.tester, this.delegate);

  final WidgetTester tester;
  final SqliteTimelineRepository delegate;
  Future<void>? _pendingWrite;

  @override
  Future<void> upsert(TimelineItem item) {
    final pending = tester.runAsync<void>(() => delegate.upsert(item));
    if (pending == null) {
      return Future<void>.error(
        StateError('SQLite write could not be scheduled by the widget test.'),
      );
    }
    _pendingWrite = pending;
    return Future<void>.value();
  }

  Future<void> flush() async {
    final pending = _pendingWrite;
    if (pending != null) await pending;
  }

  @override
  Future<TimelineItem?> findById(String id) => delegate.findById(id);

  @override
  Future<List<TimelineItem>> listNewestFirst() => delegate.listNewestFirst();

  @override
  Future<bool> deleteById(String id) => delegate.deleteById(id);
}
