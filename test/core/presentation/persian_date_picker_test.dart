import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';

String _formatNamedJalaliDate(DateTime value) {
  const formatter = PersianDateTimeFormatter();
  const monthNames = <String>[
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];
  final jalali = formatter.toJalali(value);
  return '${formatter.persianDigits('${jalali.day}')} '
      '${monthNames[jalali.month - 1]} '
      '${formatter.persianDigits('${jalali.year}')}';
}

void main() {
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

  testWidgets('week-end and next-week shortcuts use the configured week start',
      (tester) async {
    DateTime? selected;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysUntilSunday = (DateTime.sunday - today.weekday + 7) % 7;
    final expectedWeekEnd = today.add(Duration(days: daysUntilSunday));
    final daysUntilMonday = (DateTime.monday - today.weekday + 7) % 7;
    final expectedNextWeek = today.add(
      Duration(days: daysUntilMonday == 0 ? 7 : daysUntilMonday),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-configured-week-calendar'),
              onPressed: () async {
                selected = await showYadNegarPersianDatePicker(
                  context: context,
                  initialDate: today,
                  firstWeekday: DateTime.monday,
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-configured-week-calendar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-shortcut-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    expect(selected, expectedWeekEnd);

    await tester.tap(find.byKey(const Key('open-configured-week-calendar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-shortcut-5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    expect(selected, expectedNextWeek);
  });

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

  testWidgets('today shortcut selects the current local calendar date',
      (tester) async {
    DateTime? selected;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-shortcut-calendar'),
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

    await tester.tap(find.byKey(const Key('open-shortcut-calendar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-shortcut-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();

    expect(selected, today);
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

  testWidgets('six quick-date shortcuts and custom-date shortcut work',
      (tester) async {
    DateTime? selected;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expected = <DateTime>[
      today.subtract(const Duration(days: 1)),
      today,
      today.add(const Duration(days: 1)),
      today.add(const Duration(days: 2)),
      today.add(Duration(days: (DateTime.friday - today.weekday + 7) % 7)),
      today.add(
        Duration(
          days: (() {
            final daysUntilSaturday =
                (DateTime.saturday - today.weekday + 7) % 7;
            return daysUntilSaturday == 0 ? 7 : daysUntilSaturday;
          })(),
        ),
      ),
    ];
    expect(
      expected[5].difference(today).inDays,
      inInclusiveRange(1, 7),
      reason: 'next week must be the immediate next Saturday',
    );

    await tester.pumpWidget(
      TooltipVisibility(
        visible: false,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('open-all-shortcuts-calendar'),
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
      ),
    );

    await tester.tap(find.byKey(const Key('open-all-shortcuts-calendar')));
    await tester.pumpAndSettle();
    for (var index = 0; index < expected.length; index++) {
      await tester.tap(find.byKey(ValueKey('jalali-shortcut-$index')));
      await tester.pumpAndSettle();
      final selectedLabel = tester.widget<Text>(
        find.byKey(const Key('persian-date-selected-label')),
      );
      expect(
        selectedLabel.data,
        _formatNamedJalaliDate(expected[index]),
        reason: 'shortcut index $index',
      );
    }
    await tester.tap(find.byKey(const Key('jalali-shortcut-6')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('jalali-month-year-grid')), findsOneWidget);
    await tester
        .ensureVisible(find.byKey(const Key('jalali-month-year-cancel')));
    await tester.tap(find.byKey(const Key('jalali-month-year-cancel')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();
    expect(selected, expected.last);
  });
}
