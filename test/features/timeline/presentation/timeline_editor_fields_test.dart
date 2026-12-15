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
}
