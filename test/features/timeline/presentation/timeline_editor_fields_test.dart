import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_editor_fields.dart';

void main() {
  testWidgets('unified date-time field is a single one-line control', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var picks = 0;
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
                dateKey: const Key('legacy-date-field'),
                timeKey: const Key('legacy-time-field'),
                dateTimeKey: const Key('combined-date-time-field'),
                dateLabel: 'تاریخ',
                dateValue: '۱۴۰۵/۰۹/۳۰',
                timeLabel: 'ساعت',
                timeValue: '۱۵:۲۳',
                dateTimeValue: 'دوشنبه ۳۰ آذر ۱۴۰۵ _ ۱۵:۲۳',
                onPickDate: () {},
                onPickTime: () {},
                onPickDateTime: () => picks++,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final combined = find.byKey(const Key('combined-date-time-field'));
    expect(combined, findsOneWidget);
    expect(find.byKey(const Key('legacy-time-field')), findsNothing);
    final value = tester.widget<Text>(
      find.descendant(of: combined, matching: find.byType(Text)),
    );
    expect(value.maxLines, 1);
    expect(value.softWrap, isFalse);
    await tester.tap(combined);
    expect(picks, 1);
    expect(tester.takeException(), isNull);
  });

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

  testWidgets('shared reminder date-time is one tappable line with recurrence', (
    tester,
  ) async {
    var picked = 0;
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
                value: 'دوشنبه ۳۰ آذر ۱۴۰۵ _ ۱۵:۲۳',
                emptyLabel: 'یادآوری تعیین نشده است',
                onPick: () => picked++,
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
    expect(find.byKey(const Key('shared-reminder-clear')), findsNothing);
    expect(find.byKey(const Key('shared-reminder-recurrence')), findsOneWidget);
    final value = tester.widget<Text>(
      find.byKey(const Key('shared-reminder-value')),
    );
    expect(value.maxLines, 1);
    expect(value.softWrap, isFalse);

    await tester.tap(find.byKey(const Key('shared-reminder-pick')));
    await tester.pumpAndSettle();

    expect(picked, 1);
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
                value: 'دوشنبه ۳۰ آذر ۱۴۰۵ _ ۱۵:۲۳',
                emptyLabel: 'یادآوری تعیین نشده است',
                onPick: () {},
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
}
