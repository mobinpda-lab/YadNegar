import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/timeline_temporal_preferences.dart';
import 'package:yadnegar/features/timeline/data/android_local_timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final pending = <Map<String, Object?>>[];
  final calls = <MethodCall>[];
  String? failingBody;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    pending.clear();
    calls.clear();
    failingBody = null;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'areNotificationsEnabled':
          return true;
        case 'pendingNotificationRequests':
          return pending.map((entry) => Map<String, Object?>.from(entry)).toList();
        case 'cancel':
          final arguments = call.arguments;
          final id = arguments is int
              ? arguments
              : (arguments as Map<dynamic, dynamic>)['id'] as int;
          pending.removeWhere((entry) => entry['id'] == id);
          return null;
        case 'zonedSchedule':
          final args = Map<dynamic, dynamic>.from(call.arguments as Map);
          final body = args['body'] as String?;
          if (body == failingBody) {
            throw PlatformException(
              code: 'test_schedule_failure',
              message: 'Simulated Android scheduling failure',
            );
          }
          final entry = <String, Object?>{
            'id': args['id'] as int,
            'title': args['title'] as String?,
            'body': body,
            'payload': args['payload'] as String?,
          };
          final index = pending.indexWhere((value) => value['id'] == entry['id']);
          if (index == -1) {
            pending.add(entry);
          } else {
            pending[index] = entry;
          }
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  AndroidLocalTimelineReminderScheduler scheduler({
    bool localTimezoneReady = false,
    TimelineTemporalPreferences? temporalPreferences,
    Future<bool> Function()? refreshLocalTimezone,
  }) {
    return AndroidLocalTimelineReminderScheduler(
      notifications: FlutterLocalNotificationsPlugin(),
      clock: () => DateTime.utc(2026, 12, 7, 10),
      localTimezoneReady: localTimezoneReady,
      temporalPreferences: temporalPreferences,
      refreshLocalTimezone: refreshLocalTimezone,
    );
  }

  TimelineItem item(
    String id,
    String text, {
    TimelineReminderRecurrence recurrence = TimelineReminderRecurrence.none,
    DateTime? reminderAt,
    bool reminderAtHasTime = true,
  }) {
    return TimelineItem(
      id: id,
      type: TimelineItemType.activity,
      text: text,
      createdAt: DateTime.utc(2026, 12, 1),
      subjectType: TrackedSubjectType.followUp,
      reminderAt: reminderAt ?? DateTime.utc(2027, 1, 2, 9),
      reminderAtHasTime: reminderAtHasTime,
      reminderRecurrence: recurrence,
    );
  }

  Map<String, Object?> stored(
    int id,
    String timelineId,
    String body,
  ) {
    return <String, Object?>{
      'id': id,
      'title': 'یادآور یادنگار',
      'body': body,
      'payload': 'yadnegar:timeline:$timelineId',
    };
  }

  test('refreshes device timezone before recurring reminder scheduling', () async {
    var refreshed = false;
    final result = await scheduler(
      localTimezoneReady: true,
      refreshLocalTimezone: () async {
        refreshed = true;
        return true;
      },
    ).schedule(
      item(
        'timezone-refresh',
        'یادآور تکرارشونده',
        recurrence: TimelineReminderRecurrence.daily,
      ),
    );

    expect(refreshed, isTrue);
    expect(result, TimelineReminderScheduleResult.scheduled);
  });

  test('date-only reminder never schedules midnight without explicit execution time', () async {
    pending.add(stored(71, 'date-only-no-setting', 'old reminder'));
    final dateOnly = item(
      'date-only-no-setting',
      'یادآور فقط با تاریخ',
      reminderAt: DateTime(2026, 12, 8),
      reminderAtHasTime: false,
    );

    final result = await scheduler().schedule(dateOnly);

    expect(result, TimelineReminderScheduleResult.requiresExecutionTime);
    expect(pending, isEmpty);
    expect(calls.where((call) => call.method == 'zonedSchedule'), isEmpty);
    expect(calls.where((call) => call.method == 'cancel'), isNotEmpty);
  });

  test('date-only reminder uses the configured local execution time', () async {
    final preferences = TimelineTemporalPreferences(
      file: File('unused-temporal-preferences'),
      dateOnlyReminderExecutionTime: const TimeOfDay(hour: 8, minute: 15),
    );
    final dateOnly = item(
      'date-only-configured',
      'یادآور فقط با تاریخ',
      reminderAt: DateTime(2026, 12, 8),
      reminderAtHasTime: false,
    );

    final result = await scheduler(
      temporalPreferences: preferences,
    ).schedule(dateOnly);

    expect(result, TimelineReminderScheduleResult.scheduled);
    final scheduleCall = calls.singleWhere((call) => call.method == 'zonedSchedule');
    final args = Map<dynamic, dynamic>.from(scheduleCall.arguments as Map);
    expect(args['scheduledDateTime'].toString(), contains('08:15'));
    expect(args['scheduledDateTime'].toString(), isNot(contains('00:00')));
  });

  test(
    'keeps unscheduled old reminders when a later schedule fails',
    () async {
      pending
        ..add(stored(41, 'first', 'old first'))
        ..add(stored(42, 'second', 'old second'));
      failingBody = 'fail second';

      await expectLater(
        scheduler().reconcile(<TimelineItem>[
          item('first', 'updated first'),
          item('second', 'fail second'),
        ]),
        throwsA(isA<PlatformException>()),
      );

      expect(
        pending.singleWhere((entry) => entry['id'] == 41)['body'],
        'updated first',
      );
      expect(
        pending.singleWhere((entry) => entry['id'] == 42)['body'],
        'old second',
      );
      expect(calls.where((call) => call.method == 'cancel'), isEmpty);
    },
  );

  test('cleans stale and duplicate reminders only after all schedules succeed',
      () async {
    pending
      ..add(stored(51, 'wanted', 'old wanted'))
      ..add(stored(52, 'wanted', 'duplicate wanted'))
      ..add(stored(53, 'stale', 'stale reminder'))
      ..add(<String, Object?>{
        'id': 54,
        'title': 'Other app',
        'body': 'unrelated notification',
        'payload': 'other-app:notification',
      });

    await scheduler().reconcile(<TimelineItem>[
      item('wanted', 'updated wanted'),
    ]);

    expect(
      pending.map((entry) => entry['id']).toSet(),
      <int>{51, 54},
    );
    expect(
      pending.singleWhere((entry) => entry['id'] == 51)['body'],
      'updated wanted',
    );
    expect(
      calls
          .where((call) => call.method == 'cancel')
          .map((call) {
            final arguments = call.arguments;
            return arguments is int
                ? arguments
                : (arguments as Map<dynamic, dynamic>)['id'] as int;
          })
          .toSet(),
      <int>{52, 53},
    );
  });

  test('does not cancel an existing reminder when direct rescheduling lacks timezone',
      () async {
    pending.add(stored(62, 'daily-direct', 'existing daily reminder'));

    await expectLater(
      scheduler().schedule(
        item(
          'daily-direct',
          'replacement daily reminder',
          recurrence: TimelineReminderRecurrence.daily,
        ),
      ),
      throwsA(isA<StateError>()),
    );

    expect(pending.single['id'], 62);
    expect(calls.where((call) => call.method == 'cancel'), isEmpty);
    expect(calls.where((call) => call.method == 'zonedSchedule'), isEmpty);
  });

  test('validates recurring timezone before mutating pending reminders',
      () async {
    pending.add(stored(61, 'existing', 'existing reminder'));

    await expectLater(
      scheduler().reconcile(<TimelineItem>[
        item(
          'daily',
          'daily reminder',
          recurrence: TimelineReminderRecurrence.daily,
        ),
      ]),
      throwsA(isA<StateError>()),
    );

    expect(pending.single['id'], 61);
    expect(calls.where((call) => call.method == 'cancel'), isEmpty);
    expect(calls.where((call) => call.method == 'zonedSchedule'), isEmpty);
  });

  test('a medication dose entry owns the notification instead of its root template',
      () async {
    final root = TimelineItem(
      id: 'med-root',
      type: TimelineItemType.activity,
      text: 'داروی روزانه',
      createdAt: DateTime.utc(2026, 12, 1),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: DateTime.utc(2027, 1, 2, 9),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final child = TimelineItem(
      id: 'med-dose',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: DateTime.utc(2027, 1, 2, 10),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );

    await scheduler().reconcile(<TimelineItem>[root, child]);

    expect(pending, hasLength(1));
    expect(pending.single['payload'], 'yadnegar:timeline:med-dose');
  });

  test('a child with notifications disabled prevents root reminder reactivation',
      () async {
    final root = TimelineItem(
      id: 'med-root-disabled',
      type: TimelineItemType.activity,
      text: 'داروی بدون اعلان',
      createdAt: DateTime.utc(2026, 12, 1),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: DateTime.utc(2027, 1, 2, 9),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final child = TimelineItem(
      id: 'med-dose-disabled',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: null,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );

    await scheduler().reconcile(<TimelineItem>[root, child]);

    expect(pending, isEmpty);
  });


  test('duplicate medication entries for one subject are not scheduled', () async {
    final root = TimelineItem(
      id: 'med-root-duplicate',
      type: TimelineItemType.activity,
      text: 'داروی دارای تعارض',
      createdAt: DateTime.utc(2026, 12, 1),
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: DateTime.utc(2027, 1, 2, 9),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final first = TimelineItem(
      id: 'med-dose-duplicate-1',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: DateTime.utc(2027, 1, 2, 10),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );
    final second = TimelineItem(
      id: 'med-dose-duplicate-2',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime.utc(2026, 12, 2),
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: DateTime.utc(2027, 1, 2, 11),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );

    await scheduler().reconcile(<TimelineItem>[root, first, second]);

    expect(pending, isEmpty);
  });


  test('medication child under a non-medication subject is not scheduled', () async {
    final root = TimelineItem(
      id: 'note-root-with-old-medication',
      type: TimelineItemType.activity,
      text: 'یادداشت',
      createdAt: DateTime.utc(2026, 12, 1),
      subjectType: TrackedSubjectType.note,
      reminderAt: null,
    );
    final child = TimelineItem(
      id: 'orphaned-medication-dose',
      parentId: root.id,
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: DateTime.utc(2027, 1, 2, 10),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );

    await scheduler().reconcile(<TimelineItem>[root, child]);

    expect(pending, isEmpty);
  });


  test('legacy reminder values on note and idea subjects are ignored', () async {
    final note = TimelineItem(
      id: 'note-with-legacy-reminder',
      type: TimelineItemType.note,
      text: 'یادداشت',
      createdAt: DateTime.utc(2026, 12, 1),
      subjectType: TrackedSubjectType.note,
      reminderAt: DateTime.utc(2027, 1, 2, 9),
    );
    final idea = TimelineItem(
      id: 'idea-with-legacy-reminder',
      type: TimelineItemType.note,
      text: 'ایده',
      createdAt: DateTime.utc(2026, 12, 1),
      subjectType: TrackedSubjectType.idea,
      reminderAt: DateTime.utc(2027, 1, 2, 10),
    );

    await scheduler().reconcile(<TimelineItem>[note, idea]);

    expect(pending, isEmpty);
  });


  test('orphaned medication entry is not scheduled', () async {
    final orphan = TimelineItem(
      id: 'orphaned-medication-entry',
      parentId: 'missing-medication-subject',
      type: TimelineItemType.activity,
      text: 'مصرف کردم',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderKind: TimelineReminderKind.medicationConsumption,
      reminderAt: DateTime.utc(2027, 1, 2, 10),
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );

    await scheduler().reconcile(<TimelineItem>[orphan]);

    expect(pending, isEmpty);
  });

}