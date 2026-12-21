import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_home.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_item_type_presentation.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_screen.dart';

class _MemoryTimelineRepository implements TimelineRepository {
  final Map<String, TimelineItem> _items = <String, TimelineItem>{};

  @override
  Future<bool> deleteById(String id) async => _items.remove(id) != null;

  @override
  Future<TimelineItem?> findById(String id) async => _items[id];

  @override
  Future<List<TimelineItem>> listNewestFirst() async {
    final items = _items.values.toList();
    items.sort((left, right) => right.timelineAt.compareTo(left.timelineAt));
    return items;
  }

  @override
  Future<void> upsert(TimelineItem item) async {
    _items[item.id] = item;
  }
}

const _expected = <TimelineItemType, ({String label, IconData icon})>{
  TimelineItemType.note: (label: 'یادداشت', icon: Icons.note_outlined),
  TimelineItemType.event: (label: 'رویداد', icon: Icons.event_outlined),
  TimelineItemType.call: (label: 'تماس', icon: Icons.call_outlined),
  TimelineItemType.idea: (label: 'ایده', icon: Icons.lightbulb_outline),
  TimelineItemType.activity: (
    label: 'فعالیت',
    icon: Icons.check_circle_outline,
  ),
};

void _expectOpenTypeOptions() {
  for (final entry in _expected.entries) {
    expect(timelineItemTypeLabel(entry.key), entry.value.label);
    expect(timelineItemTypeIcon(entry.key), entry.value.icon);
    expect(
      find.byKey(Key('timeline-type-option-${entry.key.name}-icon')),
      findsWidgets,
    );
    expect(find.text(entry.value.label), findsWidgets);
  }
}

void _expectOpenQuickCaptureSubjectOptions() {
  const options = <({TrackedSubjectType type, String label})>[
    (type: TrackedSubjectType.note, label: 'یادداشت'),
    (type: TrackedSubjectType.eventMeeting, label: 'رویداد/جلسه'),
    (type: TrackedSubjectType.contact, label: 'تماس'),
    (type: TrackedSubjectType.idea, label: 'ایده'),
    (type: TrackedSubjectType.followUp, label: 'پیگیری'),
  ];
  for (final option in options) {
    expect(trackedSubjectTypeLabel(option.type), option.label);
    expect(
      find.byKey(Key('tracked-subject-type-option-${option.type.name}-icon')),
      findsWidgets,
    );
    expect(find.text(option.label), findsWidgets);
  }
}

Widget _buildHome(_MemoryTimelineRepository repository) {
  return MaterialApp(
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: TimelineHome(
        quickCapture: QuickCapture(
          repository: repository,
          clock: () => DateTime.utc(2026, 8, 27, 17),
          idGenerator: () => 'new-item',
        ),
        loadTimeline: LoadTimeline(repository: repository),
        editTimelineItem: EditTimelineItem(repository: repository),
      ),
    ),
  );
}

void main() {
  test('subject types share seven distinct semantic pastel color roles', () {
    final palettes = TrackedSubjectType.values
        .map(YadNegarSubjectTypeColors.forType)
        .toList(growable: false);
    expect(palettes, hasLength(7));
    expect(palettes.map((palette) => palette.foreground).toSet(), hasLength(7));
    expect(palettes.map((palette) => palette.background).toSet(), hasLength(7));
    expect(palettes.every((palette) => palette.foreground != palette.background), isTrue);

    double luminance(Color color) {
      double channel(int value) {
        final normalized = value / 255;
        return normalized <= 0.04045
            ? normalized / 12.92
            : math.pow((normalized + 0.055) / 1.055, 2.4).toDouble();
      }

      return 0.2126 * channel((color.r * 255.0).round() & 0xff) +
          0.7152 * channel((color.g * 255.0).round() & 0xff) +
          0.0722 * channel((color.b * 255.0).round() & 0xff);
    }

    for (final palette in palettes) {
      final foreground = luminance(palette.foreground);
      final background = luminance(palette.background);
      final lighter = foreground > background ? foreground : background;
      final darker = foreground > background ? background : foreground;
      final contrast = (lighter + 0.05) / (darker + 0.05);
      expect(
        contrast,
        greaterThanOrEqualTo(4.5),
        reason: 'Semantic type labels must meet WCAG AA normal-text contrast.',
      );
    }
  });

  testWidgets('Timeline tab omits the type filter and keeps date filtering',
      (tester) async {
    final searchController = TextEditingController();
    addTearDown(searchController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TimelineScreen(
            searchController: searchController,
            onSearchChanged: (_) {},
            onTypeFilterChanged: (_) {},
            onDateRangeTap: () {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byKey(const Key('timeline-type-filter')), findsNothing);
    expect(find.byKey(const Key('timeline-date-filter')), findsOneWidget);
  });

  testWidgets('Quick Capture type selector reuses shared type options',
      (tester) async {
    final repository = _MemoryTimelineRepository();

    await tester.pumpWidget(_buildHome(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('quick-capture-action')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quick-capture-type')));
    await tester.pumpAndSettle();

    _expectOpenQuickCaptureSubjectOptions();
  });

  testWidgets('Edit type selector reuses shared type options', (tester) async {
    final repository = _MemoryTimelineRepository();
    await repository.upsert(
      TimelineItem(
        id: 'edit-item',
        type: TimelineItemType.idea,
        text: 'مورد قابل ویرایش',
        createdAt: DateTime.utc(2026, 8, 27, 16),
      ),
    );

    await tester.pumpWidget(_buildHome(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('timeline-item-edit-item')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('timeline-edit-type')));
    await tester.pumpAndSettle();

    _expectOpenTypeOptions();
  });
}
