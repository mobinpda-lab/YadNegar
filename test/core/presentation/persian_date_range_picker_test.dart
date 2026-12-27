import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/calendar_system_preference.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/persian_date_range_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

void main() {
  testWidgets('Gregorian range grid honors configured week start',
      (tester) async {
    YadNegarCalendarRuntime.configure(
      () => YadNegarEffectiveCalendar.gregorian,
    );
    addTearDown(YadNegarCalendarRuntime.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-gregorian-range'),
              onPressed: () => showYadNegarPersianDateRangePicker(
                context: context,
                firstWeekday: DateTime.monday,
              ),
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-gregorian-range')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('gregorian-date-range-dialog')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('gregorian-calendar-grid')), findsOneWidget);
    const expected = <String>['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'];
    for (var index = 0; index < expected.length; index++) {
      expect(
        tester
            .widget<Text>(
              find.byKey(Key('gregorian-weekday-header-$index')),
            )
            .data,
        expected[index],
      );
    }
  });

  testWidgets('Gregorian optional range preserves start-only behavior',
      (tester) async {
    YadNegarCalendarRuntime.configure(
      () => YadNegarEffectiveCalendar.gregorian,
    );
    addTearDown(YadNegarCalendarRuntime.reset);
    DateTimeRange? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-gregorian-optional-range'),
              onPressed: () async {
                selected = await showYadNegarPersianDateRangePicker(
                  context: context,
                  firstWeekday: DateTime.saturday,
                  requireEnd: false,
                  clock: () => DateTime(2026, 12, 27),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-gregorian-optional-range')));
    await tester.pumpAndSettle();
    final selectedDay =
        find.byKey(const Key('gregorian-calendar-day-2026-12-27'));
    await tester.ensureVisible(selectedDay);
    await tester.pumpAndSettle();
    await tester.tap(selectedDay);
    await tester.pump();
    await tester.tap(find.byKey(const Key('gregorian-date-range-confirm')));
    await tester.pumpAndSettle();

    expect(
      selected,
      DateTimeRange(
        start: DateTime(2026, 12, 27),
        end: DateTime(2026, 12, 27),
      ),
    );
  });

  testWidgets('Gregorian required range enforces an explicit end date',
      (tester) async {
    YadNegarCalendarRuntime.configure(
      () => YadNegarEffectiveCalendar.gregorian,
    );
    addTearDown(YadNegarCalendarRuntime.reset);
    DateTimeRange? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-gregorian-required-range'),
              onPressed: () async {
                selected = await showYadNegarPersianDateRangePicker(
                  context: context,
                  requireEnd: true,
                  clock: () => DateTime(2026, 12, 27),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-gregorian-required-range')));
    await tester.pumpAndSettle();
    final confirm = tester.widget<FilledButton>(
      find.byKey(const Key('gregorian-date-range-confirm')),
    );
    expect(confirm.onPressed, isNull);

    final firstDay =
        find.byKey(const Key('gregorian-calendar-day-2026-12-27'));
    await tester.ensureVisible(firstDay);
    await tester.pumpAndSettle();
    await tester.tap(firstDay);
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('gregorian-date-range-confirm')),
          )
          .onPressed,
      isNull,
    );
    final endDay =
        find.byKey(const Key('gregorian-calendar-day-2026-12-29'));
    await tester.ensureVisible(endDay);
    await tester.pumpAndSettle();
    await tester.tap(endDay);
    await tester.pump();
    await tester.tap(find.byKey(const Key('gregorian-date-range-confirm')));
    await tester.pumpAndSettle();

    expect(
      selected,
      DateTimeRange(
        start: DateTime(2026, 12, 27),
        end: DateTime(2026, 12, 29),
      ),
    );
  });

  testWidgets('date-range picker inherits the app calendar week-start scope',
      (tester) async {
    await tester.pumpWidget(
      CalendarWeekStartScope(
        firstWeekday: DateTime.monday,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('open-scoped-range'),
                onPressed: () => showYadNegarPersianDateRangePicker(
                  context: context,
                  initialRange: null,
                ),
                child: const Text('باز کردن'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-scoped-range')));
    await tester.pumpAndSettle();

    const expected = <String>['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'];
    for (var index = 0; index < expected.length; index++) {
      expect(
        tester
            .widget<Text>(
              find.byKey(Key('persian-range-weekday-header-$index')),
            )
            .data,
        expected[index],
      );
    }
    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();
  });

  testWidgets('date-range calendar header and grid honor configured week start',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-monday-first-range'),
              onPressed: () => showYadNegarPersianDateRangePicker(
                context: context,
                initialRange: null,
                firstWeekday: DateTime.monday,
              ),
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-monday-first-range')));
    await tester.pumpAndSettle();
    const expected = <String>['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'];
    for (var index = 0; index < expected.length; index++) {
      expect(
        tester
            .widget<Text>(
              find.byKey(Key('persian-range-weekday-header-$index')),
            )
            .data,
        expected[index],
      );
    }
    expect(find.byKey(const Key('persian-calendar-grid')), findsOneWidget);
  });

  testWidgets(
      'range calendar is fully Persian Jalali and returns selected range',
      (tester) async {
    DateTimeRange? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                key: const Key('open-range'),
                onPressed: () async {
                  selected = await showYadNegarPersianDateRangePicker(
                    context: context,
                    initialRange: DateTimeRange(
                      start: DateTime(2026, 8, 28),
                      end: DateTime(2026, 8, 30),
                    ),
                  );
                },
                child: const Text('باز کردن'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-range')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('persian-date-range-dialog')), findsOneWidget);
    expect(find.text('شهریور ۱۴۰۵'), findsOneWidget);
    for (final label in const ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']) {
      expect(find.text(label), findsWidgets);
    }

    for (final english in const [
      'Start Date',
      'End Date',
      'August 2026',
      'September 2026',
      'S',
      'F',
      'T',
      'W',
      'M',
    ]) {
      expect(find.text(english), findsNothing);
    }

    await tester.tap(find.byKey(const Key('persian-calendar-day-1405-6-7')));
    await tester.tap(find.byKey(const Key('persian-calendar-day-1405-6-9')));
    await tester.tap(find.byKey(const Key('persian-date-range-confirm')));
    await tester.pumpAndSettle();

    expect(selected, isNotNull);
    expect(selected!.start, DateTime(2026, 8, 29));
    expect(selected!.end, DateTime(2026, 8, 31));
  });

  testWidgets('range picker uses app theme colors in dark mode',
      (tester) async {
    const primary = Color(0xFF4169A1);
    const onPrimary = Colors.white;
    const primaryContainer = Color(0xFF213B5C);
    const onPrimaryContainer = Colors.white;
    const surface = Color(0xFF121212);
    const scheme = ColorScheme.dark(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      surface: surface,
      onSurface: Colors.white,
      onSurfaceVariant: Colors.white70,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorScheme: scheme, useMaterial3: true),
        darkTheme: ThemeData(colorScheme: scheme, useMaterial3: true),
        themeMode: ThemeMode.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-dark-range'),
              onPressed: () => showYadNegarPersianDateRangePicker(
                context: context,
                initialRange: DateTimeRange(
                  start: DateTime(2026, 8, 28),
                  end: DateTime(2026, 8, 29),
                ),
              ),
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-dark-range')));
    await tester.pumpAndSettle();

    final dialog = tester.widget<AlertDialog>(
      find.byKey(const Key('persian-date-range-dialog')),
    );
    expect(dialog.backgroundColor, surface);

    final selectedDay = find.byKey(const Key('persian-calendar-day-1405-6-6'));
    final selectedContainer = tester.widget<Container>(
      find.descendant(of: selectedDay, matching: find.byType(Container)),
    );
    expect(
      (selectedContainer.decoration! as BoxDecoration).color,
      primary,
    );
    final selectedText = tester.widget<Text>(
      find.descendant(of: selectedDay, matching: find.byType(Text)),
    );
    expect(selectedText.style?.color, onPrimary);

    final summary = tester.widget<Container>(
      find.byKey(const Key('persian-date-range-summary')),
    );
    expect((summary.decoration! as BoxDecoration).color, primaryContainer);

    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();
  });

  testWidgets('range mode requires an explicit end date when requested',
      (tester) async {
    DateTimeRange? selected;
    final today = DateTime(2026, 8, 29, 14, 35);
    final jalali = const PersianDateTimeFormatter().toJalali(today);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-required-range'),
              onPressed: () async {
                selected = await showYadNegarPersianDateRangePicker(
                  context: context,
                  requireEnd: true,
                  clock: () => today,
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-required-range')));
    await tester.pumpAndSettle();
    final confirm = find.byKey(const Key('persian-date-range-confirm'));
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    final day = find.byKey(Key(
      'persian-calendar-day-${jalali.year}-${jalali.month}-${jalali.day}',
    ));
    await tester.tap(day);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    await tester.tap(day);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(selected, isNotNull);
    expect(selected!.start, DateTime(today.year, today.month, today.day));
    expect(selected!.end, DateTime(today.year, today.month, today.day));
  });

  testWidgets('range picker shape and day cells use central radius tokens',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-token-range'),
              onPressed: () => showYadNegarPersianDateRangePicker(
                context: context,
                initialRange: DateTimeRange(
                  start: DateTime(2026, 8, 27),
                  end: DateTime(2026, 8, 28),
                ),
              ),
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-token-range')));
    await tester.pumpAndSettle();

    final dialog = tester.widget<AlertDialog>(
      find.byKey(const Key('persian-date-range-dialog')),
    );
    final shape = dialog.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(YadNegarRadii.sheet));

    final day = tester.widget<InkWell>(
      find.byKey(const Key('persian-calendar-day-1405-6-5')),
    );
    expect(day.borderRadius, BorderRadius.circular(YadNegarRadii.control));

    final summary = tester.widget<Container>(
      find.byKey(const Key('persian-date-range-summary')),
    );
    final summaryDecoration = summary.decoration! as BoxDecoration;
    expect(
      summaryDecoration.borderRadius,
      BorderRadius.circular(YadNegarRadii.input),
    );
  });
}
