import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

class SimpleEntry {
  const SimpleEntry({
    required this.id,
    required this.text,
    required this.occurredAt,
    required this.createdAt,
  });

  final String id;
  final String text;
  final DateTime occurredAt;
  final DateTime createdAt;

  factory SimpleEntry.fromJson(Map<String, dynamic> json) => SimpleEntry(
        id: json['id'] as String,
        text: json['text'] as String,
        occurredAt: DateTime.parse(json['occurredAt'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'text': text,
        'occurredAt': occurredAt.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };
}

class SimpleEvent {
  const SimpleEvent({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.entries = const <SimpleEntry>[],
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<SimpleEntry> entries;

  factory SimpleEvent.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'];
    if (rawEntries is! List) {
      throw const FormatException('Simple event entries must be a list.');
    }
    return SimpleEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      entries: rawEntries
          .map((value) => SimpleEntry.fromJson(value as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'entries': entries.map((entry) => entry.toJson()).toList(),
      };

  SimpleEvent copyWith({
    String? title,
    DateTime? updatedAt,
    List<SimpleEntry>? entries,
  }) =>
      SimpleEvent(
        id: id,
        title: title ?? this.title,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        entries: entries ?? this.entries,
      );
}

class SimpleEntryDraft {
  const SimpleEntryDraft({required this.text, required this.occurredAt});

  final String text;
  final DateTime occurredAt;
}

abstract interface class SimpleEventStore {
  Future<String> createBackup();
  Future<void> restoreBackup(String backupJson);
  Future<List<SimpleEvent>> listEvents();
  Future<SimpleEvent?> getEvent(String eventId);
  Future<SimpleEvent> addEvent(String title);
  Future<void> renameEvent(String eventId, String title);
  Future<void> deleteEvent(String eventId);
  Future<void> addEntry(String eventId, SimpleEntryDraft draft);
  Future<void> updateEntry(
    String eventId,
    String entryId,
    SimpleEntryDraft draft,
  );
  Future<void> deleteEntry(String eventId, String entryId);
}

/// A file-backed store used only by the separately installed YadNegar Simple app.
/// Android gives the full and Simple application IDs different private directories.
class SimpleEventRepository implements SimpleEventStore {
  SimpleEventRepository(this.file);

  final File file;
  Future<void> _tail = Future<void>.value();
  final Random _random = Random.secure();

  Future<T> _serialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  @override
  Future<List<SimpleEvent>> listEvents() => _serialized(() async {
        final events = await _read();
        events.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        return List<SimpleEvent>.unmodifiable(events);
      });

  @override
  Future<SimpleEvent?> getEvent(String eventId) => _serialized(() async {
        for (final event in await _read()) {
          if (event.id == eventId) return event;
        }
        return null;
      });

  @override
  Future<SimpleEvent> addEvent(String title) {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'must not be empty');
    }
    return _serialized(() async {
        final now = DateTime.now();
        final event = SimpleEvent(
          id: _newId(),
          title: title.trim(),
          createdAt: now,
          updatedAt: now,
        );
        final events = await _read();
        events.add(event);
        await _write(events);
        return event;
      });
  }

  @override
  Future<void> renameEvent(String eventId, String title) {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'must not be empty');
    }
    return _serialized(() async {
        final events = await _read();
        final index = events.indexWhere((event) => event.id == eventId);
        if (index < 0) throw StateError('Event not found.');
        events[index] = events[index].copyWith(
          title: title.trim(),
          updatedAt: DateTime.now(),
        );
        await _write(events);
      });
  }

  @override
  Future<void> deleteEvent(String eventId) => _serialized(() async {
        final events = await _read();
        events.removeWhere((event) => event.id == eventId);
        await _write(events);
      });

  @override
  Future<void> addEntry(String eventId, SimpleEntryDraft draft) {
    if (draft.text.trim().isEmpty) {
      throw ArgumentError.value(draft.text, 'text', 'must not be empty');
    }
    return _serialized(() async {
        final events = await _read();
        final index = events.indexWhere((event) => event.id == eventId);
        if (index < 0) throw StateError('Event not found.');
        final now = DateTime.now();
        final entry = SimpleEntry(
          id: _newId(),
          text: draft.text.trim(),
          occurredAt: draft.occurredAt,
          createdAt: now,
        );
        final current = events[index];
        events[index] = current.copyWith(
          updatedAt: now,
          entries: <SimpleEntry>[...current.entries, entry],
        );
        await _write(events);
      });
  }

  @override
  Future<void> updateEntry(
    String eventId,
    String entryId,
    SimpleEntryDraft draft,
  ) {
    if (draft.text.trim().isEmpty) {
      throw ArgumentError.value(draft.text, 'text', 'must not be empty');
    }
    return _serialized(() async {
        final events = await _read();
        final eventIndex = events.indexWhere((event) => event.id == eventId);
        if (eventIndex < 0) throw StateError('Event not found.');
        final event = events[eventIndex];
        final entryIndex =
            event.entries.indexWhere((entry) => entry.id == entryId);
        if (entryIndex < 0) throw StateError('Entry not found.');
        final oldEntry = event.entries[entryIndex];
        final updated = SimpleEntry(
          id: oldEntry.id,
          text: draft.text.trim(),
          occurredAt: draft.occurredAt,
          createdAt: oldEntry.createdAt,
        );
        final entries = event.entries.toList();
        entries[entryIndex] = updated;
        events[eventIndex] = event.copyWith(
          updatedAt: DateTime.now(),
          entries: entries,
        );
        await _write(events);
      });
  }

  @override
  Future<String> createBackup() => _serialized(() async {
        final events = await _read();
        _validateEvents(events);
        return jsonEncode(<String, Object?>{
          'format': 'yadnegar-simple-backup',
          'formatVersion': 1,
          'createdAt': DateTime.now().toIso8601String(),
          'data': <String, Object?>{
            'schemaVersion': 1,
            'events': events.map((event) => event.toJson()).toList(),
          },
        });
      });

  @override
  Future<void> restoreBackup(String backupJson) => _serialized(() async {
        final events = _decodeBackupEvents(backupJson);
        final originalBytes = await file.exists() ? await file.readAsBytes() : null;
        final temporary = File('${file.path}.tmp');
        try {
          await _write(events);
        } catch (_) {
          // A failed restore must never leave the user's previous data replaced.
          if (originalBytes != null) {
            await file.parent.create(recursive: true);
            await file.writeAsBytes(originalBytes, flush: true);
          } else if (await file.exists()) {
            await file.delete();
          }
          if (await temporary.exists()) await temporary.delete();
          rethrow;
        }
      });

  List<SimpleEvent> _decodeBackupEvents(String contents) {
    final decoded = jsonDecode(contents);
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'yadnegar-simple-backup' ||
        decoded['formatVersion'] != 1) {
      throw const FormatException('Unsupported YadNegar Simple backup.');
    }
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('YadNegar Simple backup data is invalid.');
    }
    final events = _decodeEvents(jsonEncode(data));
    _validateEvents(events);
    return events;
  }

  void _validateEvents(List<SimpleEvent> events) {
    final eventIds = <String>{};
    for (final event in events) {
      if (event.id.trim().isEmpty ||
          event.title.trim().isEmpty ||
          !eventIds.add(event.id)) {
        throw const FormatException('YadNegar Simple backup has invalid or duplicate Events.');
      }
      final entryIds = <String>{};
      for (final entry in event.entries) {
        if (entry.id.trim().isEmpty ||
            entry.text.trim().isEmpty ||
            !entryIds.add(entry.id)) {
          throw const FormatException('YadNegar Simple backup has invalid or duplicate Entries.');
        }
      }
    }
  }

  @override
  Future<void> deleteEntry(String eventId, String entryId) =>
      _serialized(() async {
        final events = await _read();
        final eventIndex = events.indexWhere((event) => event.id == eventId);
        if (eventIndex < 0) throw StateError('Event not found.');
        final event = events[eventIndex];
        final entries =
            event.entries.where((entry) => entry.id != entryId).toList();
        events[eventIndex] = event.copyWith(
          updatedAt: DateTime.now(),
          entries: entries,
        );
        await _write(events);
      });

  Future<List<SimpleEvent>> _read() async {
    if (!await file.exists()) {
      // A process may stop after the flushed temporary file is written but
      // before it is renamed to the canonical data file. Recover that first
      // successful write instead of silently treating the store as empty.
      final temporary = File('${file.path}.tmp');
      if (!await temporary.exists()) return <SimpleEvent>[];

      final recovered = _decodeEvents(await temporary.readAsString());
      await file.parent.create(recursive: true);
      await temporary.rename(file.path);
      return recovered;
    }

    // When the canonical file exists it always wins. A stale or incomplete
    // temporary file must never replace a known-good data file.
    return _decodeEvents(await file.readAsString());
  }

  List<SimpleEvent> _decodeEvents(String contents) {
    final decoded = jsonDecode(contents);
    if (decoded is! Map<String, dynamic> || decoded['schemaVersion'] != 1) {
      throw const FormatException('Unsupported YadNegar Simple data file.');
    }
    final rawEvents = decoded['events'];
    if (rawEvents is! List) {
      throw const FormatException('YadNegar Simple events must be a list.');
    }
    return rawEvents
        .map((value) => SimpleEvent.fromJson(value as Map<String, dynamic>))
        .toList();
  }

  Future<void> _write(List<SimpleEvent> events) async {
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    final json = jsonEncode(<String, Object?>{
      'schemaVersion': 1,
      'events': events.map((event) => event.toJson()).toList(),
    });
    await temporary.writeAsString(json, flush: true);
    await temporary.rename(file.path);
  }

  String _newId() {
    final time = DateTime.now().toUtc().microsecondsSinceEpoch;
    final random = _random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0');
    return '$time-$random';
  }
}
