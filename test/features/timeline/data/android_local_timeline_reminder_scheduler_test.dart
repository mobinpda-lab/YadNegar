import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:yadnegar/core/time/event_wall_clock_resolver.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/data/android_local_timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late tz.Location berlin;

  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC'));
    berlin = tz.getLocation('Europe/Berlin');
  });

  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final pending = <Map<String, Object?>>[];
  final calls = <MethodCall>[];
  String? failingBody;

  setUp(() {
    tz.setLocalLocation(tz.getLocation('UTC'));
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
          return pending
              .map((entry) => Map<String, Object?>.from(entry))
              .toList();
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
          final index =
              pending.indexWhere((value) => value['id'] == entry['id']);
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

  group('event wall-clock DST resolution', () {
    test('spring-forward nonexistent time shifts forward by the DST gap', () {
      final resolved = EventWallClockResolver.resolve(
        berlin,
        year: 2027,
        month: 3,
        day: 28,
        hour: 2,
        minute: 30,
      );

      expect(resolved.year, 2027);
      expect(resolved.month, 3);
      expect(resolved.day, 28);
      expect(resolved.hour, 3);
      expect(resolved.minute, 30);
      expect(resolved.timeZoneOffset, const Duration(hours: 2));
    });

    test('fall-back ambiguous time chooses the earlier daylight-time instant',
        () {
      final resolved = EventWallClockResolver.resolve(
        berlin,
        year: 2027,
        month: 10,
        day: 31,
        hour: 2,
        minute: 30,
      );

      expect(resolved.year, 2027);
      expect(resolved.month, 10);
      expect(resolved.day, 31);
      expect(resolved.hour, 2);
      expect(resolved.minute, 30);
      expect(resolved.timeZoneOffset, const Duration(hours: 2));
      expect(
        resolved.millisecondsSinceEpoch,
        DateTime.utc(2027, 10, 31, 0, 30).millisecondsSinceEpoch,
      );
    });

    test('ordinary wall-clock time keeps its exact local components', () {
      final resolved = EventWallClockResolver.resolve(
        berlin,
        year: 2027,
        month: 2,
        day: 10,
        hour: 9,
        minute: 15,
      );

      expect(resolved.hour, 9);
      expect(resolved.minute, 15);
      expect(resolved.timeZoneOffset, const Duration(hours: 1));
    });
  });

  AndroidLocalTimelineReminderScheduler scheduler({
    bool localTimezoneReady = false,
    Future<bool> Function()? ensureLocalTimezone,
    TimeOfDay? dateOnlyReminderTime,
  }) {
    return AndroidLocalTimelineReminderScheduler(
      notifications: FlutterLocalNotificationsPlugin(),
      clock: () => DateTime.utc(2026, 12, 7, 10),
      localTimezoneReady: localTimezoneReady,
      ensureLocalTimezone: ensureLocalTimezone,
      dateOnlyReminderTime: () => dateOnlyReminderTime,
    );
  }

  TimelineItem item(
    String id,
    String text, {
    TimelineReminderRecurrence recurrence = TimelineReminderRecurrence.none,
  }) {
    return TimelineItem(
      id: id,
      type: TimelineItemType.activity,
      text: text,
      createdAt: DateTime.utc(2026, 12, 1),
      subjectType: TrackedSubjectType.followUp,
      reminderAt: DateTime.utc(2027, 1, 2, 9),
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

  test('preview shares recurrence and configured date-only execution time', () {
    final daily = TimelineItem(
      id: 'preview-daily',
      type: TimelineItemType.activity,
      text: 'یادآور روزانه',
      createdAt: DateTime.utc(2026, 12, 1),
      timeZoneId: 'UTC',
      reminderAt: DateTime.utc(2026, 12, 6, 9),
      reminderRecurrence: TimelineReminderRecurrence.daily,
    );
    final dailyPreview =
        scheduler(localTimezoneReady: true).nextOccurrenceFor(daily);
    expect(
      dailyPreview?.scheduledAt.toUtc(),
      DateTime.utc(2026, 12, 8, 9),
    );
    expect(dailyPreview?.hasTime, isTrue);
    expect(dailyPreview?.isResolved, isTrue);

    final dateOnly = TimelineItem(
      id: 'preview-date-only',
      type: TimelineItemType.activity,
      text: 'یادآور تاریخ‌محور',
      createdAt: DateTime.utc(2026, 12, 1),
      timeZoneId: 'UTC',
      reminderAt: DateTime.utc(2026, 12, 7),
      reminderAtHasTime: false,
    );
    final dateOnlyPreview = scheduler(
      localTimezoneReady: true,
      dateOnlyReminderTime: const TimeOfDay(hour: 12, minute: 30),
    ).nextOccurrenceFor(dateOnly);
    expect(
      dateOnlyPreview?.scheduledAt.toUtc(),
      DateTime.utc(2026, 12, 7, 12, 30),
    );
    expect(dateOnlyPreview?.hasTime, isTrue);
  });

  test('reminders remain active independently of follow-up status', () async {
    final waiting = TimelineItem(
      id: 'legacy-waiting-reminder',
      parentId: 'legacy-waiting-root',
      type: TimelineItemType.activity,
      text: 'منتظر پاسخ',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderKind: TimelineReminderKind.standard,
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      reminderAt: DateTime.utc(2027, 1, 2, 9),
    );
    pending.add(stored(79, waiting.id, 'legacy reminder'));

    final result = await scheduler(localTimezoneReady: true).schedule(waiting);
    expect(result, TimelineReminderScheduleResult.scheduled);
    expect(pending, hasLength(1));
    expect(
      calls.where((call) => call.method == 'zonedSchedule'),
      hasLength(1),
    );

    final cancelledAction = TimelineItem(
      id: waiting.id,
      parentId: waiting.parentId,
      type: waiting.type,
      text: waiting.text,
      createdAt: waiting.createdAt,
      reminderKind: waiting.reminderKind,
      followUpStatus: TimelineFollowUpStatus.cancelled,
      reminderAt: waiting.reminderAt,
    );
    await scheduler(localTimezoneReady: true).reconcile([cancelledAction]);
    expect(pending, hasLength(1));
    expect(pending.single['payload'], 'yadnegar:timeline:${waiting.id}');

    final resolvedAction = TimelineItem(
      id: waiting.id,
      parentId: waiting.parentId,
      type: waiting.type,
      text: waiting.text,
      createdAt: waiting.createdAt,
      reminderKind: waiting.reminderKind,
      followUpStatus: TimelineFollowUpStatus.resolved,
      reminderAt: waiting.reminderAt,
    );
    await scheduler(localTimezoneReady: true).reconcile([resolvedAction]);
    expect(pending, hasLength(1));
    expect(pending.single['payload'], 'yadnegar:timeline:${waiting.id}');
  });

  test('disabled reminders retain their time but never schedule notifications',
      () async {
    final disabled = TimelineItem(
      id: 'disabled-reminder',
      parentId: 'disabled-reminder-root',
      type: TimelineItemType.activity,
      text: 'یادآور غیرفعال',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderAt: DateTime.utc(2027, 1, 2, 9),
      reminderEnabled: false,
    );
    pending.add(stored(80, disabled.id, 'existing disabled reminder'));

    final localScheduler = scheduler(localTimezoneReady: true);
    expect(localScheduler.nextOccurrenceFor(disabled), isNull);
    expect(
      await localScheduler.schedule(disabled),
      TimelineReminderScheduleResult.skippedDisabled,
    );
    expect(pending, isEmpty);
    expect(calls.where((call) => call.method == 'zonedSchedule'), isEmpty);
    expect(calls.where((call) => call.method == 'cancel'), hasLength(1));

    await localScheduler.reconcile([disabled]);
    expect(pending, isEmpty);
  });

  test(
      'does not schedule a date-only reminder without an explicit execution time',
      () async {
    pending.add(stored(70, 'date-only', 'existing reminder'));
    final result = await scheduler(localTimezoneReady: true).schedule(
      TimelineItem(
        id: 'date-only',
        type: TimelineItemType.activity,
        text: 'یادآور تاریخ‌محور',
        createdAt: DateTime.utc(2026, 12, 1),
        reminderAt: DateTime(2027, 1, 2),
        reminderAtHasTime: false,
      ),
    );
    expect(result, TimelineReminderScheduleResult.skippedUnconfigured);
    expect(pending, isEmpty);
    expect(calls.where((call) => call.method == 'zonedSchedule'), isEmpty);
    expect(calls.where((call) => call.method == 'cancel'), hasLength(1));
  });

  test('schedules a date-only reminder at the configured local wall-clock time',
      () async {
    final dateOnly = TimelineItem(
      id: 'date-only-configured',
      type: TimelineItemType.activity,
      text: 'یادآور تاریخ‌محور',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderAt: DateTime(2027, 1, 2),
      reminderAtHasTime: false,
    );
    await scheduler(
      localTimezoneReady: true,
      dateOnlyReminderTime: const TimeOfDay(hour: 9, minute: 30),
    ).schedule(dateOnly);
    final scheduleCall =
        calls.singleWhere((call) => call.method == 'zonedSchedule');
    final args = Map<dynamic, dynamic>.from(scheduleCall.arguments as Map);
    // flutter_local_notifications serializes TZDateTime as an ISO-8601 local
    // wall-clock string on its method channel, not epoch milliseconds.
    expect(args['scheduledDateTime'], '2027-01-02T09:30:00');
    expect(pending.single['payload'], 'yadnegar:timeline:date-only-configured');
  });

  test(
      'unconfigured date-only reminders do not block other reminders during reconciliation',
      () async {
    pending.add(stored(71, 'date-only-old', 'old date-only alert'));
    final dateOnly = TimelineItem(
      id: 'date-only-unconfigured',
      type: TimelineItemType.activity,
      text: 'یادآور فقط تاریخ',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderAt: DateTime(2027, 1, 2),
      reminderAtHasTime: false,
      reminderRecurrence: TimelineReminderRecurrence.weekly,
    );

    await scheduler(localTimezoneReady: true).reconcile(<TimelineItem>[
      dateOnly,
      item('timed', 'یادآور ساعت‌دار'),
    ]);

    expect(
      pending.map((entry) => entry['payload']).toSet(),
      <String>{'yadnegar:timeline:timed'},
    );
    expect(calls.where((call) => call.method == 'zonedSchedule'), hasLength(1));
  });

  test(
    'keeps unscheduled old reminders when a later schedule fails',
    () async {
      pending
        ..add(stored(41, 'first', 'old first'))
        ..add(stored(42, 'second', 'old second'));
      failingBody = 'fail second';

      await expectLater(
        scheduler(localTimezoneReady: true).reconcile(<TimelineItem>[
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

    await scheduler(localTimezoneReady: true).reconcile(<TimelineItem>[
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
      calls.where((call) => call.method == 'cancel').map((call) {
        final arguments = call.arguments;
        return arguments is int
            ? arguments
            : (arguments as Map<dynamic, dynamic>)['id'] as int;
      }).toSet(),
      <int>{52, 53},
    );
  });

  test(
      'does not cancel an existing reminder when direct rescheduling lacks timezone',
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

  test('retries timezone initialization when scheduling a recurring reminder',
      () async {
    var attempts = 0;
    final result = await scheduler(
      ensureLocalTimezone: () async {
        for (var attempt = 0; attempt < 3; attempt++) {
          attempts++;
          if (attempt == 0) continue;
          tz.setLocalLocation(tz.getLocation('Europe/Berlin'));
          return true;
        }
        return false;
      },
    ).schedule(
      item(
        'daily-retry',
        'یادآور روزانه',
        recurrence: TimelineReminderRecurrence.daily,
      ),
    );

    expect(result, TimelineReminderScheduleResult.scheduled);
    expect(attempts, 2);
    expect(calls.where((call) => call.method == 'zonedSchedule'), hasLength(1));
  });

  test('refreshes device timezone even when startup initialization succeeded',
      () async {
    var refreshes = 0;
    await scheduler(
      localTimezoneReady: true,
      ensureLocalTimezone: () async {
        refreshes++;
        tz.setLocalLocation(tz.getLocation('Europe/Berlin'));
        return true;
      },
    ).schedule(
      item(
        'daily-timezone-refresh',
        'یادآور روزانه',
        recurrence: TimelineReminderRecurrence.daily,
      ),
    );

    expect(refreshes, 1);
    expect(calls.where((call) => call.method == 'zonedSchedule'), hasLength(1));
  });

  test('does not mutate existing reminders when timezone retries are exhausted',
      () async {
    pending.add(stored(63, 'daily-unavailable', 'existing daily reminder'));
    var attempts = 0;

    await expectLater(
      scheduler(
        ensureLocalTimezone: () async {
          attempts++;
          return false;
        },
      ).schedule(
        item(
          'daily-unavailable',
          'replacement daily reminder',
          recurrence: TimelineReminderRecurrence.daily,
        ),
      ),
      throwsA(isA<StateError>()),
    );

    expect(attempts, 1);
    expect(pending.single['body'], 'existing daily reminder');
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

  test(
      'a medication dose entry owns the notification instead of its root template',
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

    await scheduler(localTimezoneReady: true)
        .reconcile(<TimelineItem>[root, child]);

    expect(pending, hasLength(1));
    expect(pending.single['payload'], 'yadnegar:timeline:med-dose');
  });

  test(
      'a child with notifications disabled prevents root reminder reactivation',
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

    await scheduler(localTimezoneReady: true)
        .reconcile(<TimelineItem>[root, child]);

    expect(pending, isEmpty);
  });

  test('duplicate medication entries for one subject are not scheduled',
      () async {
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

  test('medication child under a non-medication subject is not scheduled',
      () async {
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

    await scheduler(localTimezoneReady: true)
        .reconcile(<TimelineItem>[root, child]);

    expect(pending, isEmpty);
  });

  test('legacy reminder values on note and idea subjects are ignored',
      () async {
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

  test('daily recurrence does not fire before its configured start date',
      () async {
    await scheduler(localTimezoneReady: true).schedule(
      item(
        'daily-future-start',
        'یادآور روزانه',
        recurrence: TimelineReminderRecurrence.daily,
      ),
    );
    final call = calls.singleWhere((call) => call.method == 'zonedSchedule');
    final args = Map<dynamic, dynamic>.from(call.arguments as Map);
    expect(args['scheduledDateTime'], '2027-01-02T09:00:00');
  });

  test('weekly recurrence does not fire before its configured start date',
      () async {
    await scheduler(localTimezoneReady: true).schedule(
      item(
        'weekly-future-start',
        'یادآور هفتگی',
        recurrence: TimelineReminderRecurrence.weekly,
      ),
    );
    final call = calls.singleWhere((call) => call.method == 'zonedSchedule');
    final args = Map<dynamic, dynamic>.from(call.arguments as Map);
    expect(args['scheduledDateTime'], '2027-01-02T09:00:00');
  });

  test(
    'reconciliation removes pending reminders for archived subjects and descendants',
    () async {
      pending
        ..add(stored(81, 'archived-root', 'old archived root'))
        ..add(stored(82, 'archived-child', 'old archived child'))
        ..add(stored(83, 'active', 'old active reminder'));
      final archivedRoot = item('archived-root', 'موضوع بایگانی‌شده')
          .withArchiveState(DateTime.utc(2026, 12, 7, 11));
      final archivedChild = TimelineItem(
        id: 'archived-child',
        parentId: archivedRoot.id,
        type: TimelineItemType.activity,
        text: 'پیگیری بایگانی‌شده',
        createdAt: DateTime.utc(2026, 12, 1, 2),
        reminderAt: DateTime.utc(2027, 1, 2, 9),
      );

      await scheduler(localTimezoneReady: true).reconcile(<TimelineItem>[
        archivedRoot,
        archivedChild,
        item('active', 'یادآور فعال'),
      ]);

      expect(
        pending.map((entry) => entry['payload']).toSet(),
        <String>{'yadnegar:timeline:active'},
      );
      final cancelledIds =
          calls.where((call) => call.method == 'cancel').map((call) {
        final arguments = call.arguments;
        return arguments is int
            ? arguments
            : (arguments as Map<dynamic, dynamic>)['id'] as int;
      }).toSet();
      expect(cancelledIds, containsAll(<int>{81, 82}));
    },
  );

  test('daily recurrence shifts only the first DST-gap occurrence', () async {
    final planned = TimelineItem(
      id: 'daily-dst-gap',
      type: TimelineItemType.event,
      text: 'یادآور روزانه در تغییر ساعت',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderAt: DateTime(2027, 3, 28, 2, 30),
      reminderRecurrence: TimelineReminderRecurrence.daily,
      timeZoneId: 'Europe/Berlin',
    );

    await scheduler().schedule(planned);
    final scheduleCalls =
        calls.where((call) => call.method == 'zonedSchedule').toList();

    expect(scheduleCalls, hasLength(2));
    final first = Map<dynamic, dynamic>.from(scheduleCalls[0].arguments as Map);
    final recurring =
        Map<dynamic, dynamic>.from(scheduleCalls[1].arguments as Map);

    expect(first['scheduledDateTime'], '2027-03-28T03:30:00');
    expect(first['matchDateTimeComponents'], isNull);
    expect(first['payload'], 'yadnegar:timeline:daily-dst-gap:dst-first');

    expect(recurring['scheduledDateTime'], '2027-03-29T02:30:00');
    expect(recurring['matchDateTimeComponents'], isNotNull);
    expect(recurring['payload'], 'yadnegar:timeline:daily-dst-gap:recurring');
  });

  test('weekly recurrence preserves its intended wall time after DST gap',
      () async {
    final planned = TimelineItem(
      id: 'weekly-dst-gap',
      type: TimelineItemType.event,
      text: 'یادآور هفتگی در تغییر ساعت',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderAt: DateTime(2027, 3, 28, 2, 30),
      reminderRecurrence: TimelineReminderRecurrence.weekly,
      timeZoneId: 'Europe/Berlin',
    );

    await scheduler().schedule(planned);
    final scheduleCalls =
        calls.where((call) => call.method == 'zonedSchedule').toList();

    expect(scheduleCalls, hasLength(2));
    final first = Map<dynamic, dynamic>.from(scheduleCalls[0].arguments as Map);
    final recurring =
        Map<dynamic, dynamic>.from(scheduleCalls[1].arguments as Map);

    expect(first['scheduledDateTime'], '2027-03-28T03:30:00');
    expect(first['matchDateTimeComponents'], isNull);
    expect(recurring['scheduledDateTime'], '2027-04-04T02:30:00');
    expect(recurring['matchDateTimeComponents'], isNotNull);
  });

  test('direct rescheduling removes obsolete DST split notifications',
      () async {
    final reminderScheduler = scheduler();
    final gapStart = TimelineItem(
      id: 'dst-split-replaced',
      type: TimelineItemType.event,
      text: 'یادآور روزانه',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderAt: DateTime(2027, 3, 28, 2, 30),
      reminderRecurrence: TimelineReminderRecurrence.daily,
      timeZoneId: 'Europe/Berlin',
    );
    final ordinaryStart = TimelineItem(
      id: gapStart.id,
      type: TimelineItemType.event,
      text: gapStart.text,
      createdAt: gapStart.createdAt,
      reminderAt: DateTime(2027, 4, 10, 2, 30),
      reminderRecurrence: TimelineReminderRecurrence.daily,
      timeZoneId: 'Europe/Berlin',
    );

    await reminderScheduler.schedule(gapStart);
    expect(pending, hasLength(2));

    await reminderScheduler.schedule(ordinaryStart);

    expect(pending, hasLength(1));
    expect(
      pending.single['payload'],
      'yadnegar:timeline:dst-split-replaced',
    );
    expect(calls.where((call) => call.method == 'cancel'), hasLength(2));
  });

  test('uses the event IANA zone instead of the current device zone', () async {
    final planned = TimelineItem(
      id: 'event-zone-berlin',
      type: TimelineItemType.event,
      text: 'جلسه ساعت ۹ برلین',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderAt: DateTime(2027, 1, 2, 9),
      timeZoneId: 'Europe/Berlin',
    );

    await scheduler().schedule(planned);
    final call = calls.singleWhere((entry) => entry.method == 'zonedSchedule');
    final args = Map<dynamic, dynamic>.from(call.arguments as Map);
    expect(args['timeZoneName'], 'Europe/Berlin');
    expect(args['scheduledDateTime'], '2027-01-02T09:00:00');
  });

  test('recurring reminders retain their event IANA zone', () async {
    var refreshCalls = 0;
    final planned = TimelineItem(
      id: 'event-zone-tehran-daily',
      type: TimelineItemType.event,
      text: 'یادآور روزانه تهران',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderAt: DateTime(2027, 1, 2, 8, 15),
      reminderRecurrence: TimelineReminderRecurrence.daily,
      timeZoneId: 'Asia/Tehran',
    );

    await scheduler(
      ensureLocalTimezone: () async {
        refreshCalls++;
        return true;
      },
    ).schedule(planned);
    final call = calls.singleWhere((entry) => entry.method == 'zonedSchedule');
    final args = Map<dynamic, dynamic>.from(call.arguments as Map);
    expect(args['timeZoneName'], 'Asia/Tehran');
    expect(args['scheduledDateTime'], '2027-01-02T08:15:00');
    expect(refreshCalls, 0);
  });

  test('invalid event timezone fails closed without deleting old reminders',
      () async {
    pending.add(stored(88, 'invalid-zone', 'previous valid reminder'));
    final invalid = TimelineItem(
      id: 'invalid-zone',
      type: TimelineItemType.event,
      text: 'زمان با منطقه نامعتبر',
      createdAt: DateTime.utc(2026, 12, 1),
      reminderAt: DateTime(2027, 1, 2, 9),
      timeZoneId: 'Not/A_Real_Zone',
    );

    await expectLater(
      scheduler().reconcile(<TimelineItem>[invalid]),
      throwsA(isA<StateError>()),
    );
    expect(pending.single['body'], 'previous valid reminder');
    expect(calls.where((entry) => entry.method == 'cancel'), isEmpty);
  });
}
