import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_editor_fields.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('date/time editor stays usable in RTL at 320dp ($brightness)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var datePicks = 0;
      var timePicks = 0;
      var clears = 0;
      final theme = brightness == Brightness.light
          ? ThemeData.light(useMaterial3: true)
          : ThemeData.dark(useMaterial3: true);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: TimelineDateTimeFieldGroup(
                  key: const Key('date-time-group'),
                  title: 'زمان پیگیری',
                  icon: Icons.event_outlined,
                  summary: '۱۴۰۵/۰۹/۲۴ - ۱۲:۳۰',
                  dateKey: const Key('date-field'),
                  timeKey: const Key('time-field'),
                  dateLabel: 'تاریخ',
                  dateValue: '۱۴۰۵/۰۹/۲۴',
                  timeLabel: 'ساعت',
                  timeValue: '۱۲:۳۰',
                  onPickDate: () => datePicks++,
                  onPickTime: () => timePicks++,
                  clearKey: const Key('clear-field'),
                  onClear: () => clears++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('date-field')), findsOneWidget);
      expect(find.byKey(const Key('time-field')), findsOneWidget);
      expect(find.byKey(const Key('clear-field')), findsOneWidget);

      await tester.tap(find.byKey(const Key('date-field')));
      await tester.tap(find.byKey(const Key('time-field')));
      await tester.tap(find.byKey(const Key('clear-field')));
      await tester.pumpAndSettle();

      expect(datePicks, 1);
      expect(timePicks, 1);
      expect(clears, 1);
      expect(tester.takeException(), isNull);
    });

  }

  testWidgets('date/time editor aligns fields side by side when width permits', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: TimelineDateTimeFieldGroup(
                title: 'زمان پیگیری',
                icon: Icons.event_outlined,
                dateKey: const Key('wide-date-field'),
                timeKey: const Key('wide-time-field'),
                dateLabel: 'تاریخ',
                dateValue: '۱۴۰۵/۰۹/۲۴',
                timeLabel: 'ساعت',
                timeValue: '۱۲:۳۰',
                onPickDate: () {},
                onPickTime: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final dateRect = tester.getRect(find.byKey(const Key('wide-date-field')));
    final timeRect = tester.getRect(find.byKey(const Key('wide-time-field')));
    expect(dateRect.top, timeRect.top);
    expect(dateRect.height, timeRect.height);
    expect(tester.takeException(), isNull);
  });

  testWidgets('date/time editor safely falls back to vertical layout with unbounded width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: TimelineDateTimeFieldGroup(
                title: 'زمان پیگیری',
                icon: Icons.event_outlined,
                dateKey: const Key('unbounded-date-field'),
                timeKey: const Key('unbounded-time-field'),
                dateLabel: 'تاریخ',
                dateValue: '۱۴۰۵/۰۹/۲۴',
                timeLabel: 'ساعت',
                timeValue: '۱۲:۳۰',
                onPickDate: () {},
                onPickTime: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final dateRect = tester.getRect(find.byKey(const Key('unbounded-date-field')));
    final timeRect = tester.getRect(find.byKey(const Key('unbounded-time-field')));
    expect(timeRect.top, greaterThan(dateRect.bottom));
  });

  testWidgets('shared reminder fields keep actions and recurrence together', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var picked = 0;
    var cleared = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: TimelineReminderFieldGroup(
                sectionKey: const Key('shared-reminder-section'),
                valueKey: const Key('shared-reminder-value'),
                pickKey: const Key('shared-reminder-pick'),
                clearKey: const Key('shared-reminder-clear'),
                value: '۱۴۰۵/۰۹/۲۵ - ۱۲:۳۰',
                emptyLabel: 'یادآوری تعیین نشده است',
                pickLabel: 'تنظیم یادآور',
                changeLabel: 'تغییر زمان',
                onPick: () => picked++,
                onClear: () => cleared++,
                recurrenceControl: DropdownButtonFormField<String>(
                  key: const Key('shared-reminder-recurrence'),
                  initialValue: 'daily',
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('روزانه')),
                  ],
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('shared-reminder-section')), findsOneWidget);
    expect(find.byKey(const Key('shared-reminder-value')), findsOneWidget);
    expect(find.byKey(const Key('shared-reminder-pick')), findsOneWidget);
    expect(find.byKey(const Key('shared-reminder-clear')), findsOneWidget);
    expect(find.byKey(const Key('shared-reminder-recurrence')), findsOneWidget);
    expect(find.byTooltip('تغییر زمان'), findsOneWidget);

    await tester.tap(find.byKey(const Key('shared-reminder-pick')));
    await tester.tap(find.byKey(const Key('shared-reminder-clear')));
    await tester.pumpAndSettle();

    expect(picked, 1);
    expect(cleared, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared reminder fields safely shrink-wrap with unbounded width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: TimelineReminderFieldGroup(
                sectionKey: const Key('unbounded-reminder-section'),
                valueKey: const Key('unbounded-reminder-value'),
                pickKey: const Key('unbounded-reminder-pick'),
                clearKey: const Key('unbounded-reminder-clear'),
                value: '۱۴۰۵/۰۹/۲۵ - ۱۲:۳۰',
                emptyLabel: 'یادآوری تعیین نشده است',
                pickLabel: 'تنظیم یادآور',
                changeLabel: 'تغییر زمان',
                onPick: () {},
                onClear: () {},
                recurrenceControl: const Text('تکرار روزانه'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('unbounded-reminder-section')), findsOneWidget);
    expect(find.byKey(const Key('unbounded-reminder-pick')), findsOneWidget);
    expect(find.text('تکرار روزانه'), findsOneWidget);
  });
  testWidgets('reminder row morphs from action label to value and clears independently', (
    tester,
  ) async {
    var picked = 0;
    var cleared = 0;
    String? value;
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(12),
                child: TimelineReminderFieldGroup(
                  sectionKey: const Key('morph-reminder-group'),
                  valueKey: const Key('morph-reminder-value'),
                  pickKey: const Key('morph-reminder-pick'),
                  clearKey: const Key('morph-reminder-clear'),
                  value: value,
                  emptyLabel: 'یادآوری تعیین نشده است',
                  pickLabel: 'تنظیم یادآور',
                  changeLabel: 'تغییر زمان',
                  onPick: () {
                    picked++;
                    setState(() => value = 'فردا، ساعت ۱۹:۰۰');
                  },
                  onClear: () {
                    cleared++;
                    setState(() => value = null);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('افزودن یادآور'), findsOneWidget);
    expect(find.byKey(const Key('morph-reminder-clear')), findsNothing);

    await tester.tap(find.byKey(const Key('morph-reminder-pick')));
    await tester.pumpAndSettle();

    expect(picked, 1);
    expect(find.text('افزودن یادآور'), findsNothing);
    expect(find.text('فردا، ساعت ۱۹:۰۰'), findsOneWidget);
    expect(find.byKey(const Key('morph-reminder-clear')), findsOneWidget);

    await tester.tap(find.byKey(const Key('morph-reminder-clear')));
    await tester.pumpAndSettle();

    expect(cleared, 1);
    expect(picked, 1, reason: 'Clear must not re-trigger the row editor.');
    expect(find.text('افزودن یادآور'), findsOneWidget);
    expect(find.text('فردا، ساعت ۱۹:۰۰'), findsNothing);
    expect(tester.takeException(), isNull);
  });

}
