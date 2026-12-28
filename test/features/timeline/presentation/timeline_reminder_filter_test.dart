import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_screen.dart';

void main() {
  testWidgets('Timeline keeps date filtering but has no type or reminder filters', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final items = [
      TimelineItem(
        id: 'with-reminder',
        type: TimelineItemType.note,
        text: 'دارای یادآور',
        createdAt: DateTime(2026, 8, 27, 10),
        reminderAt: DateTime(2026, 8, 28, 9),
      ),
      TimelineItem(
        id: 'without-reminder',
        type: TimelineItemType.idea,
        text: 'بدون یادآور',
        createdAt: DateTime(2026, 8, 27, 11),
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: TimelineScreen(
          items: items,
          searchController: controller,
          onSearchChanged: (_) {},
          onDateRangeTap: () {},
          dateRangeLabel: 'همه تاریخ‌ها',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('timeline-item-with-reminder')), findsOneWidget);
    expect(find.byKey(const Key('timeline-item-without-reminder')), findsOneWidget);
    expect(find.byKey(const Key('timeline-date-filter')), findsOneWidget);
    expect(find.byKey(const Key('timeline-date-filter-active')), findsOneWidget);
    expect(find.byKey(const Key('timeline-type-filter')), findsNothing);
    expect(find.byKey(const Key('timeline-reminder-filter')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
