import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_screen.dart';

void main() {
  testWidgets('Timeline cards distinguish Actual, Recorded and Created times',
      (tester) async {
    final event = TimelineItem(
      id: 'event-1',
      type: TimelineItemType.event,
      text: 'جلسه پروژه',
      createdAt: DateTime.utc(2026, 8, 26, 18, 45),
      occurredAt: DateTime.utc(2026, 8, 28, 9, 30),
    );
    final note = TimelineItem(
      id: 'note-1',
      type: TimelineItemType.note,
      text: 'یادداشت سریع',
      createdAt: DateTime.utc(2026, 8, 26, 7, 5),
    );
    final followUp = TimelineItem(
      id: 'follow-up-1',
      parentId: event.id,
      type: TimelineItemType.activity,
      text: 'پیگیری بدون زمان وقوع',
      createdAt: DateTime.utc(2026, 8, 27, 9),
      occurredAt: null,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TimelineScreen(
            items: [event, note, followUp],
            subjectTitlesById: const {'event-1': 'جلسه پروژه'},
            clock: () => DateTime.utc(2026, 8, 28, 12),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('timeline-date-event-1')), findsOneWidget);
    expect(find.byKey(const Key('timeline-time-event-1')), findsOneWidget);
    expect(find.text('زمان رخداد: جمعه ۶ شهریور ۱۴۰۵ _ ۰۹:۳۰'), findsOneWidget);

    expect(find.byKey(const Key('timeline-date-note-1')), findsOneWidget);
    expect(find.byKey(const Key('timeline-time-note-1')), findsOneWidget);
    expect(find.text('ایجاد: چهارشنبه ۴ شهریور ۱۴۰۵ _ ۰۷:۰۵'), findsOneWidget);
    final noteElapsed = tester.widget<Text>(
      find.byKey(const Key('timeline-elapsed-note-1')),
    );
    expect(noteElapsed.data, startsWith('از ایجاد: '));

    final followUpDate = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('timeline-date-time-follow-up-1')),
        matching: find.byType(Text),
      ),
    );
    expect(followUpDate.data, 'ثبت: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۰۹:۰۰');
    final followUpElapsed = tester.widget<Text>(
      find.byKey(const Key('timeline-elapsed-follow-up-1')),
    );
    expect(followUpElapsed.data, startsWith('از ثبت: '));
  });
}
