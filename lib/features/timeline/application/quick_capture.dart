import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

typedef TimelineClock = DateTime Function();
typedef TimelineIdGenerator = String Function();

class QuickCapture {
  const QuickCapture({required this.repository, required this.clock, required this.idGenerator});

  final TimelineRepository repository;
  final TimelineClock clock;
  final TimelineIdGenerator idGenerator;

  Future<TimelineItem> capture({
    required String text,
    String? description,
    String? projectId,
    String? categoryId,
    List<String> tagIds = const <String>[],
    DateTime? nextActionAt,
    TimelineItemType type = TimelineItemType.note,
    TrackedSubjectType? subjectType,
    TrackedSubjectPriority? priority,
    DateTime? occurredAt,
    DateTime? reminderAt,
    TimelineReminderRecurrence reminderRecurrence = TimelineReminderRecurrence.none,
    TimelineReminderKind reminderKind = TimelineReminderKind.standard,
    String? medicationName,
    double? medicationAmount,
    String? medicationUnit,
    Duration? medicationInterval,
    MedicationScheduleMode? medicationScheduleMode,
    List<int> medicationDailyTimesMinutes = const <int>[],
    DateTime? scheduledAt,
  }) async {
    if (priority != null && subjectType == null) {
      throw ArgumentError.value(
        priority,
        'priority',
        'Priority can only be assigned to a tracked root subject.',
      );
    }
    final normalizedText = text.trim();
    if (normalizedText.isEmpty) {
      throw ArgumentError.value(text, 'text', 'Quick Capture text cannot be empty.');
    }
    final normalizedDescription = description?.trim();
    final targetDescription = normalizedDescription == null || normalizedDescription.isEmpty ? null : normalizedDescription;
    final normalizedProjectId = projectId?.trim();
    final targetProjectId = normalizedProjectId == null || normalizedProjectId.isEmpty ? null : normalizedProjectId;
    final normalizedCategoryId = categoryId?.trim();
    final targetCategoryId = normalizedCategoryId == null || normalizedCategoryId.isEmpty ? null : normalizedCategoryId;
    final targetTagIds = tagIds.map((value) => value.trim()).where((value) => value.isNotEmpty).toSet().toList(growable: false);
    final selectedMedicationMode = medicationScheduleMode ??
        (medicationDailyTimesMinutes.isNotEmpty
            ? MedicationScheduleMode.dailyTimes
            : MedicationScheduleMode.fixedInterval);
    if (reminderKind == TimelineReminderKind.medicationConsumption) {
      final intervalMode =
          selectedMedicationMode != MedicationScheduleMode.dailyTimes;
      final invalidInterval = intervalMode &&
          (medicationInterval == null || medicationInterval <= Duration.zero);
      final invalidDailyTimes =
          selectedMedicationMode == MedicationScheduleMode.dailyTimes &&
              (medicationDailyTimesMinutes.isEmpty ||
                  medicationDailyTimesMinutes.any((minute) => minute < 0 || minute >= 1440) ||
                  medicationDailyTimesMinutes.toSet().length != medicationDailyTimesMinutes.length);
      if (medicationName == null || medicationName.trim().isEmpty ||
          medicationAmount == null || !medicationAmount.isFinite || medicationAmount <= 0 ||
          medicationUnit == null || medicationUnit.trim().isEmpty ||
          invalidInterval || invalidDailyTimes) {
        throw const FormatException('Medication subject fields are incomplete.');
      }
    }
    final id = idGenerator().trim();
    if (id.isEmpty) throw StateError('Quick Capture id generator returned an empty id.');
    final item = TimelineItem(
      id: id,
      type: type,
      text: normalizedText,
      description: targetDescription,
      subjectType: subjectType,
      priority: subjectType == null ||
              subjectType == TrackedSubjectType.medicationReminder
          ? null
          : priority ?? TrackedSubjectPriority.p3,
      projectId: targetProjectId,
      categoryId: targetCategoryId,
      tagIds: targetTagIds,
      nextActionAt: nextActionAt,
      createdAt: clock(),
      occurredAt: occurredAt,
      reminderAt: reminderAt,
      reminderRecurrence: reminderRecurrence,
      reminderKind: reminderKind,
      medicationName: medicationName?.trim(),
      medicationAmount: medicationAmount,
      medicationUnit: medicationUnit?.trim(),
      medicationInterval: medicationInterval,
      medicationScheduleMode: reminderKind == TimelineReminderKind.medicationConsumption
          ? selectedMedicationMode
          : null,
      medicationDailyTimesMinutes: reminderKind == TimelineReminderKind.medicationConsumption
          ? List<int>.unmodifiable(medicationDailyTimesMinutes)
          : const <int>[],
      scheduledAt: reminderKind == TimelineReminderKind.medicationConsumption
          ? scheduledAt
          : null,
    );
    await repository.upsert(item);
    return item;
  }
}
