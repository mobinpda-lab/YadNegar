import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';

void main() {
  testWidgets(
      'date-time shortcut menu offers today, tomorrow, next week and custom',
      (tester) async {
    DateTime? selected;
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 9);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-date-time-shortcut-menu'),
              onPressed: () async {
                selected = await pickPersianTimelineDateTime(
                  context,
                  DateTime(2026, 8, 27, 14, 30),
                );
              },
              child: const Text('انتخاب تاریخ و ساعت'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-date-time-shortcut-menu')));
    await tester.pumpAndSettle();
    const weekdays = <int, String>{
      DateTime.saturday: 'شنبه',
      DateTime.sunday: 'یکشنبه',
      DateTime.monday: 'دوشنبه',
      DateTime.tuesday: 'سه‌شنبه',
      DateTime.wednesday: 'چهارشنبه',
      DateTime.thursday: 'پنجشنبه',
      DateTime.friday: 'جمعه',
    };
    expect(
      find.text('امروز بعداً (${weekdays[now.weekday]}، ۱۷:۰۰)'),
      findsOneWidget,
    );
    expect(find.textContaining('فردا ('), findsOneWidget);
    expect(find.textContaining('هفته آینده ('), findsOneWidget);
    expect(find.text('تاریخ و ساعت را انتخاب کنید'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('timeline-date-time-shortcut-tomorrow')),
    );
    await tester.pumpAndSettle();
    expect(selected, tomorrow);
  });

  testWidgets('timeline date-time helper inherits the app week-start scope',
      (tester) async {
    await tester.pumpWidget(
      CalendarWeekStartScope(
        firstWeekday: DateTime.monday,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('open-scoped-timeline-date-time'),
                onPressed: () => pickPersianTimelineDateTime(
                  context,
                  DateTime(2026, 8, 27, 14, 30),
                ),
                child: const Text('انتخاب تاریخ و ساعت'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-scoped-timeline-date-time')));
    await tester.pumpAndSettle();
    await tester
        .tap(find.byKey(const Key('timeline-date-time-shortcut-custom')));
    await tester.pumpAndSettle();

    const expected = <String>['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'];
    for (var index = 0; index < expected.length; index++) {
      expect(
        tester
            .widget<Text>(
              find.byKey(Key('jalali-weekday-header-$index')),
            )
            .data,
        expected[index],
      );
    }

    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-cancel')));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'timeline date-time picker stores the selected minute without hidden old seconds',
    (tester) async {
      DateTime? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('open-timeline-date-time'),
                onPressed: () async {
                  selected = await pickPersianTimelineDateTime(
                    context,
                    DateTime(2026, 8, 27, 14, 30, 45, 123, 456),
                  );
                },
                child: const Text('انتخاب تاریخ و ساعت'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('open-timeline-date-time')));
      await tester.pumpAndSettle();
      await tester
          .tap(find.byKey(const Key('timeline-date-time-shortcut-custom')));
      await tester.pumpAndSettle();

      // Keep the original date and proceed to the shared time picker.
      await tester.tap(find.byKey(const Key('jalali-date-confirm')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('universal-time-picker-dialog')),
        findsOneWidget,
      );

      // Select 09 and enter the exact non-five-minute value 37.
      await tester.tap(
        find.byKey(const Key('universal-time-hour-outer-9')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('universal-time-manual-toggle')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('universal-time-manual-input')),
        '۰۹:۳۷',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('universal-time-save')));
      await tester.pumpAndSettle();

      expect(selected, DateTime(2026, 8, 27, 9, 37));
      expect(selected!.second, 0);
      expect(selected!.millisecond, 0);
      expect(selected!.microsecond, 0);
    },
  );

  testWidgets('without-time action returns date-only separately from cancel',
      (tester) async {
    DateTime? selected;
    DateTime? dateOnly;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-date-only-picker'),
              onPressed: () async {
                selected = await pickPersianTimelineDateTime(
                  context,
                  DateTime(2026, 8, 27, 14, 30),
                  onDateOnly: (date) => dateOnly = date,
                );
              },
              child: const Text('انتخاب تاریخ'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-date-only-picker')));
    await tester.pumpAndSettle();
    await tester
        .tap(find.byKey(const Key('timeline-date-time-shortcut-custom')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('universal-time-without-time')), findsOneWidget);
    await tester.tap(find.byKey(const Key('universal-time-without-time')));
    await tester.pumpAndSettle();

    expect(selected, isNull);
    expect(dateOnly, DateTime(2026, 8, 27));
  });

  testWidgets(
    'future reminder helper inherits the app week-start scope',
    (tester) async {
      await tester.pumpWidget(
        CalendarWeekStartScope(
          firstWeekday: DateTime.monday,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  key: const Key('open-scoped-future-reminder'),
                  onPressed: () => pickPersianFutureReminderDateTime(
                    context,
                    DateTime(2026, 8, 27, 14, 30),
                  ),
                  child: const Text('انتخاب یادآور'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('open-scoped-future-reminder')));
      await tester.pumpAndSettle();
      await tester
          .tap(find.byKey(const Key('timeline-date-time-shortcut-custom')));
      await tester.pumpAndSettle();

      const expected = <String>['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'];
      for (var index = 0; index < expected.length; index++) {
        expect(
          tester
              .widget<Text>(
                find.byKey(Key('jalali-weekday-header-$index')),
              )
              .data,
          expected[index],
        );
      }

      await tester.tap(find.byKey(const Key('jalali-date-confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('universal-time-cancel')));
      await tester.pumpAndSettle();
    },
  );
}
