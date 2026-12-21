import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_screen.dart';

TimelineItem _item({
  required String id,
  DateTime? reminderAt,
  TimelineReminderRecurrence reminderRecurrence = TimelineReminderRecurrence.none,
}) {
  return TimelineItem(
    id: id,
    type: TimelineItemType.note,
    text: 'نمونه یادنگار',
    createdAt: DateTime(2026, 8, 27, 8, 15),
    reminderAt: reminderAt,
    reminderRecurrence: reminderRecurrence,
  );
}

Future<void> _pumpTimeline(WidgetTester tester, TimelineItem item) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: TimelineScreen(items: <TimelineItem>[item]),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('timeline row follows Simple History and keeps reminder details off the row', (tester) async {
    await _pumpTimeline(tester, _item(id: 'none'));

    expect(find.byKey(const Key('timeline-reminder-none')), findsNothing);
    expect(find.text('نمونه یادنگار'), findsOneWidget);
    expect(find.byKey(const Key('timeline-date-time-none')), findsOneWidget);
    expect(find.textContaining('۰۸:۱۵'), findsOneWidget);
    expect(find.byKey(const Key('timeline-elapsed-none')), findsOneWidget);
    expect(find.byKey(const Key('timeline-type-icon-none')), findsNothing);
  });

  testWidgets('one-shot reminder metadata stays on the dedicated subject page, not Timeline row', (tester) async {
    await _pumpTimeline(
      tester,
      _item(
        id: 'one-shot',
        reminderAt: DateTime(2026, 8, 28, 9, 30),
      ),
    );

    expect(find.byKey(const Key('timeline-reminder-one-shot')), findsNothing);
    expect(find.text('نمونه یادنگار'), findsOneWidget);
  });

  testWidgets('daily reminder recurrence is not duplicated into Timeline row', (tester) async {
    await _pumpTimeline(
      tester,
      _item(
        id: 'daily',
        reminderAt: DateTime(2026, 8, 28, 10, 5),
        reminderRecurrence: TimelineReminderRecurrence.daily,
      ),
    );

    expect(find.textContaining('یادآور:'), findsNothing);
    expect(find.text('نمونه یادنگار'), findsOneWidget);
  });

  testWidgets('weekly reminder recurrence is not duplicated into Timeline row', (tester) async {
    await _pumpTimeline(
      tester,
      _item(
        id: 'weekly',
        reminderAt: DateTime(2026, 8, 28, 18, 45),
        reminderRecurrence: TimelineReminderRecurrence.weekly,
      ),
    );

    expect(find.textContaining('یادآور:'), findsNothing);
    expect(find.byKey(const Key('timeline-date-time-weekly')), findsOneWidget);
    expect(find.textContaining('۰۸:۱۵'), findsOneWidget);
  });
}
