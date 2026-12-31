/// A checklist row owned by one tracked subject.
///
/// Checklist rows are not Timeline events, reminders or recurrence occurrences.
/// They keep their own stable identity and are persisted in the canonical
/// Timeline SQLite database.
class TimelineChecklistItem {
  const TimelineChecklistItem({
    required this.id,
    required this.subjectId,
    required this.text,
    required this.position,
    required this.createdAt,
    this.isCompleted = false,
    this.completedAt,
  });

  final String id;
  final String subjectId;
  final String text;
  final int position;
  final DateTime createdAt;
  final bool isCompleted;
  final DateTime? completedAt;

  TimelineChecklistItem copyWith({
    String? text,
    int? position,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return TimelineChecklistItem(
      id: id,
      subjectId: subjectId,
      text: text ?? this.text,
      position: position ?? this.position,
      createdAt: createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }
}
