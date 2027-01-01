import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/application/manage_projects.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/domain/project_repository.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';
import 'package:yadnegar/features/timeline/presentation/category_selection_field.dart';
import 'package:yadnegar/features/timeline/presentation/tag_selection_field.dart';
import 'package:yadnegar/features/timeline/presentation/project_scope.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_home.dart';

class _MemoryProjectRepository implements ProjectRepository {
  final List<YadNegarProject> projects = <YadNegarProject>[];

  @override
  Future<List<YadNegarProject>> listProjects() async =>
      List<YadNegarProject>.of(projects);

  @override
  Future<YadNegarProject?> findProjectById(String id) async {
    for (final project in projects) {
      if (project.id == id) return project;
    }
    return null;
  }

  @override
  Future<void> upsertProject(YadNegarProject project) async {
    final index = projects.indexWhere((item) => item.id == project.id);
    if (index == -1) {
      projects.add(project);
    } else {
      projects[index] = project;
    }
  }

  @override
  Future<bool> deleteProjectById(String id) async {
    final before = projects.length;
    projects.removeWhere((item) => item.id == id);
    return projects.length != before;
  }
}

class _MemoryTimelineRepository
    implements TimelineRepository, TaxonomyRepository {
  final List<TimelineItem> items = <TimelineItem>[];
  final List<YadNegarCategory> categories = <YadNegarCategory>[];
  final List<YadNegarTag> tags = <YadNegarTag>[];

  @override
  Future<void> upsert(TimelineItem item) async {
    final index = items.indexWhere((candidate) => candidate.id == item.id);
    if (index == -1) {
      items.add(item);
    } else {
      items[index] = item;
    }
  }

  @override
  Future<TimelineItem?> findById(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<TimelineItem>> listNewestFirst() async {
    final result = List<TimelineItem>.of(items)
      ..sort((left, right) => right.timelineAt.compareTo(left.timelineAt));
    return result;
  }

  @override
  Future<bool> deleteById(String id) async {
    final before = items.length;
    items.removeWhere((item) => item.id == id);
    return items.length != before;
  }

  @override
  Future<List<YadNegarCategory>> listCategories() async =>
      List<YadNegarCategory>.of(categories);

  @override
  Future<List<YadNegarTag>> listTags() async => List<YadNegarTag>.of(tags);

  @override
  Future<YadNegarCategory?> findCategoryById(String id) async {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  @override
  Future<YadNegarTag?> findTagById(String id) async {
    for (final tag in tags) {
      if (tag.id == id) return tag;
    }
    return null;
  }

  @override
  Future<void> upsertCategory(YadNegarCategory category) async {
    final index = categories.indexWhere((item) => item.id == category.id);
    if (index == -1) {
      categories.add(category);
    } else {
      categories[index] = category;
    }
  }

  @override
  Future<void> upsertTag(YadNegarTag tag) async {
    final index = tags.indexWhere((item) => item.id == tag.id);
    if (index == -1) {
      tags.add(tag);
    } else {
      tags[index] = tag;
    }
  }

  @override
  Future<bool> deleteCategoryById(String id) async {
    final before = categories.length;
    categories.removeWhere((item) => item.id == id);
    return categories.length != before;
  }

  @override
  Future<bool> deleteTagById(String id) async {
    final before = tags.length;
    tags.removeWhere((item) => item.id == id);
    return tags.length != before;
  }
}

class _FailingTaxonomyRepository extends _MemoryTimelineRepository {
  bool failCategories = true;
  bool failTags = true;

  @override
  Future<List<YadNegarCategory>> listCategories() async {
    if (failCategories) throw StateError('category storage unavailable');
    return super.listCategories();
  }

  @override
  Future<List<YadNegarTag>> listTags() async {
    if (failTags) throw StateError('tag storage unavailable');
    return super.listTags();
  }
}

void main() {
  testWidgets('category selector exposes load failure and retries successfully',
      (tester) async {
    final repository = _FailingTaxonomyRepository();
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'category-retry',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategorySelectionField(
            manageTaxonomy: taxonomy,
            value: null,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('بارگذاری دسته‌بندی‌ها ناموفق بود.'), findsOneWidget);
    final retry = find.byKey(const Key('category-selection-retry'));
    expect(retry, findsOneWidget);

    repository.failCategories = false;
    await tester.tap(retry);
    await tester.pumpAndSettle();

    expect(find.text('بارگذاری دسته‌بندی‌ها ناموفق بود.'), findsNothing);
    expect(find.byKey(const Key('category-selection-value')), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String?>), findsNothing);
  });

  testWidgets(
      'tag selector distinguishes load failure from an empty list and retries',
      (tester) async {
    final repository = _FailingTaxonomyRepository();
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'tag-retry',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TagSelectionField(
            manageTaxonomy: taxonomy,
            selectedIds: const <String>[],
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('بارگذاری برچسب‌ها ناموفق بود.'), findsOneWidget);
    expect(find.text('هنوز برچسبی ثبت نشده است.'), findsNothing);
    final retry = find.byKey(const Key('tag-selection-retry'));
    expect(retry, findsOneWidget);

    repository.failTags = false;
    await tester.tap(retry);
    await tester.pumpAndSettle();

    expect(find.text('بارگذاری برچسب‌ها ناموفق بود.'), findsNothing);
    expect(find.text('هنوز برچسبی ثبت نشده است.'), findsOneWidget);
  });

  testWidgets('plain Home create does not expose or assign a category',
      (tester) async {
    final repository = _MemoryTimelineRepository();
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'category-0',
    );
    final now = DateTime(2026, 12, 8, 12);
    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectHome(
          quickCapture: QuickCapture(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'subject-1'),
          loadSubjects: LoadTrackedSubjects(repository: repository),
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => now,
              idGenerator: () => 'follow-up-1'),
          editTimelineItem: EditTimelineItem(repository: repository),
          manageTaxonomy: taxonomy,
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-add')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('tracked-subject-category-field')), findsNothing);
    await tester.tap(
      find.byKey(const Key('tracked-subject-create-title-menu')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان موضوع').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tracked-subject-input')),
      'موضوع ساده',
    );
    await tester.tap(
      find.byKey(const Key('tracked-subject-input-confirm')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracked-subject-save')));
    await tester.pumpAndSettle();
    final saved = await repository.findById('subject-1');
    expect(saved, isNotNull);
    expect(saved!.categoryId, isNull);
    expect(await repository.listCategories(), isEmpty);
  });

  testWidgets('subject detail displays its assigned category', (tester) async {
    final repository = _MemoryTimelineRepository();
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'category-0',
    );
    final category = await taxonomy.createCategory(
      title: 'پیگیری مالی',
      colorValue: 0xFF5B4BDB,
    );
    final subject = TimelineItem(
      id: 'subject-detail-category',
      type: TimelineItemType.activity,
      text: 'موضوع دسته‌دار',
      createdAt: DateTime(2026, 12, 8, 12),
      categoryId: category.id,
    );
    await repository.upsert(subject);

    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectDetail(
          subject: subject,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => DateTime(2026, 12, 8, 12),
            idGenerator: () => 'follow-up-1',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          manageTaxonomy: taxonomy,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('tracked-subject-detail-category')),
      findsOneWidget,
    );
    expect(find.text('پیگیری مالی'), findsOneWidget);
  });

  testWidgets('subject detail renders metadata in grouped State-Morphing rows',
      (tester) async {
    final repository = _MemoryTimelineRepository();
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'taxonomy-id',
    );
    final category = await taxonomy.createCategory(
      title: 'سلامت',
      colorValue: 0xFF5B4BDB,
    );
    final tag = await taxonomy.createTag(
      title: 'مهم',
      colorValue: 0xFF3176D5,
    );
    final projectRepository = _MemoryProjectRepository();
    final projects = ManageProjects(
      projectRepository: projectRepository,
      timelineRepository: repository,
      idGenerator: () => 'project-health',
    );
    final project = await projects.create(
      title: 'برنامه سلامت',
      colorValue: 0xFF3176D5,
    );
    final subject = TimelineItem(
      id: 'subject-detail-all-metadata',
      type: TimelineItemType.activity,
      text: 'مصرف دارو',
      createdAt: DateTime(2026, 12, 8, 12),
      subjectType: TrackedSubjectType.medicationReminder,
      projectId: project.id,
      categoryId: category.id,
      tagIds: [tag.id],
      reminderAt: DateTime(2026, 12, 9, 8),
      reminderRecurrence: TimelineReminderRecurrence.daily,
      medicationName: 'ویتامین',
      medicationAmount: 2,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    await repository.upsert(subject);

    await tester.pumpWidget(
      ProjectScope(
        manageProjects: projects,
        child: MaterialApp(
          home: TrackedSubjectDetail(
            subject: subject,
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: () => DateTime(2026, 12, 8, 12),
              idGenerator: () => 'follow-up-1',
            ),
            editTimelineItem: EditTimelineItem(repository: repository),
            manageTaxonomy: taxonomy,
            clock: () => DateTime(2026, 12, 8, 12),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final metadataKeys = [
      const Key('tracked-subject-detail-project'),
      const Key('tracked-subject-detail-category'),
      const Key('tracked-subject-detail-tags'),
      const Key('tracked-subject-reminder-value'),
    ];
    final metadataGroup = find.byKey(
      const Key('tracked-subject-metadata-group'),
    );
    expect(metadataGroup, findsOneWidget);
    for (final key in metadataKeys) {
      final row = find.byKey(key);
      expect(row, findsOneWidget);
      expect(
        find.ancestor(of: row, matching: find.byType(YadNegarActionGroup)),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: row, matching: find.byType(Card)),
        findsNothing,
        reason: 'Metadata rows belong to the shared grouped action surface.',
      );
    }
    final medicationSummary = find.byKey(
      const Key('tracked-subject-medication-summary'),
    );
    expect(medicationSummary, findsOneWidget);
    expect(
      find.descendant(
        of: medicationSummary,
        matching: find.byType(Card),
      ),
      findsNothing,
      reason: 'Medication fields are rows inside the shared action group.',
    );
    expect(
      find.descendant(
        of: medicationSummary,
        matching: find.byType(YadNegarActionRow<String>),
      ),
      findsWidgets,
    );
    expect(find.text('برنامه سلامت'), findsOneWidget);
    expect(find.text('سلامت'), findsOneWidget);
    expect(find.text('مهم'), findsOneWidget);
    expect(find.textContaining('ویتامین'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing a subject can change its existing category',
      (tester) async {
    final repository = _MemoryTimelineRepository();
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

    final categoryDropdown = find.byKey(const Key('category-selection-field'));
    await tester.scrollUntilVisible(
      categoryDropdown,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('دسته اول'), findsOneWidget);
    await tester.tap(categoryDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('دسته دوم').last);
    await tester.pumpAndSettle();
    expect(find.text('دسته دوم'), findsOneWidget);
    expect(find.text('دسته اول'), findsNothing);
    await tester.pumpAndSettle();
    final saveButton = find.byKey(
      const Key('tracked-subject-edit-confirm'),
    );
    await tester.scrollUntilVisible(
      saveButton,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final updated = await repository.findById(subject.id);
    expect(updated, isNotNull);
    expect(updated!.categoryId, second.id);
  });
  testWidgets('editing a subject can clear its category in place',
      (tester) async {
    final repository = _MemoryTimelineRepository();
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'category-clear',
    );
    final category = await taxonomy.createCategory(
      title: 'دسته قابل حذف',
      colorValue: 0xFF5B4BDB,
    );
    final subject = TimelineItem(
      id: 'subject-clear-category',
      type: TimelineItemType.activity,
      text: 'موضوع بدون دسته',
      createdAt: DateTime(2026, 12, 8, 12),
      categoryId: category.id,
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

    final categoryRow = find.byKey(const Key('category-selection-value'));
    await tester.scrollUntilVisible(
      categoryRow,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('دسته قابل حذف'), findsOneWidget);

    final clear = find.byKey(const Key('category-selection-clear'));
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(find.text('دسته قابل حذف'), findsNothing);
    expect(find.text('انتخاب دسته‌بندی'), findsOneWidget);

    final saveButton = find.byKey(
      const Key('tracked-subject-edit-confirm'),
    );
    await tester.scrollUntilVisible(
      saveButton,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final updated = await repository.findById(subject.id);
    expect(updated, isNotNull);
    expect(updated!.categoryId, isNull);
  });

  testWidgets(
      'editing a subject changes and clears its project through a State-Morphing row',
      (tester) async {
    final repository = _MemoryTimelineRepository();
    final projectRepository = _MemoryProjectRepository();
    var projectSequence = 0;
    final projects = ManageProjects(
      projectRepository: projectRepository,
      timelineRepository: repository,
      idGenerator: () => 'project-${projectSequence++}',
    );
    final first = await projects.create(
      title: 'برنامه سلامت',
      colorValue: 0xFF4169A1,
    );
    final second = await projects.create(
      title: 'پروژه کاری',
      colorValue: 0xFF7595B5,
    );
    final subject = TimelineItem(
      id: 'subject-edit-project',
      type: TimelineItemType.activity,
      text: 'موضوع دارای پروژه',
      createdAt: DateTime(2026, 12, 8, 12),
      projectId: first.id,
    );
    await repository.upsert(subject);

    var subjectToEdit = subject;
    await tester.pumpWidget(
      ProjectScope(
        manageProjects: projects,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  key: const Key('open-project-subject-editor'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TrackedSubjectEditScreen(
                          subject: subjectToEdit,
                          editTimelineItem:
                              EditTimelineItem(repository: repository),
                        ),
                      ),
                    );
                  },
                  child: const Text('ویرایش موضوع'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> openEditor(TimelineItem item) async {
      subjectToEdit = item;
      await tester.tap(find.byKey(const Key('open-project-subject-editor')));
      await tester.pumpAndSettle();
    }

    final projectRow =
        find.byKey(const Key('tracked-subject-edit-project-value'));
    final projectMenu = find.byKey(const Key('tracked-subject-edit-project'));
    final saveButton = find.byKey(const Key('tracked-subject-edit-confirm'));

    await openEditor(subject);
    await tester.scrollUntilVisible(
      projectRow,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.widget<Semantics>(projectRow).properties.label,
      'پروژه: برنامه سلامت',
    );
    await tester.tap(projectMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('پروژه کاری').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Semantics>(projectRow).properties.label,
      'پروژه: پروژه کاری',
    );
    await tester.scrollUntilVisible(
      saveButton,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final reassigned = await repository.findById(subject.id);
    expect(reassigned?.projectId, second.id);

    await openEditor(reassigned!);
    await tester.scrollUntilVisible(
      projectRow,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(projectMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('بدون پروژه').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Semantics>(projectRow).properties.label,
      'پروژه: بدون پروژه',
    );
    await tester.scrollUntilVisible(
      saveButton,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final cleared = await repository.findById(subject.id);
    expect(cleared?.projectId, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing a subject can assign existing tags', (tester) async {
    final repository = _MemoryTimelineRepository();
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'tag-1',
    );
    final tag = await taxonomy.createTag(
      title: 'فوری',
      colorValue: 0xFF5B4BDB,
    );
    final subject = TimelineItem(
      id: 'subject-edit-tags',
      type: TimelineItemType.activity,
      text: 'موضوع برچسب‌دار',
      createdAt: DateTime(2026, 12, 8, 12),
      subjectType: TrackedSubjectType.followUp,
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

    final tagsField = find.byKey(const Key('tracked-subject-edit-tags'));
    await tester.scrollUntilVisible(
      tagsField,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tagsField, findsOneWidget);
    final tagChip = find.byKey(Key('tag-selection-${tag.id}'));
    await tester.scrollUntilVisible(
      tagChip,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tagChip, findsOneWidget);
    await tester.tap(tagChip);
    await tester.pumpAndSettle();

    final saveButton = find.byKey(const Key('tracked-subject-edit-confirm'));
    await tester.drag(find.byKey(const Key('tracked-subject-edit-scroll')),
        const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final updated = await repository.findById(subject.id);
    expect(updated, isNotNull);
    expect(updated!.tagIds, [tag.id]);
  });

  testWidgets(
      'medication detail presents next-dose information inline without a nested card',
      (tester) async {
    final repository = _MemoryTimelineRepository();
    final now = DateTime(2026, 12, 8, 12);
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'medication-detail-category',
    );
    final subject = TimelineItem(
      id: 'medication-next-dose-subject',
      type: TimelineItemType.activity,
      text: 'داروی آزمایشی',
      createdAt: now,
      subjectType: TrackedSubjectType.medicationReminder,
      medicationName: 'داروی آزمایشی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    await repository.upsert(subject);
    await repository.upsert(
      TimelineItem(
        id: 'medication-next-dose-entry',
        type: TimelineItemType.activity,
        text: 'مصرف کردم',
        createdAt: now,
        parentId: subject.id,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'داروی آزمایشی',
        medicationInterval: const Duration(hours: 8),
        scheduledAt: DateTime(2026, 12, 8, 10),
        actualTakenAt: DateTime(2026, 12, 8, 11),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: YadNegarTheme.light(),
        home: TrackedSubjectDetail(
          subject: subject,
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: () => now,
            idGenerator: () => 'unused-follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          manageTaxonomy: taxonomy,
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final summary = find.byKey(const Key('tracked-subject-medication-summary'));
    expect(summary, findsOneWidget);
    expect(
      find.descendant(of: summary, matching: find.textContaining('آخرین مصرف')),
      findsNothing,
    );
    expect(
      find.descendant(
          of: summary, matching: find.textContaining('از آخرین مصرف')),
      findsNothing,
    );

    final nextDoseSummary = find.byKey(
      const Key('tracked-subject-medication-next-dose-card'),
    );
    expect(nextDoseSummary, findsOneWidget);
    expect(
      find.descendant(
        of: nextDoseSummary,
        matching: find.byType(YadNegarActionRow<String>),
      ),
      findsOneWidget,
    );
    final nextDoseIcon = tester.widget<Icon>(
      find.descendant(
        of: nextDoseSummary,
        matching: find.byIcon(Icons.schedule_rounded),
      ),
    );
    expect(nextDoseIcon.color, YadNegarTheme.light().colorScheme.primary);
    expect(
      find.descendant(of: nextDoseSummary, matching: find.byType(Card)),
      findsNothing,
    );
    expect(find.text('مصرف بعدی'), findsNothing);
    expect(find.byKey(const Key('tracked-subject-medication-next-due')),
        findsOneWidget);
    expect(
        find.byKey(const Key('tracked-subject-medication-next-dose-relative')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('inline category and tag creation use the central default color',
      (tester) async {
    final repository = _MemoryTimelineRepository();
    var nextId = 0;
    final taxonomy = ManageTaxonomy(
      taxonomyRepository: repository,
      timelineRepository: repository,
      idGenerator: () => 'taxonomy-${nextId++}',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              CategorySelectionField(
                manageTaxonomy: taxonomy,
                value: null,
                onChanged: (_) {},
              ),
              TagSelectionField(
                manageTaxonomy: taxonomy,
                selectedIds: const <String>[],
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('category-selection-create')));
    await tester.pumpAndSettle();
    final categoryTitleRow =
        find.byKey(const Key('category-inline-title-value'));
    expect(categoryTitleRow, findsOneWidget);
    expect(
      tester.widget<Semantics>(categoryTitleRow).properties.label,
      'عنوان دسته‌بندی: افزودن عنوان دسته‌بندی',
    );

    await tester.tap(find.byKey(const Key('category-inline-title-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('category-inline-title')),
      'عنوان لغوشده',
    );
    await tester.tap(find.text('لغو').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Semantics>(categoryTitleRow).properties.label,
      'عنوان دسته‌بندی: افزودن عنوان دسته‌بندی',
    );

    await tester.tap(find.byKey(const Key('category-inline-title-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('category-inline-title')),
      'دسته پیش‌فرض',
    );
    await tester.tap(find.byKey(const Key('category-inline-title-confirm')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Semantics>(categoryTitleRow).properties.label,
      'عنوان دسته‌بندی: دسته پیش‌فرض',
    );
    await tester.tap(find.byKey(const Key('category-inline-save')));
    await tester.pumpAndSettle();

    final categories = await repository.listCategories();
    expect(
      categories.single.colorValue,
      YadNegarProductColors.defaultIdentity,
    );

    await tester.tap(find.byKey(const Key('tag-selection-create')));
    await tester.pumpAndSettle();
    final tagTitleRow = find.byKey(const Key('tag-inline-title-value'));
    expect(tagTitleRow, findsOneWidget);
    expect(
      tester.widget<Semantics>(tagTitleRow).properties.label,
      'عنوان برچسب: افزودن عنوان برچسب',
    );
    await tester.tap(find.byKey(const Key('tag-inline-title-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tag-inline-title')),
      'برچسب پیش‌فرض',
    );
    await tester.tap(find.byKey(const Key('tag-inline-title-confirm')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Semantics>(tagTitleRow).properties.label,
      'عنوان برچسب: برچسب پیش‌فرض',
    );
    await tester.tap(find.byKey(const Key('tag-inline-save')));
    await tester.pumpAndSettle();

    final tags = await repository.listTags();
    expect(
      tags.single.colorValue,
      YadNegarProductColors.defaultIdentity,
    );
    expect(tester.takeException(), isNull);
  });
}
