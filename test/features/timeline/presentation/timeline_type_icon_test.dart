import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_screen.dart';

void main() {
  testWidgets('Timeline entries use the Simple History content order, not type cards', (tester) async {
    final item = TimelineItem(
      id: 'follow-up',
      parentId: 'subject',
      type: TimelineItemType.call,
      text: 'تماس انجام شد',
      createdAt: DateTime(2026, 8, 27, 9, 15),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TimelineScreen(
            items: [item],
            subjectTitlesById: const {'subject': 'پیگیری پرونده'},
            clock: () => DateTime(2026, 8, 28, 9, 15),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('تماس انجام شد'), findsOneWidget);
    expect(find.text('پیگیری پرونده'), findsOneWidget);
    final bismillah = tester.widget<Text>(find.byKey(const Key('home-bismillah')));
    expect(bismillah.style?.color, Colors.white);
    expect(find.byKey(const Key('timeline-date-time-follow-up')), findsOneWidget);
    expect(
      find.text(const PersianDateTimeFormatter().formatFullDateTime(item.timelineAt)),
      findsOneWidget,
    );
    expect(find.text('۰۹:۱۵'), findsOneWidget);
    expect(find.byKey(const Key('timeline-elapsed-follow-up')), findsOneWidget);
    expect(find.byKey(const Key('timeline-type-icon-follow-up')), findsNothing);
    expect(find.byKey(const Key('timeline-item-follow-up')), findsOneWidget);
  });
}
