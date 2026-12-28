import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common/sqlite_api.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/project_repository.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_snapshot_repository.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';

/// SQLite is the sole durable store for Timeline, projects and taxonomy.
///
/// The repository keeps the existing domain contracts and commits every
/// read/modify/write operation in a SQLite transaction. Entity attributes
/// are stored in typed columns; tags and daily medication times use relation
/// tables rather than a serialized JSON document.
class SqliteTimelineRepository
    implements
        TimelineRepository,
        AtomicTimelineItemRepository,
        AtomicMedicationConsumptionRepository,
        AtomicMedicationConsumptionEditRepository,
        AtomicMedicationConsumptionDeleteRepository,
        AtomicFirstMedicationConsumptionRepository,
        ArchivableTimelineRepository,
        ProjectRepository,
        TaxonomyRepository,
        TimelineSnapshotRepository {
  SqliteTimelineRepository({
    required this.databasePath,
    required this.legacyJsonFile,
    DatabaseFactory? databaseFactory,
  }) : _databaseFactory = databaseFactory ?? sqflite.databaseFactory;

  final String databasePath;
  final File legacyJsonFile;
  final DatabaseFactory _databaseFactory;

  Future<Database>? _opening;
  void Function()? onStorageChanged;

  static const int databaseVersion = 6;
  static const String _migrationKey = 'legacy_json_import_completed';

  Future<void> initialize() async {
    await _database;
  }

  Future<Database> get _database async {
    final current = _databaseValue;
    if (current != null) return current;
    final opening = _opening ??= _openDatabase();
    try {
      final opened = await opening;
      _databaseValue = opened;
      return opened;
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Database? _databaseValue;

  Future<Database> _openDatabase() async {
    final database = await _databaseFactory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
          final journalModeRows = await db.rawQuery(
            'PRAGMA journal_mode = WAL',
          );
          final journalMode = journalModeRows.isEmpty
              ? ''
              : journalModeRows.first.values.first.toString().toLowerCase();
          if (journalMode != 'wal') {
            throw StateError('SQLite could not enable WAL journal mode.');
          }
          await db.execute('PRAGMA synchronous = FULL');
          // Android's SQLiteDatabase only permits query-producing PRAGMAs
          // through rawQuery. Using execute here aborts onConfigure before
          // onCreate can build the schema, leaving an empty database file.
          final busyTimeoutRows = await db.rawQuery(
            'PRAGMA busy_timeout = 5000',
          );
          final busyTimeout = busyTimeoutRows.isEmpty
              ? -1
              : int.tryParse(busyTimeoutRows.first.values.first.toString()) ??
                  -1;
          if (busyTimeout != 5000) {
            throw StateError('SQLite could not set the 5000ms busy timeout.');
          }
        },
        onCreate: (db, version) async {
          await _createSchema(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('''
              ALTER TABLE timeline_items
              ADD COLUMN scheduled_at_has_time INTEGER NOT NULL DEFAULT 1
              CHECK(scheduled_at_has_time IN (0, 1))
            ''');
          }
          if (oldVersion < 3) {
            await db.execute(
              'ALTER TABLE timeline_items ADD COLUMN archived_at TEXT',
            );
          }
          if (oldVersion < 4) {
            await db.execute(
              'ALTER TABLE timeline_items ADD COLUMN time_zone_id TEXT',
            );
          }
          if (oldVersion < 5) {
            await db.execute(
              'ALTER TABLE timeline_items ADD COLUMN response_target TEXT',
            );
          }
          if (oldVersion < 6) {
            await db.execute(
              'ALTER TABLE timeline_items ADD COLUMN next_follow_up_at TEXT',
            );
            await db.execute(
              'ALTER TABLE timeline_items ADD COLUMN next_follow_up_at_has_time INTEGER NOT NULL DEFAULT 1',
            );
          }
        },
      ),
    );
    try {
      await _importLegacyJsonOnce(database);
      return database;
    } catch (_) {
      await database.close();
      rethrow;
    }
  }

  Future<void> close() async {
    final database = _databaseValue;
    _databaseValue = null;
    _opening = null;
    if (database != null) await database.close();
  }

  Future<void> _createSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE metadata (
        key TEXT PRIMARY KEY NOT NULL,
        value TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE projects (
        id TEXT PRIMARY KEY NOT NULL CHECK(length(id) > 0),
        title TEXT NOT NULL CHECK(length(title) > 0),
        color_value INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY NOT NULL CHECK(length(id) > 0),
        title TEXT NOT NULL CHECK(length(title) > 0),
        color_value INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE tags (
        id TEXT PRIMARY KEY NOT NULL CHECK(length(id) > 0),
        title TEXT NOT NULL CHECK(length(title) > 0),
        color_value INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE timeline_items (
        id TEXT PRIMARY KEY NOT NULL CHECK(length(id) > 0),
        type TEXT NOT NULL,
        text TEXT NOT NULL CHECK(length(text) > 0),
        description TEXT,
        subject_type TEXT,
        project_id TEXT REFERENCES projects(id) ON DELETE RESTRICT,
        category_id TEXT REFERENCES categories(id) ON DELETE RESTRICT,
        time_zone_id TEXT,
        next_action_at TEXT,
        next_action_at_has_time INTEGER NOT NULL DEFAULT 1 CHECK(next_action_at_has_time IN (0,1)),
        created_at TEXT NOT NULL,
        parent_id TEXT REFERENCES timeline_items(id) ON DELETE CASCADE DEFERRABLE INITIALLY DEFERRED,
        occurred_at TEXT,
        occurred_at_has_time INTEGER NOT NULL DEFAULT 1 CHECK(occurred_at_has_time IN (0,1)),
        reminder_at TEXT,
        reminder_at_has_time INTEGER NOT NULL DEFAULT 1 CHECK(reminder_at_has_time IN (0,1)),
        reminder_recurrence TEXT NOT NULL,
        reminder_kind TEXT NOT NULL,
        follow_up_status TEXT NOT NULL,
        response_target TEXT,
        next_follow_up_at TEXT,
        next_follow_up_at_has_time INTEGER NOT NULL DEFAULT 1,
        medication_name TEXT,
        medication_amount REAL CHECK(medication_amount IS NULL OR medication_amount > 0),
        medication_unit TEXT,
        medication_interval_ms INTEGER CHECK(medication_interval_ms IS NULL OR medication_interval_ms > 0),
        medication_schedule_mode TEXT,
        medication_schedule_anchor_at TEXT,
        medication_schedule_source_id TEXT REFERENCES timeline_items(id) ON DELETE CASCADE DEFERRABLE INITIALLY DEFERRED,
        medication_notifications_enabled INTEGER CHECK(medication_notifications_enabled IS NULL OR medication_notifications_enabled IN (0,1)),
        scheduled_at TEXT,
        scheduled_at_has_time INTEGER NOT NULL DEFAULT 1 CHECK(scheduled_at_has_time IN (0,1)),
        actual_taken_at TEXT,
        archived_at TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE timeline_item_tags (
        item_id TEXT NOT NULL REFERENCES timeline_items(id) ON DELETE CASCADE,
        tag_id TEXT NOT NULL REFERENCES tags(id) ON DELETE RESTRICT,
        PRIMARY KEY(item_id, tag_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE medication_daily_times (
        item_id TEXT NOT NULL REFERENCES timeline_items(id) ON DELETE CASCADE,
        minute_of_day INTEGER NOT NULL CHECK(minute_of_day >= 0 AND minute_of_day < 1440),
        PRIMARY KEY(item_id, minute_of_day)
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_timeline_created_at ON timeline_items(created_at)',
    );
    await db.execute(
      'CREATE INDEX idx_timeline_parent_id ON timeline_items(parent_id)',
    );
    await db.execute(
      'CREATE INDEX idx_timeline_source_id ON timeline_items(medication_schedule_source_id)',
    );
    await db.execute(
      'CREATE INDEX idx_timeline_next_action ON timeline_items(next_action_at)',
    );
    await db.execute(
      'CREATE INDEX idx_timeline_reminder ON timeline_items(reminder_at)',
    );
  }

  Future<void> _importLegacyJsonOnce(Database database) async {
    final marker = await database.query(
      'metadata',
      columns: <String>['value'],
      where: 'key = ?',
      whereArgs: <Object?>[_migrationKey],
      limit: 1,
    );
    if (marker.isNotEmpty) return;

    _Store imported = _Store.empty();
    final legacyBackupFile = File('${legacyJsonFile.path}.bak');
    final legacyTemporaryFile = File('${legacyJsonFile.path}.tmp');
    if (await legacyJsonFile.exists() ||
        await legacyBackupFile.exists() ||
        await legacyTemporaryFile.exists()) {
      // Parse a staged copy so legacy schema upgrades/recovery never mutate
      // the original source before the SQLite import has been verified.
      final stagingDirectory = await Directory.systemTemp.createTemp(
        'yadnegar-sqlite-legacy-import-',
      );
      try {
        final stagedFile = File(
          '${stagingDirectory.path}${Platform.pathSeparator}timeline.json',
        );
        if (await legacyJsonFile.exists()) {
          await legacyJsonFile.copy(stagedFile.path);
        }
        if (await legacyBackupFile.exists()) {
          await legacyBackupFile.copy('${stagedFile.path}.bak');
        }
        if (await legacyTemporaryFile.exists()) {
          await legacyTemporaryFile.copy('${stagedFile.path}.tmp');
        }
        final legacy = JsonFileTimelineRepository(stagedFile);
        imported = _Store(
          items: await legacy.listNewestFirst(),
          projects: await legacy.listProjects(),
          categories: await legacy.listCategories(),
          tags: await legacy.listTags(),
        );
        _validateStore(imported);
      } finally {
        await stagingDirectory.delete(recursive: true);
      }
    }

    await database.transaction((txn) async {
      final countRows = await txn.rawQuery('''
        SELECT
          (SELECT COUNT(*) FROM timeline_items) +
          (SELECT COUNT(*) FROM projects) +
          (SELECT COUNT(*) FROM categories) +
          (SELECT COUNT(*) FROM tags) +
          (SELECT COUNT(*) FROM metadata) AS count
      ''');
      final currentCount = countRows.single['count']! as int;
      if (currentCount > 0) {
        throw StateError(
          'SQLite contains records but its one-time legacy import marker is missing.',
        );
      }
      await _writeStore(txn, imported);
      final verified = await _readStore(txn);
      _verifyMigration(imported, verified);
      await txn.insert('metadata', <String, Object?>{
        'key': _migrationKey,
        'value': 'complete',
      });
    }, exclusive: true);
  }

  void _verifyMigration(_Store expected, _Store actual) {
    if (expected.items.length != actual.items.length ||
        expected.projects.length != actual.projects.length ||
        expected.categories.length != actual.categories.length ||
        expected.tags.length != actual.tags.length) {
      throw StateError(
        'SQLite migration verification failed: entity counts differ.',
      );
    }
    final actualItemsById = <String, TimelineItem>{
      for (final item in actual.items) item.id: item,
    };
    final expectedIds = expected.items.map((item) => item.id).toSet();
    if (expectedIds.length != actualItemsById.length ||
        !expectedIds.containsAll(actualItemsById.keys)) {
      throw StateError(
        'SQLite migration verification failed: Timeline IDs differ.',
      );
    }
    for (final item in expected.items) {
      final restored = actualItemsById[item.id];
      if (restored == null || !_sameItem(item, restored)) {
        throw StateError(
          'SQLite migration verification failed for item ${item.id}',
        );
      }
    }
    final actualProjectsById = <String, YadNegarProject>{
      for (final project in actual.projects) project.id: project,
    };
    for (final project in expected.projects) {
      final restored = actualProjectsById[project.id];
      if (restored == null ||
          restored.title != project.title ||
          restored.colorValue != project.colorValue) {
        throw StateError(
          'SQLite migration verification failed for project ${project.id}',
        );
      }
    }
    final actualCategoriesById = <String, YadNegarCategory>{
      for (final category in actual.categories) category.id: category,
    };
    for (final category in expected.categories) {
      final restored = actualCategoriesById[category.id];
      if (restored == null ||
          restored.title != category.title ||
          restored.colorValue != category.colorValue) {
        throw StateError(
          'SQLite migration verification failed for category ${category.id}',
        );
      }
    }
    final actualTagsById = <String, YadNegarTag>{
      for (final tag in actual.tags) tag.id: tag,
    };
    for (final tag in expected.tags) {
      final restored = actualTagsById[tag.id];
      if (restored == null ||
          restored.title != tag.title ||
          restored.colorValue != tag.colorValue) {
        throw StateError(
          'SQLite migration verification failed for tag ${tag.id}',
        );
      }
    }
  }

  bool _sameItem(TimelineItem a, TimelineItem b) {
    return a.id == b.id &&
        a.type == b.type &&
        a.text == b.text &&
        a.description == b.description &&
        a.rootSubjectType == b.rootSubjectType &&
        a.projectId == b.projectId &&
        a.categoryId == b.categoryId &&
        _sameStrings(a.tagIds, b.tagIds) &&
        a.timeZoneId == b.timeZoneId &&
        a.nextActionAt == b.nextActionAt &&
        a.nextActionAtHasTime == b.nextActionAtHasTime &&
        a.createdAt == b.createdAt &&
        a.parentId == b.parentId &&
        a.occurredAt == b.occurredAt &&
        a.occurredAtHasTime == b.occurredAtHasTime &&
        a.reminderAt == b.reminderAt &&
        a.reminderAtHasTime == b.reminderAtHasTime &&
        a.reminderRecurrence == b.reminderRecurrence &&
        a.reminderKind == b.reminderKind &&
        a.followUpStatus == b.followUpStatus &&
        a.responseTarget == b.responseTarget &&
        a.nextFollowUpAt == b.nextFollowUpAt &&
        a.nextFollowUpAtHasTime == b.nextFollowUpAtHasTime &&
        a.medicationName == b.medicationName &&
        a.medicationAmount == b.medicationAmount &&
        a.medicationUnit == b.medicationUnit &&
        a.medicationInterval == b.medicationInterval &&
        a.medicationScheduleMode == b.medicationScheduleMode &&
        a.medicationScheduleAnchorAt == b.medicationScheduleAnchorAt &&
        a.medicationScheduleSourceId == b.medicationScheduleSourceId &&
        a.isMedicationNotificationEnabled ==
            b.isMedicationNotificationEnabled &&
        _sameInts(
          a.medicationDailyTimesMinutes,
          b.medicationDailyTimesMinutes,
        ) &&
        a.scheduledAt == b.scheduledAt &&
        a.scheduledAtHasTime == b.scheduledAtHasTime &&
        a.actualTakenAt == b.actualTakenAt &&
        a.archivedAt == b.archivedAt;
  }

  bool _sameStrings(List<String> a, List<String> b) =>
      a.length == b.length &&
      a.toSet().containsAll(b) &&
      b.toSet().containsAll(a);

  bool _sameInts(List<int> a, List<int> b) =>
      a.length == b.length &&
      a.toSet().containsAll(b) &&
      b.toSet().containsAll(a);

  Future<T> _read<T>(Future<T> Function(Transaction txn) action) async {
    final database = await _database;
    return database.transaction(action);
  }

  Future<T> _mutate<T>(
    Future<T> Function(Transaction txn, _Store store) action,
  ) async {
    final database = await _database;
    final result = await database.transaction((txn) async {
      final before = await _readStore(txn);
      final after = before.copy();
      final value = await action(txn, after);
      _validateStore(after);
      final changed = await _persistDiff(txn, before, after);
      return _MutationResult<T>(value, changed);
    }, exclusive: true);
    if (result.changed) _notifyStorageChanged();
    return result.value;
  }

  Future<bool> _persistDiff(
    DatabaseExecutor db,
    _Store before,
    _Store after,
  ) async {
    var changed = false;
    final beforeProjects = <String, YadNegarProject>{
      for (final value in before.projects) value.id: value,
    };
    final afterProjects = <String, YadNegarProject>{
      for (final value in after.projects) value.id: value,
    };
    final beforeCategories = <String, YadNegarCategory>{
      for (final value in before.categories) value.id: value,
    };
    final afterCategories = <String, YadNegarCategory>{
      for (final value in after.categories) value.id: value,
    };
    final beforeTags = <String, YadNegarTag>{
      for (final value in before.tags) value.id: value,
    };
    final afterTags = <String, YadNegarTag>{
      for (final value in after.tags) value.id: value,
    };
    final beforeItems = <String, TimelineItem>{
      for (final value in before.items) value.id: value,
    };
    final afterItems = <String, TimelineItem>{
      for (final value in after.items) value.id: value,
    };

    for (final value in after.projects) {
      final previous = beforeProjects[value.id];
      if (previous == null) {
        await db.insert('projects', <String, Object?>{
          'id': value.id,
          'title': value.title,
          'color_value': value.colorValue,
        });
        changed = true;
      } else if (previous.title != value.title ||
          previous.colorValue != value.colorValue) {
        await db.update(
          'projects',
          <String, Object?>{
            'title': value.title,
            'color_value': value.colorValue,
          },
          where: 'id = ?',
          whereArgs: <Object?>[value.id],
        );
        changed = true;
      }
    }
    for (final value in after.categories) {
      final previous = beforeCategories[value.id];
      if (previous == null) {
        await db.insert('categories', <String, Object?>{
          'id': value.id,
          'title': value.title,
          'color_value': value.colorValue,
        });
        changed = true;
      } else if (previous.title != value.title ||
          previous.colorValue != value.colorValue) {
        await db.update(
          'categories',
          <String, Object?>{
            'title': value.title,
            'color_value': value.colorValue,
          },
          where: 'id = ?',
          whereArgs: <Object?>[value.id],
        );
        changed = true;
      }
    }
    for (final value in after.tags) {
      final previous = beforeTags[value.id];
      if (previous == null) {
        await db.insert('tags', <String, Object?>{
          'id': value.id,
          'title': value.title,
          'color_value': value.colorValue,
        });
        changed = true;
      } else if (previous.title != value.title ||
          previous.colorValue != value.colorValue) {
        await db.update(
          'tags',
          <String, Object?>{
            'title': value.title,
            'color_value': value.colorValue,
          },
          where: 'id = ?',
          whereArgs: <Object?>[value.id],
        );
        changed = true;
      }
    }

    // Upsert surviving items before deleting removed parents. A child can
    // then move to another parent atomically without a cascade deleting it.
    for (final item in after.items) {
      final previous = beforeItems[item.id];
      if (previous == null) {
        await db.insert('timeline_items', _itemToRow(item));
        changed = true;
      } else if (!_sameItem(previous, item)) {
        await db.update(
          'timeline_items',
          _itemToRow(item),
          where: 'id = ?',
          whereArgs: <Object?>[item.id],
        );
        changed = true;
      }
      if (previous == null || !_sameStrings(previous.tagIds, item.tagIds)) {
        await db.delete(
          'timeline_item_tags',
          where: 'item_id = ?',
          whereArgs: <Object?>[item.id],
        );
        for (final tagId
            in item.isTrackedSubject ? item.tagIds : const <String>[]) {
          await db.insert('timeline_item_tags', <String, Object?>{
            'item_id': item.id,
            'tag_id': tagId,
          });
        }
        changed = true;
      }
      if (previous == null ||
          !_sameInts(
            previous.medicationDailyTimesMinutes,
            item.medicationDailyTimesMinutes,
          )) {
        await db.delete(
          'medication_daily_times',
          where: 'item_id = ?',
          whereArgs: <Object?>[item.id],
        );
        for (final minute in item.medicationDailyTimesMinutes) {
          await db.insert('medication_daily_times', <String, Object?>{
            'item_id': item.id,
            'minute_of_day': minute,
          });
        }
        changed = true;
      }
    }

    for (final previous in before.items) {
      if (!afterItems.containsKey(previous.id)) {
        await db.delete(
          'timeline_items',
          where: 'id = ?',
          whereArgs: <Object?>[previous.id],
        );
        changed = true;
      }
    }
    for (final previous in before.tags) {
      if (!afterTags.containsKey(previous.id)) {
        await db.delete(
          'tags',
          where: 'id = ?',
          whereArgs: <Object?>[previous.id],
        );
        changed = true;
      }
    }
    for (final previous in before.categories) {
      if (!afterCategories.containsKey(previous.id)) {
        await db.delete(
          'categories',
          where: 'id = ?',
          whereArgs: <Object?>[previous.id],
        );
        changed = true;
      }
    }
    for (final previous in before.projects) {
      if (!afterProjects.containsKey(previous.id)) {
        await db.delete(
          'projects',
          where: 'id = ?',
          whereArgs: <Object?>[previous.id],
        );
        changed = true;
      }
    }

    if (changed) {
      final foreignKeyViolations = await db.rawQuery(
        'PRAGMA foreign_key_check',
      );
      if (foreignKeyViolations.isNotEmpty) {
        throw StateError('SQLite foreign-key integrity check failed.');
      }
    }
    return changed;
  }

  Future<_Store> _readStore(DatabaseExecutor db) async {
    final projects = (await db.query('projects'))
        .map(
          (row) => YadNegarProject(
            id: row['id']! as String,
            title: row['title']! as String,
            colorValue: row['color_value']! as int,
          ),
        )
        .toList();
    final categories = (await db.query('categories'))
        .map(
          (row) => YadNegarCategory(
            id: row['id']! as String,
            title: row['title']! as String,
            colorValue: row['color_value']! as int,
          ),
        )
        .toList();
    final tags = (await db.query('tags'))
        .map(
          (row) => YadNegarTag(
            id: row['id']! as String,
            title: row['title']! as String,
            colorValue: row['color_value']! as int,
          ),
        )
        .toList();

    final tagIds = <String, List<String>>{};
    for (final row in await db.query(
      'timeline_item_tags',
      orderBy: 'item_id, tag_id',
    )) {
      (tagIds[row['item_id']! as String] ??= <String>[]).add(
        row['tag_id']! as String,
      );
    }
    final dailyTimes = <String, List<int>>{};
    for (final row in await db.query(
      'medication_daily_times',
      orderBy: 'item_id, minute_of_day',
    )) {
      (dailyTimes[row['item_id']! as String] ??= <int>[]).add(
        row['minute_of_day']! as int,
      );
    }
    final items = (await db.query('timeline_items'))
        .map(
          (row) => _itemFromRow(
            row,
            tagIds[row['id']! as String] ?? const <String>[],
            dailyTimes[row['id']! as String] ?? const <int>[],
          ),
        )
        .toList();
    _sortNewestFirst(items);
    return _Store(
      items: items,
      projects: projects,
      categories: categories,
      tags: tags,
    );
  }

  Future<void> _writeStore(DatabaseExecutor db, _Store store) async {
    await db.delete('timeline_item_tags');
    await db.delete('medication_daily_times');
    await db.delete('timeline_items');
    await db.delete('projects');
    await db.delete('categories');
    await db.delete('tags');

    for (final project in store.projects) {
      await db.insert('projects', <String, Object?>{
        'id': project.id,
        'title': project.title,
        'color_value': project.colorValue,
      });
    }
    for (final category in store.categories) {
      await db.insert('categories', <String, Object?>{
        'id': category.id,
        'title': category.title,
        'color_value': category.colorValue,
      });
    }
    for (final tag in store.tags) {
      await db.insert('tags', <String, Object?>{
        'id': tag.id,
        'title': tag.title,
        'color_value': tag.colorValue,
      });
    }
    for (final item in store.items) {
      await db.insert('timeline_items', _itemToRow(item));
    }
    for (final item in store.items) {
      for (final tagId
          in item.isTrackedSubject ? item.tagIds : const <String>[]) {
        await db.insert('timeline_item_tags', <String, Object?>{
          'item_id': item.id,
          'tag_id': tagId,
        });
      }
      for (final minute in item.medicationDailyTimesMinutes) {
        await db.insert('medication_daily_times', <String, Object?>{
          'item_id': item.id,
          'minute_of_day': minute,
        });
      }
    }
    final foreignKeyViolations = await db.rawQuery('PRAGMA foreign_key_check');
    if (foreignKeyViolations.isNotEmpty) {
      throw StateError('SQLite foreign-key integrity check failed.');
    }
  }

  Map<String, Object?> _itemToRow(TimelineItem item) => <String, Object?>{
        'id': item.id,
        'type': item.type.name,
        'text': item.text,
        'description': item.description,
        'subject_type': item.rootSubjectType?.name,
        'project_id': item.isTrackedSubject ? item.projectId : null,
        'category_id': item.isTrackedSubject ? item.categoryId : null,
        'time_zone_id': item.timeZoneId,
        'next_action_at': _dateToStorage(
          item.nextActionAt,
          item.nextActionAtHasTime,
        ),
        'next_action_at_has_time': item.nextActionAtHasTime ? 1 : 0,
        'created_at': item.createdAt.toIso8601String(),
        'parent_id': item.parentId,
        'occurred_at': _dateToStorage(item.occurredAt, item.occurredAtHasTime),
        'occurred_at_has_time': item.occurredAtHasTime ? 1 : 0,
        'reminder_at': _dateToStorage(item.reminderAt, item.reminderAtHasTime),
        'reminder_at_has_time': item.reminderAtHasTime ? 1 : 0,
        'reminder_recurrence': item.reminderRecurrence.name,
        'reminder_kind': item.reminderKind.name,
        'follow_up_status': item.isFollowUp
            ? item.followUpStatus.name
            : TimelineFollowUpStatus.open.name,
        'response_target': item.isFollowUp ? item.responseTarget : null,
        'next_follow_up_at':
            item.isFollowUp ? item.nextFollowUpAt?.toIso8601String() : null,
        'next_follow_up_at_has_time': item.nextFollowUpAtHasTime ? 1 : 0,
        'medication_name': item.medicationName,
        'medication_amount': item.medicationAmount,
        'medication_unit': item.medicationUnit,
        'medication_interval_ms': item.medicationInterval?.inMilliseconds,
        'medication_schedule_mode': item.medicationScheduleMode?.name,
        'medication_schedule_anchor_at':
            item.medicationScheduleAnchorAt?.toIso8601String(),
        'medication_schedule_source_id': item.medicationScheduleSourceId,
        'medication_notifications_enabled':
            item.medicationNotificationsEnabled == null
                ? null
                : (item.medicationNotificationsEnabled! ? 1 : 0),
        'scheduled_at':
            _dateToStorage(item.scheduledAt, item.scheduledAtHasTime),
        'scheduled_at_has_time': item.scheduledAtHasTime ? 1 : 0,
        'actual_taken_at': item.actualTakenAt?.toIso8601String(),
        'archived_at': item.archivedAt?.toIso8601String(),
      };

  TimelineItem _itemFromRow(
    Map<String, Object?> row,
    List<String> tagIds,
    List<int> dailyTimes,
  ) {
    return TimelineItem(
      id: row['id']! as String,
      type: _enumValue(
        TimelineItemType.values,
        row['type'],
        'Timeline item type',
      ),
      text: row['text']! as String,
      description: row['description'] as String?,
      subjectType: _nullableEnumValue(
        TrackedSubjectType.values,
        row['subject_type'],
        'subject type',
      ),
      projectId: row['project_id'] as String?,
      categoryId: row['category_id'] as String?,
      tagIds: List<String>.unmodifiable(tagIds),
      timeZoneId: row['time_zone_id'] as String?,
      nextActionAt: _parseDate(row['next_action_at']),
      nextActionAtHasTime: _asBool(row['next_action_at_has_time']),
      createdAt: DateTime.parse(row['created_at']! as String),
      parentId: row['parent_id'] as String?,
      occurredAt: _parseDate(row['occurred_at']),
      occurredAtHasTime: _asBool(row['occurred_at_has_time']),
      reminderAt: _parseDate(row['reminder_at']),
      reminderAtHasTime: _asBool(row['reminder_at_has_time']),
      reminderRecurrence: _enumValue(
        TimelineReminderRecurrence.values,
        row['reminder_recurrence'],
        'reminder recurrence',
      ),
      reminderKind: _enumValue(
        TimelineReminderKind.values,
        row['reminder_kind'],
        'reminder kind',
      ),
      followUpStatus: _enumValue(
        TimelineFollowUpStatus.values,
        row['follow_up_status'],
        'follow-up status',
      ),
      responseTarget: row['response_target'] as String?,
      nextFollowUpAt: _parseDate(row['next_follow_up_at']),
      nextFollowUpAtHasTime:
          (row['next_follow_up_at_has_time'] as int? ?? 1) == 1,
      medicationName: row['medication_name'] as String?,
      medicationAmount: (row['medication_amount'] as num?)?.toDouble(),
      medicationUnit: row['medication_unit'] as String?,
      medicationInterval: row['medication_interval_ms'] == null
          ? null
          : Duration(milliseconds: row['medication_interval_ms']! as int),
      medicationScheduleMode: _nullableEnumValue(
        MedicationScheduleMode.values,
        row['medication_schedule_mode'],
        'medication schedule mode',
      ),
      medicationScheduleAnchorAt: _parseDate(
        row['medication_schedule_anchor_at'],
      ),
      medicationScheduleSourceId:
          row['medication_schedule_source_id'] as String?,
      medicationNotificationsEnabled:
          row['medication_notifications_enabled'] == null
              ? null
              : _asBool(row['medication_notifications_enabled']),
      medicationDailyTimesMinutes: List<int>.unmodifiable(dailyTimes),
      scheduledAt: _parseDate(row['scheduled_at']),
      scheduledAtHasTime: _asBool(row['scheduled_at_has_time']),
      actualTakenAt: _parseDate(row['actual_taken_at']),
      archivedAt: _parseDate(row['archived_at']),
    );
  }

  static T _enumValue<T extends Enum>(
    List<T> values,
    Object? raw,
    String field,
  ) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
    throw FormatException('Unknown persisted $field value: $raw');
  }

  static T? _nullableEnumValue<T extends Enum>(
    List<T> values,
    Object? raw,
    String field,
  ) {
    if (raw == null) return null;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    throw FormatException('Unknown persisted $field value: $raw');
  }

  static bool _asBool(Object? value) => value == 1 || value == true;

  static DateTime? _parseDate(Object? value) =>
      value == null ? null : DateTime.parse(value as String);

  static String? _dateToStorage(DateTime? value, bool hasTime) {
    if (value == null) return null;
    if (hasTime) return value.toIso8601String();
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  void _validateStore(_Store store) {
    final itemIds = <String>{};
    final projectIds = store.projects.map((e) => e.id).toSet();
    final categoryIds = store.categories.map((e) => e.id).toSet();
    final tagIds = store.tags.map((e) => e.id).toSet();
    if (projectIds.length != store.projects.length ||
        categoryIds.length != store.categories.length ||
        tagIds.length != store.tags.length) {
      throw const FormatException(
        'Duplicate project, category or tag identity.',
      );
    }
    for (final item in store.items) {
      if (item.timeZoneId != null &&
          (item.timeZoneId!.trim().isEmpty || item.timeZoneId!.length > 128)) {
        throw const FormatException('Timeline timezone identifier is invalid.');
      }
      if (item.id.isEmpty || item.text.isEmpty || !itemIds.add(item.id)) {
        throw FormatException(
          'Invalid or duplicate Timeline item identity: ${item.id}',
        );
      }
      if (item.archivedAt != null && !item.isTrackedSubject) {
        throw const FormatException(
          'Only tracked subjects can own archive state.',
        );
      }
      if (item.medicationConsumptionHistory.isNotEmpty) {
        throw const FormatException(
          'Embedded medication history must be migrated to Timeline events.',
        );
      }
      if (item.isFollowUp) {
        if (item.projectId != null ||
            item.categoryId != null ||
            item.tagIds.isNotEmpty ||
            item.nextActionAt != null) {
          throw const FormatException(
            'Follow-ups cannot own project, taxonomy or next-action fields.',
          );
        }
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
          'Tracked subjects cannot own follow-up status.',
        );
      }
      if (item.projectId != null && !projectIds.contains(item.projectId)) {
        throw FormatException('Missing project reference: ${item.projectId}');
      }
      if (item.categoryId != null && !categoryIds.contains(item.categoryId)) {
        throw FormatException('Missing category reference: ${item.categoryId}');
      }
      final itemTags = <String>{};
      for (final id in item.tagIds) {
        if (id.isEmpty || !itemTags.add(id) || !tagIds.contains(id)) {
          throw FormatException('Invalid tag reference: $id');
        }
      }
      if (item.medicationAmount != null &&
          (!item.medicationAmount!.isFinite || item.medicationAmount! <= 0)) {
        throw const FormatException('Medication amount must be positive.');
      }
      if (item.medicationInterval != null &&
          item.medicationInterval!.inMilliseconds <= 0) {
        throw const FormatException('Medication interval must be positive.');
      }
      final daily = item.medicationDailyTimesMinutes;
      if (daily.any((m) => m < 0 || m >= 1440) ||
          daily.toSet().length != daily.length) {
        throw const FormatException(
          'Medication daily times must be unique minute values within a day.',
        );
      }
      if (item.medicationScheduleMode == MedicationScheduleMode.dailyTimes &&
          daily.isEmpty) {
        throw const FormatException(
          'Daily-time medication schedule requires clock times.',
        );
      }
    }
    final byId = <String, TimelineItem>{
      for (final item in store.items) item.id: item,
    };
    final childParentIds = <String>{
      for (final item in store.items)
        if (item.parentId != null) item.parentId!,
    };
    for (final item in store.items) {
      if (item.parentId != null) {
        final parent = byId[item.parentId];
        if (parent == null ||
            !parent.isTrackedSubject ||
            parent.id == item.id) {
          throw FormatException(
            'Invalid or missing parent reference: ${item.parentId}',
          );
        }
      }
      if (item.isMedicationConsumptionEvent) {
        final sourceId = item.medicationScheduleSourceId;
        final source = sourceId == null ? null : byId[sourceId];
        if (!item.isFollowUp ||
            item.actualTakenAt == null ||
            item.occurredAt != item.actualTakenAt ||
            item.reminderAt != null ||
            item.reminderRecurrence != TimelineReminderRecurrence.none ||
            source == null ||
            !source.isMedicationConsumptionReminder ||
            source.parentId != item.parentId) {
          throw const FormatException(
            'Invalid medication consumption event relationship.',
          );
        }
      } else if (item.medicationScheduleSourceId != null) {
        throw const FormatException(
          'Only medication events may reference a schedule source.',
        );
      }
      if (item.isFollowUp && childParentIds.contains(item.id)) {
        throw FormatException('A follow-up cannot become a parent: ${item.id}');
      }
    }
  }

  void _sortNewestFirst(List<TimelineItem> items) {
    items.sort((left, right) {
      final timeline = right.timelineAt.compareTo(left.timelineAt);
      if (timeline != 0) return timeline;
      final created = right.createdAt.compareTo(left.createdAt);
      if (created != 0) return created;
      return left.id.compareTo(right.id);
    });
  }

  TimelineItem _preserveExistingTimeZone(
    TimelineItem item,
    TimelineItem? previous,
  ) =>
      item.timeZoneId == null && previous?.timeZoneId != null
          ? item.withTimeZoneId(previous!.timeZoneId)
          : item;

  /// Synchronizes only automatic terminal-follow-up archiving. A manually
  /// archived subject is never silently restored by editing an unrelated event.
  void _synchronizeTerminalFollowUpArchive(
    _Store store,
    String parentId, {
    TimelineItem? replacedOrRemovedEvent,
  }) {
    final parentIndex = store.items.indexWhere(
      (candidate) => candidate.id == parentId && candidate.isTrackedSubject,
    );
    if (parentIndex < 0) return;
    final parent = store.items[parentIndex];
    final followUps = store.items
        .where((candidate) =>
            candidate.parentId == parentId &&
            candidate.reminderKind == TimelineReminderKind.standard)
        .toList()
      ..sort((left, right) {
        final created = left.createdAt.compareTo(right.createdAt);
        return created != 0 ? created : left.id.compareTo(right.id);
      });
    if (followUps.isNotEmpty && followUps.last.followUpStatus.isTerminal) {
      if (!parent.isArchived) {
        store.items[parentIndex] =
            parent.withArchiveState(followUps.last.createdAt);
      }
      return;
    }
    if (!parent.isArchived) return;
    final archiveInstant = parent.archivedAt;
    final wasAutoArchivedByRemovedEvent = replacedOrRemovedEvent != null &&
        replacedOrRemovedEvent.isFollowUp &&
        replacedOrRemovedEvent.followUpStatus.isTerminal &&
        replacedOrRemovedEvent.createdAt == archiveInstant;
    final wasAutoArchivedByCurrentHistory = followUps.any(
      (event) =>
          event.followUpStatus.isTerminal && event.createdAt == archiveInstant,
    );
    if (wasAutoArchivedByRemovedEvent || wasAutoArchivedByCurrentHistory) {
      store.items[parentIndex] = parent.withArchiveState(null);
    }
  }

  @override
  Future<void> upsert(TimelineItem item) => _mutate((txn, store) async {
        final index = store.items.indexWhere(
          (candidate) => candidate.id == item.id,
        );
        if (item.isFollowUp &&
            store.items.any((candidate) => candidate.parentId == item.id)) {
          throw TrackedSubjectCannotBecomeFollowUpException(item.id);
        }
        final previous = index < 0 ? null : store.items[index];
        final persisted = _preserveExistingTimeZone(item, previous);
        if (index < 0) {
          store.items.add(persisted);
        } else {
          store.items[index] = persisted;
        }
        if (persisted.isFollowUp &&
            persisted.reminderKind == TimelineReminderKind.standard) {
          _synchronizeTerminalFollowUpArchive(
            store,
            persisted.parentId!,
            replacedOrRemovedEvent: previous,
          );
        }
        _sortNewestFirst(store.items);
      });

  @override
  Future<TimelineItem?> updateById(
    String id,
    TimelineItem Function(TimelineItem current) update,
  ) =>
      _mutate((txn, store) async {
        final index = store.items.indexWhere((item) => item.id == id);
        if (index < 0) return null;
        final current = store.items[index];
        final updated = update(current);
        if (updated.id != id) {
          throw const FormatException(
            'An atomic Timeline update cannot change item identity.',
          );
        }
        if (updated.isFollowUp &&
            store.items.any((candidate) => candidate.parentId == updated.id)) {
          throw TrackedSubjectCannotBecomeFollowUpException(updated.id);
        }
        final persisted = _preserveExistingTimeZone(updated, current);
        store.items[index] = persisted;
        if (persisted.isFollowUp &&
            persisted.reminderKind == TimelineReminderKind.standard) {
          _synchronizeTerminalFollowUpArchive(
            store,
            persisted.parentId!,
            replacedOrRemovedEvent: current,
          );
        }
        _sortNewestFirst(store.items);
        return persisted;
      });

  @override
  Future<TimelineItem> recordMedicationConsumption({
    required String reminderId,
    required DateTime actualTakenAt,
    required TimelineItem Function(TimelineItem current, DateTime actualTakenAt)
        finalize,
    required TimelineItem Function(TimelineItem current, DateTime actualTakenAt)
        createEvent,
  }) =>
      _mutate((txn, store) async {
        final index = store.items.indexWhere((item) => item.id == reminderId);
        if (index < 0) throw StateError('Medication reminder was not found.');
        final current = store.items[index];
        if (!current.isMedicationConsumptionReminder) {
          throw ArgumentError.value(
            reminderId,
            'reminderId',
            'Not a medication reminder.',
          );
        }
        final createdEvent = createEvent(current, actualTakenAt);
        final event = createdEvent.withTimeZoneId(
          createdEvent.timeZoneId ?? current.timeZoneId,
        );
        final duplicate = store.items.where((item) => item.id == event.id);
        if (duplicate.isNotEmpty) {
          final existing = duplicate.single;
          if (existing.isMedicationConsumptionEvent &&
              existing.parentId == current.parentId &&
              existing.medicationScheduleSourceId == current.id) {
            return current;
          }
          throw FormatException('Duplicate Timeline item id: ${event.id}');
        }
        final updated = finalize(current, actualTakenAt);
        if (updated.id != current.id || updated.parentId != current.parentId) {
          throw StateError('Medication schedule update changed identity.');
        }
        final persistedUpdated = updated.withTimeZoneId(
          updated.timeZoneId ?? current.timeZoneId,
        );
        store.items[index] = persistedUpdated;
        store.items.add(event);
        _sortNewestFirst(store.items);
        return persistedUpdated;
      });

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
  }) =>
      _mutate((txn, store) async {
        final eventIndex = store.items.indexWhere((item) => item.id == eventId);
        if (eventIndex < 0) throw StateError('Medication event was not found.');
        final currentEvent = store.items[eventIndex];
        if (!currentEvent.isMedicationConsumptionEvent) {
          throw ArgumentError.value(
              eventId, 'eventId', 'Not a medication event.');
        }
        final sourceId = currentEvent.medicationScheduleSourceId;
        final parentId = currentEvent.parentId;
        if (sourceId == null || parentId == null) {
          throw StateError(
            'Medication event has incomplete relationship identity.',
          );
        }
        final activeIndex =
            store.items.indexWhere((item) => item.id == sourceId);
        final subjectIndex =
            store.items.indexWhere((item) => item.id == parentId);
        if (activeIndex < 0 || subjectIndex < 0) {
          throw StateError('Medication event source or subject is missing.');
        }
        final currentActive = store.items[activeIndex];
        final currentSubject = store.items[subjectIndex];
        if (!currentActive.isMedicationConsumptionReminder ||
            currentActive.parentId != parentId ||
            !currentSubject.isTrackedSubject) {
          throw StateError('Medication event relationship is invalid.');
        }
        final updatedEvent = updateEvent(currentEvent);
        if (updatedEvent.id != eventId ||
            updatedEvent.parentId != parentId ||
            updatedEvent.medicationScheduleSourceId != sourceId ||
            !updatedEvent.isMedicationConsumptionEvent ||
            updatedEvent.reminderAt != null) {
          throw StateError('Medication event edit changed immutable identity.');
        }
        final sourceEvents = store.items
            .where(
              (item) =>
                  item.isMedicationConsumptionEvent &&
                  item.medicationScheduleSourceId == sourceId,
            )
            .toList(growable: false);
        if (sourceEvents.any((item) => item.parentId != parentId)) {
          throw StateError(
            'Medication source contains an event from another subject.',
          );
        }
        final persistedEvent = updatedEvent.withTimeZoneId(
          updatedEvent.timeZoneId ?? currentEvent.timeZoneId,
        );
        final updatedEvents = sourceEvents
            .map((item) => item.id == eventId ? persistedEvent : item)
            .toList(growable: false);
        final updatedActiveRaw = updateActiveReminder(
          currentActive,
          updatedEvents,
        );
        final updatedActive = updatedActiveRaw.withTimeZoneId(
          updatedActiveRaw.timeZoneId ?? currentActive.timeZoneId,
        );
        if (updatedActive.id != sourceId ||
            updatedActive.parentId != parentId ||
            !updatedActive.isMedicationConsumptionReminder) {
          throw StateError('Medication edit changed active reminder identity.');
        }
        final updatedSubjectRaw = updateSubject(currentSubject, updatedActive);
        final updatedSubject = updatedSubjectRaw.withTimeZoneId(
          updatedSubjectRaw.timeZoneId ?? currentSubject.timeZoneId,
        );
        if (updatedSubject.id != parentId || !updatedSubject.isTrackedSubject) {
          throw StateError('Medication edit changed subject identity.');
        }
        store.items[eventIndex] = persistedEvent;
        store.items[activeIndex] = updatedActive;
        store.items[subjectIndex] = updatedSubject;
        _sortNewestFirst(store.items);
        return persistedEvent;
      });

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
  }) =>
      _mutate((txn, store) async {
        final eventIndex = store.items.indexWhere((item) => item.id == eventId);
        if (eventIndex < 0) throw StateError('Medication event was not found.');
        final event = store.items[eventIndex];
        if (!event.isMedicationConsumptionEvent) {
          throw ArgumentError.value(
              eventId, 'eventId', 'Not a medication event.');
        }
        final sourceId = event.medicationScheduleSourceId;
        final parentId = event.parentId;
        if (sourceId == null || parentId == null) {
          throw StateError(
            'Medication event has incomplete relationship identity.',
          );
        }
        final activeIndex =
            store.items.indexWhere((item) => item.id == sourceId);
        final subjectIndex =
            store.items.indexWhere((item) => item.id == parentId);
        if (activeIndex < 0 || subjectIndex < 0) {
          throw StateError('Medication event source or subject is missing.');
        }
        final active = store.items[activeIndex];
        final subject = store.items[subjectIndex];
        final sourceEvents = store.items
            .where(
              (item) =>
                  item.isMedicationConsumptionEvent &&
                  item.medicationScheduleSourceId == sourceId,
            )
            .toList(growable: false);
        if (sourceEvents.any((item) => item.parentId != parentId)) {
          throw StateError(
            'Medication source contains an event from another subject.',
          );
        }
        final remaining =
            sourceEvents.where((item) => item.id != eventId).toList();
        final updatedActive = updateActiveReminder(
          active,
          List.unmodifiable(remaining),
        );
        if (updatedActive.id != sourceId ||
            updatedActive.parentId != parentId ||
            !updatedActive.isMedicationConsumptionReminder) {
          throw StateError(
              'Medication deletion changed active reminder identity.');
        }
        final updatedSubjectRaw = updateSubject(subject, updatedActive);
        final updatedSubject = updatedSubjectRaw.withTimeZoneId(
          updatedSubjectRaw.timeZoneId ?? subject.timeZoneId,
        );
        if (updatedSubject.id != parentId || !updatedSubject.isTrackedSubject) {
          throw StateError('Medication deletion changed subject identity.');
        }
        store.items.removeAt(eventIndex);
        final newActiveIndex = store.items.indexWhere(
          (item) => item.id == sourceId,
        );
        final newSubjectIndex = store.items.indexWhere(
          (item) => item.id == parentId,
        );
        final persistedActive = updatedActive.withTimeZoneId(
          updatedActive.timeZoneId ?? active.timeZoneId,
        );
        store.items[newActiveIndex] = persistedActive;
        store.items[newSubjectIndex] = updatedSubject;
        _sortNewestFirst(store.items);
        return persistedActive;
      });

  @override
  Future<TimelineItem> createAndRecordFirstMedicationConsumption({
    required TimelineItem item,
    required DateTime actualTakenAt,
    required TimelineItem Function(TimelineItem item, DateTime actualTakenAt)
        finalize,
    required TimelineItem Function(TimelineItem item, DateTime actualTakenAt)
        createEvent,
  }) =>
      _mutate((txn, store) async {
        if (!item.isFollowUp || !item.isMedicationConsumptionReminder) {
          throw ArgumentError.value(
            item.id,
            'item',
            'First dose must be a medication follow-up.',
          );
        }
        final createdEvent = createEvent(item, actualTakenAt);
        final event = createdEvent.withTimeZoneId(
          createdEvent.timeZoneId ?? item.timeZoneId,
        );
        final duplicate = store.items.where(
          (candidate) => candidate.id == event.id,
        );
        if (duplicate.isNotEmpty) {
          final active = store.items
              .where(
                (candidate) =>
                    candidate.parentId == item.parentId &&
                    candidate.isMedicationConsumptionReminder,
              )
              .toList();
          if (duplicate.single.isMedicationConsumptionEvent &&
              duplicate.single.parentId == item.parentId &&
              active.length == 1 &&
              duplicate.single.medicationScheduleSourceId == active.single.id) {
            return active.single;
          }
          throw FormatException('Duplicate Timeline item id: ${event.id}');
        }
        if (store.items.any((candidate) => candidate.id == item.id)) {
          throw FormatException('Duplicate Timeline item id: ${item.id}');
        }
        final completedRaw = finalize(item, actualTakenAt);
        final completed = completedRaw.withTimeZoneId(
          completedRaw.timeZoneId ?? item.timeZoneId,
        );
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
        store.items.addAll(<TimelineItem>[completed, event]);
        _sortNewestFirst(store.items);
        return completed;
      });

  @override
  Future<bool> deleteById(String id) => _mutate((txn, store) async {
        if (!store.items.any((item) => item.id == id)) return false;
        final idsToDelete = <String>{id};
        var changed = true;
        while (changed) {
          changed = false;
          for (final item in store.items) {
            if (((item.parentId != null &&
                        idsToDelete.contains(item.parentId)) ||
                    (item.medicationScheduleSourceId != null &&
                        idsToDelete
                            .contains(item.medicationScheduleSourceId))) &&
                idsToDelete.add(item.id)) {
              changed = true;
            }
          }
        }
        final removed = store.items
            .where((item) => idsToDelete.contains(item.id))
            .toList(growable: false);
        store.items.removeWhere((item) => idsToDelete.contains(item.id));
        final affectedParents = removed
            .where((item) => item.isFollowUp && item.parentId != null)
            .map((item) => item.parentId!)
            .toSet();
        for (final parentId in affectedParents) {
          final removedTerminalCandidates = removed
              .where((item) =>
                  item.parentId == parentId &&
                  item.reminderKind == TimelineReminderKind.standard &&
                  item.followUpStatus.isTerminal)
              .toList();
          final removedTerminal = removedTerminalCandidates.isEmpty
              ? null
              : removedTerminalCandidates.last;
          _synchronizeTerminalFollowUpArchive(
            store,
            parentId,
            replacedOrRemovedEvent: removedTerminal,
          );
        }
        _sortNewestFirst(store.items);
        return true;
      });

  @override
  Future<bool> archiveSubject(String id, DateTime archivedAt) =>
      _mutate((txn, store) async {
        final index = store.items.indexWhere((item) => item.id == id);
        if (index < 0 || !store.items[index].isTrackedSubject) return false;
        final current = store.items[index];
        if (current.isArchived) return false;
        store.items[index] = current.withArchiveState(archivedAt);
        return true;
      });

  @override
  Future<bool> restoreSubject(String id) => _mutate((txn, store) async {
        final index = store.items.indexWhere((item) => item.id == id);
        if (index < 0 || !store.items[index].isArchived) return false;
        store.items[index] = store.items[index].withArchiveState(null);
        return true;
      });

  @override
  Future<List<TimelineItem>> listArchivedSubjects() => _read((txn) async {
        final store = await _readStore(txn);
        final archived = store.items
            .where((item) => item.isArchived)
            .toList(growable: false)
          ..sort((left, right) {
            final byArchivedAt = right.archivedAt!.compareTo(left.archivedAt!);
            return byArchivedAt != 0
                ? byArchivedAt
                : left.id.compareTo(right.id);
          });
        return List<TimelineItem>.unmodifiable(archived);
      });

  @override
  Future<TimelineItem?> findById(String id) => _read((txn) async {
        final store = await _readStore(txn);
        for (final item in store.items) {
          if (item.id == id) return item;
        }
        return null;
      });

  @override
  Future<List<TimelineItem>> listNewestFirst() => _read((txn) async {
        final store = await _readStore(txn);
        _sortNewestFirst(store.items);
        return List<TimelineItem>.unmodifiable(store.items);
      });

  @override
  Future<List<YadNegarProject>> listProjects() => _read((txn) async {
        final store = await _readStore(txn);
        store.projects.sort((a, b) => a.title.compareTo(b.title));
        return List<YadNegarProject>.unmodifiable(store.projects);
      });

  @override
  Future<YadNegarProject?> findProjectById(String id) => _read((txn) async {
        final rows = await txn.query(
          'projects',
          where: 'id = ?',
          whereArgs: <Object?>[id],
          limit: 1,
        );
        if (rows.isEmpty) return null;
        final row = rows.single;
        return YadNegarProject(
          id: row['id']! as String,
          title: row['title']! as String,
          colorValue: row['color_value']! as int,
        );
      });

  @override
  Future<void> upsertProject(YadNegarProject project) =>
      _mutate((txn, store) async {
        final index = store.projects.indexWhere((p) => p.id == project.id);
        if (index < 0) {
          store.projects.add(project);
        } else {
          store.projects[index] = project;
        }
      });

  @override
  Future<bool> deleteProjectById(String id) => _mutate((txn, store) async {
        if (store.items.any(
          (item) => item.isTrackedSubject && item.projectId == id,
        )) {
          return false;
        }
        final before = store.projects.length;
        store.projects.removeWhere((project) => project.id == id);
        return before != store.projects.length;
      });

  @override
  Future<List<YadNegarCategory>> listCategories() => _read((txn) async {
        final store = await _readStore(txn);
        store.categories.sort((a, b) => a.title.compareTo(b.title));
        return List<YadNegarCategory>.unmodifiable(store.categories);
      });

  @override
  Future<List<YadNegarTag>> listTags() => _read((txn) async {
        final store = await _readStore(txn);
        store.tags.sort((a, b) => a.title.compareTo(b.title));
        return List<YadNegarTag>.unmodifiable(store.tags);
      });

  @override
  Future<YadNegarCategory?> findCategoryById(String id) => _read((txn) async {
        final rows = await txn.query(
          'categories',
          where: 'id = ?',
          whereArgs: <Object?>[id],
          limit: 1,
        );
        if (rows.isEmpty) return null;
        final row = rows.single;
        return YadNegarCategory(
          id: row['id']! as String,
          title: row['title']! as String,
          colorValue: row['color_value']! as int,
        );
      });

  @override
  Future<YadNegarTag?> findTagById(String id) => _read((txn) async {
        final rows = await txn.query(
          'tags',
          where: 'id = ?',
          whereArgs: <Object?>[id],
          limit: 1,
        );
        if (rows.isEmpty) return null;
        final row = rows.single;
        return YadNegarTag(
          id: row['id']! as String,
          title: row['title']! as String,
          colorValue: row['color_value']! as int,
        );
      });

  @override
  Future<void> upsertCategory(YadNegarCategory category) =>
      _mutate((txn, store) async {
        final index = store.categories.indexWhere((c) => c.id == category.id);
        if (index < 0) {
          store.categories.add(category);
        } else {
          store.categories[index] = category;
        }
      });

  @override
  Future<void> upsertTag(YadNegarTag tag) => _mutate((txn, store) async {
        final index = store.tags.indexWhere((t) => t.id == tag.id);
        if (index < 0) {
          store.tags.add(tag);
        } else {
          store.tags[index] = tag;
        }
      });

  @override
  Future<bool> deleteCategoryById(String id) => _mutate((txn, store) async {
        if (store.items.any(
          (item) => item.isTrackedSubject && item.categoryId == id,
        )) {
          return false;
        }
        final before = store.categories.length;
        store.categories.removeWhere((category) => category.id == id);
        return before != store.categories.length;
      });

  @override
  Future<bool> deleteTagById(String id) => _mutate((txn, store) async {
        if (store.items.any(
          (item) => item.isTrackedSubject && item.tagIds.contains(id),
        )) {
          return false;
        }
        final before = store.tags.length;
        store.tags.removeWhere((tag) => tag.id == id);
        return before != store.tags.length;
      });

  /// A consistent export is read from the committed SQLite transaction state.
  /// JSON is an interchange envelope only; it is never reopened as live storage.
  @override
  Future<List<int>> readValidatedSnapshotBytes() => _read((txn) async {
        final store = await _readStore(txn);
        _validateStore(store);
        final payload = <String, Object?>{
          'schemaVersion': JsonFileTimelineRepository.schemaVersion,
          'projects': store.projects
              .map(
                (p) => <String, Object?>{
                  'id': p.id,
                  'title': p.title,
                  'colorValue': p.colorValue,
                },
              )
              .toList(),
          'categories': store.categories
              .map(
                (c) => <String, Object?>{
                  'id': c.id,
                  'title': c.title,
                  'colorValue': c.colorValue,
                },
              )
              .toList(),
          'tags': store.tags
              .map(
                (t) => <String, Object?>{
                  'id': t.id,
                  'title': t.title,
                  'colorValue': t.colorValue,
                },
              )
              .toList(),
          'items': store.items.map(_itemToJson).toList(),
        };
        return utf8.encode(const JsonEncoder.withIndent('  ').convert(payload));
      });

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
        'nextActionAt':
            _dateToStorage(item.nextActionAt, item.nextActionAtHasTime),
        'nextActionAtHasTime': item.nextActionAtHasTime,
        'createdAt': item.createdAt.toIso8601String(),
        'parentId': item.parentId,
        'occurredAt': _dateToStorage(item.occurredAt, item.occurredAtHasTime),
        'occurredAtHasTime': item.occurredAtHasTime,
        'reminderAt': _dateToStorage(item.reminderAt, item.reminderAtHasTime),
        'reminderAtHasTime': item.reminderAtHasTime,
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
            _dateToStorage(item.scheduledAt, item.scheduledAtHasTime),
        'scheduledAtHasTime': item.scheduledAtHasTime,
        'actualTakenAt': item.actualTakenAt?.toIso8601String(),
        'medicationScheduleSourceId': item.medicationScheduleSourceId,
        'medicationNotificationsEnabled':
            item.medicationNotificationsEnabled ?? item.reminderAt != null,
        'followUpStatus': item.isFollowUp
            ? item.followUpStatus.name
            : TimelineFollowUpStatus.open.name,
        'archivedAt': item.archivedAt?.toIso8601String(),
      };

  @override
  Future<void> restoreValidatedSnapshotBytes(List<int> bytes) async {
    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'yadnegar-sqlite-restore-',
    );
    try {
      final temporaryFile = File(
        '${temporaryDirectory.path}${Platform.pathSeparator}timeline.json',
      );
      await temporaryFile.writeAsBytes(bytes, flush: true);
      final validator = JsonFileTimelineRepository(temporaryFile);
      final imported = _Store(
        items: await validator.listNewestFirst(),
        projects: await validator.listProjects(),
        categories: await validator.listCategories(),
        tags: await validator.listTags(),
      );
      _validateStore(imported);
      final database = await _database;
      await database.transaction((txn) async {
        await _writeStore(txn, imported);
        final verified = await _readStore(txn);
        _verifyMigration(imported, verified);
      }, exclusive: true);
      _notifyStorageChanged();
    } finally {
      await temporaryDirectory.delete(recursive: true);
    }
  }

  void _notifyStorageChanged() {
    final callback = onStorageChanged;
    if (callback == null) return;
    unawaited(
      Future<void>.delayed(Duration.zero, () {
        try {
          callback();
        } catch (_) {}
      }),
    );
  }
}

class _Store {
  _Store({
    required this.items,
    required this.projects,
    required this.categories,
    required this.tags,
  });

  factory _Store.empty() => _Store(
        items: <TimelineItem>[],
        projects: <YadNegarProject>[],
        categories: <YadNegarCategory>[],
        tags: <YadNegarTag>[],
      );

  final List<TimelineItem> items;
  final List<YadNegarProject> projects;
  final List<YadNegarCategory> categories;
  final List<YadNegarTag> tags;

  _Store copy() => _Store(
        items: List<TimelineItem>.of(items),
        projects: List<YadNegarProject>.of(projects),
        categories: List<YadNegarCategory>.of(categories),
        tags: List<YadNegarTag>.of(tags),
      );
}

class _MutationResult<T> {
  const _MutationResult(this.value, this.changed);

  final T value;
  final bool changed;
}
Formatted 1 file (1 changed) in 0.32 seconds.
