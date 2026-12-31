import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

class _Repository implements TimelineRepository {
  final Map<String, TimelineItem> items = <String, TimelineItem>{};

  @override
  Future<bool> deleteById(String id) async => items.remove(id) != null;

  @override
  Future<TimelineItem?> findById(String id) async => items[id];

  @override
  Future<List<TimelineItem>> listNewestFirst() async => items.values.toList();

  @override
  Future<void> upsert(TimelineItem item) async => items[item.id] = item;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('follow-up can be created as waiting for response', () async {
    final repository = _Repository();
    final root = TimelineItem(
      id: 'root',
      type: TimelineItemType.activity,
      text: 'تماس با مشتری',
      createdAt: DateTime(2026, 9, 20, 9),
    );
    repository.items[root.id] = root;

    final saved = await AddTimelineFollowUp(
      repository: repository,
      clock: () => DateTime(2026, 9, 20, 10),
      idGenerator: () => 'follow-up',
    ).add(
      subject: root,
      text: 'ارسال پیشنهاد',
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      responseTarget: 'مشتری',
      nextFollowUpAt: DateTime(2026, 9, 21, 10),
    );

    expect(saved.isFollowUp, isTrue);
    expect(saved.isWaitingForResponse, isTrue);
    expect(saved.followUpStatus, TimelineFollowUpStatus.waitingForResponse);
    expect(saved.responseTarget, 'مشتری');
    expect(saved.nextFollowUpAt, DateTime(2026, 9, 21, 10));
  });

  test('follow-up status can be changed without changing sibling history',
      () async {
    final repository = _Repository();
    final root = TimelineItem(
      id: 'root',
      type: TimelineItemType.activity,
      text: 'پیگیری قرارداد',
      createdAt: DateTime(2026, 9, 20, 8),
    );
    final sibling = TimelineItem(
      id: 'sibling',
      parentId: root.id,
      type: root.type,
      text: 'تماس اول',
      createdAt: DateTime(2026, 9, 20, 9),
    );
    final target = TimelineItem(
      id: 'target',
      parentId: root.id,
      type: root.type,
      text: 'ارسال پیش‌نویس',
      createdAt: DateTime(2026, 9, 20, 10),
    );
    repository.items
        .addAll({root.id: root, sibling.id: sibling, target.id: target});

    final updated = await EditTimelineItem(repository: repository).update(
      id: target.id,
      text: target.text,
      replaceFollowUpStatus: true,
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      replaceResponseTarget: true,
      responseTarget: 'واحد مالی',
      replaceNextFollowUpAt: true,
      nextFollowUpAt: DateTime(2026, 9, 21, 10),
    );

    expect(updated.followUpStatus, TimelineFollowUpStatus.waitingForResponse);
    expect(repository.items[sibling.id]?.followUpStatus,
        TimelineFollowUpStatus.open);
  });

  test('needs revisit stores a distinct next follow-up and reminder', () async {
    final repository = _Repository();
    final root = TimelineItem(
      id: 'revisit-root',
      type: TimelineItemType.activity,
      text: 'پیگیری درخواست',
      createdAt: DateTime.utc(2026, 9, 20, 8),
    );
    repository.items[root.id] = root;
    final nextFollowUpAt = DateTime.utc(2026, 9, 22, 10);
    final reminderAt = DateTime.utc(2026, 9, 22, 9);

    final saved = await AddTimelineFollowUp(
      repository: repository,
      clock: () => DateTime.utc(2026, 9, 20, 10),
      idGenerator: () => 'revisit-event',
    ).add(
      subject: root,
      text: 'پیگیری مجدد با واحد مربوط',
      followUpStatus: TimelineFollowUpStatus.needsRevisit,
      nextFollowUpAt: nextFollowUpAt,
      reminderAt: reminderAt,
    );

    expect(saved.nextFollowUpAt, nextFollowUpAt);
    expect(saved.scheduledAt, isNull);
    expect(saved.reminderAt, reminderAt);
  });

  test(
      'terminal status clears next follow-up but preserves independent reminder',
      () async {
    final repository = _Repository();
    final root = TimelineItem(
      id: 'terminal-recurrence-root',
      type: TimelineItemType.activity,
      text: 'پیگیری درخواست',
      createdAt: DateTime.utc(2026, 9, 20, 8),
    );
    repository.items[root.id] = root;
    final reminderAt = DateTime.utc(2026, 9, 22, 9);
    final followUp = await AddTimelineFollowUp(
      repository: repository,
      clock: () => DateTime.utc(2026, 9, 20, 10),
      idGenerator: () => 'terminal-recurrence-follow-up',
    ).add(
      subject: root,
      text: 'پیگیری مجدد',
      followUpStatus: TimelineFollowUpStatus.needsRevisit,
      nextFollowUpAt: DateTime.utc(2026, 9, 22, 10),
      reminderAt: reminderAt,
      reminderRecurrence: TimelineReminderRecurrence.daily,
    );

    final updated = await EditTimelineItem(repository: repository).update(
      id: followUp.id,
      text: followUp.text,
      replaceFollowUpStatus: true,
      followUpStatus: TimelineFollowUpStatus.resolved,
    );

    expect(updated.reminderAt, reminderAt);
    expect(updated.reminderRecurrence, TimelineReminderRecurrence.daily);
    expect(updated.nextFollowUpAt, isNull);
  });

  test('an open follow-up can own an independent optional reminder', () async {
    final repository = _Repository();
    final root = TimelineItem(
      id: 'open-reminder-root',
      type: TimelineItemType.activity,
      text: 'موضوع',
      createdAt: DateTime.utc(2026, 9, 20, 8),
    );
    repository.items[root.id] = root;
    final reminderAt = DateTime.utc(2026, 9, 22, 9);

    final saved = await AddTimelineFollowUp(
      repository: repository,
      clock: () => DateTime.utc(2026, 9, 20, 10),
      idGenerator: () => 'open-reminder-follow-up',
    ).add(
      subject: root,
      text: 'اقدام با یادآور مستقل',
      followUpStatus: TimelineFollowUpStatus.open,
      reminderAt: reminderAt,
      reminderRecurrence: TimelineReminderRecurrence.weekly,
    );

    expect(saved.followUpStatus, TimelineFollowUpStatus.open);
    expect(saved.reminderAt, reminderAt);
    expect(saved.reminderRecurrence, TimelineReminderRecurrence.weekly);
  });

  test('reminder can be disabled and re-enabled without losing its schedule',
      () async {
    final repository = _Repository();
    final root = TimelineItem(
      id: 'toggle-root',
      type: TimelineItemType.activity,
      text: 'موضوع',
      createdAt: DateTime.utc(2026, 9, 20, 8),
    );
    repository.items[root.id] = root;
    final reminderAt = DateTime.utc(2026, 9, 22, 9);
    final followUp = await AddTimelineFollowUp(
      repository: repository,
      clock: () => DateTime.utc(2026, 9, 20, 10),
      idGenerator: () => 'toggle-reminder-follow-up',
    ).add(
      subject: root,
      text: 'پیگیری مستقل',
      reminderAt: reminderAt,
      reminderRecurrence: TimelineReminderRecurrence.daily,
    );

    final disabled = await EditTimelineItem(repository: repository).update(
      id: followUp.id,
      text: followUp.text,
      replaceReminderEnabled: true,
      reminderEnabled: false,
    );
    expect(disabled.reminderEnabled, isFalse);
    expect(disabled.reminderAt, reminderAt);
    expect(disabled.reminderRecurrence, TimelineReminderRecurrence.daily);

    final enabled = await EditTimelineItem(repository: repository).update(
      id: followUp.id,
      text: followUp.text,
      replaceReminderEnabled: true,
      reminderEnabled: true,
    );
    expect(enabled.reminderEnabled, isTrue);
    expect(enabled.reminderAt, reminderAt);
    expect(enabled.reminderRecurrence, TimelineReminderRecurrence.daily);
  });

  test('waiting status survives SQLite close and reopen', () async {
    final directory =
        await Directory.systemTemp.createTemp('yadnegar_waiting_sqlite_');
    addTearDown(() => directory.delete(recursive: true));
    final databasePath = '${directory.path}/timeline.sqlite3';
    var sqlite = SqliteTimelineRepository(
      databasePath: databasePath,
      databaseFactory: databaseFactoryFfi,
    );
    final root = TimelineItem(
      id: 'root',
      type: TimelineItemType.activity,
      text: 'درخواست',
      createdAt: DateTime.utc(2026, 9, 20, 8),
    );
    final follow = TimelineItem(
      id: 'follow',
      parentId: root.id,
      type: root.type,
      text: 'منتظر پاسخ',
      createdAt: DateTime.utc(2026, 9, 20, 9),
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      responseTarget: 'مشتری',
      nextFollowUpAt: DateTime.utc(2026, 9, 21, 10),
    );
    await sqlite.upsert(root);
    await sqlite.upsert(follow);
    await sqlite.close();

    sqlite = SqliteTimelineRepository(
      databasePath: databasePath,
      databaseFactory: databaseFactoryFfi,
    );
    addTearDown(sqlite.close);
    final reloaded = await sqlite.findById('follow');
    expect(reloaded?.followUpStatus, TimelineFollowUpStatus.waitingForResponse);
    expect(reloaded?.responseTarget, 'مشتری');
    expect(reloaded?.nextFollowUpAt, DateTime.utc(2026, 9, 21, 10));
    expect(reloaded?.isWaitingForResponse, isTrue);
  });
}
