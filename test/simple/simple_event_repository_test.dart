import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/simple/data/simple_event_repository.dart';

void main() {
  late Directory temporaryDirectory;
  late SimpleEventRepository repository;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp('yadnegar-simple-');
    repository = SimpleEventRepository(
      File('${temporaryDirectory.path}/simple_events.json'),
    );
  });

  tearDown(() async {
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test('Event and Entry survive repository recreation', () async {
    final event = await repository.addEvent('پیگیری قرارداد');
    final occurredAt = DateTime(2026, 12, 9, 14, 35);
    await repository.addEntry(
      event.id,
      SimpleEntryDraft(text: 'با واحد مالی تماس گرفتم', occurredAt: occurredAt),
    );

    final reopened = SimpleEventRepository(repository.file);
    final events = await reopened.listEvents();

    expect(events, hasLength(1));
    expect(events.single.title, 'پیگیری قرارداد');
    expect(events.single.entries, hasLength(1));
    expect(events.single.entries.single.text, 'با واحد مالی تماس گرفتم');
    expect(events.single.entries.single.occurredAt, occurredAt);
  });

  test('Entry remains attached to its owning Event', () async {
    final first = await repository.addEvent('کار اول');
    final second = await repository.addEvent('کار دوم');

    await repository.addEntry(
      first.id,
      SimpleEntryDraft(
        text: 'پیگیری اول',
        occurredAt: DateTime(2026, 12, 9, 8),
      ),
    );

    final events = await repository.listEvents();
    final firstReloaded = events.singleWhere((event) => event.id == first.id);
    final secondReloaded = events.singleWhere((event) => event.id == second.id);

    expect(firstReloaded.entries.map((entry) => entry.text), ['پیگیری اول']);
    expect(secondReloaded.entries, isEmpty);
  });

  test('Entry can be edited and deleted without losing its identity', () async {
    final event = await repository.addEvent('کار');
    await repository.addEntry(
      event.id,
      SimpleEntryDraft(
        text: 'متن اولیه',
        occurredAt: DateTime(2026, 12, 9, 9),
      ),
    );
    var loaded = (await repository.getEvent(event.id))!;
    final entryId = loaded.entries.single.id;

    await repository.updateEntry(
      event.id,
      entryId,
      SimpleEntryDraft(
        text: 'متن اصلاح‌شده',
        occurredAt: DateTime(2026, 12, 9, 10),
      ),
    );
    loaded = (await repository.getEvent(event.id))!;

    expect(loaded.entries.single.id, entryId);
    expect(loaded.entries.single.text, 'متن اصلاح‌شده');
    expect(loaded.entries.single.occurredAt, DateTime(2026, 12, 9, 10));

    await repository.deleteEntry(event.id, entryId);
    expect((await repository.getEvent(event.id))!.entries, isEmpty);
  });

  test('Concurrent writes do not lose Events or Entries', () async {
    final event = await repository.addEvent('کار هم‌زمان');
    await Future.wait([
      for (var index = 0; index < 12; index++)
        repository.addEntry(
          event.id,
          SimpleEntryDraft(
            text: 'پیگیری $index',
            occurredAt: DateTime(2026, 12, 9, 12, index),
          ),
        ),
    ]);

    final loaded = (await repository.getEvent(event.id))!;
    expect(loaded.entries, hasLength(12));
    expect(loaded.entries.map((entry) => entry.id).toSet(), hasLength(12));
  });


  test('Event can be renamed and deleted', () async {
    final event = await repository.addEvent('عنوان اولیه');
    await repository.renameEvent(event.id, 'عنوان تازه');

    expect((await repository.getEvent(event.id))!.title, 'عنوان تازه');

    await repository.deleteEvent(event.id);
    expect(await repository.getEvent(event.id), isNull);
    expect(await repository.listEvents(), isEmpty);
  });

  test('Empty Event and Entry text is rejected', () async {
    expect(() => repository.addEvent('   '), throwsArgumentError);
    final event = await repository.addEvent('کار معتبر');
    expect(
      () => repository.addEntry(
        event.id,
        SimpleEntryDraft(text: '  ', occurredAt: DateTime(2026, 12, 9)),
      ),
      throwsArgumentError,
    );
  });

  test('Recovers a valid orphaned temporary file when canonical data is absent', () async {
    const recoveredJson =
        '{"schemaVersion":1,"events":[{"id":"recovered-event","title":"کار بازیابی‌شده","createdAt":"2026-12-10T10:00:00.000Z","updatedAt":"2026-12-10T10:05:00.000Z","entries":[{"id":"recovered-entry","text":"پیگیری بازیابی‌شده","occurredAt":"2026-12-10T10:03:00.000Z","createdAt":"2026-12-10T10:04:00.000Z"}]}]}';
    final temporary = File('${repository.file.path}.tmp');
    await temporary.parent.create(recursive: true);
    await temporary.writeAsString(recoveredJson, flush: true);

    final events = await repository.listEvents();

    expect(events, hasLength(1));
    expect(events.single.id, 'recovered-event');
    expect(events.single.entries.single.id, 'recovered-entry');
    expect(await repository.file.readAsString(), recoveredJson);
    expect(await temporary.exists(), isFalse);
  });

  test('Preserves an invalid orphaned temporary file instead of resetting to empty', () async {
    const invalidJson = '{"schemaVersion":99,"events":[]}';
    final temporary = File('${repository.file.path}.tmp');
    await temporary.parent.create(recursive: true);
    await temporary.writeAsString(invalidJson, flush: true);

    await expectLater(repository.listEvents(), throwsFormatException);

    expect(await repository.file.exists(), isFalse);
    expect(await temporary.readAsString(), invalidJson);
  });

  test('Canonical data wins over a stale or invalid temporary file', () async {
    const canonicalJson = '{"schemaVersion":1,"events":[]}';
    const staleTemporaryJson = '{"schemaVersion":99,"events":[]}';
    await repository.file.parent.create(recursive: true);
    await repository.file.writeAsString(canonicalJson, flush: true);
    final temporary = File('${repository.file.path}.tmp');
    await temporary.writeAsString(staleTemporaryJson, flush: true);

    expect(await repository.listEvents(), isEmpty);
    expect(await repository.file.readAsString(), canonicalJson);
    expect(await temporary.readAsString(), staleTemporaryJson);
  });

  test('Simple backup restores Events and Entries and replaces current data', () async {
    final original = await repository.addEvent('موضوع پشتیبان');
    await repository.addEntry(
      original.id,
      SimpleEntryDraft(
        text: 'پیگیری داخل نسخه پشتیبان',
        occurredAt: DateTime(2026, 12, 10, 9, 30),
      ),
    );
    final backup = await repository.createBackup();
    await repository.deleteEvent(original.id);
    await repository.addEvent('اطلاعات موقت جدید');

    await repository.restoreBackup(backup);

    final restored = await repository.listEvents();
    expect(restored, hasLength(1));
    expect(restored.single.title, 'موضوع پشتیبان');
    expect(restored.single.entries.single.text, 'پیگیری داخل نسخه پشتیبان');
  });

  test('Malformed or unsupported backup never changes existing data', () async {
    await repository.addEvent('اطلاعات اصلی');
    final original = await repository.file.readAsString();

    await expectLater(
      repository.restoreBackup('{not-json'),
      throwsFormatException,
    );
    await expectLater(
      repository.restoreBackup(
        '{"format":"yadnegar-simple-backup","formatVersion":99,"data":{"schemaVersion":1,"events":[]}}',
      ),
      throwsFormatException,
    );

    expect(await repository.file.readAsString(), original);
    expect((await repository.listEvents()).single.title, 'اطلاعات اصلی');
  });

  test('Backup with duplicate Event IDs is rejected without replacing data', () async {
    await repository.addEvent('اطلاعات اصلی');
    final original = await repository.file.readAsString();
    const duplicateBackup =
        '{"format":"yadnegar-simple-backup","formatVersion":1,"createdAt":"2026-12-10T10:00:00.000Z","data":{"schemaVersion":1,"events":[{"id":"same","title":"اول","createdAt":"2026-12-10T10:00:00.000Z","updatedAt":"2026-12-10T10:00:00.000Z","entries":[]},{"id":"same","title":"دوم","createdAt":"2026-12-10T10:00:00.000Z","updatedAt":"2026-12-10T10:00:00.000Z","entries":[]}]}}';

    await expectLater(
      repository.restoreBackup(duplicateBackup),
      throwsFormatException,
    );

    expect(await repository.file.readAsString(), original);
    expect((await repository.listEvents()).single.title, 'اطلاعات اصلی');
  });

  test('Unsupported data is rejected without silently resetting it', () async {
    await repository.file.parent.create(recursive: true);
    await repository.file.writeAsString('{"schemaVersion":99,"events":[]}');

    await expectLater(repository.listEvents(), throwsFormatException);
    expect(await repository.file.readAsString(), '{"schemaVersion":99,"events":[]}');
  });
}
