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
    final medication = TimelineItem(
      id: 'medication-1',
      type: TimelineItemType.activity,
      text: 'داروی نمونه',
      createdAt: DateTime.utc(2026, 8, 26, 6),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی نمونه',
      scheduledAt: DateTime.utc(2026, 8, 27, 8, 30),
      actualTakenAt: DateTime.utc(2026, 8, 27, 7, 55),
    );
    final dose = TimelineItem(
      id: 'dose-1',
      parentId: 'medication-1',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime.utc(2026, 8, 27, 8, 6),
      reminderKind: TimelineReminderKind.medicationConsumptionEvent,
      medicationName: 'داروی نمونه',
      scheduledAt: DateTime.utc(2026, 8, 27, 8),
      actualTakenAt: DateTime.utc(2026, 8, 27, 8, 5),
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
            items: [event, note, followUp, medication, dose],
            subjectTitlesById: const {
              'event-1': 'جلسه پروژه',
              'medication-1': 'داروی نمونه',
            },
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

    expect(
      find.text('آخرین مصرف: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۰۷:۵۵'),
      findsOneWidget,
    );
    expect(
      find.text('برنامه: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۰۸:۳۰'),
      findsOneWidget,
    );
    final medicationElapsed = tester.widget<Text>(
      find.byKey(const Key('timeline-elapsed-medication-1')),
    );
    expect(medicationElapsed.data, startsWith('از آخرین مصرف: '));
    expect(
      find.text('مصرف واقعی: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۰۸:۰۵'),
      findsOneWidget,
    );
  });
}
