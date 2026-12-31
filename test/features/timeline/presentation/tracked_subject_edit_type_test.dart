import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';

class _MemoryTimelineRepository implements TimelineRepository {
  _MemoryTimelineRepository(this.item);

  TimelineItem item;

  @override
  Future<bool> deleteById(String id) async => false;

  @override
  Future<TimelineItem?> findById(String id) async =>
      item.id == id ? item : null;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => [item];

  @override
  Future<void> upsert(TimelineItem value) async => item = value;
}

Future<void> _enterMedicationValue(
  WidgetTester tester, {
  required String rowMenuKey,
  required String customLabel,
  required String inputKey,
  required String value,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  final row = find.byKey(Key(rowMenuKey));
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
  await tester.tap(find.text(customLabel).last);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(Key(inputKey)), value);
  await tester.tap(find.text('تأیید').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Edit selects medication type and saves a custom unit',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final subject = TimelineItem(
      id: 'edit-type-root',
      type: TimelineItemType.activity,
      text: 'موضوع نمونه',
      createdAt: DateTime(2026, 12, 11, 9),
      subjectType: TrackedSubjectType.followUp,
    );
    final repository = _MemoryTimelineRepository(subject);
    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: subject,
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final subjectTypeDropdown = find.byKey(
      const Key('tracked-subject-edit-type'),
    );
    expect(subjectTypeDropdown, findsOneWidget);
    expect(
        find.byKey(const Key('tracked-subject-edit-medication')), findsNothing);
    await tester.tap(subjectTypeDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('یادآور دارو').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-edit-medication')),
        findsOneWidget);
    await _enterMedicationValue(
      tester,
      rowMenuKey: 'tracked-subject-edit-medication-name-menu-button',
      customLabel: 'ویرایش نام دارو',
      inputKey: 'tracked-subject-edit-medication-name',
      value: 'داروی نمونه',
    );
    await _enterMedicationValue(
      tester,
      rowMenuKey: 'tracked-subject-edit-medication-amount-menu-button',
      customLabel: 'ویرایش مقدار مصرف',
      inputKey: 'tracked-subject-edit-medication-amount',
      value: '۲',
    );
    final medicationUnit = find.byKey(
      const Key('tracked-subject-edit-medication-unit'),
    );
    await tester.ensureVisible(medicationUnit);
    await tester.pumpAndSettle();
    await tester.tap(medicationUnit);
    await tester.pumpAndSettle();
    await tester.tap(find.text('واحد دیگر / ورود دستی').last);
    await tester.pumpAndSettle();
    await _enterMedicationValue(
      tester,
      rowMenuKey: 'tracked-subject-edit-medication-custom-unit-menu-button',
      customLabel: 'ویرایش واحد دلخواه',
      inputKey: 'tracked-subject-edit-medication-custom-unit',
      value: 'قطره',
    );

    final typeDropdown = find.byKey(
      const Key('tracked-subject-edit-type'),
    );
    // The ListView lazily builds off-screen children. After editing the
    // custom unit field, return to the top so the type dropdown is mounted
    // before tapping it.
    await tester.drag(
      find.byKey(const Key('tracked-subject-edit-scroll')),
      const Offset(0, 1200),
    );
    await tester.pumpAndSettle();
    expect(typeDropdown, findsOneWidget);
    await tester.tap(typeDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('یادداشت').last);
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('tracked-subject-edit-medication')), findsNothing);

    await tester.tap(typeDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('یادآور دارو').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Semantics>(
            find.byKey(
              const Key('tracked-subject-edit-medication-name-value'),
            ),
          )
          .properties
          .label,
      'نام دارو: داروی نمونه',
    );
    expect(
      tester
          .widget<Semantics>(
            find.byKey(
              const Key('tracked-subject-edit-medication-custom-unit-value'),
            ),
          )
          .properties
          .label,
      'واحد دلخواه: قطره',
    );

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('tracked-subject-edit-confirm'));
    await tester.drag(find.byKey(const Key('tracked-subject-edit-scroll')),
        const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(
        repository.item.rootSubjectType, TrackedSubjectType.medicationReminder);
    expect(repository.item.medicationName, 'داروی نمونه');
    expect(repository.item.medicationAmount, 2);
    expect(repository.item.medicationUnit, 'قطره');
    expect(repository.item.medicationInterval, const Duration(hours: 8));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Edit shows only fields relevant to the selected subject type',
      (tester) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final subject = TimelineItem(
      id: 'edit-contact-root',
      type: TimelineItemType.note,
      text: 'موضوع نمونه',
      createdAt: DateTime(2026, 12, 11, 9),
      subjectType: TrackedSubjectType.note,
    );
    final repository = _MemoryTimelineRepository(subject);
    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: subject,
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-edit-next-action')),
        findsNothing);
    expect(
        find.byKey(const Key('tracked-subject-edit-reminder')), findsNothing);
    expect(
        find.byKey(const Key('tracked-subject-edit-medication')), findsNothing);
    expect(
        find.byKey(const Key('tracked-subject-edit-occurrence')), findsNothing);

    final subjectTypeDropdown = find.byKey(
      const Key('tracked-subject-edit-type'),
    );
    await tester.ensureVisible(subjectTypeDropdown);
    await tester.tap(subjectTypeDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تماس').last);
    await tester.pumpAndSettle();

    final occurrenceRow = find.byKey(
      const Key('tracked-subject-edit-occurrence'),
    );
    expect(occurrenceRow, findsOneWidget);
    expect(
      find.byKey(const Key('tracked-subject-edit-occurrence-value')),
      findsOneWidget,
    );

    // The row owns one contextual menu and one custom date/time route.
    // Cancelling the time step must not create or persist a partial date.
    await tester.ensureVisible(occurrenceRow);
    await tester.tap(occurrenceRow);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        const Key('tracked-subject-edit-occurrence-custom-picker'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('jalali-calendar-grid')), findsOneWidget);
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('universal-time-picker-dialog')),
      findsOneWidget,
    );
    final cancelTimePicker = find.byKey(
      const Key('universal-time-cancel'),
    );
    await tester.ensureVisible(cancelTimePicker);
    await tester.pumpAndSettle();
    await tester.tap(cancelTimePicker);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('universal-time-picker-dialog')),
      findsNothing,
    );

    expect(find.byKey(const Key('tracked-subject-edit-next-action')),
        findsNothing);
    final reminderSection = find.byKey(
      const Key('tracked-subject-edit-reminder'),
    );
    await tester.scrollUntilVisible(
      reminderSection,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(reminderSection, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'medication Edit switches from fixed interval to daily clock times',
      (tester) async {
    final subject = TimelineItem(
      id: 'edit-daily-root',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: DateTime(2026, 12, 11, 9),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'دارو',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final repository = _MemoryTimelineRepository(subject);
    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: subject,
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-edit-medication-interval')),
        findsOneWidget);
    final scheduleMode = find.byKey(
      const Key('tracked-subject-edit-medication-schedule-mode'),
    );
    await tester.scrollUntilVisible(
      scheduleMode,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(scheduleMode);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ساعت‌های مشخص روزانه').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tracked-subject-edit-medication-interval')),
        findsNothing);
    expect(find.byKey(const Key('tracked-subject-edit-medication-add-time')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'medication unit picker exposes every approved preset and manual entry',
      (tester) async {
    final subject = TimelineItem(
      id: 'edit-unit-options',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: DateTime(2026, 12, 11, 9),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'دارو',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: subject,
          editTimelineItem: EditTimelineItem(
            repository: _MemoryTimelineRepository(subject),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final medicationUnit = find.byKey(
      const Key('tracked-subject-edit-medication-unit'),
    );
    await tester.scrollUntilVisible(
      medicationUnit,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(medicationUnit);
    await tester.pumpAndSettle();

    for (final label in <String>[
      'عدد',
      'قرص',
      'میلی‌لیتر',
      'قاشق غذاخوری',
      'قاشق چای‌خوری',
      'واحد دیگر / ورود دستی',
    ]) {
      expect(find.text(label), findsWidgets);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('medication accepts and saves a Latin custom unit',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final subject = TimelineItem(
      id: 'edit-latin-unit',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: DateTime(2026, 12, 11, 9),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'دارو',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final repository = _MemoryTimelineRepository(subject);
    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: subject,
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final medicationUnit = find.byKey(
      const Key('tracked-subject-edit-medication-unit'),
    );
    await tester.scrollUntilVisible(
      medicationUnit,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(medicationUnit);
    await tester.pumpAndSettle();
    await tester.tap(find.text('واحد دیگر / ورود دستی').last);
    await tester.pumpAndSettle();
    await _enterMedicationValue(
      tester,
      rowMenuKey: 'tracked-subject-edit-medication-custom-unit-menu-button',
      customLabel: 'ویرایش واحد دلخواه',
      inputKey: 'tracked-subject-edit-medication-custom-unit',
      value: 'drops',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('tracked-subject-edit-confirm'));
    await tester.drag(find.byKey(const Key('tracked-subject-edit-scroll')),
        const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(repository.item.medicationUnit, 'drops');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Edit synchronizes medication title and name both ways and on reopen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final subject = TimelineItem(
      id: 'edit-medication-name-sync',
      type: TimelineItemType.activity,
      text: 'عنوان قدیمی',
      createdAt: DateTime(2026, 12, 12, 9),
      subjectType: TrackedSubjectType.medicationReminder,
      medicationName: 'نام داروی اصلی',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final repository = _MemoryTimelineRepository(subject);
    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: subject,
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final titleRow = find.byKey(const Key('tracked-subject-edit-title'));
    final medicationNameValue = find.byKey(
      const Key('tracked-subject-edit-medication-name-value'),
    );
    final titleValueBeforeEdit = tester.widget<Semantics>(
      find.byKey(const Key('tracked-subject-edit-title-value')),
    );
    expect(
      titleValueBeforeEdit.properties.label,
      'عنوان موضوع: نام داروی اصلی',
    );
    expect(
      tester.widget<Semantics>(medicationNameValue).properties.label,
      'نام دارو: نام داروی اصلی',
    );

    await tester.tap(titleRow);
    await tester.pumpAndSettle();
    await tester.tap(find.text('انتخاب سفارشی').last);
    await tester.pumpAndSettle();
    final titleDialogInput =
        find.byKey(const Key('tracked-subject-edit-title-dialog-input'));
    expect(
      tester.widget<TextFormField>(titleDialogInput).initialValue,
      'نام داروی اصلی',
    );
    await tester.enterText(titleDialogInput, 'عنوان جدید');
    await tester.tap(find.text('تأیید').last);
    await tester.pumpAndSettle();
    final updatedTitleValue = tester.widget<Semantics>(
      find.byKey(const Key('tracked-subject-edit-title-value')),
    );
    expect(updatedTitleValue.properties.label, 'عنوان موضوع: عنوان جدید');
    expect(
      tester.widget<Semantics>(medicationNameValue).properties.label,
      'نام دارو: عنوان جدید',
    );

    await _enterMedicationValue(
      tester,
      rowMenuKey: 'tracked-subject-edit-medication-name-menu-button',
      customLabel: 'ویرایش نام دارو',
      inputKey: 'tracked-subject-edit-medication-name',
      value: 'نام نهایی دارو',
    );
    final titleValueFinder =
        find.byKey(const Key('tracked-subject-edit-title-value'));
    // The expanded medication editor can move the title row outside the
    // lazy ListView viewport. Scroll it back into the mounted range before
    // asking ensureVisible to resolve the finder.
    await tester.drag(
      find.byKey(const Key('tracked-subject-edit-scroll')),
      const Offset(0, 1200),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(titleValueFinder);
    await tester.pumpAndSettle();
    final titleValue = tester.widget<Semantics>(titleValueFinder);
    expect(titleValue.properties.label, 'عنوان موضوع: نام نهایی دارو');

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('tracked-subject-edit-confirm'));
    await tester.drag(
      find.byKey(const Key('tracked-subject-edit-scroll')),
      const Offset(0, -1200),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(repository.item.text, 'نام نهایی دارو');
    expect(repository.item.medicationName, 'نام نهایی دارو');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'combined occurrence picker persists an explicit date-only result',
      (tester) async {
    final subject = TimelineItem(
      id: 'edit-date-only-occurrence',
      type: TimelineItemType.call,
      text: 'تماس نمونه',
      createdAt: DateTime(2026, 12, 11, 9),
      subjectType: TrackedSubjectType.contact,
    );
    final repository = _MemoryTimelineRepository(subject);
    await tester.pumpWidget(
      MaterialApp(
        home: TrackedSubjectEditScreen(
          subject: subject,
          editTimelineItem: EditTimelineItem(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final occurrenceRow = find.byKey(
      const Key('tracked-subject-edit-occurrence'),
    );
    await tester.ensureVisible(occurrenceRow);
    await tester.tap(occurrenceRow);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        const Key('tracked-subject-edit-occurrence-custom-picker'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('jalali-calendar-grid')), findsOneWidget);
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('universal-time-picker-dialog')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('universal-time-without-time')));
    await tester.pumpAndSettle();

    final save = find.byKey(const Key('tracked-subject-edit-confirm'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(repository.item.occurredAt, isNotNull);
    expect(repository.item.occurredAtHasTime, isFalse);
    expect(repository.item.occurredAt!.hour, 0);
    expect(repository.item.occurredAt!.minute, 0);
    expect(tester.takeException(), isNull);
  });
}
