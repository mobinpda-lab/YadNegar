import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/export_timeline_text.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  const export = ExportTimelineText();

  test('returns empty output when the visible Timeline has no items', () {
    expect(export.export(const <TimelineItem>[]), isEmpty);
  });

  test('preserves visible order with Persian type and effective time labels',
      () {
    final items = <TimelineItem>[
      TimelineItem(
        id: 'event-1',
        parentId: 'subject-1',
        type: TimelineItemType.event,
        text: 'جلسه مهم',
        createdAt: DateTime.utc(2026, 8, 27, 7),
        occurredAt: DateTime.utc(2026, 8, 27, 10, 30),
        scheduledAt: DateTime.utc(2026, 8, 27, 9, 30),
      ),
      TimelineItem(
        id: 'recorded-follow-up-1',
        parentId: 'subject-1',
        type: TimelineItemType.activity,
        text: 'پیگیری ثبت‌شده',
        createdAt: DateTime.utc(2026, 8, 27, 11),
        occurredAt: null,
      ),
      TimelineItem(
        id: 'medication-1',
        type: TimelineItemType.activity,
        text: 'داروی نمونه',
        createdAt: DateTime.utc(2026, 8, 26, 6),
        subjectType: TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: 'داروی نمونه',
        scheduledAt: DateTime.utc(2026, 8, 27, 8, 30),
        actualTakenAt: DateTime.utc(2026, 8, 27, 7, 55),
      ),
      TimelineItem(
        id: 'dose-1',
        parentId: 'medication-1',
        type: TimelineItemType.activity,
        text: 'مصرف کردم',
        createdAt: DateTime.utc(2026, 8, 27, 8, 6),
        reminderKind: TimelineReminderKind.medicationConsumptionEvent,
        medicationName: 'داروی نمونه',
        scheduledAt: DateTime.utc(2026, 8, 27, 8),
        actualTakenAt: DateTime.utc(2026, 8, 27, 8, 5),
      ),
      TimelineItem(
        id: 'note-1',
        type: TimelineItemType.note,
        text: 'یادداشت قدیمی',
        createdAt: DateTime.utc(2026, 8, 27, 8, 15),
      ),
    ];

    final text = export.export(items);

    expect(text, startsWith('یادنگار — خروجی Timeline'));
    expect(text, contains('نوع: رویداد'));
    expect(text, contains('زمان واقعی: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۱۰:۳۰'));
    expect(
      text,
      contains('زمان برنامه‌ریزی‌شده: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۰۹:۳۰'),
    );
    expect(text, contains('متن: جلسه مهم'));
    expect(text, contains('نوع: یادداشت'));
    expect(text, contains('زمان ایجاد: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۰۸:۱۵'));
    expect(text, contains('زمان ثبت: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۱۱:۰۰'));
    expect(text, contains('آخرین مصرف: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۰۷:۵۵'));
    expect(
      text,
      contains('زمان برنامه‌ریزی‌شده: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۰۸:۳۰'),
    );
    expect(text, contains('زمان مصرف واقعی: پنجشنبه ۵ شهریور ۱۴۰۵ _ ۰۸:۰۵'));
    expect(text.indexOf('جلسه مهم'), lessThan(text.indexOf('یادداشت قدیمی')));
  });
}
