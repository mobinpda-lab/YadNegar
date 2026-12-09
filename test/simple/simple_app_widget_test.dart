import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/simple/data/simple_event_repository.dart';
import 'package:yadnegar/simple/presentation/simple_app.dart';

void main() {
  testWidgets('Simple app creates an Event and persists its Entry', (tester) async {
    final directory = await Directory.systemTemp.createTemp('simple-ui-');
    final file = File('${directory.path}/simple_events.json');
    final repository = SimpleEventRepository(file);
    addTearDown(() async {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });

    await tester.pumpWidget(SimpleYadNegarApp(repository: repository));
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

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'فروشنده');
    await tester.pumpAndSettle();
    expect(find.text('پیگیری سفارش'), findsOneWidget);

    final reopened = SimpleEventRepository(file);
    final events = await reopened.listEvents();
    expect(events, hasLength(1));
    expect(events.single.title, 'پیگیری سفارش');
    expect(events.single.entries, hasLength(1));
    expect(events.single.entries.single.text, 'با فروشنده تماس گرفتم');
  });
}
