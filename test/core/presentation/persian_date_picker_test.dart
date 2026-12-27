import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/calendar_system_preference.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

void main() {
  testWidgets('uses the shared Gregorian picker when Gregorian is active',
      (tester) async {
    YadNegarCalendarRuntime.configure(
      () => YadNegarEffectiveCalendar.gregorian,
    );
    addTearDown(YadNegarCalendarRuntime.reset);
    DateTime? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-gregorian-calendar'),
              onPressed: () async {
                selected = await showYadNegarPersianDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 8, 27),
                  firstWeekday: DateTime.monday,
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-gregorian-calendar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gregorian-calendar-grid')), findsOneWidget);
    expect(find.byKey(const Key('jalali-calendar-grid')), findsNothing);
    const expectedWeekdays = <String>['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'];
    for (var index = 0; index < expectedWeekdays.length; index++) {
      expect(
        tester
            .widget<Text>(
              find.byKey(Key('gregorian-weekday-header-$index')),
            )
            .data,
        expectedWeekdays[index],
      );
    }
    await tester.tap(
      find.byKey(const Key('gregorian-calendar-day-2026-8-28')),
    );
    await tester.pump();
    await tester.tap(find.text('تأیید'));
    await tester.pumpAndSettle();

    expect(selected, DateTime(2026, 8, 28));
  });

  testWidgets('date picker inherits the app calendar week-start scope',
      (tester) async {
    await tester.pumpWidget(
      CalendarWeekStartScope(
        firstWeekday: DateTime.monday,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('open-scoped-calendar'),
                onPressed: () => showYadNegarPersianDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 8, 27),
                ),
                child: const Text('باز کردن'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-scoped-calendar')));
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
  });

  testWidgets('calendar header follows the configured first weekday',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-monday-first-calendar'),
              onPressed: () => showYadNegarPersianDatePicker(
                context: context,
                initialDate: DateTime(2026, 8, 27),
                firstWeekday: DateTime.monday,
              ),
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-monday-first-calendar')));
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
  });

  testWidgets(
    'date picker shows six shortcuts and applies next-week date',
    (tester) async {
      DateTime? selected;
      final now = DateTime(2026, 12, 26, 10);
      await tester.pumpWidget(
        CalendarWeekStartScope(
          firstWeekday: DateTime.saturday,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  key: const Key('open-calendar-with-shortcuts'),
                  onPressed: () async {
                    selected = await showYadNegarPersianDatePicker(
                      context: context,
                      initialDate: now,
                      clock: () => now,
                    );
                  },
                  child: const Text('باز کردن'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('open-calendar-with-shortcuts')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('jalali-date-shortcuts')), findsOneWidget);
      for (final label in <String>[
        'دیروز',
        'امروز',
        'فردا',
        'پس‌فردا',
        'آخر هفته',
        'هفته آینده',
      ]) {
        expect(find.text(label), findsOneWidget);
      }

      final nextWeek = find.byKey(const Key('jalali-date-shortcut-next-week'));
      await tester.ensureVisible(nextWeek);
      await tester.tap(nextWeek);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('jalali-date-confirm')));
      await tester.pumpAndSettle();
      expect(selected, DateTime(2027, 1, 2));
    },
  );

  testWidgets(
      'Arvin-style Jalali picker shows year and selected date and returns Gregorian date',
      (tester) async {
    DateTime? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-calendar'),
              onPressed: () async {
                selected = await showYadNegarPersianDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 8, 27),
                  firstDate: DateTime(2020, 1, 1),
                  lastDate: DateTime(2030, 12, 31),
                  helpText: 'انتخاب تاریخ پیگیری',
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-calendar')));
    await tester.pumpAndSettle();
    expect(find.text('انتخاب تاریخ پیگیری'), findsOneWidget);
    expect(find.text('شهریور ۱۴۰۵'), findsOneWidget);
    expect(find.textContaining('۱۴۰۵'), findsWidgets);
    expect(find.text('۵ شهریور ۱۴۰۵'), findsOneWidget);
    expect(find.byKey(const Key('jalali-calendar-grid')), findsOneWidget);
    await tester.tap(find.byKey(const Key('jalali-day-6')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    expect(selected, DateTime(2026, 8, 28));
  });

  testWidgets('date and time can be cleared from below the calendar grid',
      (tester) async {
    DateTime? selected;
    var cleared = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-clearable-calendar'),
              onPressed: () async {
                selected = await showYadNegarPersianDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 8, 28),
                  onClear: () => cleared = true,
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-clearable-calendar')));
    await tester.pumpAndSettle();
    final grid = tester.getRect(find.byKey(const Key('jalali-calendar-grid')));
    final clear = tester.getRect(find.byKey(const Key('jalali-date-clear')));
    expect(clear.top, greaterThanOrEqualTo(grid.bottom));
    await tester.ensureVisible(find.byKey(const Key('jalali-date-clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-clear')));
    await tester.pumpAndSettle();
    expect(cleared, isTrue);
    expect(selected, isNull);
  });

  testWidgets('month and year selector applies the chosen Jalali month',
      (tester) async {
    DateTime? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-month-year-calendar'),
              onPressed: () async {
                selected = await showYadNegarPersianDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 8, 27),
                  firstDate: DateTime(2020, 1, 1),
                  lastDate: DateTime(2030, 12, 31),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-month-year-calendar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-month-year-open')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('jalali-month-year-grid')), findsOneWidget);
    expect(
        find.byKey(const Key('jalali-month-year-year-wheel')), findsOneWidget);
    expect(find.byKey(const Key('jalali-month-year-month-wheel-box')),
        findsOneWidget);
    expect(find.byKey(const Key('jalali-calendar-grid')), findsNothing);

    await tester.enterText(
      find.byKey(const Key('jalali-month-year-year')),
      '۱۴۰۶',
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('jalali-month-option-7')));
    await tester.tap(find.byKey(const Key('jalali-month-option-7')));
    await tester.pumpAndSettle();
    await tester
        .ensureVisible(find.byKey(const Key('jalali-month-year-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-month-year-confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('jalali-calendar-grid')), findsOneWidget);
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();

    expect(
        selected,
        const PersianDateTimeFormatter().toGregorian(
          const JalaliDate(1406, 7, 5),
        ));
  });

  testWidgets('default Jalali year navigation has no arbitrary century limit',
      (tester) async {
    DateTime? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-unbounded-year-calendar'),
              onPressed: () async {
                selected = await showYadNegarPersianDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 8, 27),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    Future<void> chooseYear(int year) async {
      await tester.tap(find.byKey(const Key('open-unbounded-year-calendar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('jalali-month-year-open')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('jalali-month-year-year')),
        const PersianDateTimeFormatter().persianDigits('$year'),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const Key('jalali-month-year-confirm')),
            )
            .onPressed,
        isNotNull,
      );
      await tester
          .ensureVisible(find.byKey(const Key('jalali-month-option-7')));
      await tester.tap(find.byKey(const Key('jalali-month-option-7')));
      await tester.pumpAndSettle();
      await tester
          .ensureVisible(find.byKey(const Key('jalali-month-year-confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('jalali-month-year-confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('jalali-date-confirm')));
      await tester.pumpAndSettle();
    }

    await chooseYear(1200);
    expect(
      selected,
      const PersianDateTimeFormatter().toGregorian(
        const JalaliDate(1200, 7, 5),
      ),
    );

    await chooseYear(1600);
    expect(
      selected,
      const PersianDateTimeFormatter().toGregorian(
        const JalaliDate(1600, 7, 5),
      ),
    );
  });

  testWidgets('default calendar starts at the first supported Jalali year',
      (tester) async {
    DateTime? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-minimum-jalali-year-calendar'),
              onPressed: () async {
                selected = await showYadNegarPersianDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 8, 27),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(
      find.byKey(const Key('open-minimum-jalali-year-calendar')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-month-year-open')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('jalali-month-year-year')),
      '۰',
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('jalali-month-year-confirm')),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(
      find.byKey(const Key('jalali-month-year-year')),
      '۱',
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('jalali-month-year-confirm')),
          )
          .onPressed,
      isNotNull,
    );

    await tester.ensureVisible(
      find.byKey(const Key('jalali-month-year-month-wheel-box')),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('jalali-month-year-grid')),
      const Offset(0, 200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-month-option-1')));
    await tester.pumpAndSettle();
    await tester
        .ensureVisible(find.byKey(const Key('jalali-month-year-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-month-year-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();

    expect(
      selected,
      const PersianDateTimeFormatter().toGregorian(
        const JalaliDate(1, 1, 5),
      ),
    );
  });

  testWidgets('explicit date bounds remain enforced by direct year entry',
      (tester) async {
    DateTime? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-bounded-year-calendar'),
              onPressed: () async {
                selected = await showYadNegarPersianDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 8, 27),
                  firstDate: DateTime(2020, 1, 1),
                  lastDate: DateTime(2030, 12, 31),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-bounded-year-calendar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-month-year-open')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('jalali-month-year-year')),
      '۱۵۰۰',
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('jalali-month-year-confirm')),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(
      find.byKey(const Key('jalali-month-year-year')),
      '۱۴۰۶',
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('jalali-month-year-confirm')),
          )
          .onPressed,
      isNotNull,
    );
    await tester.ensureVisible(find.byKey(const Key('jalali-month-option-7')));
    await tester.tap(find.byKey(const Key('jalali-month-option-7')));
    await tester.pumpAndSettle();
    await tester
        .ensureVisible(find.byKey(const Key('jalali-month-year-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-month-year-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();

    expect(
      selected,
      const PersianDateTimeFormatter().toGregorian(
        const JalaliDate(1406, 7, 5),
      ),
    );
  });

  testWidgets('Jalali day and month-year controls use central radius tokens',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-token-date'),
              onPressed: () => showYadNegarPersianDatePicker(
                context: context,
                initialDate: DateTime(2026, 8, 27),
              ),
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-token-date')));
    await tester.pumpAndSettle();

    final day = tester.widget<InkWell>(
      find.byKey(const ValueKey('jalali-day-5')),
    );
    expect(day.borderRadius, BorderRadius.circular(YadNegarRadii.pill));

    await tester.tap(find.byKey(const ValueKey('jalali-month-year-open')));
    await tester.pumpAndSettle();
    final monthWheel = tester.widget<Container>(
      find.byKey(const ValueKey('jalali-month-year-month-wheel-box')),
    );
    final decoration = monthWheel.decoration! as BoxDecoration;
    expect(
        decoration.borderRadius, BorderRadius.circular(YadNegarRadii.control));
  });
}
