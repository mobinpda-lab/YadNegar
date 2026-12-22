import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/simple/data/simple_event_repository.dart';
import 'package:yadnegar/simple/presentation/simple_app.dart';

class _MemorySimpleEventStore implements SimpleEventStore {
  @override
  Future<String> createBackup() async => 'test-backup';

  String? restoredBackup;
  bool rejectBackup = false;

  @override
  Future<void> restoreBackup(String backupJson) async {
    if (rejectBackup) {
      throw const FormatException('Invalid backup.');
    }
    restoredBackup = backupJson;
  }

  final List<SimpleEvent> events = <SimpleEvent>[];
  int _nextId = 0;

  @override
  Future<List<SimpleEvent>> listEvents() async {
    final result = List<SimpleEvent>.of(events)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return result;
  }

  @override
  Future<SimpleEvent?> getEvent(String eventId) async {
    for (final event in events) {
      if (event.id == eventId) return event;
    }
    return null;
  }

  @override
  Future<SimpleEvent> addEvent(String title) async {
    final now = DateTime.now();
    final event = SimpleEvent(
      id: 'event-${_nextId++}',
      title: title,
      createdAt: now,
      updatedAt: now,
    );
    events.add(event);
    return event;
  }

  @override
  Future<void> renameEvent(String eventId, String title) async {
    final index = events.indexWhere((event) => event.id == eventId);
    if (index < 0) throw StateError('Event not found.');
    events[index] = events[index].copyWith(
      title: title,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    events.removeWhere((event) => event.id == eventId);
  }

  @override
  Future<void> addEntry(String eventId, SimpleEntryDraft draft) async {
    final index = events.indexWhere((event) => event.id == eventId);
    if (index < 0) throw StateError('Event not found.');
    final event = events[index];
    final now = DateTime.now();
    events[index] = event.copyWith(
      updatedAt: now,
      entries: <SimpleEntry>[
        ...event.entries,
        SimpleEntry(
          id: 'entry-${_nextId++}',
          text: draft.text,
          occurredAt: draft.occurredAt,
          createdAt: now,
        ),
      ],
    );
  }

  @override
  Future<void> updateEntry(
    String eventId,
    String entryId,
    SimpleEntryDraft draft,
  ) async {
    final index = events.indexWhere((event) => event.id == eventId);
    if (index < 0) throw StateError('Event not found.');
    final event = events[index];
    final entries = event.entries.map((entry) {
      if (entry.id != entryId) return entry;
      return SimpleEntry(
        id: entry.id,
        text: draft.text,
        occurredAt: draft.occurredAt,
        createdAt: entry.createdAt,
      );
    }).toList();
    events[index] = event.copyWith(
      updatedAt: DateTime.now(),
      entries: entries,
    );
  }

  @override
  Future<void> deleteEntry(String eventId, String entryId) async {
    final index = events.indexWhere((event) => event.id == eventId);
    if (index < 0) throw StateError('Event not found.');
    final event = events[index];
    events[index] = event.copyWith(
      updatedAt: DateTime.now(),
      entries: event.entries.where((entry) => entry.id != entryId).toList(),
    );
  }
}

void main() {

  testWidgets('backup menu exports the repository backup through the share boundary', (tester) async {
    final store = _MemorySimpleEventStore();
    String? exportedBackup;

    await tester.pumpWidget(
      SimpleYadNegarApp(
        repository: store,
        backupExporter: (backup) async {
          exportedBackup = backup;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('پشتیبان‌گیری'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تهیه نسخه پشتیبان'));
    await tester.pumpAndSettle();

    expect(exportedBackup, 'test-backup');
    expect(tester.takeException(), isNull);
  });

  testWidgets('backup restore asks for confirmation and passes the selected JSON to the store', (tester) async {
    final store = _MemorySimpleEventStore();
    await store.addEvent('اطلاعات فعلی');

    await tester.pumpWidget(
      SimpleYadNegarApp(
        repository: store,
        backupImporter: () async => 'valid-backup-json',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('پشتیبان‌گیری'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بازیابی نسخه پشتیبان'));
    await tester.pumpAndSettle();

    expect(find.text('اطلاعات فعلی با اطلاعات نسخه پشتیبان جایگزین می‌شود. ادامه می‌دهید؟'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'بازیابی'));
    await tester.pumpAndSettle();

    expect(store.restoredBackup, 'valid-backup-json');
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalid backup shows an error and leaves existing Event data untouched', (tester) async {
    final store = _MemorySimpleEventStore()..rejectBackup = true;
    await store.addEvent('اطلاعات اصلی');

    await tester.pumpWidget(
      SimpleYadNegarApp(
        repository: store,
        backupImporter: () async => '{invalid-json',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('پشتیبان‌گیری'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بازیابی نسخه پشتیبان'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'بازیابی'));
    await tester.pumpAndSettle();

    expect(store.events, hasLength(1));
    expect(store.events.single.title, 'اطلاعات اصلی');
    expect(store.restoredBackup, isNull);
    expect(find.text('فایل پشتیبان معتبر نیست یا بازیابی انجام نشد؛ اطلاعات قبلی حفظ شد.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('blank Entry saves as پیگیری and closes immediately', (tester) async {
    final store = _MemorySimpleEventStore();
    await store.addEvent('قرارداد احسان');

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قرارداد احسان'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت پیگیری'));
    await tester.pumpAndSettle();

    expect(find.text('پیگیری جدید'), findsOneWidget);
    expect(find.text('Iran Standard Time'), findsNothing);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'ذخیره')).onPressed, isNotNull);

    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(find.text('پیگیری جدید'), findsNothing);
    expect(store.events.single.entries, hasLength(1));
    expect(store.events.single.entries.single.text, 'پیگیری');
    expect(find.text('پیگیری'), findsOneWidget);
  });

  testWidgets('swiping an Event row in either direction opens quick Entry', (tester) async {
    final store = _MemorySimpleEventStore();
    await store.addEvent('کار سمت چپ');
    await store.addEvent('کار سمت راست');

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();

    await tester.drag(find.text('کار سمت چپ'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('پیگیری جدید'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);
    expect(find.byIcon(Icons.access_time), findsOneWidget);
    expect(
      tester.getCenter(find.byIcon(Icons.calendar_month_outlined)).dy,
      closeTo(tester.getCenter(find.byIcon(Icons.access_time)).dy, 1),
    );
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    await tester.drag(find.text('کار سمت راست'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('پیگیری جدید'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);
    expect(find.byIcon(Icons.access_time), findsOneWidget);
    expect(
      tester.getCenter(find.byIcon(Icons.calendar_month_outlined)).dy,
      closeTo(tester.getCenter(find.byIcon(Icons.access_time)).dy, 1),
    );
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(find.text('پیگیری جدید'), findsNothing);
    expect(store.events.every((event) => event.entries.length == 1), isTrue);
    expect(store.events.every((event) => event.entries.single.text == 'پیگیری'), isTrue);
  });

  testWidgets('D-028 outlined cards wrap Home, History and Detail items', (tester) async {
    final store = _MemorySimpleEventStore();
    final event = await store.addEvent('موضوع کادردار');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری داخل کادر',
        occurredAt: DateTime(2026, 12, 9, 9),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();

    expect(find.byType(Card), findsOneWidget);
    final theme = Theme.of(tester.element(find.byType(Card).first));
    final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
    expect(cardShape.borderRadius, BorderRadius.circular(16));
    expect(cardShape.side.width, 1);
    expect(theme.cardTheme.margin, EdgeInsets.zero);

    await tester.tap(find.text('موضوع کادردار'));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsOneWidget);
    expect(find.text('پیگیری داخل کادر'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخچه'));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsOneWidget);
    expect(find.text('پیگیری داخل کادر'), findsOneWidget);
  });

  testWidgets('Simple app creates an Event and its Entry', (tester) async {
    final store = _MemorySimpleEventStore();

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('کار جدید'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'پیگیری سفارش');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(find.text('پیگیری سفارش'), findsOneWidget);
    await tester.tap(find.text('پیگیری سفارش'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ثبت پیگیری'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'با فروشنده تماس گرفتم');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(find.text('با فروشنده تماس گرفتم'), findsOneWidget);
    expect(store.events, hasLength(1));
    expect(store.events.single.title, 'پیگیری سفارش');
    expect(store.events.single.entries, hasLength(1));
    expect(store.events.single.entries.single.text, 'با فروشنده تماس گرفتم');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'فروشنده');
    await tester.pumpAndSettle();
    expect(find.text('پیگیری سفارش'), findsOneWidget);
  });

  testWidgets('Event and Entry can be edited and deleted through the UI', (tester) async {
    final store = _MemorySimpleEventStore();
    final event = await store.addEvent('عنوان اولیه');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری اولیه',
        occurredAt: DateTime(2026, 12, 9, 9),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('عنوان اولیه'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'پیگیری اصلاح‌شده');
    await tester.tap(find.widgetWithText(FilledButton, 'ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('پیگیری اصلاح‌شده'), findsOneWidget);

    final entryRow = find.ancestor(
      of: find.text('پیگیری اصلاح‌شده'),
      matching: find.byType(ListTile),
    ).first;
    await tester.tap(
      find.descendant(
        of: entryRow,
        matching: find.byType(PopupMenuButton<String>),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
    await tester.pumpAndSettle();
    expect(find.text('هنوز پیگیری‌ای ثبت نشده است.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    final eventRow = find.ancestor(
      of: find.text('عنوان اولیه'),
      matching: find.byType(ListTile),
    ).first;
    await tester.tap(
      find.descendant(
        of: eventRow,
        matching: find.byType(PopupMenuButton<String>),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'عنوان اصلاح‌شده');
    await tester.tap(find.widgetWithText(FilledButton, 'ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('عنوان اصلاح‌شده'), findsOneWidget);

    final eventRowForDelete = find.ancestor(
      of: find.text('عنوان اصلاح‌شده'),
      matching: find.byType(ListTile),
    ).first;
    await tester.tap(
      find.descendant(
        of: eventRowForDelete,
        matching: find.byType(PopupMenuButton<String>),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
    await tester.pumpAndSettle();

    expect(find.text('عنوان اصلاح‌شده'), findsNothing);
    expect(find.text('هنوز کاری ثبت نشده است.'), findsOneWidget);
    expect(store.events, isEmpty);
  });


  testWidgets('home Persian add-follow-up action opens the shared editor and History tab lists saved Entries', (tester) async {
    final store = _MemorySimpleEventStore();
    await store.addEvent('موضوع نمونه');

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();

    expect(find.text('افزودن پیگیری'), findsOneWidget);
    await tester.tap(find.text('افزودن پیگیری'));
    await tester.pumpAndSettle();
    expect(find.text('پیگیری جدید'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'تماس انجام شد');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(find.text('پیگیری جدید'), findsNothing);
    expect(store.events.single.entries.single.text, 'تماس انجام شد');

    await tester.tap(find.text('تاریخچه'));
    await tester.pumpAndSettle();
    expect(find.text('تماس انجام شد'), findsOneWidget);
    expect(find.textContaining('موضوع نمونه'), findsOneWidget);
    expect(find.textContaining('مرتب‌سازی:'), findsNothing);
    expect(find.text('جست‌وجو در تاریخچه'), findsOneWidget);
  });

  testWidgets('Simple topic rows keep Persian add-follow-up usable on a narrow phone width', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = _MemorySimpleEventStore();
    await store.addEvent('موضوع اول با عنوان نسبتاً طولانی');
    await store.addEvent('موضوع دوم');

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();

    expect(find.text('افزودن پیگیری'), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(ValueKey<String>('add-entry-${store.events.last.id}')));
    await tester.pumpAndSettle();
    expect(find.text('پیگیری جدید'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'پیگیری موضوع دوم');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(store.events.last.entries.single.text, 'پیگیری موضوع دوم');
    expect(store.events.first.entries, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each follow-up in work detail shows its own elapsed time', (tester) async {
    final store = _MemorySimpleEventStore();
    final now = DateTime(2026, 12, 10, 12);
    final event = await store.addEvent('فاصله مستقل پیگیری‌ها');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری یک ساعت و هفده دقیقه‌ای',
        occurredAt: now.subtract(const Duration(hours: 1, minutes: 17)),
      ),
    );
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری دو ساعت و پنج دقیقه‌ای',
        occurredAt: now.subtract(const Duration(hours: 2, minutes: 5)),
      ),
    );

    await tester.pumpWidget(
      SimpleYadNegarApp(repository: store, now: () => now),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('فاصله مستقل پیگیری‌ها'));
    await tester.pumpAndSettle();

    expect(find.text('۱ ساعت، ۱۷ دقیقه'), findsOneWidget);
    expect(find.text('۲ ساعت، ۵ دقیقه'), findsOneWidget);
    expect(find.text('۱ ساعت، ۱۷ دقیقه'), findsOneWidget);
    expect(find.text('پیگیری یک ساعت و هفده دقیقه‌ای'), findsOneWidget);
    expect(find.text('پیگیری دو ساعت و پنج دقیقه‌ای'), findsOneWidget);
  });

  testWidgets('Entry history is newest-first and edit opens saved Jalali date and 24-hour time', (tester) async {
    final store = _MemorySimpleEventStore();
    final event = await store.addEvent('تاریخچه قرارداد');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری قدیمی‌تر',
        occurredAt: DateTime(2026, 12, 8, 8, 5),
      ),
    );
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری جدیدتر',
        occurredAt: DateTime(2026, 12, 9, 9, 15),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخچه'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('تاریخچه · جدیدتر به قدیمی‌تر'), findsOneWidget);
    expect(find.byIcon(Icons.sort), findsOneWidget);

    final newerY = tester.getTopLeft(find.text('پیگیری جدیدتر')).dy;
    final olderY = tester.getTopLeft(find.text('پیگیری قدیمی‌تر')).dy;
    expect(newerY, lessThan(olderY));
    final newerRow = find.ancestor(
      of: find.text('پیگیری جدیدتر'),
      matching: find.byType(ListTile),
    ).first;
    final newerRowTexts = tester
        .widgetList<Text>(
          find.descendant(
            of: newerRow,
            matching: find.byType(Text, skipOffstage: false),
          ),
        )
        .map((widget) => widget.data)
        .whereType<String>()
        .toList();
    final expectedTimestamp = const PersianDateTimeFormatter()
        .formatFullDateTime(store.events.single.entries.last.occurredAt);
    expect(
      newerRowTexts,
      contains(expectedTimestamp),
      reason: 'متن‌های ردیف پیگیری جدیدتر: ${newerRowTexts.join(' | ')}',
    );
    expect(newerRowTexts, contains('ثبت پیگیری'));

    await tester.tap(find.byTooltip('تاریخچه · جدیدتر به قدیمی‌تر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخ پیگیری · قدیمی‌تر به جدیدتر'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('پیگیری قدیمی‌تر')).dy,
      lessThan(tester.getTopLeft(find.text('پیگیری جدیدتر')).dy),
    );

    await tester.tap(find.byTooltip('تاریخچه · قدیمی‌تر به جدیدتر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخ پیگیری · جدیدتر به قدیمی‌تر'));
    await tester.pumpAndSettle();

    final entryRow = find.ancestor(
      of: find.text('پیگیری جدیدتر'),
      matching: find.byType(ListTile),
    ).first;
    await tester.tap(
      find.descendant(
        of: entryRow,
        matching: find.byType(PopupMenuButton<String>),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ویرایش').last);
    await tester.pumpAndSettle();

    expect(find.text('ویرایش پیگیری'), findsOneWidget);
    final dateButton = find.ancestor(
      of: find.byIcon(Icons.calendar_month_outlined),
      matching: find.byWidgetPredicate(
        (widget) => widget is OutlinedButton,
      ),
    );
    final timeButton = find.ancestor(
      of: find.byIcon(Icons.access_time),
      matching: find.byWidgetPredicate(
        (widget) => widget is OutlinedButton,
      ),
    );
    expect(dateButton, findsOneWidget);
    expect(timeButton, findsOneWidget);
    expect(
      find.descendant(of: dateButton, matching: find.text('۱۴۰۵/۰۹/۱۸')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: timeButton, matching: find.text('۰۹:۱۵')),
      findsOneWidget,
    );
    expect(find.text('Iran Standard Time'), findsNothing);
  });
  testWidgets('topic row shows two follow-up lines and time pill opens the shared editor', (tester) async {
    final store = _MemorySimpleEventStore();
    final event = await store.addEvent('موضوع با پیگیری');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'خط اول پیگیری\nخط دوم پیگیری',
        occurredAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();

    final formatter = const PersianDateTimeFormatter();
    final occurredAt = store.events.single.entries.single.occurredAt;
    final title = find.text('موضوع با پیگیری');
    final twoLinePreview = find.text('خط اول پیگیری\nخط دوم پیگیری');
    final date = find.text(formatter.formatDate(occurredAt));
    final elapsed = find.text('۳ ساعت');
    expect(twoLinePreview, findsOneWidget);
    expect(find.text('افزودن پیگیری'), findsNothing);
    final capsule = find.byKey(const ValueKey('simple-time-capsule'));
    expect(capsule, findsOneWidget);
    expect(tester.getTopLeft(title).dy, lessThan(tester.getTopLeft(twoLinePreview).dy));
    expect(tester.getTopLeft(twoLinePreview).dy, lessThan(tester.getTopLeft(date).dy));
    expect((tester.getCenter(date).dy - tester.getCenter(capsule).dy).abs(), lessThanOrEqualTo(8));
    expect(tester.getTopLeft(capsule).dy, lessThanOrEqualTo(tester.getTopLeft(elapsed).dy));
    expect(find.text('۱ پیگیری'), findsNothing);
    expect(tester.getTopLeft(elapsed).dy, greaterThanOrEqualTo(tester.getBottomLeft(capsule).dy - 2));
    await tester.tap(capsule);
    await tester.pumpAndSettle();
    expect(find.text('پیگیری جدید'), findsOneWidget);
  });

  testWidgets('elapsed time includes days and is placed below date and time without follow-up count', (tester) async {
    final store = _MemorySimpleEventStore();
    final now = DateTime(2026, 12, 10, 12);
    final event = await store.addEvent('فاصله چندروزه');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'آخرین پیگیری',
        occurredAt: DateTime(2026, 12, 5, 9, 45),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store, now: () => now));
    await tester.pumpAndSettle();

    expect(find.text('۵ روز، ۲ ساعت، ۱۵ دقیقه'), findsOneWidget);
    expect(find.textContaining('پیگیری', skipOffstage: false), findsOneWidget);
    expect(find.text('۱ پیگیری'), findsNothing);

    final date = find.text(const PersianDateTimeFormatter().formatDate(DateTime(2026, 12, 5, 9, 45)));
    final capsule = find.byKey(const ValueKey('simple-time-capsule'));
    final elapsed = find.text('۵ روز، ۲ ساعت، ۱۵ دقیقه');
    expect(tester.getTopLeft(elapsed).dy, greaterThan(tester.getBottomLeft(date).dy - 1));
    expect(tester.getTopLeft(elapsed).dy, greaterThan(tester.getBottomLeft(capsule).dy - 1));
    final elapsedStyle = tester.widget<Text>(elapsed).style!;
    final bodySmallSize = Theme.of(tester.element(elapsed)).textTheme.bodySmall?.fontSize ?? 14;
    expect(elapsedStyle.fontSize, lessThan(bodySmallSize));
  });

  testWidgets('elapsed time includes Jalali calendar months, days, hours and minutes', (tester) async {
    final store = _MemorySimpleEventStore();
    const formatter = PersianDateTimeFormatter();
    final occurredAt = formatter.toGregorian(
      const JalaliDate(1405, 7, 15),
      hour: 8,
      minute: 45,
    );
    final now = formatter.toGregorian(
      const JalaliDate(1405, 9, 19),
      hour: 12,
    );
    final event = await store.addEvent('فاصله چندماهه');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'آخرین پیگیری',
        occurredAt: occurredAt,
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store, now: () => now));
    await tester.pumpAndSettle();

    expect(find.text('۲ ماه، ۴ روز، ۳ ساعت، ۱۵ دقیقه'), findsOneWidget);
    expect(find.text('۱ پیگیری'), findsNothing);
  });

  testWidgets('home latest follow-up text expands from two lines with ellipsis tap', (tester) async {
    final store = _MemorySimpleEventStore();
    final event = await store.addEvent('موضوع صفحه اصلی');
    const longText = 'خط اول پیگیری صفحه اصلی\nخط دوم پیگیری صفحه اصلی\nخط سوم پیگیری که باید با لمس سه نقطه نمایش داده شود';
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: longText,
        occurredAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();

    final collapsedPreview = tester.widget<RichText>(
      find.ancestor(
        of: find.byKey(const ValueKey('simple-history-expand')),
        matching: find.byType(RichText),
      ).first,
    );
    expect(collapsedPreview.maxLines, 2);
    expect(find.text('...'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('simple-history-expand')));
    await tester.pumpAndSettle();
    expect(find.text(longText), findsOneWidget);
    expect(find.byKey(const ValueKey('simple-history-collapse')), findsOneWidget);
    await tester.tap(find.text(longText));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('simple-history-expand')), findsOneWidget);
  });

  testWidgets('history follow-up text expands from two lines with ellipsis tap', (tester) async {
    final store = _MemorySimpleEventStore();
    final event = await store.addEvent('موضوع متن بلند');
    const longText = 'خط اول متن پیگیری\nخط دوم متن پیگیری\nخط سوم متن پیگیری که باید پس از لمس سه نقطه دیده شود';
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: longText,
        occurredAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخچه'));
    await tester.pumpAndSettle();

    final collapsedHistoryRichText = tester.widget<RichText>(
      find.ancestor(
        of: find.byKey(const ValueKey('simple-history-expand')),
        matching: find.byType(RichText),
      ).first,
    );
    expect(collapsedHistoryRichText.maxLines, 2);
    expect(find.text('...'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('simple-history-expand')));
    await tester.pumpAndSettle();
    expect(find.text(longText), findsOneWidget);
    expect(find.byKey(const ValueKey('simple-history-collapse')), findsOneWidget);
    await tester.tap(find.text(longText));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('simple-history-expand')), findsOneWidget);
  });

  testWidgets('work detail follow-up text expands from two lines with ellipsis tap', (tester) async {
    final store = _MemorySimpleEventStore();
    final event = await store.addEvent('کار با متن بلند');
    const longText = 'خط اول جزئیات پیگیری\nخط دوم جزئیات پیگیری\nخط سوم جزئیات پیگیری که باید با لمس سه نقطه نمایش داده شود';
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: longText,
        occurredAt: DateTime.now().subtract(const Duration(minutes: 12)),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('کار با متن بلند'));
    await tester.pumpAndSettle();

    final collapsedDetailRichText = tester.widget<RichText>(
      find.ancestor(
        of: find.byKey(const ValueKey('simple-history-expand')),
        matching: find.byType(RichText),
      ).first,
    );
    expect(collapsedDetailRichText.maxLines, 2);
    expect(find.text('...'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('simple-history-expand')));
    await tester.pumpAndSettle();
    expect(find.text(longText), findsOneWidget);
    expect(find.byKey(const ValueKey('simple-history-collapse')), findsOneWidget);
    await tester.tap(find.text(longText));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('simple-history-expand')), findsOneWidget);
  });

  testWidgets('elapsed time under one hour is shown in minutes', (tester) async {
    final store = _MemorySimpleEventStore();
    final event = await store.addEvent('موضوع با زمان کوتاه');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری تازه',
        occurredAt: DateTime.now().subtract(const Duration(minutes: 17)),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();

    expect(find.text('۱۷ دقیقه'), findsOneWidget);
    expect(find.text('کمتر از ۱ ساعت'), findsNothing);
  });

  testWidgets('history shows green elapsed time under 24 hours', (tester) async {
    final store = _MemorySimpleEventStore();
    final event = await store.addEvent('موضوع تاریخچه');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری امروز',
        occurredAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخچه'));
    await tester.pumpAndSettle();

    expect(find.text('۵ ساعت'), findsOneWidget);
    expect(find.text('موضوع تاریخچه'), findsOneWidget);
    final capsule = find.byKey(const ValueKey('simple-time-capsule'));
    expect(capsule, findsOneWidget);
    await tester.tap(capsule);
    await tester.pumpAndSettle();
    expect(find.text('پیگیری جدید'), findsOneWidget);
  });

  testWidgets('home shows the Bismillah heading and sorts Events by work date, title and creation date', (tester) async {
    final store = _MemorySimpleEventStore();
    store.events.addAll([
      SimpleEvent(
        id: 'alpha',
        title: 'الف',
        createdAt: DateTime(2026, 12, 9),
        updatedAt: DateTime(2026, 12, 9),
        entries: [
          SimpleEntry(
            id: 'alpha-entry',
            text: 'قدیمی',
            occurredAt: DateTime(2026, 12, 7),
            createdAt: DateTime(2026, 12, 9),
          ),
        ],
      ),
      SimpleEvent(
        id: 'beta',
        title: 'ب',
        createdAt: DateTime(2026, 12, 7),
        updatedAt: DateTime(2026, 12, 8),
        entries: [
          SimpleEntry(
            id: 'beta-entry',
            text: 'جدید',
            occurredAt: DateTime(2026, 12, 8),
            createdAt: DateTime(2026, 12, 8),
          ),
        ],
      ),
      SimpleEvent(
        id: 'gamma',
        title: 'پ',
        createdAt: DateTime(2026, 12, 8),
        updatedAt: DateTime(2026, 12, 7),
      ),
    ]);

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();

    expect(find.text('بسم الله الرحمن الرحیم'), findsOneWidget);
    expect(tester.getTopLeft(find.text('بسم الله الرحمن الرحیم')).dy,
        lessThan(tester.getTopLeft(find.byType(TextField)).dy));
    expect(
      tester.getCenter(find.byIcon(Icons.sort)).dx,
      lessThan(tester.getTopLeft(find.byType(TextField)).dx),
    );

    void expectOrder(List<String> titles) {
      final positions = titles.map((title) => tester.getTopLeft(find.text(title)).dy).toList();
      for (var i = 1; i < positions.length; i++) {
        expect(positions[i - 1], lessThan(positions[i]));
      }
    }

    expectOrder(['ب', 'الف', 'پ']);

    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عنوان · از اول به آخر'));
    await tester.pumpAndSettle();
    expectOrder(['الف', 'ب', 'پ']);

    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخ ایجاد · از اول به آخر'));
    await tester.pumpAndSettle();
    expectOrder(['ب', 'پ', 'الف']);

    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخ کار · از اول به آخر'));
    await tester.pumpAndSettle();
    expectOrder(['الف', 'ب', 'پ']);

    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخ کار · از آخر به اول'));
    await tester.pumpAndSettle();
    expectOrder(['ب', 'الف', 'پ']);

    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عنوان · از آخر به اول'));
    await tester.pumpAndSettle();
    expectOrder(['پ', 'ب', 'الف']);

    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریخ ایجاد · از آخر به اول'));
    await tester.pumpAndSettle();
    expectOrder(['الف', 'پ', 'ب']);
  });

  testWidgets('search finds Event titles and Entry text in Topics and History', (tester) async {
    final store = _MemorySimpleEventStore();
    final contract = await store.addEvent('قرارداد آلفا');
    await store.addEntry(
      contract.id,
      SimpleEntryDraft(
        text: 'تماس با واحد مالی',
        occurredAt: DateTime(2026, 12, 10, 9),
      ),
    );
    final purchase = await store.addEvent('خرید تجهیزات');
    await store.addEntry(
      purchase.id,
      SimpleEntryDraft(
        text: 'پیگیری ارسال',
        occurredAt: DateTime(2026, 12, 10, 10),
      ),
    );

    await tester.pumpWidget(SimpleYadNegarApp(repository: store));
    await tester.pumpAndSettle();
    final search = find.byType(TextField).first;

    await tester.enterText(search, 'مالی');
    await tester.pumpAndSettle();
    expect(find.text('قرارداد آلفا'), findsOneWidget);
    expect(find.text('خرید تجهیزات'), findsNothing);

    await tester.enterText(search, 'عبارت ناموجود');
    await tester.pumpAndSettle();
    expect(find.text('موردی پیدا نشد.'), findsOneWidget);

    await tester.tap(find.text('تاریخچه'));
    await tester.pumpAndSettle();
    await tester.enterText(search, 'ارسال');
    await tester.pumpAndSettle();
    expect(find.text('خرید تجهیزات'), findsOneWidget);
    expect(find.text('پیگیری ارسال'), findsOneWidget);
    expect(find.text('قرارداد آلفا'), findsNothing);
  });


  testWidgets('elapsed minutes refresh at the one-hour boundary', (tester) async {
    final store = _MemorySimpleEventStore();
    final now = tester.binding.clock.now();
    final event = await store.addEvent('مرز یک ساعت');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری نزدیک یک ساعت',
        occurredAt: now.subtract(const Duration(minutes: 59)),
      ),
    );

    await tester.pumpWidget(
      SimpleYadNegarApp(
        repository: store,
        now: () => tester.binding.clock.now(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('۵۹ دقیقه'), findsOneWidget);
    expect(find.text('۱ ساعت'), findsNothing);

    await tester.pump(const Duration(minutes: 1, seconds: 1));

    expect(find.text('۱ ساعت'), findsOneWidget);
    expect(find.text('۵۹ دقیقه'), findsNothing);
  });

  testWidgets('elapsed label includes remaining minutes after one hour', (tester) async {
    final store = _MemorySimpleEventStore();
    final now = DateTime(2026, 12, 10, 12);
    final event = await store.addEvent('زمان دقیق بیش از یک ساعت');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری یک ساعت و هفده دقیقه قبل',
        occurredAt: now.subtract(const Duration(hours: 1, minutes: 17)),
      ),
    );

    await tester.pumpWidget(
      SimpleYadNegarApp(
        repository: store,
        now: () => now,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('۱ ساعت، ۱۷ دقیقه'), findsOneWidget);
    expect(find.text('۱ ساعت'), findsNothing);
  });

  testWidgets('elapsed label shows full hours and remaining minutes', (tester) async {
    final store = _MemorySimpleEventStore();
    final now = DateTime(2026, 12, 10, 12);
    final event = await store.addEvent('زمان دقیق بیش از دو ساعت');
    await store.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'پیگیری دو ساعت و پنج دقیقه قبل',
        occurredAt: now.subtract(const Duration(hours: 2, minutes: 5)),
      ),
    );

    await tester.pumpWidget(
      SimpleYadNegarApp(
        repository: store,
        now: () => now,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('۲ ساعت، ۵ دقیقه'), findsOneWidget);
    expect(find.text('۱ ساعت'), findsNothing);
  });

}
