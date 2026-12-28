import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/main.dart';

void main() {
  testWidgets(
      'refreshes the device timezone before reconciling reminders on resume',
      (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      YadNegarApp(
        home: const Scaffold(body: SizedBox()),
        refreshLocalTimezone: () async {
          calls.add('timezone');
          return true;
        },
        reconcileReminders: () async {
          calls.add('reminders');
          return true;
        },
      ),
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(calls, ['timezone', 'reminders']);
  });

  testWidgets(
      'refreshes timezone and reminders after a native system time change',
      (tester) async {
    final changes = StreamController<dynamic>.broadcast();
    addTearDown(changes.close);
    final calls = <String>[];
    final temporalContextRevision = ValueNotifier<int>(0);

    await tester.pumpWidget(
      YadNegarApp(
        home: const Scaffold(body: SizedBox()),
        temporalContextRevision: temporalContextRevision,
        systemTimeChanges: changes.stream,
        refreshLocalTimezone: () async {
          calls.add('timezone');
          return true;
        },
        reconcileReminders: () async {
          calls.add('reminders');
          return true;
        },
      ),
    );

    for (final action in <String>[
      'android.intent.action.TIMEZONE_CHANGED',
      'android.intent.action.TIME_SET',
      'android.intent.action.DATE_CHANGED',
    ]) {
      changes.add(action);
      await tester.pump();
      await tester.pump();
    }

    expect(calls, <String>[
      'timezone',
      'reminders',
      'timezone',
      'reminders',
      'timezone',
      'reminders',
    ]);
    expect(temporalContextRevision.value, 3);
  });

  testWidgets(
      'continues timezone refresh and reminder reconciliation when calendar refresh fails',
      (tester) async {
    final calls = <String>[];
    final temporalContextRevision = ValueNotifier<int>(0);
    await tester.pumpWidget(
      YadNegarApp(
        home: const Scaffold(body: SizedBox()),
        temporalContextRevision: temporalContextRevision,
        refreshCalendarSystem: () async {
          calls.add('calendar');
          throw StateError('calendar adapter unavailable');
        },
        refreshLocalTimezone: () async {
          calls.add('timezone');
          return true;
        },
        reconcileReminders: () async {
          calls.add('reminders');
          return true;
        },
      ),
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(calls, <String>['calendar', 'timezone', 'reminders']);
    expect(temporalContextRevision.value, 1);
    expect(find.text('به‌روزرسانی تقویم دستگاه انجام نشد.'), findsOneWidget);
    expect(
      find.text('همگام‌سازی یادآورها با اطلاعات ذخیره‌شده انجام نشد.'),
      findsNothing,
    );
  });

  testWidgets(
      'does not reschedule reminders when device timezone refresh fails',
      (tester) async {
    var reconcileCalls = 0;
    final temporalContextRevision = ValueNotifier<int>(0);
    await tester.pumpWidget(
      YadNegarApp(
        home: const Scaffold(body: SizedBox()),
        temporalContextRevision: temporalContextRevision,
        refreshLocalTimezone: () async => false,
        reconcileReminders: () async {
          reconcileCalls++;
          return true;
        },
      ),
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(reconcileCalls, 0);
    expect(temporalContextRevision.value, 1);
    expect(
      find.text('همگام‌سازی یادآورها با اطلاعات ذخیره‌شده انجام نشد.'),
      findsOneWidget,
    );
  });

  testWidgets(
      'keeps the app Persian and RTL when the device locale is not Persian',
      (tester) async {
    tester.binding.platformDispatcher.localeTestValue =
        const Locale('de', 'DE');
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);

    Locale? resolvedLocale;
    TextDirection? resolvedDirection;
    await tester.pumpWidget(
      YadNegarApp(
        home: Builder(
          builder: (context) {
            resolvedLocale = Localizations.localeOf(context);
            resolvedDirection = Directionality.of(context);
            return const Scaffold(body: SizedBox());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(resolvedLocale, const Locale('fa', 'IR'));
    expect(resolvedDirection, TextDirection.rtl);
  });

  testWidgets('reconciles persisted reminders when app resumes',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      YadNegarApp(
        home: const Scaffold(body: SizedBox()),
        reconcileReminders: () async {
          calls++;
          return true;
        },
      ),
    );

    expect(calls, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(calls, 1);
  });

  testWidgets('does not overlap repeated resume reconciliations',
      (tester) async {
    final completer = Completer<bool>();
    var calls = 0;
    await tester.pumpWidget(
      YadNegarApp(
        home: const Scaffold(body: SizedBox()),
        reconcileReminders: () {
          calls++;
          return completer.future;
        },
      ),
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(calls, 1);
    completer.complete(true);
    await tester.pump();
  });

  testWidgets('shows a warning when resume reconciliation fails',
      (tester) async {
    await tester.pumpWidget(
      YadNegarApp(
        home: const Scaffold(body: SizedBox()),
        reconcileReminders: () async => false,
      ),
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(
      find.text('همگام‌سازی یادآورها با اطلاعات ذخیره‌شده انجام نشد.'),
      findsOneWidget,
    );
  });
}
