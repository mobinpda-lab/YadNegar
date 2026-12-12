import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

void main() {
  test('editing text preserves an existing reminderAt', () async {
    final reminderAt = DateTime.utc(2026, 8, 28, 8);
    final original = TimelineItem(
      id: 'note-1',
      type: TimelineItemType.note,
      text: 'قبل',
      createdAt: DateTime.utc(2026, 8, 27, 8),
      reminderAt: reminderAt,
    );
    final repository = _MemoryTimelineRepository(original);

    final updated = await EditTimelineItem(repository: repository).updateText(
      id: original.id,
      text: 'بعد',
    );

    expect(updated.text, 'بعد');
    expect(updated.reminderAt, reminderAt);
    expect(repository.item.reminderAt, reminderAt);
  });

  test('allows clearing the notification time of a medication reminder', () async {
    final scheduled = DateTime.utc(2026, 12, 9, 8);
    final original = TimelineItem(
      id: 'med-clear-time',
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: DateTime.utc(2026, 12, 8, 8),
      reminderAt: scheduled,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: 'نمونه',
      medicationAmount: 1,
      medicationUnit: 'قرص',
      medicationInterval: const Duration(hours: 8),
      scheduledAt: scheduled,
    );
    final repository = _MemoryTimelineRepository(original);

    final updated = await EditTimelineItem(repository: repository).update(
      id: original.id,
      text: original.text,
      replaceReminderAt: true,
      reminderAt: null,
      replaceReminderRecurrence: true,
      reminderRecurrence: TimelineReminderRecurrence.none,
      replaceMedication: true,
      reminderKind: TimelineReminderKind.medicationConsumption,
      medicationName: original.medicationName,
      medicationAmount: original.medicationAmount,
      medicationUnit: original.medicationUnit,
      medicationInterval: original.medicationInterval,
      scheduledAt: null,
    );

    expect(updated.reminderAt, isNull);
    expect(updated.scheduledAt, isNull);
    expect(updated.reminderRecurrence, TimelineReminderRecurrence.none);
    expect(updated.isMedicationConsumptionReminder, isTrue);
  });
}

class _MemoryTimelineRepository implements TimelineRepository {
  _MemoryTimelineRepository(this.item);

  TimelineItem item;

  @override
  Future<bool> deleteById(String id) async => false;

  @override
  Future<TimelineItem?> findById(String id) async => id == item.id ? item : null;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => <TimelineItem>[item];

  @override
  Future<void> upsert(TimelineItem item) async {
    this.item = item;
  }
}
