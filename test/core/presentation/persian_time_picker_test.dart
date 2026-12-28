import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

void main() {
  testWidgets('inner-ring midnight returns canonical hour zero',
      (tester) async {
    TimeOfDay? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-clock'),
              onPressed: () async {
                selected = await showYadNegarPersianTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 8, minute: 5),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-clock')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('universal-time-clock-hand')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('universal-time-hour-inner-۰۰')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('universal-time-hour-value')),
      findsOneWidget,
    );
    expect(find.text('۰۰'), findsWidgets);

    await tester.tap(find.byKey(const Key('universal-time-save')));
    await tester.pumpAndSettle();

    expect(selected, const TimeOfDay(hour: 0, minute: 5));
    expect(selected!.hour, 0);
  });

  testWidgets('inner ring selects 17 and clock hand remains visible',
      (tester) async {
    TimeOfDay? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-clock-17'),
              onPressed: () async {
                selected = await showYadNegarPersianTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 9, minute: 30),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-clock-17')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('universal-time-hour-inner-۱۷')),
    );
    await tester.pumpAndSettle();
    expect(find.text('۱۷'), findsWidgets);
    expect(find.byKey(const Key('universal-time-clock-hand')), findsOneWidget);

    await tester.tap(find.byKey(const Key('universal-time-minute-45')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-save')));
    await tester.pumpAndSettle();

    expect(selected, const TimeOfDay(hour: 17, minute: 45));
  });

  testWidgets('manual entry accepts exact 24-hour values', (tester) async {
    TimeOfDay? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-clock'),
              onPressed: () async {
                selected = await showYadNegarPersianTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 8, minute: 5),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-clock')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-manual-toggle')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('universal-time-manual-input')),
      '۲۳:۴۷',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-save')));
    await tester.pumpAndSettle();

    expect(selected, const TimeOfDay(hour: 23, minute: 47));
  });

  testWidgets('manual entry rejects 24:00 without accepting a value',
      (tester) async {
    TimeOfDay? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-clock'),
              onPressed: () async {
                selected = await showYadNegarPersianTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 8, minute: 5),
                );
              },
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-clock')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('universal-time-manual-toggle')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('universal-time-manual-input')),
      '۲۴:۰۰',
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('ساعت معتبر وارد کنید'), findsOneWidget);
    final save = tester.widget<FilledButton>(
      find.byKey(const Key('universal-time-save')),
    );
    expect(save.onPressed, isNull);
    expect(selected, isNull);
  });

  testWidgets('clock dial fits a compact mobile viewport without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-compact-clock'),
              onPressed: () => showYadNegarPersianTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 17, minute: 37),
              ),
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-compact-clock')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('universal-time-clock-hand')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const Key('universal-time-cancel')));
    await tester.tap(find.byKey(const Key('universal-time-cancel')));
    await tester.pumpAndSettle();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('24-hour clock dialog uses the central sheet radius token',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-token-clock'),
              onPressed: () => showYadNegarPersianTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 8, minute: 5),
              ),
              child: const Text('باز کردن'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-token-clock')));
    await tester.pumpAndSettle();

    final dialog = tester.widget<Dialog>(
      find.byKey(const ValueKey('universal-time-picker-dialog')),
    );
    final shape = dialog.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(YadNegarRadii.sheet));

    final selectedValue = find.byKey(
      const ValueKey('universal-time-selected-value'),
    );
    final selectedBanner = tester.widget<Container>(
      find.ancestor(of: selectedValue, matching: find.byType(Container)).first,
    );
    final bannerDecoration = selectedBanner.decoration! as BoxDecoration;
    expect(
      bannerDecoration.borderRadius,
      BorderRadius.circular(YadNegarRadii.featuredControl),
    );
  });
}
