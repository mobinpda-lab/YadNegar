import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_reminder_recurrence_action_row.dart';

void main() {
  testWidgets(
    'recurrence row replaces its value in place using supported presets',
    (tester) async {
        var recurrence = TimelineReminderRecurrence.none;
    
        await tester.pumpWidget(
          MaterialApp(
            home: StatefulBuilder(
              builder: (context, setState) => Scaffold(
                body: Directionality(
                  textDirection: TextDirection.rtl,
                  child: TimelineReminderRecurrenceActionList(
                    value: recurrence,
                    menuKey: const Key('recurrence-menu'),
                    valueKey: const Key('recurrence-value'),
                    onChanged: (value) => setState(() => recurrence = value),
                  ),
                ),
              ),
            ),
          ),
        );
    
        expect(find.text('بدون تکرار'), findsOneWidget);
        expect(find.byKey(const Key('recurrence-value')), findsOneWidget);
    
        await tester.tap(find.byKey(const Key('recurrence-menu')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('timeline-reminder-recurrence-preset-daily')),
            findsOneWidget);
        expect(find.byKey(const Key('timeline-reminder-recurrence-custom-picker')),
            findsNothing);
    
        await tester.tap(
          find.byKey(const Key('timeline-reminder-recurrence-preset-daily')),
        );
        await tester.pumpAndSettle();
    
        expect(recurrence, TimelineReminderRecurrence.daily);
        expect(find.text('روزانه'), findsOneWidget);
        expect(find.text('بدون تکرار'), findsNothing);
        expect(tester.takeException(), isNull);
      },
  );
}
