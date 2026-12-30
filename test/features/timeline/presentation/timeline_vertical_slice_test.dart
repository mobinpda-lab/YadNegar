import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_home.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_home.dart';

Future<void> _pumpUntilVisible(
  WidgetTester tester,
  Finder finder, {
  int maxAttempts = 40,
}) async {
  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      return;
    }

    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    });
  }

  fail('Timed out waiting for $finder');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late Directory tempDirectory;
  late String databasePath;
  late SqliteTimelineRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('yadnegar_vertical_slice_');
    databasePath = '${tempDirectory.path}/timeline.sqlite3';
    repository = SqliteTimelineRepository(
      databasePath: databasePath,
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
  });

  tearDown(() async {
    await repository.close();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  testWidgets('Quick Capture persists to disk and renders in Timeline',
      (tester) async {
    final createdAt = DateTime.utc(2026, 8, 26, 17);
    final quickCapture = QuickCapture(
      repository: repository,
      clock: () => createdAt,
      idGenerator: () => 'capture-1',
    );
    final loadTimeline = LoadTimeline(repository: repository);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TimelineHome(
            quickCapture: quickCapture,
            loadTimeline: loadTimeline,
          ),
        ),
      ),
    );
    await _pumpUntilVisible(
      tester,
      find.byKey(const Key('timeline-empty-state')),
    );

    expect(
      Theme.of(tester.element(find.byKey(const Key('quick-capture-action'))))
          .shadowColor,
      isNot(Colors.transparent),
    );

    await tester.tap(find.byKey(const Key('quick-capture-action')));
    await _pumpUntilVisible(
      tester,
      find.byKey(const Key('quick-capture-input')),
    );
    await tester.enterText(
      find.byKey(const Key('quick-capture-input')),
      '  خرید شیر  ',
    );
    await tester.tap(find.byKey(const Key('quick-capture-save')));

    // Prove the async disk write completed before waiting on the UI reload.
    // This removes host-scheduler timing from the vertical-slice assertion while
    // preserving the real file-backed repository boundary.
    await _pumpUntilVisible(
      tester,
      find.byKey(const Key('timeline-list')),
      maxAttempts: 120,
    );

    expect(find.byKey(const Key('timeline-item-capture-1')), findsOneWidget);
    expect(find.text('خرید شیر'), findsOneWidget);
    expect(File(databasePath).existsSync(), isTrue);

    final persisted = await tester.runAsync(
      () => repository.findById('capture-1'),
    );
    expect(persisted, isNotNull);
    expect(persisted!.text, 'خرید شیر');
    expect(persisted.type, TimelineItemType.note);
    expect(persisted.createdAt, createdAt);

    await repository.close();
    repository = SqliteTimelineRepository(
      databasePath: databasePath,
      databaseFactory: databaseFactoryFfi,
    );
    await repository.initialize();
    final reloadedItems = await tester.runAsync(repository.listNewestFirst);
    expect(reloadedItems, isNotNull);
    expect(reloadedItems!, hasLength(1));
    expect(reloadedItems.single.id, 'capture-1');
    expect(reloadedItems.single.text, 'خرید شیر');
  });

  testWidgets('global Timeline shows follow-up owner and opens subject history',
      (tester) async {
    debugPrint('[GLOBAL-TIMELINE-DIAG] stage 1: begin and seed root');
    final subject = TimelineItem(
      id: 'subject-1',
      type: TimelineItemType.activity,
      text: 'سرویس خودرو',
      createdAt: DateTime(2026, 8, 27, 8),
    );
    final addFollowUp = AddTimelineFollowUp(
      repository: repository,
      clock: () => DateTime(2026, 8, 28, 9),
      idGenerator: () => 'follow-up-1',
    );
    late final TimelineItem followUp;
    // File-backed repository operations must run outside testWidgets' fake
    // async clock; otherwise real dart:io futures never complete and the test
    // times out before it reaches the Timeline UI.
    await tester.runAsync(() async {
      await repository.upsert(subject);
      followUp = await addFollowUp.add(
        subject: subject,
        text: 'بررسی روغن انجام شد',
        occurredAt: DateTime(2026, 8, 28, 9),
        scheduledAt: DateTime(2026, 8, 28, 8),
      );
      expect(followUp.plannedAt, DateTime(2026, 8, 28, 8));
      final persistedFollowUp = await repository.findById(followUp.id);
      expect(persistedFollowUp?.plannedAt, DateTime(2026, 8, 28, 8));
    });

    debugPrint('[GLOBAL-TIMELINE-DIAG] stage 2: root and follow-up persisted');
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TimelineHome(
            quickCapture: QuickCapture(
              repository: repository,
              clock: () => DateTime(2026, 8, 28, 9),
              idGenerator: () => 'unused',
            ),
            loadTimeline: LoadTimeline(repository: repository),
            editTimelineItem: EditTimelineItem(repository: repository),
            loadTrackedSubjects: LoadTrackedSubjects(repository: repository),
            loadFollowUps: LoadTimelineFollowUps(repository: repository),
            addFollowUp: addFollowUp,
          ),
        ),
      ),
    );
    debugPrint('[GLOBAL-TIMELINE-DIAG] stage 3: TimelineHome mounted');
    await _pumpUntilVisible(
        tester, find.byKey(Key('timeline-date-time-${followUp.id}')));
    debugPrint('[GLOBAL-TIMELINE-DIAG] stage 4: global follow-up row visible');

    final timelineRow = find.byKey(Key('timeline-date-time-${followUp.id}'));

    final rowTile = tester.widget<ListTile>(
      find.ancestor(of: timelineRow, matching: find.byType(ListTile)).first,
    );
    final rowSubtitle = rowTile.subtitle! as Padding;
    final rowMetadata = rowSubtitle.child as Wrap;
    expect(
      rowMetadata.children.map((child) => child.key).toList(),
      <Key>[
        Key('timeline-subject-${followUp.id}'),
        Key('timeline-elapsed-${followUp.id}'),
        Key('timeline-date-${followUp.id}'),
        Key('timeline-planned-at-${followUp.id}'),
      ],
      reason:
          'D-038 requires entry text, parent subject, elapsed time, date, then time capsule.',
    );
    expect(find.ancestor(of: timelineRow, matching: find.byType(Card)),
        findsOneWidget);
    expect(timelineRow, findsOneWidget);
    expect(find.byKey(Key('timeline-subject-${followUp.id}')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(Key('timeline-subject-${followUp.id}')))
          .data,
      'سرویس خودرو',
    );
    expect(find.byKey(Key('timeline-elapsed-${followUp.id}')), findsOneWidget);
    expect(find.byKey(Key('timeline-date-${followUp.id}')), findsOneWidget);
    expect(find.byKey(Key('timeline-time-${followUp.id}')), findsOneWidget);
    expect(
      find.byKey(Key('timeline-planned-at-${followUp.id}')),
      findsOneWidget,
    );
    expect(find.byKey(Key('timeline-type-icon-${followUp.id}')), findsNothing);
    expect(find.textContaining('یادآور:'), findsNothing);
    await tester.tap(find.byKey(Key('timeline-date-time-${followUp.id}')));
    debugPrint('[GLOBAL-TIMELINE-DIAG] stage 5: follow-up tapped');
    await _pumpUntilVisible(
      tester,
      find.byKey(const Key('tracked-subject-detail-title')),
    );
    debugPrint('[GLOBAL-TIMELINE-DIAG] stage 6: subject detail title visible');
    // Wait for the child card itself; matching its text can accidentally hit
    // the still-mounted global Timeline route behind the detail page.
    await _pumpUntilVisible(
      tester,
      find.byKey(Key('follow-up-${followUp.id}')),
    );
    expect(find.text('بررسی روغن انجام شد'), findsWidgets);
    expect(
      find.byKey(Key('follow-up-planned-at-${followUp.id}')),
      findsOneWidget,
    );
    expect(find.text('دیرتر از موعد'), findsOneWidget);
    debugPrint('[GLOBAL-TIMELINE-DIAG] stage 7: follow-up history row visible');

    final detailTitle = tester.widget<Text>(
      find.byKey(const Key('tracked-subject-detail-title')),
    );
    expect(detailTitle.data, 'جزئیات موضوع');
    expect(
      find.byKey(const Key('tracked-subject-card-title')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const Key('tracked-subject-card-title')))
          .data,
      'سرویس خودرو',
    );
    expect(
        find.byKey(const Key('tracked-subject-add-follow-up')), findsOneWidget);
  });

  testWidgets('empty Quick Capture stays on the empty Timeline',
      (tester) async {
    final quickCapture = QuickCapture(
      repository: repository,
      clock: () => DateTime.utc(2026, 8, 26, 17),
      idGenerator: () => 'capture-1',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: TimelineHome(
            quickCapture: quickCapture,
            loadTimeline: LoadTimeline(repository: repository),
          ),
        ),
      ),
    );
    await _pumpUntilVisible(
      tester,
      find.byKey(const Key('timeline-empty-state')),
    );

    await tester.tap(find.byKey(const Key('quick-capture-action')));
    await _pumpUntilVisible(
      tester,
      find.byKey(const Key('quick-capture-save')),
    );
    await tester.tap(find.byKey(const Key('quick-capture-save')));
    await _pumpUntilVisible(
      tester,
      find.text('متن ثبت سریع نمی‌تواند خالی باشد.'),
    );

    expect(find.byKey(const Key('timeline-empty-state')), findsOneWidget);
    final items = await tester.runAsync(repository.listNewestFirst);
    expect(items, isNotNull);
    expect(items, isEmpty);
  });
}
