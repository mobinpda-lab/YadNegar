import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/load_timeline.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/application/search_timeline.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_home.dart';

class _MemoryTimelineRepository implements TimelineRepository {
  _MemoryTimelineRepository(this.items);

  final List<TimelineItem> items;

  @override
  Future<bool> deleteById(String id) async => false;
  @override
  Future<TimelineItem?> findById(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
  @override
  Future<List<TimelineItem>> listNewestFirst() async => List.of(items);
  @override
  Future<void> upsert(TimelineItem item) async {}
}

void main() {
  testWidgets('Timeline search includes all entry types without a type filter', (tester) async {
    final repository = _MemoryTimelineRepository([
      TimelineItem(id: 'event-1', type: TimelineItemType.event, text: 'جلسه پروژه', createdAt: DateTime.utc(2026, 8, 27, 19)),
      TimelineItem(id: 'note-1', type: TimelineItemType.note, text: 'جلسه یادداشت', createdAt: DateTime.utc(2026, 8, 27, 18)),
      TimelineItem(id: 'idea-1', type: TimelineItemType.idea, text: 'ایده سفر', createdAt: DateTime.utc(2026, 8, 27, 17)),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TimelineHome(
            quickCapture: QuickCapture(repository: repository, clock: () => DateTime.utc(2026, 8, 27, 20), idGenerator: () => 'new-item'),
            loadTimeline: LoadTimeline(repository: repository),
            searchTimeline: SearchTimeline(repository: repository),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('timeline-type-filter')), findsNothing);
    await tester.enterText(find.byKey(const Key('timeline-search-input')), 'جلسه');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('timeline-item-event-1')), findsOneWidget);
    expect(find.byKey(const Key('timeline-item-note-1')), findsOneWidget);
    expect(find.byKey(const Key('timeline-item-idea-1')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
