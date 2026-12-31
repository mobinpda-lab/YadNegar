import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/manage_subject_checklist.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/subject_checklist_section.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory directory;
  late SqliteTimelineRepository repository;
  late TimelineItem subject;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('yadnegar-checklist-ui-');
    repository = SqliteTimelineRepository(
      databasePath: '${directory.path}/yadnegar.sqlite3',
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    subject = TimelineItem(
      id: 'checklist-ui-subject',
      type: TimelineItemType.note,
      text: 'آماده‌سازی سفر',
      createdAt: DateTime.utc(2026, 12, 31, 8),
    );
    await repository.upsert(subject);
  });

  tearDown(() async {
    await repository.close();
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  testWidgets(
    'adds, checks, edits and deletes checklist items in the subject section',
    (tester) async {
      final manager = ManageSubjectChecklist(
        repository: repository,
        clock: () => DateTime.utc(2026, 12, 31, 9),
        idGenerator: () => 'checklist-ui-item',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: SubjectChecklistSection(
                  subject: subject,
                  manageChecklist: manager,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('چک‌لیست کار'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('subject-checklist-add')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('subject-checklist-item-editor')),
        'گذرنامه را بررسی کن',
      );
      await tester.tap(find.byKey(const Key('subject-checklist-item-save')));
      await tester.pumpAndSettle();

      var items = await repository.listChecklistItems(subject.id);
      expect(items, hasLength(1));
      expect(items.single.text, 'گذرنامه را بررسی کن');
      expect(items.single.isCompleted, isFalse);

      await tester.tap(
        find.byKey(const Key('subject-checklist-check-checklist-ui-item')),
      );
      await tester.pumpAndSettle();
      items = await repository.listChecklistItems(subject.id);
      expect(items.single.isCompleted, isTrue);
      expect(items.single.completedAt, DateTime.utc(2026, 12, 31, 9));

      await tester.tap(
        find.byKey(const Key('subject-checklist-edit-checklist-ui-item')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('subject-checklist-item-editor')),
        'گذرنامه و مدارک را بررسی کن',
      );
      await tester.tap(find.byKey(const Key('subject-checklist-item-save')));
      await tester.pumpAndSettle();
      items = await repository.listChecklistItems(subject.id);
      expect(items.single.id, 'checklist-ui-item');
      expect(items.single.text, 'گذرنامه و مدارک را بررسی کن');
      expect(items.single.isCompleted, isTrue);

      await tester.tap(
        find.byKey(const Key('subject-checklist-delete-checklist-ui-item')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
      await tester.pumpAndSettle();
      expect(await repository.listChecklistItems(subject.id), isEmpty);
      expect(
        (await repository.listNewestFirst()).map((item) => item.id),
        [subject.id],
      );
    },
  );

  testWidgets(
    'TrackedSubjectDetail exposes generic checklist for ordinary subjects but not medication',
    (tester) async {
      Future<void> pumpDetail(TimelineItem value) async {
        await repository.upsert(value);
        await tester.pumpWidget(
          MaterialApp(
            home: TrackedSubjectDetail(
              subject: value,
              loadFollowUps: LoadTimelineFollowUps(repository: repository),
              addFollowUp: AddTimelineFollowUp(
                repository: repository,
                clock: () => DateTime.utc(2026, 12, 31, 9),
                idGenerator: () => 'detail-checklist-item',
              ),
              editTimelineItem: EditTimelineItem(repository: repository),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpDetail(subject);
      expect(find.text('چک‌لیست کار'), findsOneWidget);
      await tester.ensureVisible(find.text('چک‌لیست کار'));
      await tester.tap(find.text('چک‌لیست کار'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('subject-checklist-add')),
      );
      expect(find.byKey(const Key('subject-checklist-add')), findsOneWidget);

      final medication = TimelineItem(
        id: 'checklist-ui-medication',
        type: TimelineItemType.activity,
        text: 'دارو',
        createdAt: DateTime.utc(2026, 12, 31, 10),
        subjectType: TrackedSubjectType.medicationReminder,
      );
      await pumpDetail(medication);
      expect(find.text('چک‌لیست کار'), findsNothing);
      expect(find.byKey(const Key('subject-checklist-add')), findsNothing);
    },
  );
}
