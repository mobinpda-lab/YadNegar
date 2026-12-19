import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  test('legacy priority metadata has no product meaning', () {
    final legacy = TimelineItem(
      id: 'legacy-priority',
      type: TimelineItemType.activity,
      text: 'موضوع قدیمی',
      createdAt: DateTime.utc(2026, 12, 19),
      priority: TrackedSubjectPriority.p1,
    );
    expect(legacy.priority, TrackedSubjectPriority.p1);
    expect(legacy.rootSubjectPriority, isNull);
  });
}
