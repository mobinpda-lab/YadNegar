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

  testWidgets('shared floating menu can be opened by its owning card',
      (tester) async {
    final menuKey =
        GlobalKey<YadNegarFloatingMenuButtonState<String>>();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: YadNegarFloatingMenuButton<String>(
            key: menuKey,
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'edit',
                child: Text('ویرایش'),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text('حذف'),
              ),
            ],
            child: const Icon(Icons.more_vert),
          ),
        ),
      ),
    );

    menuKey.currentState!.showMenu();
    await tester.pumpAndSettle();

    expect(find.text('ویرایش'), findsOneWidget);
    expect(find.text('حذف'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared floating menu dismisses on system back', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.center,
            child: YadNegarFloatingMenuButton<String>(
              key: const Key('back-dismissible-floating-menu'),
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'weekly',
                  child: Text('هفتگی'),
                ),
              ],
              child: const Icon(Icons.more_vert),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('back-dismissible-floating-menu')));
    await tester.pumpAndSettle();
    expect(find.text('هفتگی'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('هفتگی'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared floating menu stays inside a short viewport',
      (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomRight,
            child: YadNegarFloatingMenuButton<String>(
              key: const Key('viewport-floating-menu'),
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'tomorrow',
                  child: Text('فردا'),
                ),
                PopupMenuItem<String>(
                  value: 'next-week',
                  child: Text('هفته بعد'),
                ),
              ],
              child: const Icon(Icons.more_vert),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('viewport-floating-menu')));
    await tester.pumpAndSettle();

    final menuRect = tester.getRect(find.byType(PopupMenuItem<String>).first);
    expect(menuRect.top, greaterThanOrEqualTo(0));
    expect(menuRect.bottom, lessThanOrEqualTo(480));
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
