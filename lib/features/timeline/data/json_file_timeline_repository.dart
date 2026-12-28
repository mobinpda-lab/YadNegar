import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:yadnegar/features/timeline/domain/project_repository.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';

class UnsupportedTimelineStorageSchemaException extends FormatException {
  UnsupportedTimelineStorageSchemaException(Object? version)
      : super('Unsupported Timeline storage schema version: $version.');
}

class DuplicateTimelineItemIdException extends FormatException {
  DuplicateTimelineItemIdException(String id)
      : super('Duplicate Timeline item id: $id.');
}

class DuplicateProjectIdException extends FormatException {
  DuplicateProjectIdException(String id) : super('Duplicate Project id: $id.');
}

class DuplicateCategoryIdException extends FormatException {
  DuplicateCategoryIdException(String id)
      : super('Duplicate Category id: $id.');
}

class DuplicateTagIdException extends FormatException {
  DuplicateTagIdException(String id) : super('Duplicate Tag id: $id.');
}

class MissingFollowUpParentReferenceException extends FormatException {
  MissingFollowUpParentReferenceException(String id)
      : super(
            'FollowUp parent must reference an existing tracked subject: $id.');
}

class MissingProjectReferenceException extends FormatException {
  MissingProjectReferenceException(String id)
      : super('Tracked subject references a missing Project: $id.');
}

class MissingCategoryReferenceException extends FormatException {
  MissingCategoryReferenceException(String id)
      : super('Tracked subject references a missing Category: $id.');
}

class MissingTagReferenceException extends FormatException {
  MissingTagReferenceException(String id)
      : super('Tracked subject references a missing Tag: $id.');
}

class TrackedSubjectCannotBecomeFollowUpException extends FormatException {
  TrackedSubjectCannotBecomeFollowUpException(String id)
      : super(
            'A Timeline item with existing FollowUps cannot become a FollowUp: $id.');
}

typedef TimelineTemporarySnapshotWriter = Future<void> Function(
  File file,
  String contents,
);

class JsonFileTimelineRepository
    implements
        TimelineRepository,
        AtomicTimelineItemRepository,
        AtomicMedicationConsumptionRepository,
        AtomicMedicationConsumptionEditRepository,
        AtomicMedicationConsumptionDeleteRepository,
        AtomicFirstMedicationConsumptionRepository,
        ArchivableTimelineRepository,
        ProjectRepository,
        TaxonomyRepository {
  JsonFileTimelineRepository(this.file, {this.temporarySnapshotWriter});

  final TimelineTemporarySnapshotWriter? temporarySnapshotWriter;

  /// Called after a validated snapshot has been durably replaced.
  /// The callback is intentionally detached from the storage transaction so
  /// its projection reads cannot deadlock behind the current storage lock.
  void Function()? onStorageChanged;

  static const int schemaVersion = 24;
  static const int timeZoneSchemaVersion = 22;
  static const int responseTargetSchemaVersion = 23;
  static const int nextFollowUpSchemaVersion = 24;
  static const int dateOnlySchemaVersion = 19;
  static const int scheduledAtPrecisionSchemaVersion = 20;
  static const int archiveSchemaVersion = 21;
  // Schema v16 stored retired Eisenhower metadata; keep the snapshot readable.
  static const int legacyPrioritySchemaVersion = 16;
  static const int medicationEventSchemaVersion = 17;
  static const int medicationNotificationPreferenceSchemaVersion = 18;
  static const int medicationScheduleAnchorSchemaVersion = 15;
  static const int medicationScheduleSchemaVersion = 14;
  static const int trackedSubjectTypeSchemaVersion = 13;
  static const int generalReminderSchemaVersion = 12;
  static const int medicationHistorySchemaVersion = 11;
  static const int medicationSchemaVersion = 9;
  static const int followUpStatusSchemaVersion = 10;
  static const int nextActionSchemaVersion = 7;
  static const int projectSchemaVersion = 6;
  static const int taxonomySchemaVersion = 8;
  static const int descriptionSchemaVersion = 5;
  static const int followUpSchemaVersion = 4;
  static const int recurrenceSchemaVersion = 3;
  static const int reminderSchemaVersion = 2;
  static const int legacySchemaVersion = 1;

  static final Map<String, Future<void>> _storageQueues =
      <String, Future<void>>{};

  final File file;

  /// Serializes every read/modify/write transaction for this file path,
  /// including calls made through separate repository instances.
  Future<T> _withStorageLock<T>(Future<T> Function() action) {
    final key = file.absolute.path;
    final previous = _storageQueues[key] ?? Future<void>.value();
    final result = previous.then((_) => action());
    _storageQueues[key] = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return result;
  }

  File get _temporaryFile => File('${file.path}.tmp');
  File get _backupFile => File('${file.path}.bak');

  @override
  Future<void> upsert(TimelineItem item) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      TimelineItem? existing;
      for (final candidate in storage.items) {
        if (candidate.id == item.id) {
          existing = candidate;
          break;
        }
      }
      if (item.isFollowUp &&
          storage.items.any((candidate) => candidate.parentId == item.id)) {
        throw TrackedSubjectCannotBecomeFollowUpException(item.id);
      }
      _validateItemReferences(item, storage, existing: existing);
      final items = List<TimelineItem>.of(storage.items);
      final existingIndex =
          items.indexWhere((candidate) => candidate.id == item.id);
      if (existingIndex == -1) {
        items.add(item);
      } else {
        items[existingIndex] = item;
      }
      final candidateStorage = storage.copyWith(items: items);
      _validateUniqueIds(candidateStorage);
      _validateRelationships(candidateStorage);
      _sortNewestFirst(items);
      await _writeStorage(storage.copyWith(items: items));
    });
  }

  @override
  Future<TimelineItem?> updateById(
    String id,
    TimelineItem Function(TimelineItem current) update,
  ) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final items = List<TimelineItem>.of(storage.items);
      final index = items.indexWhere((item) => item.id == id);
      if (index == -1) return null;

      final current = items[index];
      final updated = update(current);
      if (updated.id != id) {
        throw const FormatException(
          'An atomic Timeline update cannot change the item id.',
        );
      }
      if (updated.isFollowUp &&
          items.any((candidate) => candidate.parentId == updated.id)) {
        throw TrackedSubjectCannotBecomeFollowUpException(updated.id);
      }
      _validateItemReferences(updated, storage, existing: current);
      items[index] = updated;
      final candidateStorage = storage.copyWith(items: items);
      _validateUniqueIds(candidateStorage);
      _validateRelationships(candidateStorage);
      _sortNewestFirst(items);
      await _writeStorage(storage.copyWith(items: items));
      return updated;
    });
  }

  @override
  Future<TimelineItem> recordMedicationConsumption({
    required String reminderId,
    required DateTime actualTakenAt,
    required TimelineItem Function(TimelineItem current, DateTime actualTakenAt)
        finalize,
    required TimelineItem Function(TimelineItem current, DateTime actualTakenAt)
        createEvent,
  }) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final items = List<TimelineItem>.of(storage.items);
      final index = items.indexWhere((candidate) => candidate.id == reminderId);
      if (index < 0) {
        throw StateError('Medication reminder "$reminderId" was not found.');
      }
      final current = items[index];
      if (!current.isMedicationConsumptionReminder) {
        throw ArgumentError.value(
            reminderId, 'reminderId', 'Not a medication reminder.');
      }
      final event = createEvent(current, actualTakenAt);
      TimelineItem? duplicate;
      for (final candidate in items) {
        if (candidate.id == event.id) {
          duplicate = candidate;
          break;
        }
      }
      if (duplicate != null) {
        if (duplicate.isMedicationConsumptionEvent &&
            duplicate.parentId == current.parentId &&
            duplicate.medicationScheduleSourceId == current.id) {
          return current;
        }
        throw DuplicateTimelineItemIdException(event.id);
      }
      final updated = finalize(current, actualTakenAt);
      if (updated.id != current.id || updated.parentId != current.parentId) {
        throw StateError(
            'Medication schedule update changed its identity or subject.');
      }
      final candidateItems = List<TimelineItem>.of(items);
      candidateItems[index] = updated;
      candidateItems.add(event);
      final candidateStorage = storage.copyWith(items: candidateItems);
      _validateItemReferences(updated, storage, existing: current);
      _validateItemReferences(event, candidateStorage);
      _validateUniqueIds(candidateStorage);
      _validateRelationships(candidateStorage);
      _sortNewestFirst(candidateItems);
      await _writeStorage(storage.copyWith(items: candidateItems));
      return updated;
    });
  }

  @override
  Future<TimelineItem> updateMedicationConsumptionRecord({
    required String eventId,
    required TimelineItem Function(TimelineItem current) updateEvent,
    required TimelineItem Function(
      TimelineItem current,
      List<TimelineItem> updatedEvents,
    ) updateActiveReminder,
    required TimelineItem Function(
      TimelineItem current,
      TimelineItem activeReminder,
    ) updateSubject,
  }) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final items = List<TimelineItem>.of(storage.items);
      final eventIndex = items.indexWhere((item) => item.id == eventId);
      if (eventIndex < 0) {
        throw StateError(
            'Medication consumption event "$eventId" was not found.');
      }
      final currentEvent = items[eventIndex];
      if (!currentEvent.isMedicationConsumptionEvent) {
        throw ArgumentError.value(
            eventId, 'eventId', 'Not a medication consumption event.');
      }
      final sourceId = currentEvent.medicationScheduleSourceId;
      final parentId = currentEvent.parentId;
      if (sourceId == null || parentId == null) {
        throw StateError(
            'Medication consumption event has incomplete parent/source identity.');
      }
      final activeIndex = items.indexWhere((item) => item.id == sourceId);
      final subjectIndex = items.indexWhere((item) => item.id == parentId);
      if (activeIndex < 0 || subjectIndex < 0) {
        throw StateError(
            'Medication consumption event has a missing active reminder or subject.');
      }
      final currentActive = items[activeIndex];
      final currentSubject = items[subjectIndex];
      if (!currentActive.isMedicationConsumptionReminder ||
          currentActive.parentId != parentId ||
          !currentSubject.isTrackedSubject) {
        throw StateError(
            'Medication consumption event parent/source relationship is invalid.');
      }

      final updatedEvent = updateEvent(currentEvent);
      if (updatedEvent.id != currentEvent.id ||
          updatedEvent.parentId != parentId ||
          updatedEvent.medicationScheduleSourceId != sourceId ||
          !updatedEvent.isMedicationConsumptionEvent ||
          updatedEvent.reminderAt != null) {
        throw StateError(
            'Medication consumption edit changed immutable event identity.');
      }
      final updatedEvents = items
          .where((item) =>
              item.isMedicationConsumptionEvent &&
              item.medicationScheduleSourceId == sourceId)
          .map((item) => item.id == eventId ? updatedEvent : item)
          .toList(growable: false);
      final updatedActive = updateActiveReminder(currentActive, updatedEvents);
      if (updatedActive.id != currentActive.id ||
          updatedActive.parentId != parentId ||
          !updatedActive.isMedicationConsumptionReminder) {
        throw StateError(
            'Medication schedule edit changed active reminder identity.');
      }
      final updatedSubject = updateSubject(currentSubject, updatedActive);
      if (updatedSubject.id != currentSubject.id ||
          !updatedSubject.isTrackedSubject) {
        throw StateError('Medication schedule edit changed subject identity.');
      }

      items[eventIndex] = updatedEvent;
      items[activeIndex] = updatedActive;
      items[subjectIndex] = updatedSubject;
      final candidateStorage = storage.copyWith(items: items);
      _validateItemReferences(updatedEvent, candidateStorage,
          existing: currentEvent);
      _validateItemReferences(updatedActive, candidateStorage,
          existing: currentActive);
      _validateItemReferences(updatedSubject, candidateStorage,
          existing: currentSubject);
      _validateUniqueIds(candidateStorage);
      _validateRelationships(candidateStorage);
      _sortNewestFirst(items);
      await _writeStorage(storage.copyWith(items: items));
      return updatedEvent;
    });
  }

  @override
  Future<TimelineItem> deleteMedicationConsumptionRecord({
    required String eventId,
    required TimelineItem Function(
      TimelineItem current,
      List<TimelineItem> remainingEvents,
    ) updateActiveReminder,
    required TimelineItem Function(
      TimelineItem current,
      TimelineItem activeReminder,
    ) updateSubject,
  }) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final items = List<TimelineItem>.of(storage.items);
      final eventIndex = items.indexWhere((item) => item.id == eventId);
      if (eventIndex < 0) {
        throw StateError(
            'Medication consumption event "$eventId" was not found.');
      }
      final currentEvent = items[eventIndex];
      if (!currentEvent.isMedicationConsumptionEvent) {
        throw ArgumentError.value(
            eventId, 'eventId', 'Not a medication consumption event.');
      }
      final sourceId = currentEvent.medicationScheduleSourceId;
      final parentId = currentEvent.parentId;
      if (sourceId == null || parentId == null) {
        throw StateError(
            'Medication consumption event has incomplete parent/source identity.');
      }
      final currentActiveIndex =
          items.indexWhere((item) => item.id == sourceId);
      final currentSubjectIndex =
          items.indexWhere((item) => item.id == parentId);
      if (currentActiveIndex < 0 || currentSubjectIndex < 0) {
        throw StateError(
            'Medication consumption event has a missing active reminder or subject.');
      }
      final currentActive = items[currentActiveIndex];
      final currentSubject = items[currentSubjectIndex];
      if (!currentActive.isMedicationConsumptionReminder ||
          currentActive.parentId != parentId ||
          !currentSubject.isTrackedSubject) {
        throw StateError(
            'Medication consumption event parent/source relationship is invalid.');
      }

      final sourceEvents = items
          .where((item) =>
              item.isMedicationConsumptionEvent &&
              item.medicationScheduleSourceId == sourceId)
          .toList(growable: false);
      if (sourceEvents.any((item) => item.parentId != parentId)) {
        throw StateError(
            'Medication consumption source contains an event from another subject.');
      }
      final remainingEvents = sourceEvents
          .where((item) => item.id != eventId)
          .toList(growable: false);
      final updatedActive = updateActiveReminder(
        currentActive,
        List<TimelineItem>.unmodifiable(remainingEvents),
      );
      if (updatedActive.id != currentActive.id ||
          updatedActive.parentId != parentId ||
          !updatedActive.isMedicationConsumptionReminder) {
        throw StateError(
            'Medication deletion changed active reminder identity.');
      }
      final updatedSubject = updateSubject(currentSubject, updatedActive);
      if (updatedSubject.id != currentSubject.id ||
          !updatedSubject.isTrackedSubject) {
        throw StateError('Medication deletion changed subject identity.');
      }

      items.removeAt(eventIndex);
      final activeIndex = items.indexWhere((item) => item.id == sourceId);
      final subjectIndex = items.indexWhere((item) => item.id == parentId);
      if (activeIndex < 0 || subjectIndex < 0) {
        throw StateError(
            'Medication deletion lost its active reminder or subject.');
      }
      items[activeIndex] = updatedActive;
      items[subjectIndex] = updatedSubject;
      final candidateStorage = storage.copyWith(items: items);
      _validateItemReferences(updatedActive, candidateStorage,
          existing: currentActive);
      _validateItemReferences(updatedSubject, candidateStorage,
          existing: currentSubject);
      _validateUniqueIds(candidateStorage);
      _validateRelationships(candidateStorage);
      _sortNewestFirst(items);
      await _writeStorage(storage.copyWith(items: items));
      return updatedActive;
    });
  }

  @override
  Future<TimelineItem> createAndRecordFirstMedicationConsumption({
    required TimelineItem item,
    required DateTime actualTakenAt,
    required TimelineItem Function(TimelineItem item, DateTime actualTakenAt)
        finalize,
    required TimelineItem Function(TimelineItem item, DateTime actualTakenAt)
        createEvent,
  }) async {
    return _withStorageLock(() async {
      if (!item.isFollowUp || !item.isMedicationConsumptionReminder) {
        throw ArgumentError.value(
          item.id,
          'item',
          'A first dose must be a medication follow-up.',
        );
      }
      final storage = await _readStorage();
      final event = createEvent(item, actualTakenAt);
      // Idempotency is keyed by subject + stable event identity, not by a
      // newly generated reminder draft ID.
      TimelineItem? duplicate;
      for (final candidate in storage.items) {
        if (candidate.id == event.id) {
          duplicate = candidate;
          break;
        }
      }
      if (duplicate != null) {
        final active = storage.items
            .where((candidate) =>
                candidate.parentId == item.parentId &&
                candidate.isMedicationConsumptionReminder)
            .toList();
        if (duplicate.isMedicationConsumptionEvent &&
            duplicate.parentId == item.parentId &&
            active.length == 1 &&
            duplicate.medicationScheduleSourceId == active.single.id) {
          return active.single;
        }
        throw DuplicateTimelineItemIdException(event.id);
      }
      if (storage.items.any((candidate) => candidate.id == item.id)) {
        throw DuplicateTimelineItemIdException(item.id);
      }
      final completed = finalize(item, actualTakenAt);
      if (completed.id != item.id ||
          completed.parentId != item.parentId ||
          completed.actualTakenAt != actualTakenAt ||
          event.medicationScheduleSourceId != completed.id ||
          event.parentId != completed.parentId ||
          !event.isMedicationConsumptionEvent ||
          event.actualTakenAt != actualTakenAt) {
        throw StateError(
            'First-dose finalization produced an incomplete event.');
      }
      final items = List<TimelineItem>.of(storage.items)
        ..addAll(<TimelineItem>[completed, event]);
      final candidateStorage = storage.copyWith(items: items);
      _validateItemReferences(completed, storage);
      _validateItemReferences(event, candidateStorage);
      _validateUniqueIds(candidateStorage);
      _validateRelationships(candidateStorage);
      _sortNewestFirst(items);
      await _writeStorage(storage.copyWith(items: items));
      return completed;
    });
  }

  @override
  Future<bool> deleteById(String id) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final items = List<TimelineItem>.of(storage.items);
      TimelineItem? target;
      for (final item in items) {
        if (item.id == id) {
          target = item;
          break;
        }
      }
      if (target == null) return false;
      // Delete the complete descendant tree in one storage transaction.
      // Medication consumption history is embedded in each medication entry,
      // so removing every descendant also removes its associated history.
      final idsToDelete = <String>{id};
      var foundNewDescendant = true;
      while (foundNewDescendant) {
        foundNewDescendant = false;
        for (final item in items) {
          if (((item.parentId != null && idsToDelete.contains(item.parentId)) ||
                  (item.medicationScheduleSourceId != null &&
                      idsToDelete.contains(item.medicationScheduleSourceId))) &&
              idsToDelete.add(item.id)) {
            foundNewDescendant = true;
          }
        }
      }
      items.removeWhere((item) => idsToDelete.contains(item.id));
      _sortNewestFirst(items);
      await _writeStorage(storage.copyWith(items: items));
      return true;
    });
  }

  @override
  Future<bool> archiveSubject(String id, DateTime archivedAt) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final items = List<TimelineItem>.of(storage.items);
      final index = items.indexWhere((item) => item.id == id);
      if (index < 0 ||
          !items[index].isTrackedSubject ||
          items[index].isArchived) {
        return false;
      }
      items[index] = items[index].withArchiveState(archivedAt);
      await _writeStorage(storage.copyWith(items: items));
      return true;
    });
  }

  @override
  Future<bool> restoreSubject(String id) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final items = List<TimelineItem>.of(storage.items);
      final index = items.indexWhere((item) => item.id == id);
      if (index < 0 || !items[index].isArchived) return false;
      items[index] = items[index].withArchiveState(null);
      await _writeStorage(storage.copyWith(items: items));
      return true;
    });
  }

  @override
  Future<List<TimelineItem>> listArchivedSubjects() async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final items = storage.items.where((item) => item.isArchived).toList()
        ..sort((left, right) {
          final byArchivedAt = right.archivedAt!.compareTo(left.archivedAt!);
          return byArchivedAt != 0 ? byArchivedAt : left.id.compareTo(right.id);
        });
      return List<TimelineItem>.unmodifiable(items);
    });
  }

  @override
  Future<TimelineItem?> findById(String id) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      for (final item in storage.items) {
        if (item.id == id) return item;
      }
      return null;
    });
  }

  @override
  Future<List<TimelineItem>> listNewestFirst() async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final items = List<TimelineItem>.of(storage.items);
      _sortNewestFirst(items);
      return List<TimelineItem>.unmodifiable(items);
    });
  }

  @override
  Future<List<YadNegarProject>> listProjects() async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final projects = List<YadNegarProject>.of(storage.projects)
        ..sort((left, right) => left.title.compareTo(right.title));
      return List<YadNegarProject>.unmodifiable(projects);
    });
  }

  @override
  Future<YadNegarProject?> findProjectById(String id) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      for (final project in storage.projects) {
        if (project.id == id) return project;
      }
      return null;
    });
  }

  @override
  Future<void> upsertProject(YadNegarProject project) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final projects = List<YadNegarProject>.of(storage.projects);
      final index =
          projects.indexWhere((candidate) => candidate.id == project.id);
      if (index == -1) {
        projects.add(project);
      } else {
        projects[index] = project;
      }
      await _writeStorage(storage.copyWith(projects: projects));
    });
  }

  @override
  Future<bool> deleteProjectById(String id) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      // A project is optional root metadata, but deleting it must not leave
      // existing tracked subjects with a dangling projectId.
      if (storage.items
          .any((item) => item.isTrackedSubject && item.projectId == id)) {
        return false;
      }
      final projects = List<YadNegarProject>.of(storage.projects);
      final previousLength = projects.length;
      projects.removeWhere((project) => project.id == id);
      if (projects.length == previousLength) return false;
      await _writeStorage(storage.copyWith(projects: projects));
      return true;
    });
  }

  @override
  Future<List<YadNegarCategory>> listCategories() async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final categories = List<YadNegarCategory>.of(storage.categories)
        ..sort((left, right) => left.title.compareTo(right.title));
      return List<YadNegarCategory>.unmodifiable(categories);
    });
  }

  @override
  Future<List<YadNegarTag>> listTags() async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final tags = List<YadNegarTag>.of(storage.tags)
        ..sort((left, right) => left.title.compareTo(right.title));
      return List<YadNegarTag>.unmodifiable(tags);
    });
  }

  @override
  Future<YadNegarCategory?> findCategoryById(String id) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      for (final category in storage.categories) {
        if (category.id == id) return category;
      }
      return null;
    });
  }

  @override
  Future<YadNegarTag?> findTagById(String id) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      for (final tag in storage.tags) {
        if (tag.id == id) return tag;
      }
      return null;
    });
  }

  @override
  Future<void> upsertCategory(YadNegarCategory category) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final categories = List<YadNegarCategory>.of(storage.categories);
      final index =
          categories.indexWhere((candidate) => candidate.id == category.id);
      if (index == -1) {
        categories.add(category);
      } else {
        categories[index] = category;
      }
      await _writeStorage(storage.copyWith(categories: categories));
    });
  }

  @override
  Future<void> upsertTag(YadNegarTag tag) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      final tags = List<YadNegarTag>.of(storage.tags);
      final index = tags.indexWhere((candidate) => candidate.id == tag.id);
      if (index == -1) {
        tags.add(tag);
      } else {
        tags[index] = tag;
      }
      await _writeStorage(storage.copyWith(tags: tags));
    });
  }

  @override
  Future<bool> deleteCategoryById(String id) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      if (storage.items
          .any((item) => item.isTrackedSubject && item.categoryId == id)) {
        return false;
      }
      final categories = List<YadNegarCategory>.of(storage.categories);
      final previousLength = categories.length;
      categories.removeWhere((category) => category.id == id);
      if (categories.length == previousLength) return false;
      await _writeStorage(storage.copyWith(categories: categories));
      return true;
    });
  }

  @override
  Future<bool> deleteTagById(String id) async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      if (storage.items
          .any((item) => item.isTrackedSubject && item.tagIds.contains(id))) {
        return false;
      }
      final tags = List<YadNegarTag>.of(storage.tags);
      final previousLength = tags.length;
      tags.removeWhere((tag) => tag.id == id);
      if (tags.length == previousLength) return false;
      await _writeStorage(storage.copyWith(tags: tags));
      return true;
    });
  }

  Future<List<int>> readValidatedSnapshotBytes() async {
    return _withStorageLock(() async {
      final storage = await _readStorage();
      if (await file.exists()) return file.readAsBytes();
      return utf8.encode(_encodeStorage(storage));
    });
  }

  Future<void> restoreValidatedSnapshotBytes(List<int> bytes) async {
    return _withStorageLock(() async {
      final raw = utf8.decode(bytes, allowMalformed: false);
      if (raw.trim().isEmpty) {
        throw const FormatException('Timeline backup cannot be empty.');
      }
      final storage = _decodeStorage(raw);
      _validateUniqueIds(storage);
      _validateRelationships(storage);
      final items = List<TimelineItem>.of(storage.items);
      _sortNewestFirst(items);
      await _writeStorage(storage.copyWith(items: items));
    });
  }

  Future<_TimelineStorage> _readStorage() async {
    await _recoverMissingPrimary();
    if (!await file.exists()) return const _TimelineStorage.empty();
    try {
      final storage = await _readStorageFrom(
        file,
        allowEmpty: !await _backupFile.exists(),
      );
      final decoded =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      if ((decoded['schemaVersion'] as int) < medicationEventSchemaVersion &&
          storage.items.any((item) => item.isMedicationConsumptionEvent)) {
        // Persist only when legacy medication history was promoted to
        // first-class Timeline events; unrelated legacy schemas retain their
        // established read-only migration behavior.
        await _writeStorage(storage);
      }
      await _cleanupStagingFiles();
      return storage;
    } on UnsupportedTimelineStorageSchemaException {
      // A newer/unknown schema may contain the only copy of newer user data.
      // Never replace it with an older backup: fail closed and preserve both
      // files so a compatible app version can reopen the primary snapshot.
      rethrow;
    } on FormatException {
      if (!await _backupFile.exists()) rethrow;
      final backupStorage = await _readStorageFrom(_backupFile);
      await file.delete();
      await _backupFile.rename(file.path);
      await _writeStorage(backupStorage);
      await _tryDelete(_temporaryFile);
      return backupStorage;
    }
  }

  Future<void> _recoverMissingPrimary() async {
    if (await file.exists()) return;

    // A validated staged write is the newest complete snapshot. Prefer it
    // over the older backup left by an interrupted primary-file rotation.
    if (await _temporaryFile.exists()) {
      try {
        await _readStorageFrom(_temporaryFile);
        await _temporaryFile.rename(file.path);
        return;
      } on UnsupportedTimelineStorageSchemaException {
        // Do not discard a staged snapshot written by a newer app version.
        // Keep it and the older backup intact; fail closed for a compatible app.
        rethrow;
      } on FormatException {
        await _tryDelete(_temporaryFile);
      }
    }

    if (await _backupFile.exists()) {
      // Validate before promotion so a corrupt backup cannot replace the
      // missing primary and hide another recoverable snapshot.
      await _readStorageFrom(_backupFile);
      await _backupFile.rename(file.path);
    }
  }

  Future<_TimelineStorage> _readStorageFrom(
    File source, {
    bool allowEmpty = false,
  }) async {
    final raw = await source.readAsString();
    if (raw.trim().isEmpty) {
      if (allowEmpty) return const _TimelineStorage.empty();
      throw const FormatException('Timeline storage cannot be empty.');
    }
    return _decodeStorage(raw);
  }

  _TimelineStorage _decodeStorage(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
          'Timeline storage root must be a JSON object.');
    }
    final version = decoded['schemaVersion'];
    if (version is! int ||
        (version != schemaVersion &&
            version != archiveSchemaVersion &&
            version != timeZoneSchemaVersion &&
            version != responseTargetSchemaVersion &&
            version != nextFollowUpSchemaVersion &&
            version != scheduledAtPrecisionSchemaVersion &&
            version != dateOnlySchemaVersion &&
            version != medicationEventSchemaVersion &&
            version != medicationNotificationPreferenceSchemaVersion &&
            version != legacyPrioritySchemaVersion &&
            version != medicationScheduleSchemaVersion &&
            version != medicationScheduleAnchorSchemaVersion &&
            version != trackedSubjectTypeSchemaVersion &&
            version != generalReminderSchemaVersion &&
            version != medicationHistorySchemaVersion &&
            version != medicationSchemaVersion &&
            version != followUpStatusSchemaVersion &&
            version != taxonomySchemaVersion &&
            version != nextActionSchemaVersion &&
            version != projectSchemaVersion &&
            version != descriptionSchemaVersion &&
            version != followUpSchemaVersion &&
            version != recurrenceSchemaVersion &&
            version != reminderSchemaVersion &&
            version != legacySchemaVersion)) {
      throw UnsupportedTimelineStorageSchemaException(version);
    }

    final rawItems = decoded['items'];
    if (rawItems is! List<dynamic>) {
      throw const FormatException(
          'Timeline storage items must be a JSON list.');
    }
    final decodedItems = rawItems
        .map<TimelineItem>(
            (value) => _itemFromJson(value, sourceSchemaVersion: version))
        .toList(growable: true);
    final items = _migrateEmbeddedMedicationConsumptionEvents(decodedItems);

    final projects = <YadNegarProject>[];
    if (version >= projectSchemaVersion) {
      final rawProjects = decoded['projects'];
      if (rawProjects is! List<dynamic>) {
        throw const FormatException(
            'Timeline storage projects must be a JSON list.');
      }
      projects.addAll(rawProjects.map<YadNegarProject>(_projectFromJson));
    }

    final categories = <YadNegarCategory>[];
    final tags = <YadNegarTag>[];
    if (version >= taxonomySchemaVersion) {
      final rawCategories = decoded['categories'];
      final rawTags = decoded['tags'];
      if (rawCategories is! List<dynamic>) {
        throw const FormatException(
            'Timeline storage categories must be a JSON list.');
      }
      if (rawTags is! List<dynamic>) {
        throw const FormatException(
            'Timeline storage tags must be a JSON list.');
      }
      categories.addAll(rawCategories.map<YadNegarCategory>(_categoryFromJson));
      tags.addAll(rawTags.map<YadNegarTag>(_tagFromJson));
    }

    final storage = _TimelineStorage(
      items: items,
      projects: projects,
      categories: categories,
      tags: tags,
    );
    _validateUniqueIds(storage);
    // Every disk read (including primary, staged and backup snapshots) must
    // enforce the same relationship rules as an explicit restore. Otherwise
    // legacy/corrupt JSON can silently expose orphan follow-ups or dangling
    // project/taxonomy references to the application.
    _validateRelationships(storage);
    return storage;
  }

  void _validateItemReferences(
    TimelineItem item,
    _TimelineStorage storage, {
    TimelineItem? existing,
  }) {
    _validateItemShape(item);
    if (item.parentId != null) {
      final parentId = item.parentId!;
      TimelineItem? parent;
      for (final candidate in storage.items) {
        if (candidate.id == parentId) {
          parent = candidate;
          break;
        }
      }
      if ((parent == null ||
              !parent.isTrackedSubject ||
              parent.id == item.id) &&
          existing?.parentId != parentId) {
        throw MissingFollowUpParentReferenceException(parentId);
      }
      if (item.isMedicationConsumptionEvent) {
        final sourceId = item.medicationScheduleSourceId;
        TimelineItem? source;
        if (sourceId != null) {
          for (final candidate in storage.items) {
            if (candidate.id == sourceId) {
              source = candidate;
              break;
            }
          }
        }
        if (source == null ||
            !source.isMedicationConsumptionReminder ||
            source.parentId != parentId) {
          throw FormatException(
              'Medication consumption event "${item.id}" has an invalid schedule source.');
        }
      }
      return;
    }

    if (item.projectId != null &&
        !storage.projects.any((project) => project.id == item.projectId) &&
        existing?.projectId != item.projectId) {
      throw MissingProjectReferenceException(item.projectId!);
    }
    if (item.categoryId != null &&
        !storage.categories.any((category) => category.id == item.categoryId) &&
        existing?.categoryId != item.categoryId) {
      throw MissingCategoryReferenceException(item.categoryId!);
    }
    for (final tagId in item.tagIds) {
      if (!storage.tags.any((tag) => tag.id == tagId) &&
          !(existing?.tagIds.contains(tagId) ?? false)) {
        throw MissingTagReferenceException(tagId);
      }
    }
  }

  void _validateItemShape(TimelineItem item) {
    if (item.id.isEmpty || item.text.isEmpty) {
      throw const FormatException(
          'Timeline item id and text must be non-empty.');
    }
    if (item.archivedAt != null && !item.isTrackedSubject) {
      throw const FormatException(
        'Only tracked subjects can own archive state.',
      );
    }
    if (item.medicationConsumptionHistory.isNotEmpty) {
      throw const FormatException(
          'Embedded medication consumption history must be migrated to Timeline events.');
    }
    if (!item.isMedicationConsumptionEvent &&
        item.medicationScheduleSourceId != null) {
      throw const FormatException(
          'Only medication consumption events may reference a medication schedule source.');
    }
    if (item.isMedicationConsumptionEvent) {
      if (!item.isFollowUp ||
          item.actualTakenAt == null ||
          item.occurredAt != item.actualTakenAt ||
          item.medicationScheduleSourceId == null ||
          item.reminderAt != null ||
          item.reminderRecurrence != TimelineReminderRecurrence.none) {
        throw const FormatException(
            'Medication consumption events require an actual time, source reminder and no active notification.');
      }
    }
    if (item.isFollowUp) {
      if (item.reminderKind == TimelineReminderKind.standard) {
        final responseTarget = item.responseTarget?.trim();
        if (!item.followUpStatus.requiresResponseTarget &&
            responseTarget != null &&
            responseTarget.isNotEmpty) {
          throw const FormatException(
              'Only waiting follow-ups may own a response target.');
        }
        if (item.followUpStatus.requiresResponseTarget &&
            item.nextFollowUpAt != null &&
            !item.nextFollowUpAtHasTime) {
          throw const FormatException(
              'Waiting follow-up next action must include a time.');
        }
        if (item.followUpStatus == TimelineFollowUpStatus.open &&
            item.nextFollowUpAt != null) {
          throw const FormatException(
              'In-progress follow-ups cannot own a next follow-up time.');
        }
        if (item.followUpStatus.isTerminal &&
            (item.nextFollowUpAt != null || item.reminderAt != null)) {
          throw const FormatException(
              'Terminal follow-ups cannot own next actions or reminders.');
        }
        if (item.followUpStatus == TimelineFollowUpStatus.needsRevisit &&
            (item.nextFollowUpAt == null ||
                !item.nextFollowUpAtHasTime ||
                item.reminderAt == null ||
                !item.reminderAtHasTime)) {
          throw const FormatException(
              'Revisit follow-ups require next follow-up and reminder date/time.');
        }
        if (item.projectId != null ||
            item.categoryId != null ||
            item.tagIds.isNotEmpty ||
            item.nextActionAt != null) {
          throw const FormatException(
            'FollowUps cannot own project, category, tags or next-action fields.',
          );
        }
      } else if (item.responseTarget != null ||
          item.followUpStatus != TimelineFollowUpStatus.open) {
        throw const FormatException(
          'Only ordinary follow-ups may own follow-up status metadata.',
        );
      }
    } else if (item.followUpStatus != TimelineFollowUpStatus.open ||
        item.responseTarget != null ||
        item.nextFollowUpAt != null) {
      throw const FormatException(
        'Tracked subjects cannot own a follow-up status.',
      );
    }

    final seenTagIds = <String>{};
    for (final tagId in item.tagIds) {
      if (tagId.isEmpty || !seenTagIds.add(tagId)) {
        throw const FormatException(
          'Tracked subject tag references must be non-empty and unique.',
        );
      }
    }

    if (item.medicationAmount != null &&
        (!item.medicationAmount!.isFinite || item.medicationAmount! <= 0)) {
      throw const FormatException(
        'Medication amount must be positive when provided.',
      );
    }
    if (item.medicationInterval != null &&
        item.medicationInterval!.inMilliseconds <= 0) {
      throw const FormatException(
        'Medication interval must be positive when provided.',
      );
    }
    final dailyTimes = item.medicationDailyTimesMinutes;
    if (dailyTimes.any((minute) => minute < 0 || minute >= 24 * 60) ||
        dailyTimes.toSet().length != dailyTimes.length) {
      throw const FormatException(
        'Medication daily times must be unique minute values within a day.',
      );
    }
    if (item.medicationScheduleMode == MedicationScheduleMode.dailyTimes &&
        dailyTimes.isEmpty) {
      throw const FormatException(
        'Daily-time medication schedules require at least one clock time.',
      );
    }

    final seenConsumptionIds = <String>{};
    for (final record in item.medicationConsumptionHistory) {
      if (record.id.isEmpty || !seenConsumptionIds.add(record.id)) {
        throw const FormatException(
          'Medication consumption record ids must be non-empty and unique.',
        );
      }
      if (record.medicationName != null && record.medicationName!.isEmpty) {
        throw const FormatException(
          'Medication consumption name must be non-empty.',
        );
      }
      if (record.medicationAmount != null &&
          (!record.medicationAmount!.isFinite ||
              record.medicationAmount! <= 0)) {
        throw const FormatException(
          'Medication consumption amount must be positive when provided.',
        );
      }
      if (record.medicationUnit != null && record.medicationUnit!.isEmpty) {
        throw const FormatException(
          'Medication consumption unit must be non-empty when provided.',
        );
      }
    }
  }

  void _validateRelationships(_TimelineStorage storage) {
    for (final item in storage.items) {
      _validateItemReferences(item, storage);
    }
  }

  void _validateUniqueIds(_TimelineStorage storage) {
    final seenItemIds = <String>{};
    for (final item in storage.items) {
      if (!seenItemIds.add(item.id)) {
        throw DuplicateTimelineItemIdException(item.id);
      }
    }
    final seenProjectIds = <String>{};
    for (final project in storage.projects) {
      if (!seenProjectIds.add(project.id)) {
        throw DuplicateProjectIdException(project.id);
      }
    }
    final seenCategoryIds = <String>{};
    for (final category in storage.categories) {
      if (!seenCategoryIds.add(category.id)) {
        throw DuplicateCategoryIdException(category.id);
      }
    }
    final seenTagIds = <String>{};
    for (final tag in storage.tags) {
      if (!seenTagIds.add(tag.id)) throw DuplicateTagIdException(tag.id);
    }
  }

  Future<void> _writeStorage(_TimelineStorage storage) async {
    await file.parent.create(recursive: true);
    final encoded = _encodeStorage(storage);
    await _tryDelete(_temporaryFile);
    final writer = temporarySnapshotWriter;
    try {
      if (writer == null) {
        await _temporaryFile.writeAsString(encoded, flush: true);
      } else {
        await writer(_temporaryFile, encoded);
      }
      await _readStorageFrom(_temporaryFile);
    } catch (_) {
      // A failed/partial staged snapshot must never be left behind. The
      // primary snapshot has not been rotated yet, so preserve it unchanged.
      await _tryDelete(_temporaryFile);
      rethrow;
    }
    await _tryDelete(_backupFile);
    if (await file.exists()) await file.rename(_backupFile.path);
    try {
      await _temporaryFile.rename(file.path);
    } catch (_) {
      if (!await file.exists() && await _backupFile.exists()) {
        await _backupFile.rename(file.path);
      }
      rethrow;
    }
    await _tryDelete(_backupFile);
    final callback = onStorageChanged;
    if (callback != null) {
      unawaited(Future<void>.delayed(Duration.zero, () {
        try {
          callback();
        } catch (_) {
          // A widget refresh failure must never roll back or fail a saved user
          // mutation. The next successful mutation/resume retries projection.
        }
      }));
    }
  }

  String _encodeStorage(_TimelineStorage storage) {
    final payload = <String, Object>{
      'schemaVersion': schemaVersion,
      'projects':
          storage.projects.map<Map<String, Object?>>(_projectToJson).toList(),
      'categories': storage.categories
          .map<Map<String, Object?>>(_categoryToJson)
          .toList(),
      'tags': storage.tags.map<Map<String, Object?>>(_tagToJson).toList(),
      'items': storage.items.map<Map<String, Object?>>(_itemToJson).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<void> _cleanupStagingFiles() async {
    await _tryDelete(_temporaryFile);
    await _tryDelete(_backupFile);
  }

  Future<void> _tryDelete(File candidate) async {
    try {
      if (await candidate.exists()) await candidate.delete();
    } on FileSystemException {
      // Best-effort cleanup; recovery will retry safely.
    }
  }

  List<TimelineItem> _migrateEmbeddedMedicationConsumptionEvents(
      List<TimelineItem> source) {
    final result = <TimelineItem>[];
    final existingIds = source.map((item) => item.id).toSet();
    for (final item in source) {
      final history = item.medicationConsumptionHistory;
      if (history.isEmpty) {
        result.add(item);
        continue;
      }
      if (item.parentId == null || !item.isMedicationConsumptionReminder) {
        throw FormatException(
            'Legacy medication history on "${item.id}" has no valid medication subject/source relationship.');
      }
      result.add(_withoutLegacyMedicationHistory(item));
      for (final record in history) {
        final eventId = 'medication-dose-${item.parentId}-${record.id}';
        if (!existingIds.add(eventId)) {
          TimelineItem? existing;
          for (final candidate in source) {
            if (candidate.id == eventId) {
              existing = candidate;
              break;
            }
          }
          if (existing != null &&
              existing.isMedicationConsumptionEvent &&
              existing.parentId == item.parentId &&
              existing.medicationScheduleSourceId == item.id) {
            continue;
          }
          throw DuplicateTimelineItemIdException(eventId);
        }
        result.add(TimelineItem(
          id: eventId,
          type: TimelineItemType.activity,
          text: 'مصرف دارو',
          createdAt: record.actualTakenAt,
          parentId: item.parentId,
          occurredAt: record.actualTakenAt,
          reminderKind: TimelineReminderKind.medicationConsumptionEvent,
          medicationName: record.medicationName,
          medicationAmount: record.medicationAmount,
          medicationUnit: record.medicationUnit,
          scheduledAt: record.scheduledAt,
          actualTakenAt: record.actualTakenAt,
          medicationScheduleSourceId: item.id,
          timeZoneId: item.timeZoneId,
        ));
      }
    }
    return result;
  }

  TimelineItem _withoutLegacyMedicationHistory(TimelineItem item) =>
      TimelineItem(
        id: item.id,
        type: item.type,
        text: item.text,
        createdAt: item.createdAt,
        description: item.description,
        subjectType: item.subjectType,
        projectId: item.projectId,
        categoryId: item.categoryId,
        tagIds: item.tagIds,
        timeZoneId: item.timeZoneId,
        nextActionAt: item.nextActionAt,
        nextActionAtHasTime: item.nextActionAtHasTime,
        parentId: item.parentId,
        occurredAt: item.occurredAt,
        occurredAtHasTime: item.occurredAtHasTime,
        reminderAt: item.reminderAt,
        reminderAtHasTime: item.reminderAtHasTime,
        reminderRecurrence: item.reminderRecurrence,
        reminderKind: item.reminderKind,
        followUpStatus: item.followUpStatus,
        responseTarget: item.responseTarget,
        nextFollowUpAt: item.nextFollowUpAt,
        nextFollowUpAtHasTime: item.nextFollowUpAtHasTime,
        medicationName: item.medicationName,
        medicationAmount: item.medicationAmount,
        medicationUnit: item.medicationUnit,
        medicationInterval: item.medicationInterval,
        medicationScheduleMode: item.medicationScheduleMode,
        medicationScheduleAnchorAt: item.medicationScheduleAnchorAt,
        medicationScheduleSourceId: item.medicationScheduleSourceId,
        medicationDailyTimesMinutes: item.medicationDailyTimesMinutes,
        scheduledAt: item.scheduledAt,
        actualTakenAt: item.actualTakenAt,
      );

  TimelineItem _itemFromJson(dynamic value,
      {required int sourceSchemaVersion}) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Timeline item must be a JSON object.');
    }
    final id = _requiredString(value, 'id');
    final typeName = _requiredString(value, 'type');
    final text = _requiredString(value, 'text');
    final createdAt = _requiredDateTime(value, 'createdAt');

    TimelineItemType? type;
    for (final candidate in TimelineItemType.values) {
      if (candidate.name == typeName) {
        type = candidate;
        break;
      }
    }
    if (type == null) {
      throw FormatException('Unknown Timeline item type: $typeName.');
    }

    final description = sourceSchemaVersion >= descriptionSchemaVersion
        ? _optionalString(value, 'description')
        : null;
    final projectId = sourceSchemaVersion >= projectSchemaVersion
        ? _optionalString(value, 'projectId')
        : null;
    final categoryId = sourceSchemaVersion >= taxonomySchemaVersion
        ? _optionalString(value, 'categoryId')
        : null;
    final tagIds = sourceSchemaVersion >= taxonomySchemaVersion
        ? _optionalStringList(value, 'tagIds')
        : const <String>[];
    final timeZoneId = sourceSchemaVersion >= timeZoneSchemaVersion
        ? _optionalString(value, 'timeZoneId')
        : null;
    if (timeZoneId != null && timeZoneId.length > 128) {
      throw const FormatException('timeZoneId is too long.');
    }
    final nextActionAt = sourceSchemaVersion >= nextActionSchemaVersion
        ? _optionalDateTime(value, 'nextActionAt')
        : null;
    final nextActionAtHasTime = _hasTimeComponent(
      value['nextActionAt'],
      sourceSchemaVersion: sourceSchemaVersion,
    );
    final parentId = sourceSchemaVersion >= followUpSchemaVersion
        ? _optionalString(value, 'parentId')
        : null;
    final occurredAt = _optionalDateTime(value, 'occurredAt');
    final occurredAtHasTime = _hasTimeComponent(
      value['occurredAt'],
      sourceSchemaVersion: sourceSchemaVersion,
    );
    final reminderAt = sourceSchemaVersion >= reminderSchemaVersion
        ? _optionalDateTime(value, 'reminderAt')
        : null;
    final reminderAtHasTime = _hasTimeComponent(
      value['reminderAt'],
      sourceSchemaVersion: sourceSchemaVersion,
    );
    final reminderRecurrence = sourceSchemaVersion >= recurrenceSchemaVersion
        ? _requiredReminderRecurrence(value, 'reminderRecurrence')
        : TimelineReminderRecurrence.none;
    final reminderKind = sourceSchemaVersion >= medicationSchemaVersion
        ? _requiredReminderKind(value, 'reminderKind')
        : TimelineReminderKind.standard;
    if (reminderKind == TimelineReminderKind.general &&
        sourceSchemaVersion < generalReminderSchemaVersion) {
      throw const FormatException(
        'General reminder entries require Timeline schema v12 or newer.',
      );
    }
    final medicationName = sourceSchemaVersion >= medicationSchemaVersion
        ? _optionalString(value, 'medicationName')
        : null;
    final medicationAmount = sourceSchemaVersion >= medicationSchemaVersion
        ? _optionalDouble(value, 'medicationAmount')
        : null;
    final medicationUnit = sourceSchemaVersion >= medicationSchemaVersion
        ? _optionalString(value, 'medicationUnit')
        : null;
    final medicationInterval = sourceSchemaVersion >= medicationSchemaVersion
        ? _optionalDuration(value, 'medicationIntervalMs')
        : null;
    final scheduledAt = sourceSchemaVersion >= medicationSchemaVersion
        ? _optionalDateTime(value, 'scheduledAt')
        : null;
    final scheduledAtHasTimeValue = value['scheduledAtHasTime'];
    if (sourceSchemaVersion >= scheduledAtPrecisionSchemaVersion &&
        scheduledAtHasTimeValue != null &&
        scheduledAtHasTimeValue is! bool) {
      throw const FormatException('scheduledAtHasTime must be a boolean.');
    }
    final scheduledAtHasTime =
        sourceSchemaVersion >= scheduledAtPrecisionSchemaVersion
            ? scheduledAtHasTimeValue as bool? ?? true
            : true;
    final actualTakenAt = sourceSchemaVersion >= medicationSchemaVersion
        ? _optionalDateTime(value, 'actualTakenAt')
        : null;
    final notificationPreferenceValue = value['medicationNotificationsEnabled'];
    if (sourceSchemaVersion >= medicationNotificationPreferenceSchemaVersion &&
        notificationPreferenceValue != null &&
        notificationPreferenceValue is! bool) {
      throw const FormatException(
          'Medication notification preference must be a boolean.');
    }
    final medicationNotificationsEnabled =
        sourceSchemaVersion >= medicationNotificationPreferenceSchemaVersion
            ? notificationPreferenceValue as bool?
            : null;
    final medicationConsumptionHistory =
        sourceSchemaVersion >= medicationEventSchemaVersion
            ? _rejectLegacyMedicationHistoryInCurrentSchema(value)
            : sourceSchemaVersion >= medicationHistorySchemaVersion
                ? _requiredMedicationConsumptionHistory(value)
                : _migrateLegacyMedicationConsumptionHistory(
                    actualTakenAt: actualTakenAt,
                    medicationName: medicationName ?? text,
                    medicationAmount: medicationAmount,
                    medicationUnit: medicationUnit,
                  );
    final followUpStatus = sourceSchemaVersion >= followUpStatusSchemaVersion
        ? _requiredFollowUpStatus(value, 'followUpStatus')
        : TimelineFollowUpStatus.open;
    final responseTarget = sourceSchemaVersion >= responseTargetSchemaVersion
        ? _optionalString(value, 'responseTarget')
        : null;
    final nextFollowUpAt = sourceSchemaVersion >= nextFollowUpSchemaVersion
        ? _optionalDateTime(value, 'nextFollowUpAt')
        : null;
    final rawNextFollowUpAtHasTime = value['nextFollowUpAtHasTime'];
    final nextFollowUpAtHasTime =
        sourceSchemaVersion >= nextFollowUpSchemaVersion &&
                rawNextFollowUpAtHasTime is bool
            ? rawNextFollowUpAtHasTime
            : true;

    TrackedSubjectType? subjectType;
    if (sourceSchemaVersion >= trackedSubjectTypeSchemaVersion) {
      final subjectTypeName = _optionalString(value, 'subjectType');
      if (subjectTypeName != null) {
        for (final candidate in TrackedSubjectType.values) {
          if (candidate.name == subjectTypeName) {
            subjectType = candidate;
            break;
          }
        }
        if (subjectType == null) {
          throw FormatException(
              'Unknown tracked subject type: $subjectTypeName.');
        }
      }
    }
    MedicationScheduleMode? medicationScheduleMode;
    final medicationScheduleAnchorAt =
        sourceSchemaVersion >= medicationScheduleAnchorSchemaVersion
            ? _optionalDateTime(value, 'medicationScheduleAnchorAt')
            : null;
    var medicationDailyTimesMinutes = const <int>[];
    if (sourceSchemaVersion >= medicationScheduleSchemaVersion) {
      final modeName = _optionalString(value, 'medicationScheduleMode');
      if (modeName != null) {
        for (final candidate in MedicationScheduleMode.values) {
          if (candidate.name == modeName) {
            medicationScheduleMode = candidate;
            break;
          }
        }
        if (medicationScheduleMode == null) {
          throw FormatException('Unknown medication schedule mode: $modeName.');
        }
      }
      final rawTimes = value['medicationDailyTimesMinutes'];
      if (rawTimes is! List<dynamic>) {
        throw const FormatException(
            'Medication daily times must be a JSON list.');
      }
      medicationDailyTimesMinutes = rawTimes.map<int>((entry) {
        if (entry is! int) {
          throw const FormatException(
              'Medication daily time must be an integer minute value.');
        }
        return entry;
      }).toList(growable: false);
    }

    if (parentId != null && projectId != null) {
      throw const FormatException('FollowUps cannot own projectId.');
    }
    if (parentId != null && nextActionAt != null) {
      throw const FormatException('FollowUps cannot own nextActionAt.');
    }
    if (parentId != null && categoryId != null) {
      throw const FormatException('FollowUps cannot own categoryId.');
    }
    if (parentId != null && tagIds.isNotEmpty) {
      throw const FormatException('FollowUps cannot own tagIds.');
    }
    if (parentId == null && followUpStatus != TimelineFollowUpStatus.open) {
      throw const FormatException(
          'Tracked subjects cannot own a follow-up status.');
    }

    return TimelineItem(
      id: id,
      type: type,
      text: text,
      description: description,
      subjectType: parentId == null ? subjectType : null,
      projectId: projectId,
      categoryId: categoryId,
      tagIds: tagIds,
      timeZoneId: timeZoneId,
      nextActionAt: nextActionAt,
      nextActionAtHasTime: nextActionAtHasTime,
      createdAt: createdAt,
      parentId: parentId,
      occurredAt: occurredAt,
      occurredAtHasTime: occurredAtHasTime,
      reminderAt: reminderAt,
      reminderAtHasTime: reminderAtHasTime,
      reminderRecurrence: reminderRecurrence,
      reminderKind: reminderKind,
      medicationName: medicationName,
      medicationAmount: medicationAmount,
      medicationUnit: medicationUnit,
      medicationInterval: medicationInterval,
      medicationScheduleMode: medicationScheduleMode,
      medicationScheduleAnchorAt: medicationScheduleAnchorAt,
      medicationScheduleSourceId:
          sourceSchemaVersion >= medicationEventSchemaVersion
              ? _optionalString(value, 'medicationScheduleSourceId')
              : null,
      medicationNotificationsEnabled: medicationNotificationsEnabled,
      medicationDailyTimesMinutes: medicationDailyTimesMinutes,
      scheduledAt: scheduledAt,
      scheduledAtHasTime: scheduledAtHasTime,
      actualTakenAt: actualTakenAt,
      medicationConsumptionHistory: medicationConsumptionHistory,
      followUpStatus: followUpStatus,
      responseTarget: responseTarget,
      nextFollowUpAt: nextFollowUpAt,
      nextFollowUpAtHasTime: nextFollowUpAtHasTime,
      archivedAt: sourceSchemaVersion >= archiveSchemaVersion
          ? _optionalDateTime(value, 'archivedAt')
          : null,
    );
  }

  Map<String, Object?> _itemToJson(TimelineItem item) => <String, Object?>{
        'id': item.id,
        'type': item.type.name,
        'text': item.text,
        'description': item.description,
        'subjectType': item.rootSubjectType?.name,
        'projectId': item.isTrackedSubject ? item.projectId : null,
        'categoryId': item.isTrackedSubject ? item.categoryId : null,
        'tagIds': item.isTrackedSubject ? item.tagIds : const <String>[],
        'timeZoneId': item.timeZoneId,
        'nextActionAt': item.isTrackedSubject
            ? _dateTimeToJson(item.nextActionAt, item.nextActionAtHasTime)
            : null,
        'createdAt': item.createdAt.toIso8601String(),
        'parentId': item.parentId,
        'occurredAt': _dateTimeToJson(item.occurredAt, item.occurredAtHasTime),
        'reminderAt': _dateTimeToJson(item.reminderAt, item.reminderAtHasTime),
        'reminderRecurrence': item.reminderRecurrence.name,
        'reminderKind': item.reminderKind.name,
        'medicationName': item.medicationName,
        'medicationAmount': item.medicationAmount,
        'medicationUnit': item.medicationUnit,
        'medicationIntervalMs': item.medicationInterval?.inMilliseconds,
        'medicationScheduleMode': item.medicationScheduleMode?.name,
        'medicationScheduleAnchorAt':
            item.medicationScheduleAnchorAt?.toIso8601String(),
        'medicationDailyTimesMinutes': item.medicationDailyTimesMinutes,
        'scheduledAt':
            _dateTimeToJson(item.scheduledAt, item.scheduledAtHasTime),
        'scheduledAtHasTime': item.scheduledAtHasTime,
        'actualTakenAt': item.actualTakenAt?.toIso8601String(),
        'medicationScheduleSourceId': item.medicationScheduleSourceId,
        'medicationNotificationsEnabled':
            item.medicationNotificationsEnabled ?? (item.reminderAt != null),
        'followUpStatus': item.isFollowUp
            ? item.followUpStatus.name
            : TimelineFollowUpStatus.open.name,
        'responseTarget': item.isFollowUp ? item.responseTarget : null,
        'nextFollowUpAt':
            item.isFollowUp ? item.nextFollowUpAt?.toIso8601String() : null,
        'nextFollowUpAtHasTime': item.nextFollowUpAtHasTime,
        'archivedAt': item.archivedAt?.toIso8601String(),
      };

  List<MedicationConsumptionRecord> _migrateLegacyMedicationConsumptionHistory({
    required DateTime? actualTakenAt,
    required String medicationName,
    required double? medicationAmount,
    required String? medicationUnit,
  }) {
    if (actualTakenAt == null) return const <MedicationConsumptionRecord>[];
    // Older schemas kept only the latest actualTakenAt. Its exact scheduled
    // time cannot be reconstructed, but the known consumption itself is retained.
    return <MedicationConsumptionRecord>[
      MedicationConsumptionRecord(
        id: 'legacy-${actualTakenAt.toUtc().microsecondsSinceEpoch}',
        scheduledAt: null,
        actualTakenAt: actualTakenAt,
        medicationName: medicationName,
        medicationAmount: medicationAmount,
        medicationUnit: medicationUnit,
      ),
    ];
  }

  List<MedicationConsumptionRecord>
      _rejectLegacyMedicationHistoryInCurrentSchema(
    Map<String, dynamic> json,
  ) {
    final raw = json['medicationConsumptionHistory'];
    if (raw == null) return const <MedicationConsumptionRecord>[];
    if (raw is! List<dynamic> || raw.isNotEmpty) {
      throw const FormatException(
        'Schema v17 stores medication consumption as Timeline events, not embedded history.',
      );
    }
    return const <MedicationConsumptionRecord>[];
  }

  List<MedicationConsumptionRecord> _requiredMedicationConsumptionHistory(
    Map<String, dynamic> json,
  ) {
    final raw = json['medicationConsumptionHistory'];
    if (raw is! List<dynamic>) {
      throw const FormatException(
          'Medication consumption history must be a JSON list.');
    }
    final records = raw
        .map<MedicationConsumptionRecord>(_medicationConsumptionRecordFromJson)
        .toList();
    final seenIds = <String>{};
    for (final record in records) {
      if (!seenIds.add(record.id)) {
        throw FormatException(
            'Duplicate medication consumption record id: ${record.id}.');
      }
    }
    return List<MedicationConsumptionRecord>.unmodifiable(records);
  }

  MedicationConsumptionRecord _medicationConsumptionRecordFromJson(
      dynamic value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException(
          'Medication consumption record must be a JSON object.');
    }
    final amount = _optionalDouble(value, 'medicationAmount');
    if (amount != null && (!amount.isFinite || amount <= 0)) {
      throw const FormatException(
          'Medication consumption amount must be positive when provided.');
    }
    return MedicationConsumptionRecord(
      id: _requiredString(value, 'id'),
      scheduledAt: _optionalDateTime(value, 'scheduledAt'),
      actualTakenAt: _requiredDateTime(value, 'actualTakenAt'),
      medicationName: _optionalString(value, 'medicationName'),
      medicationAmount: amount,
      medicationUnit: _optionalString(value, 'medicationUnit'),
    );
  }

  YadNegarProject _projectFromJson(dynamic value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Project must be a JSON object.');
    }
    return YadNegarProject(
      id: _requiredString(value, 'id'),
      title: _requiredString(value, 'title'),
      colorValue: _requiredColor(value, 'Project'),
    );
  }

  Map<String, Object?> _projectToJson(YadNegarProject value) =>
      <String, Object?>{
        'id': value.id,
        'title': value.title,
        'colorValue': value.colorValue,
      };

  YadNegarCategory _categoryFromJson(dynamic value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Category must be a JSON object.');
    }
    return YadNegarCategory(
      id: _requiredString(value, 'id'),
      title: _requiredString(value, 'title'),
      colorValue: _requiredColor(value, 'Category'),
    );
  }

  Map<String, Object?> _categoryToJson(YadNegarCategory value) =>
      <String, Object?>{
        'id': value.id,
        'title': value.title,
        'colorValue': value.colorValue,
      };

  YadNegarTag _tagFromJson(dynamic value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Tag must be a JSON object.');
    }
    return YadNegarTag(
      id: _requiredString(value, 'id'),
      title: _requiredString(value, 'title'),
      colorValue: _requiredColor(value, 'Tag'),
    );
  }

  Map<String, Object?> _tagToJson(YadNegarTag value) => <String, Object?>{
        'id': value.id,
        'title': value.title,
        'colorValue': value.colorValue,
      };

  int _requiredColor(Map<String, dynamic> json, String entity) {
    final colorValue = json['colorValue'];
    if (colorValue is! int) {
      throw FormatException('$entity colorValue must be an integer.');
    }
    return colorValue;
  }

  String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('$key must be a non-empty string.');
    }
    return value;
  }

  String? _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String || value.isEmpty) {
      throw FormatException('$key must be a non-empty string when present.');
    }
    return value;
  }

  double? _optionalDouble(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is num && value.isFinite) return value.toDouble();
    throw FormatException('$key must be a finite number when present.');
  }

  Duration? _optionalDuration(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is int && value > 0) return Duration(milliseconds: value);
    throw FormatException('$key must be a positive integer when present.');
  }

  List<String> _optionalStringList(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return const <String>[];
    if (value is! List<dynamic>) {
      throw FormatException('$key must be a JSON list.');
    }
    final result = <String>[];
    final seen = <String>{};
    for (final entry in value) {
      if (entry is! String || entry.isEmpty) {
        throw FormatException('$key entries must be non-empty strings.');
      }
      if (seen.add(entry)) result.add(entry);
    }
    return List<String>.unmodifiable(result);
  }

  DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
    final raw = _requiredString(json, key);
    final value = DateTime.tryParse(raw);
    if (value == null) {
      throw FormatException('$key must be a valid ISO-8601 value.');
    }
    return value;
  }

  DateTime? _optionalDateTime(Map<String, dynamic> json, String key) {
    final raw = json[key];
    if (raw == null) return null;
    if (raw is! String) {
      throw FormatException(
          '$key must be an ISO-8601 string or date-only value.');
    }
    final value = DateTime.tryParse(raw);
    if (value == null) throw FormatException('Invalid $key value: $raw.');
    return value;
  }

  bool _hasTimeComponent(
    dynamic raw, {
    required int sourceSchemaVersion,
  }) {
    if (raw == null) return false;
    if (raw is! String) {
      throw const FormatException('Date/time values must be strings.');
    }
    // Before schema v19 every persisted value was a timestamp, including
    // midnight values. Never infer date-only from a legacy 00:00 clock.
    if (sourceSchemaVersion < dateOnlySchemaVersion) return true;
    return raw.contains('T');
  }

  String? _dateTimeToJson(DateTime? value, bool hasTime) {
    if (value == null) return null;
    if (hasTime) return value.toIso8601String();
    // A date-only value is serialized as YYYY-MM-DD, not a midnight timestamp.
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  TimelineReminderRecurrence _requiredReminderRecurrence(
      Map<String, dynamic> json, String key) {
    final name = _requiredString(json, key);
    for (final candidate in TimelineReminderRecurrence.values) {
      if (candidate.name == name) return candidate;
    }
    throw FormatException('Unknown Timeline reminder recurrence: $name.');
  }

  TimelineFollowUpStatus _requiredFollowUpStatus(
      Map<String, dynamic> json, String key) {
    final name = _requiredString(json, key);
    for (final candidate in TimelineFollowUpStatus.values) {
      if (candidate.name == name) return candidate;
    }
    throw FormatException('Unknown Timeline follow-up status: $name.');
  }

  TimelineReminderKind _requiredReminderKind(
      Map<String, dynamic> json, String key) {
    final name = _requiredString(json, key);
    for (final candidate in TimelineReminderKind.values) {
      if (candidate.name == name) return candidate;
    }
    throw FormatException('Unknown Timeline reminder kind: $name.');
  }

  void _sortNewestFirst(List<TimelineItem> items) {
    items.sort((left, right) {
      final timelineOrder = right.timelineAt.compareTo(left.timelineAt);
      if (timelineOrder != 0) return timelineOrder;
      final createdOrder = right.createdAt.compareTo(left.createdAt);
      if (createdOrder != 0) return createdOrder;
      return left.id.compareTo(right.id);
    });
  }
}

class _TimelineStorage {
  const _TimelineStorage({
    required this.items,
    required this.projects,
    required this.categories,
    required this.tags,
  });

  const _TimelineStorage.empty()
      : items = const <TimelineItem>[],
        projects = const <YadNegarProject>[],
        categories = const <YadNegarCategory>[],
        tags = const <YadNegarTag>[];

  final List<TimelineItem> items;
  final List<YadNegarProject> projects;
  final List<YadNegarCategory> categories;
  final List<YadNegarTag> tags;

  _TimelineStorage copyWith({
    List<TimelineItem>? items,
    List<YadNegarProject>? projects,
    List<YadNegarCategory>? categories,
    List<YadNegarTag>? tags,
  }) {
    return _TimelineStorage(
      items: items ?? this.items,
      projects: projects ?? this.projects,
      categories: categories ?? this.categories,
      tags: tags ?? this.tags,
    );
  }
}
