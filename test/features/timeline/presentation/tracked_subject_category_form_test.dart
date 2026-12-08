import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_home.dart';

void main() {
  testWidgets('new subject can create and select a category inline', (tester) async {
    final directory = await Directory.systemTemp.createTemp('yadnegar-category-create-');
    addTearDown(() async => directory.delete(recursive: true));
    final repository = JsonFileTimelineRepository(File('${directory.path}/timeline.json'));
    var categorySequence = 0;
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'category-${categorySequence++}',
    );
    final now = DateTime(2026, 12, 8, 12);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectHome(
          quickCapture: QuickCapture(
            repository: repository,
            clock: () => now,
            idGenerator: () => 'subject-1',
          ),
          loadSubjects: LoadTrackedSubjects(repository: repository),
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => now,
            idGenerator: () => 'follow-up-1',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          manageTaxonomy: taxonomy,
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tracked-subject-add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tracked-subject-input')),
      'موضوع دسته‌دار',
    );
    await tester.tap(find.byKey(const Key('category-selection-create')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('category-inline-title')),
      'پیگیری مالی',
    );
    await tester.tap(find.byKey(const Key('category-inline-save')));
    await tester.pumpAndSettle();

    expect(find.text('پیگیری مالی'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tracked-subject-save')));
    await tester.pumpAndSettle();

    final saved = await repository.findById('subject-1');
    expect(saved, isNotNull);
    expect(saved!.categoryId, 'category-0');
    expect((await repository.listCategories()).single.title, 'پیگیری مالی');
  });

  testWidgets('editing a subject can change its existing category', (tester) async {
    final directory = await Directory.systemTemp.createTemp('yadnegar-category-edit-');
    addTearDown(() async => directory.delete(recursive: true));
    final repository = JsonFileTimelineRepository(File('${directory.path}/timeline.json'));
    var categorySequence = 0;
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'category-${categorySequence++}',
    );
    final first = await taxonomy.createCategory(
      title: 'دسته اول',
      colorValue: 0xFF5B4BDB,
    );
    final second = await taxonomy.createCategory(
      title: 'دسته دوم',
      colorValue: 0xFF3176D5,
    );
    final subject = TimelineItem(
      id: 'subject-edit',
      type: TimelineItemType.activity,
      text: 'موضوع قابل ویرایش',
      createdAt: DateTime(2026, 12, 8, 12),
      categoryId: first.id,
    );
    await repository.upsert(subject);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: subject,
          editTimelineItem: EditTimelineItem(repository: repository),
          manageTaxonomy: taxonomy,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('دسته دوم').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-edit-confirm')));
    await tester.pumpAndSettle();

    final updated = await repository.findById(subject.id);
    expect(updated, isNotNull);
    expect(updated!.categoryId, second.id);
  });
}
