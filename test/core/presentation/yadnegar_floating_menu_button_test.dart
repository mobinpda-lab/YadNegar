import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_menu_button.dart';

void main() {
  testWidgets('shared floating menu selects an item and closes its route',
      (tester) async {
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Align(
              alignment: Alignment.topRight,
              child: YadNegarFloatingMenuButton<String>(
                key: const Key('shared-floating-menu'),
                tooltip: 'بازکردن منو',
                onSelected: (value) => selected = value,
                itemBuilder: (context) => const [
                  PopupMenuItem<String>(
                    value: 'tomorrow',
                    child: Text('فردا'),
                  ),
                ],
                child: const Icon(Icons.more_vert),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('shared-floating-menu')));
    await tester.pumpAndSettle();

    expect(find.text('فردا'), findsOneWidget);
    final menuItemRect = tester.getRect(find.byType(PopupMenuItem<String>));
    expect(menuItemRect.width, greaterThanOrEqualTo(180));

    await tester.tap(find.text('فردا'));
    await tester.pumpAndSettle();

    expect(selected, 'tomorrow');
    expect(find.text('فردا'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared floating menu dismisses when the barrier is tapped',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.center,
            child: YadNegarFloatingMenuButton<String>(
              key: const Key('dismissible-floating-menu'),
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'daily',
                  child: Text('روزانه'),
                ),
              ],
              child: const Icon(Icons.more_vert),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('dismissible-floating-menu')));
    await tester.pumpAndSettle();
    expect(find.text('روزانه'), findsOneWidget);

    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    expect(find.text('روزانه'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
