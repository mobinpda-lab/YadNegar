import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/main.dart';

void main() {
  testWidgets('reconciles persisted reminders when app resumes', (tester) async {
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

  testWidgets('does not overlap repeated resume reconciliations', (tester) async {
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

  testWidgets('shows a warning when resume reconciliation fails', (tester) async {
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
