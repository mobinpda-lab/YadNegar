import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

typedef TimelineClock = DateTime Function();
typedef TimelineIdGenerator = String Function();

class QuickCapture {
  const QuickCapture(
      {required this.repository,
      required this.clock,
      required this.idGenerator,
      this.currentTimeZoneId});

  final TimelineRepository repository;
  final TimelineClock clock;
  final TimelineIdGenerator idGenerator;
  final String? Function()? currentTimeZoneId;

  Future<TimelineItem> capture({
    required String text,
    String? description,
    String? projectId,
    String? categoryId,
    List<String> tagIds = const <String>[],
    DateTime? nextActionAt,
    bool nextActionAtHasTime = true,
    TimelineItemType type = TimelineItemType.note,
    TrackedSubjectType? subjectType,
    DateTime? occurredAt,
    bool occurredAtHasTime = true,
    DateTime? reminderAt,
    bool reminderAtHasTime = true,
    TimelineReminderRecurrence reminderRecurrence =
        TimelineReminderRecurrence.none,
    TimelineReminderKind reminderKind = TimelineReminderKind.standard,
    String? medicationName,
    double? medicationAmount,
    String? medicationUnit,
    Duration? medicationInterval,
    MedicationScheduleMode? medicationScheduleMode,
    List<int> medicationDailyTimesMinutes = const <int>[],
    DateTime? scheduledAt,
  }) async {
    final normalizedText = text.trim();
    if (normalizedText.isEmpty) {
      throw ArgumentError.value(
          text, 'text', 'Quick Capture text cannot be empty.');
    }
    final normalizedDescription = description?.trim();
    final targetDescription =
        normalizedDescription == null || normalizedDescription.isEmpty
            ? null
            : normalizedDescription;
    final normalizedProjectId = projectId?.trim();
    final targetProjectId =
        normalizedProjectId == null || normalizedProjectId.isEmpty
            ? null
            : normalizedProjectId;
    final normalizedCategoryId = categoryId?.trim();
    final targetCategoryId =
        normalizedCategoryId == null || normalizedCategoryId.isEmpty
            ? null
            : normalizedCategoryId;
    final targetTagIds = tagIds
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final selectedMedicationMode = medicationScheduleMode ??
        (medicationDailyTimesMinutes.isNotEmpty
            ? MedicationScheduleMode.dailyTimes
            : MedicationScheduleMode.fixedFromFirstConsumption);
    if (reminderKind == TimelineReminderKind.medicationConsumption) {
      final intervalMode =
          selectedMedicationMode != MedicationScheduleMode.dailyTimes;
      final invalidInterval = intervalMode &&
          (medicationInterval == null || medicationInterval <= Duration.zero);
      final invalidDailyTimes =
          selectedMedicationMode == MedicationScheduleMode.dailyTimes &&
              (medicationDailyTimesMinutes.isEmpty ||
                  medicationDailyTimesMinutes
                      .any((minute) => minute < 0 || minute >= 1440) ||
                  medicationDailyTimesMinutes.toSet().length !=
                      medicationDailyTimesMinutes.length);
      if (medicationName == null ||
          medicationName.trim().isEmpty ||
          medicationAmount == null ||
          !medicationAmount.isFinite ||
          medicationAmount <= 0 ||
          medicationUnit == null ||
          medicationUnit.trim().isEmpty ||
          invalidInterval ||
          invalidDailyTimes) {
        throw const FormatException(
            'Medication subject fields are incomplete.');
      }
    }
    final id = idGenerator().trim();
    if (id.isEmpty) {
      throw StateError('Quick Capture id generator returned an empty id.');
    }
    final item = TimelineItem(
      id: id,
      type: type,
      text: normalizedText,
      description: targetDescription,
      subjectType: subjectType,
      projectId: targetProjectId,
      categoryId: targetCategoryId,
      tagIds: targetTagIds,
      timeZoneId: (occurredAt != null ||
              nextActionAt != null ||
              reminderAt != null ||
              scheduledAt != null)
          ? currentTimeZoneId?.call()
          : null,
      nextActionAt: nextActionAt,
      nextActionAtHasTime: nextActionAt != null && nextActionAtHasTime,
      createdAt: clock().toUtc(),
      occurredAt: occurredAt,
      occurredAtHasTime: occurredAt != null && occurredAtHasTime,
      reminderAt: reminderAt,
      reminderAtHasTime: reminderAt != null && reminderAtHasTime,
      reminderRecurrence: reminderRecurrence,
      reminderKind: reminderKind,
      medicationName: medicationName?.trim(),
      medicationAmount: medicationAmount,
      medicationUnit: medicationUnit?.trim(),
      medicationInterval: medicationInterval,
      medicationScheduleMode:
          reminderKind == TimelineReminderKind.medicationConsumption
              ? selectedMedicationMode
              : null,
      medicationDailyTimesMinutes:
          reminderKind == TimelineReminderKind.medicationConsumption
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
