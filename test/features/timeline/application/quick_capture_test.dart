import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

void main() {
  late _RecordingTimelineRepository repository;
  late QuickCapture quickCapture;

  final now = DateTime.utc(2026, 8, 26, 16, 30);

  setUp(() {
    repository = _RecordingTimelineRepository();
    quickCapture = QuickCapture(
      repository: repository,
      clock: () => now,
      idGenerator: () => 'capture-1',
    );
  });

  test('creates and persists a normalized Timeline item', () async {
    final occurredAt = DateTime.utc(2026, 8, 26, 15);
    final item = await quickCapture.capture(
      type: TimelineItemType.idea,
      text: '  ایده جدید  ',
      occurredAt: occurredAt,
    );
    expect(item.id, 'capture-1');
    expect(item.type, TimelineItemType.idea);
    expect(item.text, 'ایده جدید');
    expect(item.createdAt, now);
    expect(item.occurredAt, occurredAt);
    expect(repository.upsertedItems, <TimelineItem>[item]);
  });

  test('defaults capture type to note for the fastest path', () async {
    final item = await quickCapture.capture(text: 'یادداشت سریع');
    expect(item.type, TimelineItemType.note);
    expect(item.text, 'یادداشت سریع');
    expect(repository.upsertedItems.single, same(item));
  });

  test('creates a follow-up root without legacy priority semantics', () async {
    final item = await quickCapture.capture(
      text: 'موضوع پیگیری',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
    );
    expect(item.rootSubjectType, TrackedSubjectType.followUp);
    expect(repository.upsertedItems.single, same(item));
  });

  test('uses the injected clock when occurredAt is omitted', () async {
    final item = await quickCapture.capture(
      type: TimelineItemType.note,
      text: 'یادداشت',
    );
    expect(item.createdAt, now);
    expect(item.occurredAt, isNull);
    expect(item.timelineAt, now);
    expect(repository.upsertedItems.single, same(item));
  });

  test('stores Created as UTC while preserving a local planned subject date',
      () async {
    final localCreatedAt = DateTime(2026, 8, 26, 16, 30);
    final plannedAt = DateTime(2026, 8, 27, 9);
    final localCapture = QuickCapture(
      repository: repository,
      clock: () => localCreatedAt,
      idGenerator: () => 'local-created-utc',
    );

    final item = await localCapture.capture(
      type: TimelineItemType.activity,
      text: 'موضوع زمان‌دار',
      occurredAt: plannedAt,
    );

    expect(item.createdAt.isUtc, isTrue);
    expect(item.createdAt.toLocal(), localCreatedAt);
    expect(item.occurredAt, plannedAt);
    expect(item.occurredAt!.isUtc, isFalse);
  });

  test('rejects empty text without writing to the repository', () async {
    await expectLater(
      quickCapture.capture(type: TimelineItemType.note, text: '   '),
      throwsArgumentError,
    );
    expect(repository.upsertedItems, isEmpty);
  });

  test('rejects an empty generated id before persistence', () async {
    final invalidCapture = QuickCapture(
      repository: repository,
      clock: () => now,
      idGenerator: () => '   ',
    );
    await expectLater(
      invalidCapture.capture(type: TimelineItemType.activity, text: 'فعالیت'),
      throwsStateError,
    );
    expect(repository.upsertedItems, isEmpty);
  });

  test('persists complete medication setup on a medication subject', () async {
    final item = await quickCapture.capture(
      text: 'داروی روزانه',
      type: TimelineItemType.activity,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی الف',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: DateTime.utc(2026, 8, 26, 18),
    );
    expect(item.reminderKind, TimelineReminderKind.medicationConsumption);
    expect(item.medicationName, 'داروی الف');
    expect(item.medicationAmount, 1);
    expect(item.medicationUnit, 'قرص');
    expect(item.medicationInterval, const Duration(hours: 8));
    expect(
      item.medicationScheduleMode,
      MedicationScheduleMode.fixedFromFirstConsumption,
    );
    expect(item.scheduledAt, DateTime.utc(2026, 8, 26, 18));
  });

  test('does not use notification time as a planned medication dose time',
      () async {
    final notificationAt = DateTime.utc(2026, 8, 26, 17);
    final item = await quickCapture.capture(
      text: 'داروی روزانه',
      type: TimelineItemType.activity,
      reminderAt: notificationAt,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی الف',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
    );

    expect(item.reminderAt, notificationAt);
    expect(item.scheduledAt, isNull);
    expect(repository.upsertedItems.single.scheduledAt, isNull);
  });

  test('rejects incomplete medication subject setup', () async {
    await expectLater(
      quickCapture.capture(
        text: 'داروی ناقص',
        reminderKind: TimelineReminderKind.medicationConsumption,
      ),
      throwsFormatException,
    );
    expect(repository.upsertedItems, isEmpty);
  });

  test('creates a daily-time medication subject without requiring an interval',
      () async {
    final item = await quickCapture.capture(
      text: 'داروی روزانه',
      type: TimelineItemType.activity,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'داروی الف',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: const [480, 1320],
    );

    expect(item.medicationInterval, isNull);
    expect(item.medicationScheduleMode, MedicationScheduleMode.dailyTimes);
    expect(item.medicationDailyTimesMinutes, [480, 1320]);
  });
}

class _RecordingTimelineRepository implements TimelineRepository {
  final List<TimelineItem> upsertedItems = <TimelineItem>[];

  @override
  Future<bool> deleteById(String id) async => false;

  @override
  Future<void> upsert(TimelineItem item) async {
    upsertedItems.add(item);
  }

  @override
  Future<TimelineItem?> findById(String id) async => null;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => <TimelineItem>[];
}
