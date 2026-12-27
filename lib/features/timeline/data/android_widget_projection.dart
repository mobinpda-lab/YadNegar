import 'dart:async';

import 'package:flutter/services.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_duration_formatter.dart';
import 'package:yadnegar/features/timeline/domain/project_repository.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

class AndroidWidgetProjection {
  AndroidWidgetProjection({
    required this.timelineRepository,
    required this.projectRepository,
    required this.taxonomyRepository,
    this.clock = DateTime.now,
    this.dateTimeFormatter = const PersianDateTimeFormatter(),
    PersianDurationFormatter? durationFormatter,
  }) : durationFormatter = durationFormatter ??
            PersianDurationFormatter(dateTimeFormatter: dateTimeFormatter);

  static const MethodChannel _channel = MethodChannel(
    'com.mobinpda.lab.yadnegar/widget',
  );

  final TimelineRepository timelineRepository;
  final ProjectRepository projectRepository;
  final TaxonomyRepository taxonomyRepository;
  final DateTime Function() clock;
  final PersianDateTimeFormatter dateTimeFormatter;
  final PersianDurationFormatter durationFormatter;

  Timer? _refreshTimer;

  void scheduleRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(milliseconds: 150), () {
      _refreshTimer = null;
      unawaited(refresh().catchError((Object _) {}));
    });
  }

  Future<void> refresh() async {
    final now = clock();
    final items = await timelineRepository.listNewestFirst();
    final projects = await projectRepository.listProjects();
    final categories = await taxonomyRepository.listCategories();
    final tags = await taxonomyRepository.listTags();

    // Keep the Android widget a projection of the same canonical Home ordering.
    // The widget must not independently choose a date or retain repository order.
    final followUpsByParent = <String, List<TimelineItem>>{};
    for (final item in items) {
      final parentId = item.parentId;
      if (parentId == null) continue;
      followUpsByParent.putIfAbsent(parentId, () => <TimelineItem>[]).add(item);
    }
    final rootItems = items
        .where((item) => item.isTrackedSubject && !item.isArchived)
        .toList()
      ..sort((left, right) => compareTrackedSubjectsForHome(
            left,
            right,
            now: now,
            followUpsBySubject: followUpsByParent,
          ));
    final rootTasks = rootItems.map<Map<String, Object?>>((item) {
      final followUps = followUpsByParent[item.id] ?? const <TimelineItem>[];
      final latest = latestTrackedSubjectHomeActivity(
        followUps,
        parentId: item.id,
      );
      final homeDate = trackedSubjectHomeDate(
        item,
        now: now,
        followUps: followUps,
      );
      final homeDateHasTime = trackedSubjectHomeDateHasTime(
        item,
        now: now,
        followUps: followUps,
      );
      return <String, Object?>{
        'id': item.id,
        'text': item.text,
        'createdAt': item.createdAt.toIso8601String(),
        'timelineAt': _projectDate(item.timelineAt, item.timelineAtHasTime),
        'timelineAtHasTime': item.timelineAtHasTime,
        'nextActionAt':
            _projectDate(item.nextActionAt, item.nextActionAtHasTime),
        'nextActionAtHasTime': item.nextActionAtHasTime,
        'reminderAt': _projectDate(item.reminderAt, item.reminderAtHasTime),
        'reminderAtHasTime': item.reminderAtHasTime,
        'medicationNextDueAt': item.medicationNextDueAt?.toIso8601String(),
        'homeDate': _projectDate(homeDate, homeDateHasTime),
        'homeDateHasTime': homeDateHasTime,
        'homeDateText': homeDate == null
            ? ''
            : homeDateHasTime
                ? dateTimeFormatter.formatFullDateTime(homeDate)
                : dateTimeFormatter.formatDate(homeDate),
        'lastActionText': latest?.text ?? '',
        'lastActionAt': latest == null
            ? ''
            : _projectDate(latest.timelineAt, latest.timelineAtHasTime),
        'lastActionAtHasTime': latest?.timelineAtHasTime ?? false,
        'lastActionElapsedText': latest == null
            ? ''
            : '${latest.actualAt == null ? 'از ثبت: ' : ''}${durationFormatter.relativeCalendarAge(
                now: now,
                value: latest.timelineAt,
                hasTime: latest.timelineAtHasTime,
              )}',
        'projectId': item.projectId,
        'categoryId': item.categoryId,
        'tagIds': item.tagIds,
      };
    }).toList(growable: false);

    await _channel.invokeMethod<void>('writeProjection', <String, Object?>{
      'items': rootTasks,
      'projects': projects
          .map((value) =>
              <String, Object?>{'id': value.id, 'title': value.title})
          .toList(growable: false),
      'categories': categories
          .map((value) =>
              <String, Object?>{'id': value.id, 'title': value.title})
          .toList(growable: false),
      'tags': tags
          .map((value) =>
              <String, Object?>{'id': value.id, 'title': value.title})
          .toList(growable: false),
    });
  }
}

String? _projectDate(DateTime? value, bool hasTime) {
  if (value == null) return null;
  if (hasTime) return value.toIso8601String();
  final year = value.year.toString().padLeft(4, '0');
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
