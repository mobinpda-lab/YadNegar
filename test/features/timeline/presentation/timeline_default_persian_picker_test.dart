import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/filter_timeline_by_date_range.dart';
import 'package:yadnegar/features/timeline/application/load_timeline.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/application/search_timeline.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_home.dart';

class _MemoryTimelineRepository implements TimelineRepository {
  final List<TimelineItem> items = <TimelineItem>[];

  @override
  Future<bool> deleteById(String id) async => false;

  @override
  Future<TimelineItem?> findById(String id) async => null;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => List.of(items);

  @override
  Future<void> upsert(TimelineItem item) async => items.insert(0, item);
}

Widget _buildTimeline(_MemoryTimelineRepository repository) {
  return MaterialApp(
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: TimelineHome(
        quickCapture: QuickCapture(
          repository: repository,
          clock: DateTime.now,
          idGenerator: () => 'default-picker-test-item',
        ),
        loadTimeline: LoadTimeline(repository: repository),
        searchTimeline: SearchTimeline(repository: repository),
        filterTimelineByDateRange: FilterTimelineByDateRange(
          repository: repository,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('default Timeline date filter opens the Jalali range picker',
      (tester) async {
    await tester.pumpWidget(_buildTimeline(_MemoryTimelineRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('timeline-date-filter')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('persian-date-range-dialog')), findsOneWidget);
    expect(find.text('انتخاب بازه زمانی'), findsOneWidget);
    final currentJalali =
        const PersianDateTimeFormatter().toJalali(DateTime.now());
    await tester.tap(find.byKey(Key(
        'persian-calendar-day-${currentJalali.year}-${currentJalali.month}-1')));
    await tester.pumpAndSettle();
    expect(find.text('اعمال'), findsOneWidget);

    await tester.tap(find.byKey(const Key('persian-date-range-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'default quick-capture occurred-at flow opens Jalali date then time',
      (tester) async {
    await tester.pumpWidget(_buildTimeline(_MemoryTimelineRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('quick-capture-action')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('quick-capture-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رویداد/جلسه').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('quick-capture-occurred-at')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('timeline-date-time-shortcut-custom')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('jalali-calendar-grid')), findsOneWidget);
    expect(find.byKey(const Key('jalali-date-confirm')), findsOneWidget);

    await tester.tap(find.byKey(const Key('jalali-date-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('انتخاب ساعت ۲۴ ساعته'), findsOneWidget);
    expect(find.text('تأیید'), findsOneWidget);

    final timePickerCancel = find.byKey(const Key('universal-time-cancel'));
    await tester.ensureVisible(timePickerCancel);
    await tester.pumpAndSettle();
    await tester.tap(timePickerCancel);
    await tester.pumpAndSettle();
    await tester.tap(find.text('انصراف').last);
    await tester.pumpAndSettle();
  });

  testWidgets('default quick-capture reminder flow opens Jalali date picker',
      (tester) async {
    await tester.pumpWidget(_buildTimeline(_MemoryTimelineRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('quick-capture-action')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quick-capture-reminder-at')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('timeline-date-time-shortcut-custom')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('jalali-calendar-grid')), findsOneWidget);
    expect(find.byKey(const Key('jalali-date-confirm')), findsOneWidget);

    await tester.tap(find.text('لغو').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('انصراف').last);
    await tester.pumpAndSettle();
  });
}
