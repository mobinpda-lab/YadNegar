import 'dart:async';

import 'package:flutter/services.dart';
import 'package:yadnegar/features/timeline/domain/project_repository.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';

class AndroidWidgetProjection {
  AndroidWidgetProjection({
    required this.timelineRepository,
    required this.projectRepository,
    required this.taxonomyRepository,
  });

  static const MethodChannel _channel = MethodChannel(
    'com.mobinpda.lab.yadnegar/widget',
  );

  final TimelineRepository timelineRepository;
  final ProjectRepository projectRepository;
  final TaxonomyRepository taxonomyRepository;

  Timer? _refreshTimer;

  void scheduleRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(milliseconds: 150), () {
      _refreshTimer = null;
      unawaited(refresh().catchError((Object _) {}));
    });
  }

  Future<void> refresh() async {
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
    final rootItems = items.where((item) => item.isTrackedSubject).toList()
      ..sort((left, right) => compareTrackedSubjectsForHome(
        left,
        right,
        followUpsBySubject: followUpsByParent,
      ));
    final rootTasks = rootItems
        .map<Map<String, Object?>>((item) {
          final followUps = followUpsByParent[item.id] ?? const <TimelineItem>[];
          final latest = followUps.isEmpty
              ? null
              : (followUps.toList()
                  ..sort((left, right) => right.timelineAt.compareTo(left.timelineAt)))
                  .first;
          return <String, Object?>{
            'id': item.id,
            'text': item.text,
            'createdAt': item.createdAt.toIso8601String(),
            'timelineAt': item.timelineAt.toIso8601String(),
            'nextActionAt': item.nextActionAt?.toIso8601String(),
            'reminderAt': item.reminderAt?.toIso8601String(),
            'medicationNextDueAt': item.medicationNextDueAt?.toIso8601String(),
            'homeDate': trackedSubjectHomeDate(
              item,
              followUps: followUps,
            )?.toIso8601String(),
            'lastActionText': latest?.text ?? '',
            'lastActionAt': latest?.timelineAt.toIso8601String() ?? '',
            'projectId': item.projectId,
            'categoryId': item.categoryId,
            'tagIds': item.tagIds,
          };
        })
        .toList(growable: false);

    await _channel.invokeMethod<void>('writeProjection', <String, Object?>{
      'items': rootTasks,
      'projects': projects
          .map((value) => <String, Object?>{'id': value.id, 'title': value.title})
          .toList(growable: false),
      'categories': categories
          .map((value) => <String, Object?>{'id': value.id, 'title': value.title})
          .toList(growable: false),
      'tags': tags
          .map((value) => <String, Object?>{'id': value.id, 'title': value.title})
          .toList(growable: false),
    });
  }
}
