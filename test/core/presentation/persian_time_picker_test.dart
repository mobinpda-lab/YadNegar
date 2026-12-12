import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';

void main() {
  testWidgets('Arvin-style clock exposes Persian 24-hour dial and manual entry',
      (tester) async {
    TimeOfDay? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-clock'),
              onPressed: () async {
                selected = await showYadNegarPersianTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 8, minute: 5),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-clock')));
    await tester.pumpAndSettle();
    expect(find.text('انتخاب ساعت ۲۴ ساعته'), findsOneWidget);
    expect(find.byKey(const Key('universal-time-hour-inner-۲۴')), findsOneWidget);
    expect(find.byKey(const Key('universal-time-manual-toggle')), findsOneWidget);
    await tester.tap(find.byKey(const Key('universal-time-manual-toggle')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('universal-time-manual-input')),
      '۲۳:۴۷',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-save')));
    await tester.pumpAndSettle();
    expect(selected, const TimeOfDay(hour: 23, minute: 47));
  });
}
