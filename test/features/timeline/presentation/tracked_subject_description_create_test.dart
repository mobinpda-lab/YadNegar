import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_home.dart';
import 'package:yadnegar/main.dart';

void main() {
  testWidgets(
      'plain create is minimal and description is saved later from Edit',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _MemoryRepository();
    DateTime clock() => DateTime(2026, 8, 28, 14);
    await tester.pumpWidget(
      YadNegarApp(
        home: TrackedSubjectHome(
          quickCapture: QuickCapture(
              repository: repository,
              clock: clock,
              idGenerator: () => 'new-root'),
          loadSubjects: LoadTrackedSubjects(repository: repository),
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
              repository: repository,
              clock: clock,
              idGenerator: () => 'new-follow-up'),
          editTimelineItem: EditTimelineItem(repository: repository),
          clock: clock,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('tracked-subject-add')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tracked-subject-description-input')),
        findsNothing);
    expect(
        find.byKey(const Key('tracked-subject-category-field')), findsNothing);
    expect(find.byKey(const Key('tracked-subject-next-action-input')),
        findsNothing);
    expect(
        find.byKey(const Key('tracked-subject-reminder-input')), findsNothing);
    await tester.tap(
      find.byKey(const Key('tracked-subject-create-title-menu')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش عنوان موضوع').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tracked-subject-input')),
      'پیگیری قرارداد',
    );
    await tester.tap(
      find.byKey(const Key('tracked-subject-input-confirm')),
    );
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('tracked-subject-create-priority')), findsNothing);
    await tester.tap(find.byKey(const Key('tracked-subject-save')));
    await tester.pumpAndSettle();

    final created = await repository.findById('new-root');
    expect(created, isNotNull);
    expect(created!.description, isNull);
    expect(find.text('پیگیری قرارداد'), findsOneWidget);
    expect(find.text('عنوان موضوع'), findsOneWidget);
    final createdCardDate =
        find.byKey(const Key('tracked-subject-title-new-root'));
    await tester.ensureVisible(createdCardDate);
    await tester.tap(createdCardDate);
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('tracked-subject-detail-title')), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('tracked-subject-card-actions')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش موضوع').last);
    await tester.pumpAndSettle();
    final descriptionRow = find.byKey(
      const Key('tracked-subject-edit-description'),
    );
    await tester.ensureVisible(descriptionRow);
    await tester.tap(descriptionRow);
    await tester.pumpAndSettle();
    await tester.tap(find.text('انتخاب سفارشی').last);
    await tester.pumpAndSettle();
    final descriptionEditor = find.byKey(
      const Key('tracked-subject-edit-description-dialog-input'),
    );
    await tester.enterText(
      descriptionEditor,
      '  خلاصه قرارداد و اقدام بعدی  ',
    );
    await tester.tap(find.text('تأیید').last);
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final saveEdit = find.byKey(const Key('tracked-subject-edit-confirm'));
    await tester.drag(find.byKey(const Key('tracked-subject-edit-scroll')),
        const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(saveEdit);
    await tester.tap(saveEdit);
    await tester.pumpAndSettle();

    final saved = await repository.findById('new-root');
    expect(saved!.text, 'پیگیری قرارداد');
    expect(saved.description, 'خلاصه قرارداد و اقدام بعدی');
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'medication create synchronizes editable title and medication name',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _MemoryRepository();
    DateTime clock() => DateTime(2026, 12, 12, 14);
    await tester.pumpWidget(
      YadNegarApp(
        home: TrackedSubjectHome(
          quickCapture: QuickCapture(
            repository: repository,
            clock: clock,
            idGenerator: () => 'new-root',
          ),
          loadSubjects: LoadTrackedSubjects(repository: repository),
          loadFollowUps: LoadTimelineFollowUps(repository: repository),
          addFollowUp: AddTimelineFollowUp(
            repository: repository,
            clock: clock,
            idGenerator: () => 'new-follow-up',
          ),
          editTimelineItem: EditTimelineItem(repository: repository),
          clock: clock,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tracked-subject-add')));
    await tester.pumpAndSettle();
    final typeDropdown = find.byKey(
      const Key('tracked-subject-create-type'),
    );
    await tester.ensureVisible(typeDropdown);
    await tester.pumpAndSettle();
    await tester.tap(typeDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('یادآور دارو').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('tracked-subject-create-priority')),
      findsNothing,
    );

    Future<void> editCreateRow({
      required String menuKey,
      required String actionLabel,
      required String inputKey,
      required String confirmKey,
      required String value,
    }) async {
      final menu = find.byKey(Key(menuKey));
      await tester.ensureVisible(menu);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text(actionLabel).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(Key(inputKey)), value);
      await tester.tap(find.byKey(Key(confirmKey)));
      await tester.pumpAndSettle();
    }

    final titleValue =
        find.byKey(const Key('tracked-subject-create-title-value'));
    final medicationNameValue = find.byKey(
      const Key('tracked-subject-create-medication-name-value'),
    );
    await editCreateRow(
      menuKey: 'tracked-subject-create-title-menu',
      actionLabel: 'ویرایش عنوان موضوع',
      inputKey: 'tracked-subject-input',
      confirmKey: 'tracked-subject-input-confirm',
      value: 'عنوان اولیه',
    );
    expect(medicationNameValue, findsOneWidget);
    expect(find.text('عنوان اولیه'), findsWidgets);

    await editCreateRow(
      menuKey: 'tracked-subject-create-medication-name-menu',
      actionLabel: 'ویرایش نام دارو',
      inputKey: 'tracked-subject-create-medication-name',
      confirmKey: 'tracked-subject-create-medication-name-confirm',
      value: 'نام نهایی دارو',
    );
    expect(titleValue, findsOneWidget);
    expect(find.text('نام نهایی دارو'), findsWidgets);

    await tester.ensureVisible(typeDropdown);
    await tester.pumpAndSettle();
    await tester.tap(typeDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('یادداشت').last);
    await tester.pumpAndSettle();
    expect(medicationNameValue, findsNothing);

    await tester.tap(typeDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('یادآور دارو').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(medicationNameValue);
    expect(find.text('نام نهایی دارو'), findsWidgets);

    await editCreateRow(
      menuKey: 'tracked-subject-create-medication-amount-menu',
      actionLabel: 'ویرایش مقدار مصرف',
      inputKey: 'tracked-subject-create-medication-amount',
      confirmKey: 'tracked-subject-create-medication-amount-confirm',
      value: '۲',
    );
    await editCreateRow(
      menuKey: 'tracked-subject-create-medication-interval-menu',
      actionLabel: 'ویرایش فاصله مصرف',
      inputKey: 'tracked-subject-create-medication-interval',
      confirmKey: 'tracked-subject-create-medication-interval-confirm',
      value: '۸',
    );

    final unitMenu = find.byKey(
      const Key('tracked-subject-create-medication-unit'),
    );
    await tester.ensureVisible(unitMenu);
    await tester.tap(unitMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('واحد دیگر / ورود دستی').last);
    await tester.pumpAndSettle();
    await editCreateRow(
      menuKey: 'tracked-subject-create-medication-custom-unit-menu',
      actionLabel: 'ویرایش واحد دلخواه',
      inputKey: 'tracked-subject-create-medication-custom-unit',
      confirmKey: 'tracked-subject-create-medication-custom-unit-confirm',
      value: 'واحد آزمایشی',
    );

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    final save = find.byKey(const Key('tracked-subject-save'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final created = await repository.findById('new-root');
    expect(created?.rootSubjectType, TrackedSubjectType.medicationReminder);
    expect(created?.text, 'نام نهایی دارو');
    expect(created?.medicationName, 'نام نهایی دارو');
    expect(created?.medicationAmount, 2);
    expect(created?.medicationUnit, 'واحد آزمایشی');
    expect(
      find.byKey(const Key('tracked-subject-priority-p3')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}

class _MemoryRepository implements TimelineRepository {
  final List<TimelineItem> items = <TimelineItem>[];

  @override
  Future<bool> deleteById(String id) async {
    final before = items.length;
    items.removeWhere((item) => item.id == id);
    return items.length != before;
  }

  @override
  Future<TimelineItem?> findById(String id) async {
    for (final item in items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  @override
  Future<List<TimelineItem>> listNewestFirst() async {
    final result = <TimelineItem>[...items]
      ..sort((left, right) => right.timelineAt.compareTo(left.timelineAt));
    return result;
  }

  @override
  Future<void> upsert(TimelineItem item) async {
    final index = items.indexWhere((candidate) => candidate.id == item.id);
    if (index == -1) {
      items.add(item);
    } else {
      items[index] = item;
    }
  }
}
