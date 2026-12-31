import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';
import 'package:yadnegar/features/timeline/presentation/taxonomy_management_screen.dart';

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
  _MemoryTaxonomyRepository({
    List<YadNegarCategory> categories = const [],
    List<YadNegarTag> tags = const [],
  })  : categories = List<YadNegarCategory>.of(categories),
        tags = List<YadNegarTag>.of(tags);

  final List<YadNegarCategory> categories;
  final List<YadNegarTag> tags;

  @override
  Future<List<YadNegarCategory>> listCategories() async =>
      List<YadNegarCategory>.of(categories);

  @override
  Future<List<YadNegarTag>> listTags() async => List<YadNegarTag>.of(tags);

  @override
  Future<YadNegarCategory?> findCategoryById(String id) async {
    for (final value in categories) {
      if (value.id == id) return value;
    }
    return null;
  }

  @override
  Future<YadNegarTag?> findTagById(String id) async {
    for (final value in tags) {
      if (value.id == id) return value;
    }
    return null;
  }

  @override
  Future<void> upsertCategory(YadNegarCategory category) async {
    final index = categories.indexWhere((value) => value.id == category.id);
    if (index < 0) {
      categories.add(category);
    } else {
      categories[index] = category;
    }
  }

  @override
  Future<void> upsertTag(YadNegarTag tag) async {
    final index = tags.indexWhere((value) => value.id == tag.id);
    if (index < 0) {
      tags.add(tag);
    } else {
      tags[index] = tag;
    }
  }

  @override
  Future<bool> deleteCategoryById(String id) async {
    final before = categories.length;
    categories.removeWhere((value) => value.id == id);
    return categories.length != before;
  }

  @override
  Future<bool> deleteTagById(String id) async {
    final before = tags.length;
    tags.removeWhere((value) => value.id == id);
    return tags.length != before;
  }
}

class _FailingTaxonomyRepository extends _MemoryTaxonomyRepository {
  bool failCategoryRead = true;

  @override
  Future<List<YadNegarCategory>> listCategories() async {
    if (failCategoryRead) {
      throw StateError('temporary taxonomy read failure');
    }
    return super.listCategories();
  }
}

void main() {
  late _MemoryTimelineRepository timelineRepository;
  late _MemoryTaxonomyRepository taxonomyRepository;
  late ManageTaxonomy manageTaxonomy;
  var nextId = 0;

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TaxonomyManagementScreen(manageTaxonomy: manageTaxonomy),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> enterTaxonomyTitle(
    WidgetTester tester,
    String value,
  ) async {
    await tester.tap(find.byKey(const Key('taxonomy-title-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('taxonomy-title-input')),
      value,
    );
    await tester.tap(find.byKey(const Key('taxonomy-title-confirm')));
    await tester.pumpAndSettle();
  }

  setUp(() {
    timelineRepository = _MemoryTimelineRepository([]);
    taxonomyRepository = _MemoryTaxonomyRepository();
    nextId = 0;
    manageTaxonomy = ManageTaxonomy(
      taxonomyRepository: taxonomyRepository,
      timelineRepository: timelineRepository,
      idGenerator: () => 'taxonomy-${nextId++}',
    );
  });

  testWidgets('category and tag can be created, edited and deleted', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('هنوز دسته‌بندی ساخته نشده است.'), findsOneWidget);
    expect(find.text('هنوز تگی ساخته نشده است.'), findsOneWidget);

    await tester.tap(find.text('افزودن').first);
    await tester.pumpAndSettle();
    expect(find.text('دسته‌بندی جدید'), findsOneWidget);
    await enterTaxonomyTitle(tester, 'کاری');
    await tester.tap(find.byKey(const Key('taxonomy-save')));
    await tester.pumpAndSettle();

    expect(find.text('کاری'), findsOneWidget);
    expect(taxonomyRepository.categories.single.title, 'کاری');

    await tester.tap(find.byTooltip('عملیات کاری'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش'));
    await tester.pumpAndSettle();
    expect(find.text('ویرایش دسته‌بندی'), findsOneWidget);
    await tester.tap(find.byKey(const Key('taxonomy-title-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('taxonomy-title-input')))
          .initialValue,
      'کاری',
    );
    await tester.enterText(
      find.byKey(const Key('taxonomy-title-input')),
      'شغلی',
    );
    await tester.tap(find.byKey(const Key('taxonomy-title-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('شغلی'), findsOneWidget);
    await tester.tap(find.byKey(const Key('taxonomy-save')));
    await tester.pumpAndSettle();

    expect(find.text('شغلی'), findsOneWidget);
    expect(find.text('کاری'), findsNothing);
    expect(taxonomyRepository.categories.single.id, 'taxonomy-0');

    await tester.tap(find.text('افزودن').last);
    await tester.pumpAndSettle();
    expect(find.text('تگ جدید'), findsOneWidget);
    await enterTaxonomyTitle(tester, 'فوری');
    await tester.tap(find.byKey(const Key('taxonomy-save')));
    await tester.pumpAndSettle();

    expect(find.text('فوری'), findsOneWidget);
    expect(taxonomyRepository.tags.single.title, 'فوری');

    await tester.tap(find.byTooltip('عملیات فوری'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('taxonomy-delete-confirm')), findsOneWidget);
    await tester.tap(find.byKey(const Key('taxonomy-delete-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('فوری'), findsNothing);
    expect(find.text('هنوز تگی ساخته نشده است.'), findsOneWidget);
  });

  testWidgets('a category used by a subject cannot be deleted', (tester) async {
    taxonomyRepository = _MemoryTaxonomyRepository(
      categories: const [
        YadNegarCategory(
          id: 'work',
          title: 'کاری',
          colorValue: 0xFF3176D5,
        ),
      ],
    );
    timelineRepository = _MemoryTimelineRepository([
      TimelineItem(
        id: 'subject',
        type: TimelineItemType.activity,
        text: 'موضوع کاری',
        createdAt: DateTime(2026, 12, 9),
        categoryId: 'work',
      ),
    ]);
    manageTaxonomy = ManageTaxonomy(
      taxonomyRepository: taxonomyRepository,
      timelineRepository: timelineRepository,
      idGenerator: () => 'unused',
    );

    await pumpScreen(tester);
    await tester.tap(find.byTooltip('عملیات کاری'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('taxonomy-delete-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('کاری'), findsOneWidget);
    expect(
      find.text(
          'این دسته‌بندی در یک یا چند کار استفاده شده و فعلاً قابل حذف نیست.'),
      findsOneWidget,
    );
    expect(taxonomyRepository.categories, hasLength(1));
  });

  testWidgets('blank taxonomy titles cannot be submitted', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text('افزودن').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('taxonomy-title-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('taxonomy-title-confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('taxonomy-title-input')), findsOneWidget);
    expect(find.text('دسته‌بندی جدید'), findsOneWidget);
    expect(taxonomyRepository.categories, isEmpty);
  });
  testWidgets('taxonomy loading failure offers a working retry',
      (tester) async {
    final failingRepository = _FailingTaxonomyRepository();
    manageTaxonomy = ManageTaxonomy(
      taxonomyRepository: failingRepository,
      timelineRepository: timelineRepository,
      idGenerator: () => 'unused',
    );

    await pumpScreen(tester);
    expect(
      find.text('بارگذاری دسته‌بندی‌ها و تگ‌ها انجام نشد.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('taxonomy-retry')), findsOneWidget);

    failingRepository.failCategoryRead = false;
    await tester.tap(find.byKey(const Key('taxonomy-retry')));
    await tester.pumpAndSettle();

    expect(
      find.text('بارگذاری دسته‌بندی‌ها و تگ‌ها انجام نشد.'),
      findsNothing,
    );
    expect(find.text('هنوز دسته‌بندی ساخته نشده است.'), findsOneWidget);
  });
}
