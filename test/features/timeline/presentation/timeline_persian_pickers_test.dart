import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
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
    final todayLater = DateTime(now.year, now.month, now.day, 17);
    expect(
      find.text('امروز بعداً (${weekdays[now.weekday]}، ۱۷:۰۰)'),
      todayLater.isAfter(now) ? findsOneWidget : findsNothing,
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

  testWidgets('typed picker distinguishes explicit clear from cancellation',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-clear-picker'),
              onPressed: () async {
                result = await pickPersianTimelineDateTimeSelection(
                  context,
                  DateTime(2026, 8, 27, 14, 30),
                );
              },
              child: const Text('انتخاب'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-typed-clear-picker')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('timeline-date-time-shortcut-custom')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-clear')));
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateTimeCleared>());
  });

  testWidgets('typed picker returns DateOnly as a distinct value',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-date-only-picker'),
              onPressed: () async {
                result = await pickPersianTimelineDateTimeSelection(
                  context,
                  DateTime(2026, 8, 27, 14, 30),
                );
              },
              child: const Text('انتخاب'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-typed-date-only-picker')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('timeline-date-time-shortcut-custom')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-without-time')));
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateOnlySelection>());
    final dateOnly = (result! as PersianDateOnlySelection).value;
    expect(dateOnly, DateTime(2026, 8, 27));
  });

  testWidgets('typed picker returns minute-precision date-time values',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-date-time-picker'),
              onPressed: () async {
                result = await pickPersianTimelineDateTimeSelection(
                  context,
                  DateTime(2026, 8, 27, 14, 30, 45, 123, 456),
                );
              },
              child: const Text('انتخاب'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-typed-date-time-picker')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('timeline-date-time-shortcut-tomorrow')),
    );
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateTimeWithTimeSelection>());
    final value = (result! as PersianDateTimeWithTimeSelection).value;
    expect(value.hour, 9);
    expect(value.minute, 0);
    expect(value.second, 0);
    expect(value.millisecond, 0);
    expect(value.microsecond, 0);
  });

  testWidgets('typed picker reports cancellation without clearing the value',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-cancel-picker'),
              onPressed: () async {
                result = await pickPersianTimelineDateTimeSelection(
                  context,
                  DateTime(2026, 8, 27, 14, 30),
                );
              },
              child: const Text('انتخاب'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-typed-cancel-picker')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('timeline-date-time-shortcut-custom')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('لغو').last);
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateTimeCancelled>());
  });
  testWidgets('typed date-only selection preserves an existing clock value',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-date-selection-preserve-time'),
              onPressed: () async {
                result = await pickPersianTimelineDateSelection(
                  context,
                  DateTime(2026, 8, 27, 14, 30, 45),
                  preserveTime: true,
                );
              },
              child: const Text('انتخاب تاریخ'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(
      find.byKey(const Key('open-typed-date-selection-preserve-time')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateTimeWithTimeSelection>());
    final value = (result! as PersianDateTimeWithTimeSelection).value;
    expect(value, DateTime(2026, 8, 27, 14, 30));
  });

  testWidgets('typed date-only selection keeps date-only intent',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-date-only-selection'),
              onPressed: () async {
                result = await pickPersianTimelineDateSelection(
                  context,
                  DateTime(2026, 8, 27, 14, 30),
                );
              },
              child: const Text('انتخاب تاریخ'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-typed-date-only-selection')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateOnlySelection>());
    expect(
      (result! as PersianDateOnlySelection).value,
      DateTime(2026, 8, 27),
    );
  });

  testWidgets('typed date-only selection distinguishes clear from cancel',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-date-clear-selection'),
              onPressed: () async {
                result = await pickPersianTimelineDateSelection(
                  context,
                  DateTime(2026, 8, 27, 14, 30),
                );
              },
              child: const Text('انتخاب تاریخ'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-typed-date-clear-selection')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-clear')));
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateTimeCleared>());
  });

  testWidgets('typed date-only selection reports cancel without clearing',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-date-cancel-selection'),
              onPressed: () async {
                result = await pickPersianTimelineDateSelection(
                  context,
                  DateTime(2026, 8, 27, 14, 30),
                );
              },
              child: const Text('انتخاب تاریخ'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-typed-date-cancel-selection')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('لغو').last);
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateTimeCancelled>());
  });

  testWidgets('typed time selection skips calendar when a date already exists',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-existing-date-time'),
              onPressed: () async {
                result = await pickPersianTimelineTimeSelection(
                  context,
                  DateTime(2026, 8, 27, 14, 30),
                  fallbackDateTime: DateTime(2026, 8, 28),
                );
              },
              child: const Text('انتخاب ساعت'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-typed-existing-date-time')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('universal-time-picker-dialog')), findsOneWidget);
    expect(find.byKey(const Key('jalali-date-confirm')), findsNothing);
    await tester.tap(find.byKey(const Key('universal-time-hour-outer-9')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('universal-time-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-save')));
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateTimeWithTimeSelection>());
    expect(
      (result! as PersianDateTimeWithTimeSelection).value,
      DateTime(2026, 8, 27, 9, 30),
    );
  });

  testWidgets(
      'typed time selection keeps missing-date draft uncommitted on cancel',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-missing-date-time'),
              onPressed: () async {
                result = await pickPersianTimelineTimeSelection(
                  context,
                  null,
                  fallbackDateTime: DateTime(2026, 8, 27, 14, 30),
                );
              },
              child: const Text('انتخاب ساعت'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-typed-missing-date-time')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('universal-time-picker-dialog')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('universal-time-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-cancel')));
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateTimeCancelled>());
  });

  testWidgets('typed time selection returns DateOnly separately from cancel',
      (tester) async {
    PersianDateTimeSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-typed-time-date-only'),
              onPressed: () async {
                result = await pickPersianTimelineTimeSelection(
                  context,
                  null,
                  fallbackDateTime: DateTime(2026, 8, 27, 14, 30),
                );
              },
              child: const Text('انتخاب ساعت'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-typed-time-date-only')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-without-time')));
    await tester.pumpAndSettle();

    expect(result, isA<PersianDateOnlySelection>());
    expect(
      (result! as PersianDateOnlySelection).value,
      DateTime(2026, 8, 27),
    );
  });

  test('date-time presets omit the fixed today-later time after 17:00', () {
    final beforeFive = buildYadNegarDateTimePresets(
      now: DateTime(2026, 12, 26, 16, 59, 59),
      firstWeekday: DateTime.saturday,
    );
    final atFive = buildYadNegarDateTimePresets(
      now: DateTime(2026, 12, 26, 17),
      firstWeekday: DateTime.saturday,
    );
    final afterFive = buildYadNegarDateTimePresets(
      now: DateTime(2026, 12, 26, 18),
      firstWeekday: DateTime.saturday,
    );

    expect(beforeFive.map((preset) => preset.id), contains('today-later'));
    expect(atFive.map((preset) => preset.id), isNot(contains('today-later')));
    expect(
        afterFive.map((preset) => preset.id), isNot(contains('today-later')));
    expect(
      afterFive.map((preset) => preset.id),
      containsAll(<String>['tomorrow', 'next-week']),
    );
  });

  test('date-time presets retain today-later when 17:00 is still ahead', () {
    final presets = buildYadNegarDateTimePresets(
      now: DateTime(2026, 12, 26, 16, 59),
      firstWeekday: DateTime.saturday,
    );

    final todayLater = presets.singleWhere(
      (preset) => preset.id == 'today-later',
    );
    expect(todayLater.value, DateTime(2026, 12, 26, 17));
  });
}
