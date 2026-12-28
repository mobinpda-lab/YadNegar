import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_screen.dart';

void main() {
  testWidgets(
      'Timeline keeps the date filter beside search and removes type and reminder filters',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: TimelineScreen(
          items: [
            TimelineItem(
              id: 'timeline-item',
              type: TimelineItemType.activity,
              text: 'ثبت نمونه',
              createdAt: DateTime(2026, 12, 11, 9),
            ),
          ],
          searchController: controller,
          onSearchChanged: (_) {},
          onDateRangeTap: () {},
          dateRangeLabel: 'همه تاریخ‌ها',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final elapsedFinder =
        find.byKey(const Key('timeline-elapsed-timeline-item'));
    final elapsedLabel = tester.widget<Text>(elapsedFinder);
    expect(
      elapsedLabel.style?.color,
      Theme.of(tester.element(elapsedFinder)).colorScheme.onSurfaceVariant,
    );
    expect(find.byKey(const Key('timeline-search-input')), findsOneWidget);
    expect(find.byKey(const Key('timeline-date-filter')), findsOneWidget);
    expect(find.byKey(const Key('timeline-type-filter')), findsNothing);
    expect(find.byKey(const Key('timeline-reminder-filter')), findsNothing);
    expect(
        find.byKey(const Key('timeline-date-filter-active')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
