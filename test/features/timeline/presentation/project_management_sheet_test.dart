import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/calendar_system_preference.dart';
import 'package:yadnegar/features/timeline/application/manage_projects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/project_repository.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';
import 'package:yadnegar/features/timeline/presentation/project_management_sheet.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_tools_hub.dart';
import 'package:yadnegar/theme/theme_mode_preference.dart';

class _MemoryTimelineRepository implements TimelineRepository {
  _MemoryTimelineRepository(this.items);

  final List<TimelineItem> items;

  @override
  Future<bool> deleteById(String id) async {
    final before = items.length;
    items.removeWhere((item) => item.id == id);
    return items.length != before;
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
  Future<void> upsert(TimelineItem item) async {
    final index = items.indexWhere((candidate) => candidate.id == item.id);
    if (index < 0) {
      items.add(item);
    } else {
      items[index] = item;
    }
  }
}

class _MemoryTaxonomyRepository implements TaxonomyRepository {
  @override
  Future<List<YadNegarCategory>> listCategories() async => const [];

  @override
  Future<List<YadNegarTag>> listTags() async => const [];

  @override
  Future<YadNegarCategory?> findCategoryById(String id) async => null;

  @override
  Future<YadNegarTag?> findTagById(String id) async => null;

  @override
  Future<void> upsertCategory(YadNegarCategory category) async {}

  @override
  Future<void> upsertTag(YadNegarTag tag) async {}

  @override
  Future<bool> deleteCategoryById(String id) async => false;

  @override
  Future<bool> deleteTagById(String id) async => false;
}

class _MemoryProjectRepository implements ProjectRepository {
  _MemoryProjectRepository([List<YadNegarProject> projects = const []])
      : projects = List<YadNegarProject>.of(projects);

  final List<YadNegarProject> projects;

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
    final index = projects.indexWhere((value) => value.id == project.id);
    if (index < 0) {
      projects.add(project);
    } else {
      projects[index] = project;
    }
  }

  @override
  Future<bool> deleteProjectById(String id) async {
    final before = projects.length;
    projects.removeWhere((project) => project.id == id);
    return projects.length != before;
  }
}

void main() {
  late _MemoryTimelineRepository timelineRepository;
  late _MemoryProjectRepository projectRepository;
  late ManageProjects manageProjects;
  var nextId = 0;

  Future<void> pumpProjectLauncher(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                key: const Key('open-projects'),
                onPressed: () => ProjectManagementSheet.open(
                  context,
                  manageProjects: manageProjects,
                ),
                child: const Text('پروژه‌ها'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-projects')));
    await tester.pumpAndSettle();
  }

  setUp(() {
    timelineRepository = _MemoryTimelineRepository([]);
    projectRepository = _MemoryProjectRepository();
    nextId = 0;
    manageProjects = ManageProjects(
      projectRepository: projectRepository,
      timelineRepository: timelineRepository,
      idGenerator: () => 'project-${nextId++}',
    );
  });

  testWidgets('project management is available from the More Tools hub',
      (tester) async {
    // ThemeModePreference.load uses dart:io; run it outside the widget
    // test's fake-async zone so the file operation can complete.
    final loadedPreference = await tester.runAsync(
      () => ThemeModePreference.load(
        File('${Directory.systemTemp.path}/yadnegar-tools-hub-theme-test.txt'),
      ),
    );
    final preference = loadedPreference ??
        (throw StateError('ThemeModePreference.load returned no value.'));
    addTearDown(preference.dispose);
    final dateOnlyReminderTimePreference = await tester.runAsync(
      () => DateOnlyReminderTimePreference.load(
        File('${Directory.systemTemp.path}/date_only_time.txt'),
      ),
    );
    final calendarWeekStartPreference = await tester.runAsync(
      () => CalendarWeekStartPreference.load(
        File('${Directory.systemTemp.path}/yadnegar-tools-hub-week-start.txt'),
      ),
    );
    final calendarSystemPreference = await tester.runAsync(
      () => CalendarSystemPreference.load(
        File('${Directory.systemTemp.path}/calendar_system.txt'),
      ),
    );
    if (dateOnlyReminderTimePreference == null ||
        calendarWeekStartPreference == null ||
        calendarSystemPreference == null) {
      throw StateError('Could not load tools hub calendar preferences.');
    }
    addTearDown(dateOnlyReminderTimePreference.dispose);
    addTearDown(calendarWeekStartPreference.dispose);
    addTearDown(calendarSystemPreference.dispose);
    final manageTaxonomy = ManageTaxonomy(
      taxonomyRepository: _MemoryTaxonomyRepository(),
      timelineRepository: timelineRepository,
      idGenerator: () => 'taxonomy-test',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TimelineToolsHub(
          manageTaxonomy: manageTaxonomy,
          manageProjects: manageProjects,
          legacyTimeline: const Scaffold(),
          themePreference: preference,
          dateOnlyReminderTimePreference: dateOnlyReminderTimePreference,
          calendarWeekStartPreference: calendarWeekStartPreference,
          calendarSystemPreference: calendarSystemPreference,
        ),
      ),
    );
    // The hub has no asynchronous content transition to settle. Use bounded
    // frames so this navigation test cannot wait indefinitely on unrelated
    // scheduler activity from the host test environment.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final entry = find.byKey(const Key('tools-hub-project-management'));
    await tester.scrollUntilVisible(entry, 200);
    expect(entry, findsOneWidget);
    expect(find.byKey(const Key('calendar-system-preference')), findsOneWidget);
    await tester.ensureVisible(entry);
    await tester.pump();
    await tester.tap(entry);
    // Advance the finite modal-route transition directly. Waiting for global
    // scheduler quiescence is unnecessary for this navigation assertion.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('هنوز پروژه‌ای ساخته نشده است.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('project can be created, edited and deleted', (tester) async {
    await pumpProjectLauncher(tester);

    expect(find.text('هنوز پروژه‌ای ساخته نشده است.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('project-add')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('project-title-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('project-title-input')),
      'پروژه شخصی',
    );
    await tester.tap(find.byKey(const Key('project-title-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('پروژه شخصی'), findsOneWidget);
    await tester.tap(find.byKey(const Key('project-save')));
    await tester.pumpAndSettle();

    expect(find.text('پروژه شخصی'), findsOneWidget);
    expect(projectRepository.projects.single.id, 'project-0');

    await tester.tap(find.byKey(const Key('project-menu-project-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش پروژه'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('project-title-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('project-title-input')),
          )
          .initialValue,
      'پروژه شخصی',
    );
    await tester.enterText(
      find.byKey(const Key('project-title-input')),
      'پروژه کاری',
    );
    await tester.tap(find.byKey(const Key('project-title-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('پروژه کاری'), findsOneWidget);
    await tester.tap(find.byKey(const Key('project-save')));
    await tester.pumpAndSettle();

    expect(find.text('پروژه کاری'), findsOneWidget);
    expect(find.text('پروژه شخصی'), findsNothing);
    expect(projectRepository.projects.single.id, 'project-0');

    await tester.tap(find.byKey(const Key('project-menu-project-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف پروژه'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('project-delete-confirm')));
    await tester.pumpAndSettle();

    expect(projectRepository.projects, isEmpty);
    expect(find.text('هنوز پروژه‌ای ساخته نشده است.'), findsOneWidget);
  });

  testWidgets('a project with tracked subjects cannot be deleted', (
    tester,
  ) async {
    projectRepository = _MemoryProjectRepository([
      const YadNegarProject(
        id: 'active',
        title: 'پروژه فعال',
        colorValue: 0xFF3176D5,
      ),
    ]);
    timelineRepository = _MemoryTimelineRepository([
      TimelineItem(
        id: 'subject',
        type: TimelineItemType.activity,
        text: 'کار وابسته',
        createdAt: DateTime(2026, 12, 9),
        projectId: 'active',
      ),
    ]);
    manageProjects = ManageProjects(
      projectRepository: projectRepository,
      timelineRepository: timelineRepository,
      idGenerator: () => 'unused',
    );

    await pumpProjectLauncher(tester);
    await tester.tap(find.byKey(const Key('project-menu-active')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف پروژه'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('project-delete-confirm')));
    await tester.pumpAndSettle();

    expect(projectRepository.projects, hasLength(1));
    expect(find.text('پروژه فعال'), findsOneWidget);
    expect(
      find.text(
        'این پروژه دارای کار است و تا زمانی که کارهای آن منتقل یا خارج نشوند قابل حذف نیست.',
      ),
      findsOneWidget,
    );
  });
}
