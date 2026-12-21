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
        writtenProjections.add(Map<Object?, Object?>.from(call.arguments as Map));
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('projection uses canonical Home ordering and carries canonical date fields', () async {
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
      medicationScheduleMode: MedicationScheduleMode.floatingFromLastConsumption,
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
    final repositories = _FakeRepositories(
      <TimelineItem>[ordinary, medication, latestFollowUp, medicationSetupReminder],
    );
    final projection = AndroidWidgetProjection(
      timelineRepository: repositories,
      projectRepository: repositories,
      taxonomyRepository: repositories,
    );

    await projection.refresh();

    expect(writtenProjections, hasLength(1));
    final items = writtenProjections.single['items'] as List<Object?>;
    final projected = items.cast<Map<Object?, Object?>>();
    expect(projected.map((item) => item['id']), <String>['medication', 'ordinary']);
    expect(projected.first['homeDate'], base.add(const Duration(hours: 1)).toIso8601String());
    expect(projected.first['medicationNextDueAt'], base.add(const Duration(hours: 1)).toIso8601String());
    expect(projected.last['reminderAt'], base.add(const Duration(hours: 2)).toIso8601String());
    expect(projected.last['lastActionText'], 'تماس گرفتم');
    expect(projected.last['lastActionAt'], base.add(const Duration(hours: 3)).toIso8601String());
  });

  test('local DateTime projection retains no-zone wall-clock ISO representation', () async {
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
    );

    await projection.refresh();

    final projected = (writtenProjections.single['items'] as List<Object?>).single
        as Map<Object?, Object?>;
    final serialized = projected['homeDate'] as String;
    expect(serialized, localDate.toIso8601String());
    expect(serialized.endsWith('Z'), isFalse);
    expect(serialized.contains('+'), isFalse);
  });
}

class _FakeRepositories
    implements TimelineRepository, ProjectRepository, TaxonomyRepository {
  _FakeRepositories(this.items);

  final List<TimelineItem> items;

  @override
  Future<List<TimelineItem>> listNewestFirst() async => items;

  @override
  Future<List<YadNegarProject>> listProjects() async => const <YadNegarProject>[];

  @override
  Future<List<YadNegarCategory>> listCategories() async => const <YadNegarCategory>[];

  @override
  Future<List<YadNegarTag>> listTags() async => const <YadNegarTag>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
