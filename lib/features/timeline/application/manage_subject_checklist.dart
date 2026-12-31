import 'package:yadnegar/features/timeline/domain/timeline_checklist_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

typedef SubjectChecklistClock = DateTime Function();
typedef SubjectChecklistIdGenerator = String Function();

/// Application boundary for the non-recurring checklist owned by a subject.
///
/// This capability deliberately does not create Timeline entries, reminders,
/// recurrence rules or execution occurrences.
class ManageSubjectChecklist {
  const ManageSubjectChecklist({
    required this.repository,
    required this.clock,
    required this.idGenerator,
  });

  final ChecklistTimelineRepository repository;
  final SubjectChecklistClock clock;
  final SubjectChecklistIdGenerator idGenerator;

  Future<List<TimelineChecklistItem>> list(TimelineItem subject) {
    _validateSubject(subject);
    return repository.listChecklistItems(subject.id);
  }

  Future<TimelineChecklistItem> add({
    required TimelineItem subject,
    required String text,
  }) async {
    _validateSubject(subject);
    final normalized = _normalizeText(text);
    final existing = await repository.listChecklistItems(subject.id);
    final nextPosition = existing.isEmpty
        ? 0
        : existing
                .map((item) => item.position)
                .reduce((left, right) => left > right ? left : right) +
            1;
    final id = idGenerator().trim();
    if (id.isEmpty) {
      throw const FormatException('Checklist item ID cannot be empty.');
    }
    final item = TimelineChecklistItem(
      id: id,
      subjectId: subject.id,
      text: normalized,
      position: nextPosition,
      createdAt: clock().toUtc(),
    );
    await repository.upsertChecklistItem(item);
    return item;
  }

  Future<TimelineChecklistItem> update({
    required TimelineItem subject,
    required TimelineChecklistItem item,
    required String text,
  }) async {
    _validateSubject(subject);
    if (item.subjectId != subject.id) {
      throw ArgumentError.value(
        item.subjectId,
        'item.subjectId',
        'Checklist item belongs to a different subject.',
      );
    }
    final currentItems = await repository.listChecklistItems(subject.id);
    final currentIndex = currentItems.indexWhere(
      (candidate) => candidate.id == item.id,
    );
    if (currentIndex < 0) {
      throw StateError('Checklist item no longer exists: ${item.id}');
    }
    final updated = currentItems[currentIndex].copyWith(
      text: _normalizeText(text),
    );
    await repository.upsertChecklistItem(updated);
    return updated;
  }

  Future<bool> setCompleted({
    required TimelineItem subject,
    required TimelineChecklistItem item,
    required bool completed,
  }) async {
    _validateSubject(subject);
    if (item.subjectId != subject.id) return false;
    return repository.setChecklistItemCompleted(
      item.id,
      completed: completed,
      completedAt: completed ? clock().toUtc() : null,
    );
  }

  Future<bool> delete({
    required TimelineItem subject,
    required TimelineChecklistItem item,
  }) {
    _validateSubject(subject);
    if (item.subjectId != subject.id) return Future<bool>.value(false);
    return repository.deleteChecklistItem(item.id);
  }

  Future<void> reorder({
    required TimelineItem subject,
    required List<String> orderedIds,
  }) {
    _validateSubject(subject);
    return repository.reorderChecklistItems(subject.id, orderedIds);
  }

  void _validateSubject(TimelineItem subject) {
    if (!subject.isTrackedSubject) {
      throw ArgumentError.value(
        subject.id,
        'subject',
        'A checklist must belong to a root tracked subject.',
      );
    }
    if (subject.rootSubjectType == TrackedSubjectType.medicationReminder) {
      throw ArgumentError.value(
        subject.id,
        'subject',
        'Medication subjects use their dedicated lifecycle, not a generic checklist.',
      );
    }
  }

  String _normalizeText(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      throw const FormatException('Checklist item text cannot be empty.');
    }
    if (normalized.length > 500) {
      throw const FormatException(
        'Checklist item text cannot exceed 500 characters.',
      );
    }
    return normalized;
  }
}
