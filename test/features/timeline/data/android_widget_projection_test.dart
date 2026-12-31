import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/data/android_widget_projection.dart';
import 'package:yadnegar/features/timeline/domain/project_repository.dart';
import 'package:yadnegar/features/timeline/domain/taxonomy_repository.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.mobinpda.lab.yadnegar/widget');
  final writtenProjections = <Map<Object?, Object?>>[];

  setUp(() {
    writtenProjections.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'writeProjection') {
        writtenProjections
            .add(Map<Object?, Object?>.from(call.arguments as Map));
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
      'projection uses canonical Home ordering and carries canonical date fields',
      () async {
    final base = DateTime(2026, 12, 19, 8);
    final ordinary = TimelineItem(
      id: 'ordinary',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'کار عادی',
      createdAt: base,
      occurredAt: base.add(const Duration(hours: 4)),
      reminderAt: base.add(const Duration(hours: 2)),
    );
    final medication = TimelineItem(
      id: 'medication',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.medicationReminder,
      reminderKind: TimelineReminderKind.medicationConsumption,
      text: 'دارو',
      createdAt: base,
      actualTakenAt: base,
      scheduledAt: base.add(const Duration(hours: 1)),
      medicationScheduleMode:
          MedicationScheduleMode.floatingFromLastConsumption,
      medicationInterval: const Duration(hours: 1),
    );
    final latestFollowUp = TimelineItem(
      id: 'ordinary-follow-up',
      parentId: ordinary.id,
      type: TimelineItemType.activity,
      text: 'تماس گرفتم',
      createdAt: base.add(const Duration(hours: 3)),
      occurredAt: base.add(const Duration(hours: 3)),
    );
    final medicationSetupReminder = TimelineItem(
      id: 'ordinary-medication-setup',
      parentId: ordinary.id,
      type: TimelineItemType.activity,
      text: 'یادآور دارو',
      createdAt: base.add(const Duration(hours: 5)),
      scheduledAt: base.add(const Duration(hours: 5)),
      reminderKind: TimelineReminderKind.medicationConsumption,
    );
    final archived = TimelineItem(
      id: 'archived-widget-subject',
      type: TimelineItemType.note,
      text: 'نباید در ویجت باشد',
      createdAt: base.add(const Duration(hours: 6)),
    ).withArchiveState(base.add(const Duration(hours: 7)));
    final repositories = _FakeRepositories(
      <TimelineItem>[
        ordinary,
        medication,
        latestFollowUp,
        medicationSetupReminder,
        archived,
      ],
    );
    final projection = AndroidWidgetProjection(
      timelineRepository: repositories,
      projectRepository: repositories,
      taxonomyRepository: repositories,
      clock: () => base.add(const Duration(hours: 4)),
    );

    await projection.refresh();

    expect(writtenProjections, hasLength(1));
    final items = writtenProjections.single['items'] as List<Object?>;
    final projected = items.cast<Map<Object?, Object?>>();
    expect(projected.map((item) => item['id']),
        <String>['ordinary', 'medication']);
    // The ordinary subject's root Planned date is exactly now, so it sorts
    // before medication's next dose even though the medication has a separate
    // actual-consumption history. The card display date remains its latest
    // Actual timeline event, not the sort key.
    expect(projected.first['homeDate'],
        base.add(const Duration(hours: 3)).toIso8601String());
    expect(projected.first['medicationNextDueAt'], isNull);
    expect(projected.first['homeDateText'], 'شنبه ۲۸ آذر ۱۴۰۵ _ ۱۱:۰۰');
    expect(projected.first['reminderAt'],
        base.add(const Duration(hours: 2)).toIso8601String());
    expect(projected.first['lastActionText'], 'تماس گرفتم');
    expect(projected.first['lastActionAt'],
        base.add(const Duration(hours: 3)).toIso8601String());
    expect(projected.first['lastActionElapsedText'], 'امروز');
    expect(projected.last['homeDate'],
        base.add(const Duration(hours: 1)).toIso8601String());
  });

  test(
      'projection identifies elapsed age as Recorded when a follow-up has no Actual time',
      () async {
    final now = DateTime(2026, 12, 19, 10);
    final subject = TimelineItem(
      id: 'recorded-widget-subject',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع',
      createdAt: now.subtract(const Duration(days: 2)),
      occurredAt: now.subtract(const Duration(days: 2)),
      nextActionAt: now.add(const Duration(days: 2)),
    );
    final recordedOnly = TimelineItem(
      id: 'recorded-widget-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری ثبت‌شده',
      createdAt: now.subtract(const Duration(hours: 1)),
      occurredAt: null,
      followUpStatus: TimelineFollowUpStatus.resolved,
    );
    final repositories =
        _FakeRepositories(<TimelineItem>[subject, recordedOnly]);
    final projection = AndroidWidgetProjection(
      timelineRepository: repositories,
      projectRepository: repositories,
      taxonomyRepository: repositories,
      clock: () => now,
    );

    await projection.refresh();

    final projected = (writtenProjections.single['items'] as List<Object?>)
        .single as Map<Object?, Object?>;
    expect(projected['homeDate'], subject.nextActionAt!.toIso8601String());
    expect(projected['lastActionText'], 'پیگیری ثبت‌شده');
    expect(projected['lastActionElapsedText'], startsWith('از ثبت: '));
  });

  test(
      'projection preserves date-only Home, timeline, next-action and reminder values',
      () async {
    final dateOnly = DateTime(2026, 12, 21);
    final subject = TimelineItem(
      id: 'date-only-widget',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'موضوع بدون ساعت',
      createdAt: DateTime.utc(2026, 12, 20, 10),
      occurredAt: dateOnly,
      occurredAtHasTime: false,
      nextActionAt: dateOnly,
      nextActionAtHasTime: false,
      reminderAt: dateOnly,
      reminderAtHasTime: false,
    );
    final followUp = TimelineItem(
      id: 'date-only-widget-follow-up',
      parentId: subject.id,
      type: TimelineItemType.activity,
      text: 'پیگیری بدون ساعت',
      createdAt: DateTime.utc(2026, 12, 20, 11),
      occurredAt: dateOnly,
      occurredAtHasTime: false,
    );
    final repositories = _FakeRepositories(<TimelineItem>[subject, followUp]);
    final projection = AndroidWidgetProjection(
      timelineRepository: repositories,
      projectRepository: repositories,
      taxonomyRepository: repositories,
      clock: () => DateTime(2026, 12, 22),
    );

    await projection.refresh();

    final projected = (writtenProjections.single['items'] as List<Object?>)
        .single as Map<Object?, Object?>;
    expect(projected['timelineAt'], '2026-12-21');
    expect(projected['timelineAtHasTime'], isFalse);
    expect(projected['nextActionAt'], '2026-12-21');
    expect(projected['nextActionAtHasTime'], isFalse);
    expect(projected['reminderAt'], '2026-12-21');
    expect(projected['reminderAtHasTime'], isFalse);
    expect(projected['homeDate'], '2026-12-21');
    expect(projected['homeDateHasTime'], isFalse);
    expect(projected['lastActionAt'], '2026-12-21');
    expect(projected['lastActionAtHasTime'], isFalse);
    expect(projected['homeDateText'], 'دوشنبه ۳۰ آذر ۱۴۰۵');
    expect(projected['lastActionElapsedText'], 'دیروز');
  });

  test(
      'local DateTime projection retains no-zone wall-clock ISO representation',
      () async {
    final localDate = DateTime(2026, 12, 19, 14, 35, 12, 123, 456);
    final item = TimelineItem(
      id: 'local-date',
      type: TimelineItemType.activity,
      subjectType: TrackedSubjectType.followUp,
      text: 'زمان محلی',
      createdAt: localDate,
      occurredAt: localDate,
    );
    final repositories = _FakeRepositories(<TimelineItem>[item]);
    final projection = AndroidWidgetProjection(
      timelineRepository: repositories,
      projectRepository: repositories,
      taxonomyRepository: repositories,
      clock: () => DateTime(2026, 12, 19, 16),
    );

    await projection.refresh();

    final projected = (writtenProjections.single['items'] as List<Object?>)
        .single as Map<Object?, Object?>;
    final serialized = projected['homeDate'] as String;
    expect(serialized, localDate.toIso8601String());
    expect(serialized.endsWith('Z'), isFalse);
    expect(serialized.contains('+'), isFalse);
    expect(projected['homeDateText'], 'شنبه ۲۸ آذر ۱۴۰۵ _ ۱۴:۳۵');
  });
}

class _FakeRepositories
    implements TimelineRepository, ProjectRepository, TaxonomyRepository {
  _FakeRepositories(this.items);

  final List<TimelineItem> items;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => items;

  @override
  Future<List<YadNegarProject>> listProjects() async =>
      const <YadNegarProject>[];

  @override
  Future<List<YadNegarCategory>> listCategories() async =>
      const <YadNegarCategory>[];

  @override
  Future<List<YadNegarTag>> listTags() async => const <YadNegarTag>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
