import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_date_range_picker.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';

void main() {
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
        tester.widget<Text>(
          find.byKey(Key('persian-range-weekday-header-$index')),
        ).data,
        expected[index],
      );
    }
    await tester.tap(find.byKey(const Key('persian-date-range-cancel')));
    await tester.pumpAndSettle();
  });

  testWidgets('date-range calendar header and grid honor configured week start', (tester) async {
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
        tester.widget<Text>(
          find.byKey(Key('persian-range-weekday-header-$index')),
        ).data,
        expected[index],
      );
    }
    expect(find.byKey(const Key('persian-calendar-grid')), findsOneWidget);
  });

  testWidgets('range calendar is fully Persian Jalali and returns selected range', (tester) async {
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
}
