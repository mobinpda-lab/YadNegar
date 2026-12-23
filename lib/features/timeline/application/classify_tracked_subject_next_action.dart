import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

enum TrackedSubjectNextActionBucket {
  today,
  overdue,
  upcoming,
  noNextAction,
}

class ClassifyTrackedSubjectNextAction {
  const ClassifyTrackedSubjectNextAction();

  TrackedSubjectNextActionBucket call({
    required TimelineItem subject,
    required DateTime now,
  }) {
    if (!subject.isTrackedSubject) {
      throw ArgumentError.value(
        subject.id,
        'subject',
        'Next-action buckets can only classify tracked task roots.',
      );
    }

    final nextActionAt = subject.nextActionAt;
    if (nextActionAt == null) {
      return TrackedSubjectNextActionBucket.noNextAction;
    }

    // Timed actions become overdue as soon as their selected instant passes.
    // Date-only actions remain Today for the entire selected local calendar day.
    if (subject.nextActionAtHasTime && nextActionAt.isBefore(now)) {
      return TrackedSubjectNextActionBucket.overdue;
    }

    final localAction = nextActionAt.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final actionDay = DateTime(
      localAction.year,
      localAction.month,
      localAction.day,
    );

    if (actionDay.isBefore(today)) {
      return TrackedSubjectNextActionBucket.overdue;
    }
    if (actionDay.isAfter(today)) {
      return TrackedSubjectNextActionBucket.upcoming;
    }
    return TrackedSubjectNextActionBucket.today;
  }
}
