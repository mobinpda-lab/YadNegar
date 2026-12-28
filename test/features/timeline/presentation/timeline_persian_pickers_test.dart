import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/core/time/yadnegar_temporal_engine.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';

void main() {
  testWidgets(
      'date-time shortcut menu offers today, tomorrow, next week and custom',
      (tester) async {
    DateTime? selected;
    final now = DateTime(2026, 12, 26, 10, 15);
    final tomorrow = DateTime(2026, 12, 27, 14, 30);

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
                  clock: () => now,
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
    expect(find.textContaining('امروز بعداً ('), findsOneWidget);
    expect(find.textContaining('یک ساعت بعد ('), findsOneWidget);
    expect(find.textContaining('یک روز بعد ('), findsOneWidget);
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
    await tester.ensureVisible(find.byKey(const Key('jalali-date-clear')));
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
                  clock: () => DateTime(2026, 12, 26, 10, 15),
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
    expect(value, DateTime(2026, 12, 27, 14, 30));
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
    await tester.ensureVisible(find.byKey(const Key('jalali-date-clear')));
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

  test('today-later is twelve hours ahead unless it crosses midnight', () {
    expect(
      YadNegarTemporalEngine.todayLater(DateTime(2026, 12, 26, 4)),
      DateTime(2026, 12, 26, 16),
    );
    expect(
      YadNegarTemporalEngine.todayLater(DateTime(2026, 12, 26, 18)),
      DateTime(2026, 12, 27, 7),
    );
    expect(
      YadNegarTemporalEngine.todayLater(DateTime(2026, 12, 26, 23, 30)),
      DateTime(2026, 12, 27, 7),
    );
  });

  test(
      'date-time presets use current phone time and preserve selected clock time',
      () {
    final now = DateTime(2026, 12, 26, 10, 15);
    final selectedTime = DateTime(2026, 8, 27, 14, 30);
    final presets = buildYadNegarDateTimePresets(
      now: now,
      firstWeekday: DateTime.saturday,
      preserveTimeFrom: selectedTime,
    );
    DateTime value(String id) =>
        presets.singleWhere((item) => item.id == id).value;

    expect(value('today-later'), DateTime(2026, 12, 26, 22, 15));
    expect(value('one-hour-later'), DateTime(2026, 12, 26, 11, 15));
    expect(value('one-day-later'), DateTime(2026, 12, 27, 10, 15));
    expect(value('tomorrow'), DateTime(2026, 12, 27, 14, 30));
    expect(value('next-week'), DateTime(2027, 1, 2, 14, 30));
  });

  test('weekend follows the configured calendar week end', () {
    expect(
      YadNegarTemporalEngine.weekEndDate(
        DateTime(2026, 12, 26, 10),
        DateTime.saturday,
      ),
      DateTime(2027, 1, 1),
    );
    expect(
      YadNegarTemporalEngine.weekEndDate(
        DateTime(2026, 12, 26, 10),
        DateTime.monday,
      ),
      DateTime(2026, 12, 27),
    );
    expect(
      YadNegarTemporalEngine.weekEndDate(
        DateTime(2026, 12, 25, 10),
        DateTime.saturday,
      ),
      DateTime(2026, 12, 25),
    );
  });

  test('next week means the next configured week-start day', () {
    expect(
      YadNegarTemporalEngine.nextWeekStartDate(
        DateTime(2026, 12, 25, 16),
        DateTime.saturday,
      ),
      DateTime(2026, 12, 26),
    );
    expect(
      YadNegarTemporalEngine.nextWeekStartDate(
        DateTime(2026, 12, 26, 16),
        DateTime.saturday,
      ),
      DateTime(2027, 1, 2),
    );
    expect(
      YadNegarTemporalEngine.nextWeekStartDate(
        DateTime(2026, 12, 26, 16),
        DateTime.monday,
      ),
      DateTime(2026, 12, 28),
    );
  });

  test(
    'detail presets preserve seven-day meaning and date-only intent',
    () {
      final now = DateTime(2026, 12, 26, 16, 20);
      final timed = buildYadNegarDatePresets(
        now: now,
        current: DateTime(2026, 12, 25, 17, 26),
        hasTime: true,
      );
      expect(
        timed.singleWhere((item) => item.id == 'next-week').value,
        DateTime(2027, 1, 2, 17, 26),
      );

      final dateOnly = buildYadNegarDatePresets(
        now: now,
        current: null,
        hasTime: false,
      );
      final nextWeek =
          dateOnly.singleWhere((item) => item.id == 'next-week').value;
      expect(nextWeek, DateTime(2027, 1, 2));
      expect(nextWeek.hour, 0);
    },
  );

  test('detail date shortcuts preserve time and follow configured week start',
      () {
    final now = DateTime(2026, 12, 26, 16, 20);
    final timed = buildYadNegarDatePresets(
      now: now,
      current: DateTime(2026, 12, 25, 17, 26),
      hasTime: true,
      firstWeekday: DateTime.monday,
    );
    DateTime timedValue(String id) =>
        timed.singleWhere((preset) => preset.id == id).value;

    expect(timedValue('yesterday'), DateTime(2026, 12, 25, 17, 26));
    expect(timedValue('today'), DateTime(2026, 12, 26, 17, 26));
    expect(timedValue('tomorrow'), DateTime(2026, 12, 27, 17, 26));
    expect(
      timedValue('day-after-tomorrow'),
      DateTime(2026, 12, 28, 17, 26),
    );
    expect(timedValue('weekend'), DateTime(2026, 12, 27, 17, 26));
    expect(
      timedValue('next-week-start'),
      DateTime(2026, 12, 28, 17, 26),
    );
    // The established «هفته بعد» remains +7 calendar days, not week-start.
    expect(timedValue('next-week'), DateTime(2027, 1, 2, 17, 26));

    final dateOnly = buildYadNegarDatePresets(
      now: now,
      current: null,
      hasTime: false,
      firstWeekday: DateTime.monday,
    );
    DateTime dateOnlyValue(String id) =>
        dateOnly.singleWhere((preset) => preset.id == id).value;

    expect(dateOnlyValue('yesterday'), DateTime(2026, 12, 25));
    expect(dateOnlyValue('today'), DateTime(2026, 12, 26));
    expect(dateOnlyValue('tomorrow'), DateTime(2026, 12, 27));
    expect(dateOnlyValue('day-after-tomorrow'), DateTime(2026, 12, 28));
    expect(dateOnlyValue('weekend'), DateTime(2026, 12, 27));
    expect(dateOnlyValue('next-week-start'), DateTime(2026, 12, 28));
    expect(dateOnlyValue('next-week'), DateTime(2027, 1, 2));
    for (final preset in dateOnly) {
      if (!preset.id.startsWith('before-')) {
        expect(preset.hasTime, isFalse);
        expect(preset.value.hour, 0);
        expect(preset.value.minute, 0);
      }
    }
  });

  test('reminder presets are calculated from the topic date and time', () {
    final now = DateTime(2026, 12, 26, 10);
    final topicDateTime = DateTime(2026, 12, 30, 14, 30);
    final presets = buildYadNegarDatePresets(
      now: now,
      current: null,
      hasTime: false,
      relativeTo: topicDateTime,
      relativeToHasTime: true,
    );
    DateTime reminder(String id) =>
        presets.singleWhere((preset) => preset.id == id).value;

    expect(reminder('before-15-minutes'), DateTime(2026, 12, 30, 14, 15));
    expect(reminder('before-1-hour'), DateTime(2026, 12, 30, 13, 30));
    expect(reminder('before-1-day'), DateTime(2026, 12, 29, 14, 30));
    expect(
      presets.singleWhere((preset) => preset.id == 'before-1-hour').hasTime,
      isTrue,
    );
    expect(
      presets.singleWhere((preset) => preset.id == 'tomorrow').hasTime,
      isFalse,
    );
  });

  test('reminder action presets anchor to the planned topic time', () {
    final now = DateTime(2026, 12, 28, 9);
    final plannedAt = DateTime(2026, 12, 30, 10);
    final presets = buildYadNegarReminderDateTimePresets(
      now: now,
      plannedAt: plannedAt,
      plannedAtHasTime: true,
    );

    expect(
      presets.map((preset) => preset.id).toList(),
      [
        'at-planned-time',
        'before-15-minutes',
        'before-1-hour',
        'before-1-day',
      ],
    );
    expect(presets.first.value, plannedAt);
    expect(presets[1].value, DateTime(2026, 12, 30, 9, 45));
    expect(presets[2].value, DateTime(2026, 12, 30, 9));
    expect(presets[3].value, DateTime(2026, 12, 29, 10));
  });

  test('reminder action presets omit elapsed offsets and date-only targets',
      () {
    final now = DateTime(2026, 12, 28, 9);
    final soon = buildYadNegarReminderDateTimePresets(
      now: now,
      plannedAt: DateTime(2026, 12, 28, 9, 10),
      plannedAtHasTime: true,
    );
    final dateOnly = buildYadNegarReminderDateTimePresets(
      now: now,
      plannedAt: DateTime(2026, 12, 30),
      plannedAtHasTime: false,
    );

    expect(soon.map((preset) => preset.id).toList(), ['at-planned-time']);
    expect(dateOnly, isEmpty);
  });

  test('reminder offsets require a future topic time', () {
    final now = DateTime(2026, 12, 26, 10);
    final dateOnly = buildYadNegarDatePresets(
      now: now,
      current: null,
      hasTime: false,
      relativeTo: DateTime(2026, 12, 30),
      relativeToHasTime: false,
    );
    final pastOffsets = buildYadNegarDatePresets(
      now: now,
      current: null,
      hasTime: false,
      relativeTo: DateTime(2026, 12, 26, 9),
      relativeToHasTime: true,
    );
    expect(
      dateOnly.where((preset) => preset.id.startsWith('before-')),
      isEmpty,
    );
    expect(
      pastOffsets.where((preset) => preset.id.startsWith('before-')),
      isEmpty,
    );
  });
}
Formatted 1 file (1 changed) in 0.33 seconds.
