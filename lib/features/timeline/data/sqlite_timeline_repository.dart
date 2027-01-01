import 'dart:async';
import 'dart:io';

import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common/sqlite_api.dart';
import 'package:yadnegar/features/timeline/domain/project_repository.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_checklist_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_subject_occurrence.dart';
import 'package:yadnegar/features/timeline/domain/timeline_storage_exceptions.dart';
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
        ChecklistTimelineRepository,
        SubjectOccurrenceTimelineRepository,
        AtomicTimelineItemRepository,
        AtomicTimelinePairRepository,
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
    DatabaseFactory? databaseFactory,
  }) : _databaseFactory = databaseFactory ?? sqflite.databaseFactory;

  final String databasePath;
  final DatabaseFactory _databaseFactory;

  Future<Database>? _opening;
  void Function()? onStorageChanged;

  static const int databaseVersion = 12;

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
        onUpgrade: _upgradeSchema,
      ),
    );
    return database;
  }

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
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
    if (oldVersion < 7) {
      await db.execute('DROP TABLE IF EXISTS metadata');
    }
    if (oldVersion < 8) {
      await db.execute('''
        ALTER TABLE timeline_items
        ADD COLUMN entry_kind TEXT NOT NULL DEFAULT 'followUp'
        CHECK(entry_kind IN (
          'followUp', 'call', 'meeting', 'visit', 'sendDocuments',
          'receiveDocuments', 'payment', 'note', 'other'
        ))
      ''');
      await db.execute('''
        UPDATE timeline_items
        SET entry_kind = CASE
          WHEN type = 'call' THEN 'call'
          WHEN type = 'event' THEN 'meeting'
          WHEN type = 'note' THEN 'note'
          WHEN type = 'idea' THEN 'other'
          ELSE 'followUp'
        END
      ''');
    }
    if (oldVersion < 9) {
      await db.execute('''
        ALTER TABLE timeline_items
        ADD COLUMN reminder_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(reminder_enabled IN (0, 1))
      ''');
      await db.execute('''
        UPDATE timeline_items
        SET reminder_enabled = CASE
          WHEN reminder_at IS NULL THEN 0
          ELSE 1
        END
      ''');
    }
    if (oldVersion < 10 && newVersion >= 10) {
      await _createChecklistSchema(db);
    }
    if (oldVersion < 11 && newVersion >= 11) {
      await _migrateLegacyRootReminders(db);
    }
    if (oldVersion < 12 && newVersion >= 12) {
      await _createSubjectOccurrenceSchema(db);
    }
  }

  /// Moves every non-medication root reminder into one durable child reminder.
  ///
  /// The child ID is deterministic, so the migration is idempotent. The insert
  /// and root-field clearing run inside SQLite's upgrade transaction; a key
  /// collision or constraint failure aborts the upgrade before legacy data is
  /// cleared. Medication roots are intentionally excluded.
  Future<void> _migrateLegacyRootReminders(DatabaseExecutor db) async {
    await db.execute('''
      INSERT INTO timeline_items (
        id,
        type,
        entry_kind,
        text,
        created_at,
        parent_id,
        time_zone_id,
        reminder_at,
        reminder_at_has_time,
        reminder_enabled,
        reminder_recurrence,
        reminder_kind,
        follow_up_status
      )
      SELECT
        '__legacy-root-reminder__:' || root.id,
        'activity',
        'other',
        'یادآور',
        root.created_at,
        root.id,
        root.time_zone_id,
        root.reminder_at,
        root.reminder_at_has_time,
        root.reminder_enabled,
        root.reminder_recurrence,
        'general',
        'open'
      FROM timeline_items AS root
      WHERE root.parent_id IS NULL
        AND root.reminder_at IS NOT NULL
        AND COALESCE(root.subject_type, '') <> 'medicationReminder'
    ''');
    await db.execute('''
      UPDATE timeline_items
      SET reminder_at = NULL,
          reminder_at_has_time = 1,
          reminder_enabled = 0,
          reminder_recurrence = 'none'
      WHERE parent_id IS NULL
        AND reminder_at IS NOT NULL
        AND COALESCE(subject_type, '') <> 'medicationReminder'
    ''');
  }

  Future<void> close() async {
    final database = _databaseValue;
    _databaseValue = null;
    _opening = null;
    if (database != null) await database.close();
  }

  Future<void> _createSchema(DatabaseExecutor db) async {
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
        entry_kind TEXT NOT NULL DEFAULT 'followUp'
          CHECK(entry_kind IN (
            'followUp', 'call', 'meeting', 'visit', 'sendDocuments',
            'receiveDocuments', 'payment', 'note', 'other'
          )),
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
        reminder_enabled INTEGER NOT NULL DEFAULT 1 CHECK(reminder_enabled IN (0,1)),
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
    await _createChecklistSchema(db);
    await _createSubjectOccurrenceSchema(db);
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

  Future<void> _createChecklistSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS timeline_checklist_items (
        id TEXT PRIMARY KEY NOT NULL CHECK(length(id) > 0),
        subject_id TEXT NOT NULL
          REFERENCES timeline_items(id) ON DELETE CASCADE,
        text TEXT NOT NULL CHECK(length(trim(text)) > 0),
        position INTEGER NOT NULL CHECK(position >= 0),
        created_at TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0
          CHECK(is_completed IN (0, 1)),
        completed_at TEXT,
        CHECK(
          (is_completed = 0 AND completed_at IS NULL) OR
          (is_completed = 1 AND completed_at IS NOT NULL)
        )
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_checklist_subject_position '
      'ON timeline_checklist_items(subject_id, position)',
    );
  }

  Future<void> _createSubjectOccurrenceSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS timeline_subject_occurrences (
        id TEXT PRIMARY KEY NOT NULL CHECK(length(id) > 0),
        subject_id TEXT NOT NULL REFERENCES timeline_items(id) ON DELETE CASCADE,
        slot_key TEXT NOT NULL CHECK(length(trim(slot_key)) > 0),
        template_version INTEGER NOT NULL CHECK(template_version > 0),
        scheduled_at TEXT NOT NULL,
        scheduled_at_has_time INTEGER NOT NULL DEFAULT 1
          CHECK(scheduled_at_has_time IN (0, 1)),
        time_zone_id TEXT,
        status TEXT NOT NULL CHECK(status IN (
          'pending', 'inProgress', 'completed', 'missed', 'skipped', 'cancelled'
        )),
        started_at TEXT,
        completed_at TEXT,
        missed_at TEXT,
        cancelled_at TEXT,
        created_at TEXT NOT NULL,
        UNIQUE(subject_id, slot_key)
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_subject_occurrences_subject_schedule '
      'ON timeline_subject_occurrences(subject_id, scheduled_at, id)',
    );
  }

  bool _sameOccurrence(
    TimelineSubjectOccurrence a,
    TimelineSubjectOccurrence b,
  ) =>
      a.id == b.id &&
      a.subjectId == b.subjectId &&
      a.slotKey == b.slotKey &&
      a.templateVersion == b.templateVersion &&
      a.scheduledAt == b.scheduledAt &&
      a.scheduledAtHasTime == b.scheduledAtHasTime &&
      a.timeZoneId == b.timeZoneId &&
      a.status == b.status &&
      a.startedAt == b.startedAt &&
      a.completedAt == b.completedAt &&
      a.missedAt == b.missedAt &&
      a.cancelledAt == b.cancelledAt &&
      a.createdAt == b.createdAt;

  /// A recurrence slot is immutable once materialized. Idempotent retries may
  /// supply a different generated row ID or creation timestamp, but they must
  /// not silently reuse the slot for a different scheduled instant, timezone,
  /// or captured template version.
  bool _sameOccurrenceSlot(
    TimelineSubjectOccurrence existing,
    TimelineSubjectOccurrence candidate,
  ) =>
      existing.subjectId == candidate.subjectId &&
      existing.slotKey == candidate.slotKey &&
      existing.templateVersion == candidate.templateVersion &&
      existing.scheduledAt == candidate.scheduledAt &&
      existing.scheduledAtHasTime == candidate.scheduledAtHasTime &&
      existing.timeZoneId == candidate.timeZoneId;

  TimelineSubjectOccurrence _normalizeOccurrenceInstants(
    TimelineSubjectOccurrence occurrence,
  ) =>
      TimelineSubjectOccurrence(
        id: occurrence.id,
        subjectId: occurrence.subjectId,
        slotKey: occurrence.slotKey,
        templateVersion: occurrence.templateVersion,
        scheduledAt: occurrence.scheduledAt,
        scheduledAtHasTime: occurrence.scheduledAtHasTime,
        timeZoneId: occurrence.timeZoneId,
        status: occurrence.status,
        startedAt: occurrence.startedAt?.toUtc(),
        completedAt: occurrence.completedAt?.toUtc(),
        missedAt: occurrence.missedAt?.toUtc(),
        cancelledAt: occurrence.cancelledAt?.toUtc(),
        createdAt: occurrence.createdAt.toUtc(),
      );

  Map<String, Object?> _occurrenceToRow(
    TimelineSubjectOccurrence occurrence,
  ) =>
      <String, Object?>{
        'id': occurrence.id,
        'subject_id': occurrence.subjectId,
        'slot_key': occurrence.slotKey,
        'template_version': occurrence.templateVersion,
        'scheduled_at': _dateToStorage(
          occurrence.scheduledAt,
          occurrence.scheduledAtHasTime,
        ),
        'scheduled_at_has_time': occurrence.scheduledAtHasTime ? 1 : 0,
        'time_zone_id': occurrence.timeZoneId,
        'status': occurrence.status.name,
        'started_at': occurrence.startedAt?.toUtc().toIso8601String(),
        'completed_at': occurrence.completedAt?.toUtc().toIso8601String(),
        'missed_at': occurrence.missedAt?.toUtc().toIso8601String(),
        'cancelled_at': occurrence.cancelledAt?.toUtc().toIso8601String(),
        'created_at': occurrence.createdAt.toUtc().toIso8601String(),
      };

  TimelineSubjectOccurrence _occurrenceFromRow(Map<String, Object?> row) =>
      TimelineSubjectOccurrence(
        id: row['id']! as String,
        subjectId: row['subject_id']! as String,
        slotKey: row['slot_key']! as String,
        templateVersion: row['template_version']! as int,
        scheduledAt: DateTime.parse(row['scheduled_at']! as String),
        scheduledAtHasTime: _asBool(row['scheduled_at_has_time']),
        timeZoneId: row['time_zone_id'] as String?,
        status: TimelineSubjectOccurrenceStatus.values.firstWhere(
          (value) => value.name == row['status'],
          orElse: () => throw FormatException(
            'Unknown occurrence status: ${row['status']}',
          ),
        ),
        startedAt: _parseDate(row['started_at'])?.toUtc(),
        completedAt: _parseDate(row['completed_at'])?.toUtc(),
        missedAt: _parseDate(row['missed_at'])?.toUtc(),
        cancelledAt: _parseDate(row['cancelled_at'])?.toUtc(),
        createdAt: DateTime.parse(row['created_at']! as String).toUtc(),
      );

  bool _sameChecklistItem(
    TimelineChecklistItem a,
    TimelineChecklistItem b,
  ) =>
      a.id == b.id &&
      a.subjectId == b.subjectId &&
      a.text == b.text &&
      a.position == b.position &&
      a.createdAt == b.createdAt &&
      a.isCompleted == b.isCompleted &&
      a.completedAt == b.completedAt;

  Map<String, Object?> _checklistItemToRow(TimelineChecklistItem item) =>
      <String, Object?>{
        'id': item.id,
        'subject_id': item.subjectId,
        'text': item.text,
        'position': item.position,
        'created_at': item.createdAt.toIso8601String(),
        'is_completed': item.isCompleted ? 1 : 0,
        'completed_at': item.completedAt?.toIso8601String(),
      };

  TimelineChecklistItem _checklistItemFromRow(Map<String, Object?> row) =>
      TimelineChecklistItem(
        id: row['id']! as String,
        subjectId: row['subject_id']! as String,
        text: row['text']! as String,
        position: row['position']! as int,
        createdAt: DateTime.parse(row['created_at']! as String),
        isCompleted: _asBool(row['is_completed']),
        completedAt: _parseDate(row['completed_at']),
      );

  bool _sameItem(TimelineItem a, TimelineItem b) {
    return a.id == b.id &&
        a.type == b.type &&
        a.effectiveEntryKind == b.effectiveEntryKind &&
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
        a.reminderEnabled == b.reminderEnabled &&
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

  void _verifyRestoredStore(_Store expected, _Store actual) {
    bool sameNamed<T>(
      List<T> left,
      List<T> right,
      String Function(T) id,
      bool Function(T, T) same,
    ) {
      final values = <String, T>{for (final value in right) id(value): value};
      return left.every((value) {
        final other = values[id(value)];
        return other != null && same(value, other);
      });
    }

    if (expected.items.length != actual.items.length ||
        expected.occurrences.length != actual.occurrences.length ||
        expected.checklistItems.length != actual.checklistItems.length ||
        expected.projects.length != actual.projects.length ||
        expected.categories.length != actual.categories.length ||
        expected.tags.length != actual.tags.length) {
      throw const FormatException(
          'SQLite restore verification failed: entity counts differ.');
    }
    final actualItems = <String, TimelineItem>{
      for (final item in actual.items) item.id: item,
    };
    for (final item in expected.items) {
      final restored = actualItems[item.id];
      if (restored == null || !_sameItem(item, restored)) {
        throw FormatException(
            'SQLite restore verification failed for item ${item.id}.');
      }
    }
    if (!sameNamed<TimelineSubjectOccurrence>(
      expected.occurrences,
      actual.occurrences,
      (value) => value.id,
      _sameOccurrence,
    )) {
      throw const FormatException(
        'SQLite restore verification failed: subject occurrences differ.',
      );
    }

    if (!sameNamed<YadNegarProject>(
          expected.projects,
          actual.projects,
          (value) => value.id,
          (a, b) => a.title == b.title && a.colorValue == b.colorValue,
        ) ||
        !sameNamed<YadNegarCategory>(
          expected.categories,
          actual.categories,
          (value) => value.id,
          (a, b) => a.title == b.title && a.colorValue == b.colorValue,
        ) ||
        !sameNamed<YadNegarTag>(
          expected.tags,
          actual.tags,
          (value) => value.id,
          (a, b) => a.title == b.title && a.colorValue == b.colorValue,
        ) ||
        !sameNamed<TimelineChecklistItem>(
          expected.checklistItems,
          actual.checklistItems,
          (value) => value.id,
          _sameChecklistItem,
        )) {
      throw const FormatException(
          'SQLite restore verification failed: lookup records differ.');
    }
  }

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
    final beforeOccurrences = <String, TimelineSubjectOccurrence>{
      for (final value in before.occurrences) value.id: value,
    };
    final afterOccurrences = <String, TimelineSubjectOccurrence>{
      for (final value in after.occurrences) value.id: value,
    };
    final beforeChecklistItems = <String, TimelineChecklistItem>{
      for (final value in before.checklistItems) value.id: value,
    };
    final afterChecklistItems = <String, TimelineChecklistItem>{
      for (final value in after.checklistItems) value.id: value,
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

    // Occurrences are persisted in the same transaction as their root subject.
    for (final occurrence in after.occurrences) {
      final previous = beforeOccurrences[occurrence.id];
      if (previous == null) {
        await db.insert(
          'timeline_subject_occurrences',
          _occurrenceToRow(occurrence),
        );
        changed = true;
      } else if (!_sameOccurrence(previous, occurrence)) {
        await db.update(
          'timeline_subject_occurrences',
          _occurrenceToRow(occurrence),
          where: 'id = ?',
          whereArgs: <Object?>[occurrence.id],
        );
        changed = true;
      }
    }
    for (final previous in before.occurrences) {
      if (!afterOccurrences.containsKey(previous.id)) {
        await db.delete(
          'timeline_subject_occurrences',
          where: 'id = ?',
          whereArgs: <Object?>[previous.id],
        );
        changed = true;
      }
    }

    // Checklist rows are persisted in the same transaction as their root
    // subjects. Upsert rows before deleting removed rows or their parents.
    for (final item in after.checklistItems) {
      final previous = beforeChecklistItems[item.id];
      if (previous == null) {
        await db.insert('timeline_checklist_items', _checklistItemToRow(item));
        changed = true;
      } else if (!_sameChecklistItem(previous, item)) {
        await db.update(
          'timeline_checklist_items',
          _checklistItemToRow(item),
          where: 'id = ?',
          whereArgs: <Object?>[item.id],
        );
        changed = true;
      }
    }
    for (final previous in before.checklistItems) {
      if (!afterChecklistItems.containsKey(previous.id)) {
        await db.delete(
          'timeline_checklist_items',
          where: 'id = ?',
          whereArgs: <Object?>[previous.id],
        );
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
    final occurrences = (await db.query(
      'timeline_subject_occurrences',
      orderBy: 'subject_id, scheduled_at, id',
    ))
        .map(_occurrenceFromRow)
        .toList();
    final checklistItems = (await db.query(
      'timeline_checklist_items',
      orderBy: 'subject_id, position, created_at, id',
    ))
        .map(_checklistItemFromRow)
        .toList();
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
      occurrences: occurrences,
      checklistItems: checklistItems,
      projects: projects,
      categories: categories,
      tags: tags,
    );
  }

  Future<void> _writeStore(DatabaseExecutor db, _Store store) async {
    await db.delete('timeline_checklist_items');
    await db.delete('timeline_subject_occurrences');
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
    for (final occurrence in store.occurrences) {
      await db.insert(
          'timeline_subject_occurrences', _occurrenceToRow(occurrence));
    }
    for (final checklistItem in store.checklistItems) {
      await db.insert(
        'timeline_checklist_items',
        _checklistItemToRow(checklistItem),
      );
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
        'entry_kind': item.effectiveEntryKind.name,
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
        'reminder_enabled': item.reminderEnabled ? 1 : 0,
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
      entryKind: _enumValue(
        TimelineEntryKind.values,
        row['entry_kind'],
        'timeline entry kind',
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
      reminderEnabled: _asBool(row['reminder_enabled']),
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
    final occurrenceIds = <String>{};
    final occurrenceSlots = <String>{};
    for (final occurrence in store.occurrences) {
      final subject = byId[occurrence.subjectId];
      final slotIdentity = '${occurrence.subjectId}::${occurrence.slotKey}';
      if (occurrence.id.trim().isEmpty ||
          !occurrenceIds.add(occurrence.id) ||
          occurrence.subjectId.trim().isEmpty ||
          occurrence.slotKey.trim().isEmpty ||
          !occurrenceSlots.add(slotIdentity) ||
          occurrence.templateVersion <= 0 ||
          subject == null ||
          !subject.isTrackedSubject ||
          !occurrence.createdAt.isUtc ||
          (occurrence.startedAt != null && !occurrence.startedAt!.isUtc) ||
          (occurrence.completedAt != null && !occurrence.completedAt!.isUtc) ||
          (occurrence.missedAt != null && !occurrence.missedAt!.isUtc) ||
          (occurrence.cancelledAt != null && !occurrence.cancelledAt!.isUtc) ||
          (occurrence.status == TimelineSubjectOccurrenceStatus.completed) !=
              (occurrence.completedAt != null) ||
          (occurrence.status == TimelineSubjectOccurrenceStatus.missed) !=
              (occurrence.missedAt != null) ||
          (occurrence.status == TimelineSubjectOccurrenceStatus.cancelled) !=
              (occurrence.cancelledAt != null)) {
        throw FormatException('Invalid subject occurrence: ${occurrence.id}');
      }
    }
    final checklistIds = <String>{};
    final checklistPositions = <String, Set<int>>{};
    for (final item in store.checklistItems) {
      final subject = byId[item.subjectId];
      final positions =
          checklistPositions.putIfAbsent(item.subjectId, () => <int>{});
      if (item.id.trim().isEmpty ||
          !checklistIds.add(item.id) ||
          item.text.trim().isEmpty ||
          item.text != item.text.trim() ||
          item.text.length > 500 ||
          !item.createdAt.isUtc ||
          (item.completedAt != null && !item.completedAt!.isUtc) ||
          item.position < 0 ||
          !positions.add(item.position) ||
          subject == null ||
          !subject.isTrackedSubject ||
          subject.parentId != null ||
          item.isCompleted != (item.completedAt != null)) {
        throw FormatException(
          'Invalid checklist item or subject relationship: ${item.id}',
        );
      }
    }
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
  Future<void> upsertPair(TimelineItem first, TimelineItem second) =>
      _mutate((txn, store) async {
        if (first.id == second.id) {
          throw ArgumentError('Timeline pair entries must have distinct IDs.');
        }
        final entries = <TimelineItem>[first, second];
        for (final item in entries) {
          if (!item.isFollowUp || item.parentId == null) {
            throw ArgumentError(
              'Atomic Timeline pairs must contain child entries.',
            );
          }
          if (store.items.any((candidate) => candidate.id == item.id)) {
            throw StateError('Timeline item "${item.id}" already exists.');
          }
          if (store.items.any((candidate) => candidate.parentId == item.id)) {
            throw TrackedSubjectCannotBecomeFollowUpException(item.id);
          }
          final parentExists = store.items.any(
            (candidate) =>
                candidate.id == item.parentId && candidate.isTrackedSubject,
          );
          if (!parentExists) {
            throw StateError(
                'Timeline parent "${item.parentId}" was not found.');
          }
        }
        if (first.parentId != second.parentId) {
          throw ArgumentError('Timeline pair entries must share one parent.');
        }
        for (final item in entries) {
          final persisted = _preserveExistingTimeZone(item, null);
          store.items.add(persisted);
          if (persisted.reminderKind == TimelineReminderKind.standard) {
            _synchronizeTerminalFollowUpArchive(
              store,
              persisted.parentId!,
            );
          }
        }
        _sortNewestFirst(store.items);
      });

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
        store.checklistItems.removeWhere(
          (item) => idsToDelete.contains(item.subjectId),
        );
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
  Future<TimelineSubjectOccurrence> materializeOccurrence(
    TimelineSubjectOccurrence occurrence,
  ) {
    final normalized = _normalizeOccurrenceInstants(occurrence);
    return _mutate((txn, store) async {
      final subject = store.items.where(
        (item) => item.id == occurrence.subjectId,
      );
      if (subject.isEmpty || !subject.single.isTrackedSubject) {
        throw ArgumentError.value(
          occurrence.subjectId,
          'occurrence.subjectId',
          'Occurrences must belong to an existing root subject.',
        );
      }
      final existingSlot = store.occurrences.where(
        (value) =>
            value.subjectId == occurrence.subjectId &&
            value.slotKey == occurrence.slotKey,
      );
      if (existingSlot.isNotEmpty) {
        final existing = existingSlot.single;
        if (!_sameOccurrenceSlot(existing, normalized)) {
          throw StateError(
            'Occurrence slot identity conflict for '
            '${occurrence.subjectId}/${occurrence.slotKey}.',
          );
        }
        return existing;
      }
      if (store.occurrences.any((value) => value.id == occurrence.id)) {
        throw StateError('Occurrence ID already exists: ${occurrence.id}');
      }
      store.occurrences.add(normalized);
      return normalized;
    });
  }

  @override
  Future<TimelineSubjectOccurrence?> findOccurrenceById(String id) =>
      _read((txn) async {
        final rows = await txn.query('timeline_subject_occurrences',
            where: 'id = ?', whereArgs: <Object?>[id], limit: 1);
        return rows.isEmpty ? null : _occurrenceFromRow(rows.single);
      });

  @override
  Future<List<TimelineSubjectOccurrence>> listOccurrences(String subjectId) =>
      _read((txn) async {
        final rows = await txn.query('timeline_subject_occurrences',
            where: 'subject_id = ?',
            whereArgs: <Object?>[subjectId],
            orderBy: 'scheduled_at, id');
        return List<TimelineSubjectOccurrence>.unmodifiable(
            rows.map(_occurrenceFromRow));
      });

  @override
  Future<TimelineSubjectOccurrence> updateOccurrence(
    TimelineSubjectOccurrence occurrence,
  ) {
    final normalized = _normalizeOccurrenceInstants(occurrence);
    return _mutate((txn, store) async {
      final index = store.occurrences.indexWhere(
        (value) => value.id == occurrence.id,
      );
      if (index < 0) {
        throw StateError('Occurrence was not found: ${occurrence.id}');
      }
      final previous = store.occurrences[index];
      if (previous.subjectId != normalized.subjectId ||
          previous.slotKey != normalized.slotKey ||
          previous.createdAt != normalized.createdAt ||
          previous.templateVersion != normalized.templateVersion) {
        throw const FormatException(
          'Occurrence updates cannot change immutable identity or snapshot version.',
        );
      }
      store.occurrences[index] = normalized;
      return normalized;
    });
  }

  @override
  Future<List<TimelineChecklistItem>> listChecklistItems(
    String subjectId,
  ) =>
      _read((txn) async {
        final store = await _readStore(txn);
        final items = store.checklistItems
            .where((item) => item.subjectId == subjectId)
            .toList()
          ..sort((left, right) {
            final position = left.position.compareTo(right.position);
            if (position != 0) return position;
            final created = left.createdAt.compareTo(right.createdAt);
            return created != 0 ? created : left.id.compareTo(right.id);
          });
        return List<TimelineChecklistItem>.unmodifiable(items);
      });

  @override
  @override
  Future<TimelineChecklistItem> createChecklistItem(
    TimelineChecklistItem item,
  ) =>
      _mutate((txn, store) async {
        final subjectIndex = store.items.indexWhere(
          (candidate) => candidate.id == item.subjectId,
        );
        if (subjectIndex < 0 || !store.items[subjectIndex].isTrackedSubject) {
          throw ArgumentError.value(
            item.subjectId,
            'item.subjectId',
            'Checklist rows must belong to an existing root subject.',
          );
        }
        if (store.items[subjectIndex].rootSubjectType ==
            TrackedSubjectType.medicationReminder) {
          throw ArgumentError.value(
            item.subjectId,
            'item.subjectId',
            'Medication subjects use their dedicated checklist lifecycle.',
          );
        }
        if (store.checklistItems.any((candidate) => candidate.id == item.id)) {
          throw StateError('Checklist item ID already exists: ${item.id}');
        }
        final nextPosition = store.checklistItems
                .where((candidate) => candidate.subjectId == item.subjectId)
                .fold<int>(
                  -1,
                  (current, candidate) => candidate.position > current
                      ? candidate.position
                      : current,
                ) +
            1;
        final inserted = item.copyWith(position: nextPosition);
        store.checklistItems.add(inserted);
        return inserted;
      });

  @override
  Future<TimelineChecklistItem> updateChecklistItem(
    TimelineChecklistItem item,
  ) =>
      _mutate((txn, store) async {
        final index = store.checklistItems.indexWhere(
          (candidate) => candidate.id == item.id,
        );
        if (index < 0) {
          throw StateError('Checklist item no longer exists: ${item.id}');
        }
        final previous = store.checklistItems[index];
        if (previous.subjectId != item.subjectId ||
            previous.createdAt != item.createdAt) {
          throw const FormatException(
            'Checklist updates cannot change identity, owner or creation time.',
          );
        }
        store.checklistItems[index] = item;
        return item;
      });

  @override
  Future<bool> setChecklistItemCompleted(
    String id, {
    required bool completed,
    DateTime? completedAt,
  }) =>
      _mutate((txn, store) async {
        final index = store.checklistItems.indexWhere(
          (item) => item.id == id,
        );
        if (index < 0) return false;
        final current = store.checklistItems[index];
        if (current.isCompleted == completed) return true;
        if (completed && completedAt == null) {
          throw ArgumentError.notNull('completedAt');
        }
        store.checklistItems[index] = current.copyWith(
          isCompleted: completed,
          completedAt: completed ? completedAt!.toUtc() : null,
          clearCompletedAt: !completed,
        );
        return true;
      });

  @override
  Future<bool> deleteChecklistItem(String id) => _mutate((txn, store) async {
        final before = store.checklistItems.length;
        store.checklistItems.removeWhere((item) => item.id == id);
        return store.checklistItems.length != before;
      });

  @override
  Future<void> reorderChecklistItems(
    String subjectId,
    List<String> orderedIds,
  ) =>
      _mutate((txn, store) async {
        final current = store.checklistItems
            .where((item) => item.subjectId == subjectId)
            .toList();
        final expectedIds = current.map((item) => item.id).toSet();
        final receivedIds = orderedIds.toSet();
        if (receivedIds.length != orderedIds.length ||
            receivedIds.length != expectedIds.length ||
            !receivedIds.containsAll(expectedIds)) {
          throw const FormatException(
            'Checklist reorder must contain every current item exactly once.',
          );
        }
        final byId = <String, TimelineChecklistItem>{
          for (final item in current) item.id: item,
        };
        for (var index = 0; index < orderedIds.length; index++) {
          final itemIndex = store.checklistItems.indexWhere(
            (item) => item.id == orderedIds[index],
          );
          store.checklistItems[itemIndex] =
              byId[orderedIds[index]]!.copyWith(position: index);
        }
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

  /// Creates a standalone SQLite backup from one consistent source transaction.
  /// The backup contains the normalized SQLite schema and rows, never JSON.
  @override
  Future<List<int>> readValidatedSnapshotBytes() async {
    final source = await _database;
    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'yadnegar-sqlite-backup-',
    );
    final snapshotPath =
        '${temporaryDirectory.path}${Platform.pathSeparator}yadnegar-backup.sqlite3';
    Database? snapshot;
    try {
      final store = await source.transaction((txn) async {
        final value = await _readStore(txn);
        _validateStore(value);
        return value;
      });
      snapshot = await _databaseFactory.openDatabase(
        snapshotPath,
        options: OpenDatabaseOptions(
          version: databaseVersion,
          onConfigure: (db) async {
            await db.execute('PRAGMA foreign_keys = ON');
            final journalRows = await db.rawQuery('PRAGMA journal_mode = WAL');
            if (journalRows.isEmpty ||
                journalRows.first.values.first.toString().toLowerCase() !=
                    'wal') {
              throw StateError('SQLite backup could not enable WAL mode.');
            }
            await db.execute('PRAGMA synchronous = FULL');
            final timeoutRows = await db.rawQuery('PRAGMA busy_timeout = 5000');
            if (timeoutRows.isEmpty ||
                timeoutRows.first.values.first.toString() != '5000') {
              throw StateError('SQLite backup could not set busy timeout.');
            }
          },
          onCreate: (db, version) async => _createSchema(db),
        ),
      );
      await snapshot.transaction((txn) async {
        await _writeStore(txn, store);
      }, exclusive: true);
      await snapshot.close();
      snapshot = null;
      final file = File(snapshotPath);
      final bytes = await file.readAsBytes();
      await _validateSqliteBackupFile(snapshotPath);
      return bytes;
    } finally {
      if (snapshot != null) await snapshot.close();
      if (await temporaryDirectory.exists()) {
        await temporaryDirectory.delete(recursive: true);
      }
    }
  }

  /// Validates a SQLite database backup and replaces domain rows atomically.
  /// A malformed, incompatible or relationally invalid file never mutates
  /// the currently open database.
  @override
  Future<void> restoreValidatedSnapshotBytes(List<int> bytes) async {
    if (bytes.length < 16 ||
        String.fromCharCodes(bytes.take(16)) != 'SQLite format 3\u0000') {
      throw const FormatException('Backup is not a SQLite database.');
    }
    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'yadnegar-sqlite-restore-',
    );
    final temporaryPath =
        '${temporaryDirectory.path}${Platform.pathSeparator}restore.sqlite3';
    Database? backup;
    try {
      await File(temporaryPath).writeAsBytes(bytes, flush: true);
      backup = await _databaseFactory.openDatabase(temporaryPath);
      final versionRows = await backup.rawQuery('PRAGMA user_version');
      final version =
          versionRows.isEmpty ? -1 : versionRows.single.values.single as int;
      if (version < 1 || version > databaseVersion) {
        throw UnsupportedTimelineStorageSchemaException(version);
      }
      if (version < databaseVersion) {
        await backup.close();
        backup = null;
        backup = await _databaseFactory.openDatabase(
          temporaryPath,
          options: OpenDatabaseOptions(
            version: databaseVersion,
            onConfigure: (db) async {
              await db.execute('PRAGMA foreign_keys = ON');
            },
            onUpgrade: _upgradeSchema,
          ),
        );
      }
      final upgradedVersionRows = await backup.rawQuery('PRAGMA user_version');
      final upgradedVersion = upgradedVersionRows.isEmpty
          ? -1
          : upgradedVersionRows.single.values.single as int;
      if (upgradedVersion != databaseVersion) {
        throw UnsupportedTimelineStorageSchemaException(upgradedVersion);
      }
      final integrityRows = await backup.rawQuery('PRAGMA integrity_check');
      if (integrityRows.length != 1 ||
          integrityRows.single.values.single != 'ok') {
        throw const FormatException('SQLite backup integrity check failed.');
      }
      final foreignKeyRows = await backup.rawQuery('PRAGMA foreign_key_check');
      if (foreignKeyRows.isNotEmpty) {
        throw const FormatException(
            'SQLite backup has foreign-key violations.');
      }
      final imported = await _readStore(backup);
      _validateStore(imported);
      await backup.close();
      backup = null;

      final database = await _database;
      await database.transaction((txn) async {
        await _writeStore(txn, imported);
        final verified = await _readStore(txn);
        _verifyRestoredStore(imported, verified);
      }, exclusive: true);
      _notifyStorageChanged();
    } on DatabaseException catch (error) {
      throw FormatException('Invalid SQLite backup: $error');
    } finally {
      if (backup != null) await backup.close();
      if (await temporaryDirectory.exists()) {
        await temporaryDirectory.delete(recursive: true);
      }
    }
  }

  Future<void> _validateSqliteBackupFile(String path) async {
    final database = await _databaseFactory.openDatabase(path);
    try {
      final versionRows = await database.rawQuery('PRAGMA user_version');
      final version =
          versionRows.isEmpty ? -1 : versionRows.single.values.single as int;
      if (version != databaseVersion) {
        throw UnsupportedTimelineStorageSchemaException(version);
      }
      final integrityRows = await database.rawQuery('PRAGMA integrity_check');
      if (integrityRows.length != 1 ||
          integrityRows.single.values.single != 'ok') {
        throw StateError('SQLite backup integrity check failed.');
      }
      final foreignKeyRows =
          await database.rawQuery('PRAGMA foreign_key_check');
      if (foreignKeyRows.isNotEmpty) {
        throw StateError('SQLite backup foreign-key check failed.');
      }
      _validateStore(await _readStore(database));
    } finally {
      await database.close();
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
    required this.occurrences,
    required this.checklistItems,
    required this.projects,
    required this.categories,
    required this.tags,
  });

  final List<TimelineItem> items;
  final List<TimelineSubjectOccurrence> occurrences;
  final List<TimelineChecklistItem> checklistItems;
  final List<YadNegarProject> projects;
  final List<YadNegarCategory> categories;
  final List<YadNegarTag> tags;

  _Store copy() => _Store(
        items: List<TimelineItem>.of(items),
        occurrences: List<TimelineSubjectOccurrence>.of(occurrences),
        checklistItems: List<TimelineChecklistItem>.of(checklistItems),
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
