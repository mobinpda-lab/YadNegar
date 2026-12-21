import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';

void main() {
  testWidgets('Arvin-style Jalali picker shows year and selected date and returns Gregorian date',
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
    expect(find.text('شهریور'), findsOneWidget);
    expect(find.text('۱۴۰۵'), findsOneWidget);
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
    await tester.tap(find.byKey(const Key('jalali-date-clear')));
    await tester.pumpAndSettle();
    expect(cleared, isTrue);
    expect(selected, isNull);
  });
}
