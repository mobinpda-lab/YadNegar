import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  test('entry-kind labels and base timeline types are canonical', () {
    expect(
      TimelineEntryKind.values.map((kind) => kind.label).toList(),
      [
        'پیگیری',
        'تماس',
        'جلسه',
        'مراجعه',
        'ارسال مدارک',
        'دریافت مدارک',
        'پرداخت',
        'یادداشت',
        'سایر موارد',
      ],
    );

    expect(
      TimelineEntryKind.values.map((kind) => kind.timelineItemType).toList(),
      [
        TimelineItemType.activity,
        TimelineItemType.call,
        TimelineItemType.event,
        TimelineItemType.event,
        TimelineItemType.activity,
        TimelineItemType.activity,
        TimelineItemType.activity,
        TimelineItemType.note,
        TimelineItemType.idea,
      ],
    );
  });

  test('legacy item types infer a stable entry kind', () {
    expect(
      [
        TimelineItemType.activity,
        TimelineItemType.call,
        TimelineItemType.event,
        TimelineItemType.note,
        TimelineItemType.idea,
      ].map(timelineEntryKindForItemType).toList(),
      [
        TimelineEntryKind.followUp,
        TimelineEntryKind.call,
        TimelineEntryKind.meeting,
        TimelineEntryKind.note,
        TimelineEntryKind.other,
      ],
    );
  });

  test('entry lifecycle labels distinguish actual activity from next action',
      () {
    expect(
      TimelineEntryLifecycle.completedActivity.label,
      'فعالیت انجام‌شده',
    );
    expect(TimelineEntryLifecycle.nextAction.label, 'اقدام بعدی');
  });
}
Formatted 1 file (1 changed) in 0.10 seconds.
