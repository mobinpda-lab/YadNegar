import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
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

  test('terminal status clears follow-up reminder recurrence with its reminder',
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

    expect(updated.reminderAt, isNull);
    expect(updated.reminderRecurrence, TimelineReminderRecurrence.none);
    expect(updated.nextFollowUpAt, isNull);
  });

  test('schema v9 follow-ups remain open and are upgraded on next write',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('yadnegar_waiting_status_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/timeline.json');
    await file.writeAsString(
        jsonEncode({
          'schemaVersion': 9,
          'projects': <dynamic>[],
          'categories': <dynamic>[],
          'tags': <dynamic>[],
          'items': [
            {
              'id': 'root',
              'type': 'activity',
              'text': 'کار',
              'createdAt': '2026-09-20T08:00:00.000Z',
              'parentId': null,
              'occurredAt': null,
              'reminderAt': null,
              'reminderRecurrence': 'none',
              'reminderKind': 'standard',
              'medicationName': null,
              'medicationAmount': null,
              'medicationUnit': null,
              'medicationIntervalMs': null,
              'scheduledAt': null,
              'actualTakenAt': null,
              'description': null,
              'projectId': null,
              'categoryId': null,
              'tagIds': <dynamic>[],
              'nextActionAt': null,
            },
            {
              'id': 'follow',
              'type': 'activity',
              'text': 'تماس شد',
              'createdAt': '2026-09-20T09:00:00.000Z',
              'parentId': 'root',
              'occurredAt': '2026-09-20T09:00:00.000Z',
              'reminderAt': null,
              'reminderRecurrence': 'none',
              'reminderKind': 'standard',
              'medicationName': null,
              'medicationAmount': null,
              'medicationUnit': null,
              'medicationIntervalMs': null,
              'scheduledAt': null,
              'actualTakenAt': null,
              'description': null,
              'projectId': null,
              'categoryId': null,
              'tagIds': <dynamic>[],
              'nextActionAt': null,
            },
          ],
        }),
        flush: true);

    final repository = JsonFileTimelineRepository(file);
    final follow = await repository.findById('follow');
    expect(follow?.followUpStatus, TimelineFollowUpStatus.open);

    await repository.upsert(follow!);
    final decoded =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], JsonFileTimelineRepository.schemaVersion);
    final items =
        (decoded['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    expect(
        items.singleWhere((item) => item['id'] == 'follow')['followUpStatus'],
        'open');
  });

  test(
      'JSON schema v23 waiting records remain readable without guessed next time',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('yadnegar_v23_migration_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/timeline.json');
    final repository = JsonFileTimelineRepository(file);
    final root = TimelineItem(
      id: 'v23-root',
      type: TimelineItemType.activity,
      text: 'درخواست',
      createdAt: DateTime.utc(2026, 9, 20, 8),
    );
    final waiting = TimelineItem(
      id: 'v23-waiting',
      parentId: root.id,
      type: root.type,
      text: 'منتظر پاسخ',
      createdAt: DateTime.utc(2026, 9, 20, 9),
      followUpStatus: TimelineFollowUpStatus.waitingForResponse,
      responseTarget: 'مشتری',
    );
    await repository.upsert(root);
    await repository.upsert(waiting);
    final payload =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    payload['schemaVersion'] = 23;
    final items =
        (payload['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    final legacyWaiting = items.singleWhere((item) => item['id'] == waiting.id);
    legacyWaiting.remove('nextFollowUpAt');
    legacyWaiting.remove('nextFollowUpAtHasTime');
    await file.writeAsString(jsonEncode(payload), flush: true);

    final migrated = JsonFileTimelineRepository(file);
    final restored = await migrated.findById(waiting.id);
    expect(restored?.responseTarget, 'مشتری');
    expect(restored?.nextFollowUpAt, isNull);

    await migrated.upsert(restored!);
    final upgraded =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(upgraded['schemaVersion'], 24);
  });

  test('waiting status survives JSON round trip', () async {
    final directory =
        await Directory.systemTemp.createTemp('yadnegar_waiting_round_trip_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/timeline.json');
    final repository = JsonFileTimelineRepository(file);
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
    await repository.upsert(root);
    await repository.upsert(follow);

    final reloaded = await JsonFileTimelineRepository(file).findById('follow');
    expect(reloaded?.followUpStatus, TimelineFollowUpStatus.waitingForResponse);
    expect(reloaded?.isWaitingForResponse, isTrue);
  });
}
