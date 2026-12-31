import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_menu_button.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_item_card.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_duration_formatter.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/classify_tracked_subject_next_action.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/application/search_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_sheet.dart';
import 'package:yadnegar/features/timeline/presentation/medication_consumption_timing_badge.dart';
import 'package:yadnegar/features/timeline/presentation/project_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_backup_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_item_type_presentation.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_archive_screen.dart';

enum _TrackedSubjectHomeAction { edit, delete, archive, restore }

typedef TrackedSubjectHomeClock = DateTime Function();

/// Contextual heading shown above the topic's primary date and time on Home cards.
String trackedSubjectHomeTitleLabel(TrackedSubjectType type) {
  return switch (type) {
    TrackedSubjectType.followUp => 'عنوان موضوع',
    TrackedSubjectType.medicationReminder => 'عنوان دارو',
    TrackedSubjectType.note => 'عنوان یادداشت',
    TrackedSubjectType.reminder => 'عنوان یادآور',
    TrackedSubjectType.contact => 'عنوان تماس',
    TrackedSubjectType.eventMeeting => 'عنوان جلسه',
    TrackedSubjectType.idea => 'عنوان ایده',
  };
}

class TrackedSubjectHome extends StatefulWidget {
  const TrackedSubjectHome({
    super.key,
    required this.quickCapture,
    required this.loadSubjects,
    required this.loadFollowUps,
    required this.addFollowUp,
    required this.editTimelineItem,
    this.deleteTimelineItem,
    this.restoreTimelineItem,
    this.manageTaxonomy,
    this.reminderScheduler,
    this.recordMedicationConsumption,
    this.legacyTimeline,
    this.timeline,
    this.clock = DateTime.now,
    this.dateTimeFormatter = const PersianDateTimeFormatter(),
    this.durationFormatter = const PersianDurationFormatter(),
    this.temporalContextRevision,
  });

  final QuickCapture quickCapture;
  final LoadTrackedSubjects loadSubjects;
  final LoadTimelineFollowUps loadFollowUps;
  final AddTimelineFollowUp addFollowUp;
  final EditTimelineItem editTimelineItem;
  final DeleteTimelineItem? deleteTimelineItem;
  final RestoreTimelineItem? restoreTimelineItem;
  final ManageTaxonomy? manageTaxonomy;
  final TimelineReminderScheduler? reminderScheduler;
  final RecordMedicationConsumption? recordMedicationConsumption;
  final Widget? legacyTimeline;
  final Widget? timeline;
  final TrackedSubjectHomeClock clock;
  final PersianDateTimeFormatter dateTimeFormatter;
  final PersianDurationFormatter durationFormatter;
  final ValueListenable<int>? temporalContextRevision;

  @override
  State<TrackedSubjectHome> createState() => _TrackedSubjectHomeState();
}

class _TrackedSubjectHomeState extends State<TrackedSubjectHome> {
  Color get _primary => Theme.of(context).colorScheme.primary;
  Color get _background => Theme.of(context).scaffoldBackgroundColor;
  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _outline => Theme.of(context).colorScheme.outlineVariant;
  Color get _error => Theme.of(context).colorScheme.error;
  static const _classifyNextAction = ClassifyTrackedSubjectNextAction();
  static const _searchTrackedSubjects = SearchTrackedSubjects();

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _clockRefreshTimer;

  List<TimelineItem> _subjects = const <TimelineItem>[];
  Map<String, List<TimelineItem>> _followUps =
      const <String, List<TimelineItem>>{};
  List<TimelineItem> _archivedSubjects = const <TimelineItem>[];
  Map<String, List<TimelineItem>> _archivedFollowUps =
      const <String, List<TimelineItem>>{};
  List<YadNegarProject> _projects = const <YadNegarProject>[];
  List<YadNegarCategory> _categories = const <YadNegarCategory>[];
  List<YadNegarTag> _tags = const <YadNegarTag>[];
  bool _projectsLoaded = false;
  bool _isLoading = true;
  int _loadGeneration = 0;
  String? _errorMessage;
  String _query = '';
  TrackedSubjectType? _selectedSubjectType;
  TrackedSubjectNextActionBucket? _selectedNextActionBucket;
  String? _selectedProjectId;
  String? _selectedCategoryId;
  String? _selectedTagId;

  bool get _hasActiveFilters =>
      _selectedSubjectType != null ||
      _selectedNextActionBucket != null ||
      _selectedProjectId != null ||
      _selectedCategoryId != null ||
      _selectedTagId != null;

  @override
  void initState() {
    super.initState();
    _clockRefreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    widget.temporalContextRevision?.addListener(_onTemporalContextChanged);
    _reload();
  }

  @override
  void didUpdateWidget(covariant TrackedSubjectHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.temporalContextRevision != widget.temporalContextRevision) {
      oldWidget.temporalContextRevision
          ?.removeListener(_onTemporalContextChanged);
      widget.temporalContextRevision?.addListener(_onTemporalContextChanged);
    }
  }

  void _onTemporalContextChanged() {
    unawaited(_reload());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_projectsLoaded && ProjectScope.maybeOf(context) != null) {
      _projectsLoaded = true;
      _reloadProjects();
    }
    if (widget.manageTaxonomy != null) {
      _reloadTaxonomy();
    }
  }

  @override
  void dispose() {
    widget.temporalContextRevision?.removeListener(_onTemporalContextChanged);
    _clockRefreshTimer?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<TimelineItem> get _visibleSubjects {
    final visible = _subjects.where((subject) {
      if (_selectedSubjectType != null &&
          subject.rootSubjectType != _selectedSubjectType) {
        return false;
      }
      if (_selectedNextActionBucket != null &&
          _classifyNextAction(subject: subject, now: widget.clock()) !=
              _selectedNextActionBucket) {
        return false;
      }
      if (_selectedProjectId != null &&
          subject.projectId != _selectedProjectId) {
        return false;
      }
      if (_selectedCategoryId != null &&
          subject.categoryId != _selectedCategoryId) {
        return false;
      }
      if (_selectedTagId != null && !subject.tagIds.contains(_selectedTagId)) {
        return false;
      }
      return true;
    }).toList(growable: false);
    if (_query.trim().isEmpty) {
      return visible;
    }
    // Search is global: every subject remains discoverable regardless of
    // Home filters or archive state. Filters only shape the unsearched list.
    final searchableSubjects = <TimelineItem>[
      ..._subjects,
      ..._archivedSubjects,
    ];
    final searchableFollowUps = <String, List<TimelineItem>>{
      ..._followUps,
      ..._archivedFollowUps,
    };
    return _searchTrackedSubjects.search(
      subjects: searchableSubjects,
      followUpsBySubject: searchableFollowUps,
      projects: _projects,
      categories: _categories,
      tags: _tags,
      query: _query,
    );
  }

  int _nextActionBucketCount(TrackedSubjectNextActionBucket bucket) {
    final now = widget.clock();
    return _subjects
        .where((subject) =>
            _classifyNextAction(subject: subject, now: now) == bucket)
        .length;
  }

  Future<void> _reloadTaxonomy() async {
    try {
      final manageTaxonomy = widget.manageTaxonomy;
      if (manageTaxonomy == null) {
        return;
      }
      final categories = await manageTaxonomy.listCategories();
      final tags = await manageTaxonomy.listTags();
      if (mounted) {
        setState(() {
          _categories = List<YadNegarCategory>.unmodifiable(categories);
          _tags = List<YadNegarTag>.unmodifiable(tags);
        });
      }
    } catch (_) {
      // Taxonomy failure must not block the task timeline.
    }
  }

  Future<void> _reloadProjects() async {
    final scope = ProjectScope.maybeOf(context);
    if (scope == null) {
      return;
    }
    try {
      final projects = await scope.manageProjects.list();
      if (mounted) {
        setState(() => _projects = projects);
      }
    } catch (_) {
      // Project list failure must not block the task timeline.
    }
  }

  Future<void> _reload() async {
    final generation = ++_loadGeneration;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final homeData = await widget.loadSubjects.loadHomeData();
      final subjects = homeData.subjects;
      final followUps = homeData.followUpsBySubject;

      final sortReferenceTime = widget.clock();
      final sorted = List<TimelineItem>.of(subjects)
        ..sort((left, right) => compareTrackedSubjectsForHome(
              left,
              right,
              now: sortReferenceTime,
              followUpsBySubject: followUps,
            ));

      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _subjects = List<TimelineItem>.unmodifiable(sorted);
        _followUps = Map<String, List<TimelineItem>>.unmodifiable(followUps);
        _archivedSubjects =
            List<TimelineItem>.unmodifiable(homeData.archivedSubjects);
        _archivedFollowUps = Map<String, List<TimelineItem>>.unmodifiable(
          homeData.archivedFollowUpsBySubject,
        );
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _isLoading = false;
        _errorMessage = 'بارگذاری موضوعات و ثبت‌ها انجام نشد.';
      });
    }
  }

  Future<void> _archiveSubject(TimelineItem subject) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('بایگانی موضوع؟'),
        content: Text(
          'موضوع «${subject.text}» و تمام پیگیری‌ها و سوابق وابسته در بایگانی نگهداری می‌شوند. اعلان‌های آن غیرفعال خواهند شد.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            key: const Key('tracked-subject-archive-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('بایگانی'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final linkedItems = <TimelineItem>[
      subject,
      ...(_followUps[subject.id] ?? const <TimelineItem>[]),
    ];
    final hasReminders = linkedItems.any((item) => item.reminderAt != null);
    final scheduler = widget.reminderScheduler;
    if (hasReminders && scheduler == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'سرویس اعلان در دسترس نیست؛ برای جلوگیری از باقی‌ماندن اعلان، بایگانی انجام نشد.'),
        ),
      );
      return;
    }

    final cancelled = <TimelineItem>[];
    try {
      if (scheduler != null) {
        for (final item in linkedItems) {
          if (subject.isArchived || item.reminderAt == null) {
            await scheduler.cancel(item.id);
          } else {
            await scheduler.schedule(item);
          }
          cancelled.add(item);
        }
      }
      final archived = await widget.loadSubjects.archive(
        subject.id,
        widget.clock(),
      );
      if (!archived) {
        throw StateError('The tracked subject could not be archived.');
      }
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('موضوع با حفظ سوابق به بایگانی منتقل شد.')),
      );
    } catch (_) {
      if (scheduler != null) {
        for (final item in cancelled) {
          if (item.reminderAt == null) continue;
          try {
            await scheduler.schedule(item);
          } catch (_) {}
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('بایگانی انجام نشد؛ اطلاعات موضوع حفظ شد.')),
      );
    }
  }

  List<TimelineItem> _followUpsFor(String subjectId) =>
      _followUps[subjectId] ??
      _archivedFollowUps[subjectId] ??
      const <TimelineItem>[];

  Future<void> _syncSubjectRemindersAfterArchiveTransition(
    String subjectId, {
    required bool wasArchived,
  }) async {
    final subject = <TimelineItem>[..._subjects, ..._archivedSubjects]
            .where((item) => item.id == subjectId)
            .isEmpty
        ? null
        : <TimelineItem>[..._subjects, ..._archivedSubjects]
            .firstWhere((item) => item.id == subjectId);
    if (subject == null || (!subject.isArchived && !wasArchived)) return;
    final linked = <TimelineItem>[subject, ..._followUpsFor(subjectId)];
    final scheduler = widget.reminderScheduler;
    if (scheduler == null && linked.any((item) => item.reminderAt != null)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'وضعیت بایگانی تغییر کرد؛ همگام‌سازی اعلان‌های وابسته نیازمند بررسی است.',
            ),
          ),
        );
      }
      return;
    }
    if (scheduler == null) return;
    var success = true;
    for (final item in linked) {
      try {
        await scheduler.cancel(item.id);
      } catch (_) {
        success = false;
      }
    }
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('همگام‌سازی همه اعلان‌های موضوع کامل نشد.'),
        ),
      );
    }
  }

  Future<void> _restoreArchivedSubject(TimelineItem subject) async {
    try {
      final restored = await widget.loadSubjects.restore(subject.id);
      if (!restored) throw StateError('Archived subject was not found.');
      var remindersSynced = true;
      final linkedItems = <TimelineItem>[
        subject,
        ...(_archivedFollowUps[subject.id] ?? const <TimelineItem>[]),
      ];
      final scheduler = widget.reminderScheduler;
      for (final item in linkedItems) {
        if (item.reminderAt == null) continue;
        if (scheduler == null) {
          remindersSynced = false;
          continue;
        }
        try {
          await scheduler.schedule(item);
        } catch (_) {
          remindersSynced = false;
        }
      }
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            remindersSynced
                ? 'موضوع به فهرست فعال بازگردانده شد.'
                : 'موضوع بازگردانده شد؛ همگام‌سازی بعضی اعلان‌ها انجام نشد.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('بازگردانی موضوع انجام نشد.')),
      );
    }
  }

  Future<void> _openArchive() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => TrackedSubjectArchiveScreen(
          loadSubjects: widget.loadSubjects,
          loadFollowUps: widget.loadFollowUps,
          reminderScheduler: widget.reminderScheduler,
          dateTimeFormatter: widget.dateTimeFormatter,
        ),
      ),
    );
    if (mounted) await _reload();
  }

  Future<void> _createSubject() async {
    final draft = await showDialog<_TrackedSubjectDraft>(
      context: context,
      builder: (dialogContext) => _TrackedSubjectCreateDialog(
        onCancel: () => Navigator.of(dialogContext).pop(),
        onSave: (value) => Navigator.of(dialogContext).pop(value),
        clock: widget.clock,
      ),
    );
    if (!mounted || draft == null) return;
    try {
      final isMedication =
          draft.subjectType == TrackedSubjectType.medicationReminder;
      await widget.quickCapture.capture(
        text: draft.title,
        type: TimelineItemType.activity,
        subjectType: draft.subjectType,
        reminderKind: isMedication
            ? TimelineReminderKind.medicationConsumption
            : TimelineReminderKind.standard,
        medicationName: isMedication ? draft.medicationName : null,
        medicationAmount: isMedication ? draft.medicationAmount : null,
        medicationUnit: isMedication ? draft.medicationUnit : null,
        medicationInterval: isMedication &&
                draft.medicationScheduleMode !=
                    MedicationScheduleMode.dailyTimes
            ? Duration(hours: draft.medicationIntervalHours!)
            : null,
        medicationScheduleMode:
            isMedication ? draft.medicationScheduleMode : null,
        medicationDailyTimesMinutes:
            isMedication ? draft.medicationDailyTimesMinutes : const <int>[],
      );
      await _reload();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ایجاد موضوع انجام نشد.')),
      );
    }
  }

  Future<bool> _mirrorMedicationReminderToRoot(TimelineItem entry) async {
    final parentId = entry.parentId;
    if (parentId == null) return true;
    TimelineItem? parent;
    for (final subject in _subjects) {
      if (subject.id == parentId) {
        parent = subject;
        break;
      }
    }
    if (parent == null) {
      // Do not report a successful mirror when the owning subject is absent.
      return false;
    }
    if (parent.rootSubjectType != TrackedSubjectType.medicationReminder) {
      return true;
    }
    try {
      await widget.editTimelineItem.update(
        id: parent.id,
        text: parent.text,
        replaceReminderAt: true,
        reminderAt: entry.reminderAt,
        replaceReminderEnabled: true,
        reminderEnabled: entry.reminderEnabled,
        replaceReminderRecurrence: true,
        reminderRecurrence: TimelineReminderRecurrence.none,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _addFollowUpFromHome(TimelineItem subject) async {
    final wasArchived = subject.isArchived;
    final rootType = subject.rootSubjectType ?? TrackedSubjectType.followUp;
    final isMedication = rootType == TrackedSubjectType.medicationReminder;
    if (isMedication) {
      final medicationEntries =
          (_followUps[subject.id] ?? const <TimelineItem>[])
              .where((item) => item.isMedicationConsumptionReminder)
              .toList(growable: false);
      if (medicationEntries.length == 1) {
        if (widget.recordMedicationConsumption == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content:
                    Text('ثبت مصرف دارو در دسترس نیست؛ اطلاعات تغییری نکرد.')),
          );
          return;
        }
        final medication = medicationEntries.single;
        final confirmation = await showFollowUpEditorSheet(
          context,
          subject: subject,
          addFollowUp: widget.addFollowUp,
          editTimelineItem: widget.editTimelineItem,
          existing: medication,
          medicationConsumptionConfirmation: true,
          clock: widget.clock,
          dateTimeFormatter: widget.dateTimeFormatter,
        );
        if (confirmation == null || !mounted) return;
        await _recordMedicationConsumptionFromHome(
          medication,
          actualTakenAt: confirmation.occurredAt ?? widget.clock(),
        );
        return;
      }
      if (medicationEntries.length > 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'چند یادآور دارو برای این موضوع وجود دارد؛ برای جلوگیری از ثبت تکراری، ابتدا جزئیات موضوع را بررسی کنید.')),
        );
        return;
      }
      if (widget.recordMedicationConsumption == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('ثبت مصرف دارو در دسترس نیست؛ اطلاعات تغییری نکرد.')),
        );
        return;
      }
      final confirmation = await showFollowUpEditorSheet(
        context,
        subject: subject,
        addFollowUp: widget.addFollowUp,
        editTimelineItem: widget.editTimelineItem,
        initialReminderKind: TimelineReminderKind.medicationConsumption,
        medicationConsumptionConfirmation: true,
        clock: widget.clock,
        dateTimeFormatter: widget.dateTimeFormatter,
      );
      if (confirmation == null || !mounted) return;
      final actualTakenAt = confirmation.occurredAt ?? widget.clock();
      try {
        final firstDose =
            await widget.recordMedicationConsumption!.recordFirstDose(
          addFollowUp: widget.addFollowUp,
          subject: subject,
          actualTakenAt: actualTakenAt,
        );
        await _recordMedicationConsumptionFromHome(
          firstDose,
          actualTakenAt: actualTakenAt,
          alreadyRecorded: true,
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('ثبت اولین مصرف دارو انجام نشد. اطلاعات قبلی حفظ شد.')),
        );
      }
      return;
    }
    final saved = await showSharedTimelineEntrySheet(
      context,
      subject: subject,
      addFollowUp: widget.addFollowUp,
      editTimelineItem: widget.editTimelineItem,
      initialEntryKind: timelineEntryKindForItemType(rootType.defaultEntryType),
      clock: widget.clock,
      dateTimeFormatter: widget.dateTimeFormatter,
    );
    if (saved != null && mounted) {
      final rootMirrorSynced =
          isMedication ? await _mirrorMedicationReminderToRoot(saved) : true;
      if (isMedication) {
        try {
          await widget.reminderScheduler?.cancel(subject.id);
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'یادآور قبلی لغو نشد؛ ممکن است اعلان تکراری باقی بماند.'),
              ),
            );
          }
        }
      }
      try {
        if (saved.reminderAt == null) {
          await widget.reminderScheduler?.cancel(saved.id);
        } else {
          await widget.reminderScheduler?.schedule(saved);
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('پیگیری ذخیره شد؛ همگام‌سازی یادآور انجام نشد.')),
          );
        }
      }
      if (!rootMirrorSynced && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'پیگیری ذخیره شد؛ همگام‌سازی زمان یادآور موضوع انجام نشد.'),
          ),
        );
      }
      await _reload();
      await _syncSubjectRemindersAfterArchiveTransition(
        subject.id,
        wasArchived: wasArchived,
      );
    }
  }

  Future<void> _recordMedicationConsumptionFromHome(
    TimelineItem medicationEntry, {
    required DateTime actualTakenAt,
    bool alreadyRecorded = false,
  }) async {
    final recorder = widget.recordMedicationConsumption;
    if (recorder == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ثبت مصرف دارو در دسترس نیست.')),
      );
      return;
    }
    late final TimelineItem updated;
    try {
      updated = alreadyRecorded
          ? medicationEntry
          : await recorder.call(
              reminder: medicationEntry,
              actualTakenAt: actualTakenAt,
            );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ثبت مصرف دارو انجام نشد.')),
      );
      return;
    }

    final rootMirrorSynced = await _mirrorMedicationReminderToRoot(updated);
    var reminderSynced = true;
    try {
      final scheduler = widget.reminderScheduler;
      if (medicationEntry.parentId != null) {
        await scheduler?.cancel(medicationEntry.parentId!);
      }
      if (updated.reminderAt == null) {
        await scheduler?.cancel(updated.id);
      } else if (scheduler == null) {
        reminderSynced = false;
      } else {
        final result = await scheduler.schedule(updated);
        reminderSynced = result == TimelineReminderScheduleResult.scheduled ||
            result == TimelineReminderScheduleResult.skippedDisabled;
      }
    } catch (_) {
      reminderSynced = false;
    }
    reminderSynced = reminderSynced && rootMirrorSynced;

    await _reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(reminderSynced
            ? 'مصرف دارو ثبت شد.'
            : 'مصرف ثبت شد؛ اما همگام‌سازی یادآور انجام نشد.'),
      ),
    );
  }

  Future<void> _openSubject(
    TimelineItem subject, {
    TrackedSubjectDetailInitialAction? initialAction,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => TrackedSubjectDetail(
          subject: subject,
          loadFollowUps: widget.loadFollowUps,
          addFollowUp: widget.addFollowUp,
          editTimelineItem: widget.editTimelineItem,
          deleteTimelineItem: widget.deleteTimelineItem,
          restoreTimelineItem: widget.restoreTimelineItem,
          reminderScheduler: widget.reminderScheduler,
          recordMedicationConsumption: widget.recordMedicationConsumption,
          manageTaxonomy: widget.manageTaxonomy,
          initialAction: initialAction,
          clock: widget.clock,
          dateTimeFormatter: widget.dateTimeFormatter,
          durationFormatter: widget.durationFormatter,
          loadSubjects: widget.loadSubjects,
          temporalContextRevision: widget.temporalContextRevision,
        ),
      ),
    );
    if (mounted) {
      await _reload();
      await _reloadProjects();
    }
  }

  Future<void> _runBackup() async {
    final scope = TimelineBackupScope.maybeOf(context);
    if (scope == null) {
      return;
    }
    try {
      await scope.backupAction();
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('پشتیبان‌گیری انجام نشد.')),
      );
    }
  }

  Future<void> _runEncryptedBackup() async {
    final scope = TimelineBackupScope.maybeOf(context);
    final action = scope?.encryptedBackupAction;
    if (action == null) {
      return;
    }
    try {
      await action(context);
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('پشتیبان رمزگذاری‌شده ایجاد نشد.')),
      );
    }
  }

  Future<void> _runEncryptedRestore() async {
    final scope = TimelineBackupScope.maybeOf(context);
    final action = scope?.encryptedRestoreAction;
    if (action == null) {
      return;
    }
    try {
      final restored = await action(context);
      if (restored && mounted) {
        await _reload();
        await _reloadProjects();
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('بازیابی پشتیبان رمزگذاری‌شده انجام نشد.')),
      );
    }
  }

  void _openTimeline() {
    final timeline = widget.timeline;
    if (timeline == null) return;
    Navigator.of(context)
        .push<void>(MaterialPageRoute<void>(builder: (_) => timeline));
  }

  void _openLegacyTools() {
    final legacyTimeline = widget.legacyTimeline;
    if (legacyTimeline == null) {
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => legacyTimeline),
    );
  }

  Future<void> _showMore() async {
    final scheme = Theme.of(context).colorScheme;
    final nextActionFilters = <_TodayBucketData>[
      _TodayBucketData(TrackedSubjectNextActionBucket.today, 'امروز',
          Icons.today_outlined, scheme.primary, scheme.primaryContainer),
      _TodayBucketData(TrackedSubjectNextActionBucket.overdue, 'عقب‌افتاده',
          Icons.warning_amber_rounded, scheme.error, scheme.errorContainer),
      _TodayBucketData(TrackedSubjectNextActionBucket.upcoming, 'آینده',
          Icons.upcoming_outlined, scheme.tertiary, scheme.tertiaryContainer),
      _TodayBucketData(
          TrackedSubjectNextActionBucket.noNextAction,
          'بدون اقدام',
          Icons.event_busy_outlined,
          scheme.onSurfaceVariant,
          scheme.surfaceContainerHighest),
    ];

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.78,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: Text(
                      'فیلتر موضوعات',
                      style: TextStyle(
                          fontSize: 15, fontWeight: AppFontWeights.bold),
                    ),
                  ),
                  ListTile(
                    key: const Key('tracked-subject-filter-clear'),
                    leading: const Icon(Icons.filter_alt_off_outlined),
                    title: const Text('نمایش همه موضوعات'),
                    subtitle: const Text('پاک کردن تمام فیلترها'),
                    trailing: _hasActiveFilters
                        ? Icon(Icons.check_circle, color: _primary)
                        : null,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      if (mounted) {
                        setState(() {
                          _selectedSubjectType = null;
                          _selectedNextActionBucket = null;
                          _selectedProjectId = null;
                          _selectedCategoryId = null;
                          _selectedTagId = null;
                        });
                      }
                    },
                  ),
                  const Divider(height: 12),
                  ListTile(
                    key: const Key('tracked-subject-archive-menu'),
                    leading: Icon(Icons.archive_outlined, color: _primary),
                    title: const Text('بایگانی موضوعات'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _openArchive();
                    },
                  ),
                  const Divider(height: 12),
                  ListTile(
                    key: const Key('tracked-subject-timeline-menu'),
                    leading: Icon(Icons.timeline_outlined, color: _primary),
                    title: const Text('خط زمانی'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _openTimeline();
                    },
                  ),
                  const Divider(height: 12),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    child: Text('نوع موضوع',
                        style: TextStyle(
                            color: _muted, fontWeight: AppFontWeights.bold)),
                  ),
                  ListTile(
                    key: const Key('tracked-subject-type-filter'),
                    dense: true,
                    leading: const Icon(Icons.category_outlined),
                    title: const Text('همه انواع'),
                    trailing: _selectedSubjectType == null
                        ? Icon(Icons.check, color: _primary)
                        : null,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      if (mounted) setState(() => _selectedSubjectType = null);
                    },
                  ),
                  for (final type in TrackedSubjectType.values)
                    ListTile(
                      key: Key('tracked-subject-type-filter-${type.name}'),
                      dense: true,
                      leading: Icon(
                        Icons.label_outline,
                        color: _selectedSubjectType == type ? _primary : _muted,
                      ),
                      title: Text(_subjectTypeLabel(type)),
                      trailing: _selectedSubjectType == type
                          ? Icon(Icons.check, color: _primary)
                          : null,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        if (mounted) {
                          setState(() {
                            _selectedSubjectType =
                                _selectedSubjectType == type ? null : type;
                          });
                        }
                      },
                    ),
                  const Divider(height: 12),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    child: Text('اقدام بعدی',
                        style: TextStyle(
                            color: _muted, fontWeight: AppFontWeights.bold)),
                  ),
                  for (final filter in nextActionFilters)
                    ListTile(
                      key: Key(
                          'tracked-subject-filter-next-action-${filter.bucket.name}'),
                      dense: true,
                      tileColor: _selectedNextActionBucket == filter.bucket
                          ? filter.tint
                          : null,
                      leading: Icon(filter.icon, color: filter.color),
                      title: Text(filter.label),
                      trailing: _selectedNextActionBucket == filter.bucket
                          ? Icon(Icons.check, color: _primary)
                          : Text(
                              widget.dateTimeFormatter.persianDigits(
                                _nextActionBucketCount(filter.bucket)
                                    .toString(),
                              ),
                              style: TextStyle(
                                  color: _muted,
                                  fontWeight: AppFontWeights.bold),
                            ),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        if (mounted) {
                          setState(() {
                            _selectedNextActionBucket =
                                _selectedNextActionBucket == filter.bucket
                                    ? null
                                    : filter.bucket;
                          });
                        }
                      },
                    ),
                  if (_projects.isNotEmpty) ...[
                    const Divider(height: 12),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                      child: Text('پروژه',
                          style: TextStyle(
                              color: _muted, fontWeight: AppFontWeights.bold)),
                    ),
                    ListTile(
                      key: const Key('tracked-subject-filter-project-all'),
                      dense: true,
                      leading: const Icon(Icons.folder_open_outlined),
                      title: const Text('همه پروژه‌ها'),
                      trailing: _selectedProjectId == null
                          ? Icon(Icons.check, color: _primary)
                          : null,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        if (mounted) setState(() => _selectedProjectId = null);
                      },
                    ),
                    for (final project in _projects)
                      ListTile(
                        key:
                            Key('tracked-subject-filter-project-${project.id}'),
                        dense: true,
                        leading: Icon(Icons.folder_outlined,
                            color: Color(project.colorValue)),
                        title: Text(project.title),
                        trailing: _selectedProjectId == project.id
                            ? Icon(Icons.check, color: _primary)
                            : null,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          if (mounted) {
                            setState(() {
                              _selectedProjectId =
                                  _selectedProjectId == project.id
                                      ? null
                                      : project.id;
                            });
                          }
                        },
                      ),
                  ],
                  if (_categories.isNotEmpty) ...[
                    const Divider(height: 12),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                      child: Text('دسته‌بندی',
                          style: TextStyle(
                              color: _muted, fontWeight: AppFontWeights.bold)),
                    ),
                    ListTile(
                      key: const Key('tracked-subject-filter-category-all'),
                      dense: true,
                      leading: const Icon(Icons.category_outlined),
                      title: const Text('همه دسته‌بندی‌ها'),
                      trailing: _selectedCategoryId == null
                          ? Icon(Icons.check, color: _primary)
                          : null,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        if (mounted) setState(() => _selectedCategoryId = null);
                      },
                    ),
                    for (final category in _categories)
                      ListTile(
                        key: Key(
                            'tracked-subject-filter-category-${category.id}'),
                        dense: true,
                        leading: Icon(Icons.label_outline,
                            color: Color(category.colorValue)),
                        title: Text(category.title),
                        trailing: _selectedCategoryId == category.id
                            ? Icon(Icons.check, color: _primary)
                            : null,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          if (mounted) {
                            setState(() {
                              _selectedCategoryId =
                                  _selectedCategoryId == category.id
                                      ? null
                                      : category.id;
                            });
                          }
                        },
                      ),
                  ],
                  if (_tags.isNotEmpty) ...[
                    const Divider(height: 12),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                      child: Text('برچسب',
                          style: TextStyle(
                              color: _muted, fontWeight: AppFontWeights.bold)),
                    ),
                    ListTile(
                      key: const Key('tracked-subject-filter-tag-all'),
                      dense: true,
                      leading: const Icon(Icons.sell_outlined),
                      title: const Text('همه برچسب‌ها'),
                      trailing: _selectedTagId == null
                          ? Icon(Icons.check, color: _primary)
                          : null,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        if (mounted) setState(() => _selectedTagId = null);
                      },
                    ),
                    for (final tag in _tags)
                      ListTile(
                        key: Key('tracked-subject-filter-tag-${tag.id}'),
                        dense: true,
                        leading: Icon(Icons.sell_outlined, color: _primary),
                        title: Text(tag.title),
                        trailing: _selectedTagId == tag.id
                            ? Icon(Icons.check, color: _primary)
                            : null,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          if (mounted) {
                            setState(() {
                              _selectedTagId =
                                  _selectedTagId == tag.id ? null : tag.id;
                            });
                          }
                        },
                      ),
                  ],
                  const Divider(height: 16),
                  if (TimelineBackupScope.maybeOf(context) != null)
                    ListTile(
                      key: const Key('tracked-subject-backup'),
                      leading: Icon(Icons.backup_outlined, color: _primary),
                      title: const Text('پشتیبان‌گیری'),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _runBackup();
                      },
                    ),
                  if (TimelineBackupScope.maybeOf(context)
                          ?.encryptedBackupAction !=
                      null)
                    ListTile(
                      key: const Key('tracked-subject-encrypted-backup'),
                      leading: Icon(Icons.lock_outline, color: _primary),
                      title: const Text('پشتیبان رمزگذاری‌شده'),
                      subtitle: const Text('ساخت فایل پشتیبان با رمز عبور'),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _runEncryptedBackup();
                      },
                    ),
                  if (TimelineBackupScope.maybeOf(context)
                          ?.encryptedRestoreAction !=
                      null)
                    ListTile(
                      key: const Key('tracked-subject-encrypted-restore'),
                      leading: Icon(Icons.lock_open_outlined, color: _primary),
                      title: const Text('بازیابی پشتیبان رمزگذاری‌شده'),
                      subtitle: const Text('بازیابی فایل .ydb با رمز عبور'),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _runEncryptedRestore();
                      },
                    ),
                  if (widget.legacyTimeline != null)
                    ListTile(
                      leading: Icon(Icons.tune, color: _primary),
                      title: const Text('ابزارهای بیشتر'),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _openLegacyTools();
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: _background,
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: Theme(
        data: theme.copyWith(
          shadowColor: theme.colorScheme.shadow.withValues(
            alpha: theme.brightness == Brightness.light
                ? YadNegarShadowOpacity.floatingActionLight
                : YadNegarShadowOpacity.floatingActionDark,
          ),
        ),
        child: FloatingActionButton(
          key: const Key('tracked-subject-add'),
          tooltip: 'موضوع جدید',
          onPressed: _createSubject,
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          elevation: 2,
          child: const Icon(Icons.add),
        ),
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: _primary));
    }
    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!));
    }

    final visibleSubjects = _visibleSubjects;
    return RefreshIndicator(
      color: _primary,
      onRefresh: () async {
        await _reload();
        await _reloadProjects();
      },
      child: ListView(
        key: const Key('tracked-subject-home-scroll'),
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          _buildSearch(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.dateTimeFormatter.formatHomeHeader(widget.clock()),
                  key: const Key('tracked-subject-section-title'),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: AppFontWeights.bold,
                    color: YadNegarBrandColors.homeHeader,
                  ),
                ),
              ),
              Text(
                widget.dateTimeFormatter
                    .persianDigits('${visibleSubjects.length} موضوع'),
                style: TextStyle(
                    color: _primary, fontWeight: AppFontWeights.semiBold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_subjects.isEmpty && _query.trim().isEmpty)
            _buildEmptyState()
          else if (visibleSubjects.isEmpty)
            _buildSearchEmptyState()
          else
            for (final subject in visibleSubjects) ...[
              _buildSubjectCard(subject),
              const SizedBox(height: YadNegarFloatingItemCard.gap),
            ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final hasBackup = TimelineBackupScope.maybeOf(context) != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: _primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('tracked-subject-menu'),
            tooltip: 'منو',
            onPressed: _showMore,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.menu, color: Colors.white),
                if (_hasActiveFilters)
                  Positioned(
                    top: -2,
                    left: -2,
                    child: DecoratedBox(
                      decoration:
                          BoxDecoration(color: _error, shape: BoxShape.circle),
                      child: const SizedBox(width: 8, height: 8),
                    ),
                  ),
              ],
            ),
          ),
          const Expanded(
            child: Text(
              'بسم الله الرحمن الرحیم',
              key: Key('tracked-subject-bismillah'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: AppFontWeights.bold,
              ),
            ),
          ),
          if (hasBackup)
            IconButton(
              key: const Key('tracked-subject-backup'),
              tooltip: 'پشتیبان‌گیری',
              onPressed: _runBackup,
              icon: const Icon(Icons.backup_outlined, color: Colors.white),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  String _subjectTypeLabel(TrackedSubjectType type) =>
      trackedSubjectTypeLabel(type);

  Widget _buildSearch() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const Key('tracked-subject-search'),
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'جستجو در موضوعات و ثبت‌ها...',
              hintStyle: TextStyle(color: _muted),
              prefixIcon: Icon(Icons.search_rounded, color: _muted),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('tracked-subject-search-clear'),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: _outline),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectCard(TimelineItem subject) {
    return YadNegarFloatingItemCard(
      child: subject.isArchived
          ? _buildSubjectCardBody(subject)
          : Dismissible(
              key: Key('tracked-subject-swipe-${subject.id}'),
              direction: DismissDirection.horizontal,
              confirmDismiss: (_) async {
                await _addFollowUpFromHome(subject);
                return false;
              },
              background: _buildFollowUpSwipeBackground(
                Alignment.centerRight,
                subject.rootSubjectType ?? TrackedSubjectType.followUp,
              ),
              secondaryBackground: _buildFollowUpSwipeBackground(
                Alignment.centerLeft,
                subject.rootSubjectType ?? TrackedSubjectType.followUp,
              ),
              child: _buildSubjectCardBody(subject),
            ),
    );
  }

  Widget _buildFollowUpSwipeBackground(
    Alignment alignment,
    TrackedSubjectType subjectType,
  ) {
    final label = switch (subjectType) {
      TrackedSubjectType.followUp => 'ثبت مورد جدید',
      TrackedSubjectType.medicationReminder => 'مصرف کردم',
      TrackedSubjectType.note ||
      TrackedSubjectType.reminder ||
      TrackedSubjectType.contact ||
      TrackedSubjectType.eventMeeting ||
      TrackedSubjectType.idea =>
        'ثبت مورد جدید',
    };
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(YadNegarRadii.card),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add_comment_outlined, color: _primary),
          SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(color: _primary, fontWeight: AppFontWeights.bold),
          ),
        ],
      ),
    );
  }

  String _followUpStatusLabel(TimelineFollowUpStatus status) =>
      switch (status) {
        TimelineFollowUpStatus.open => 'در جریان',
        TimelineFollowUpStatus.waitingForResponse => 'منتظر پاسخ',
        TimelineFollowUpStatus.needsRevisit => 'نیازمند پیگیری مجدد',
        TimelineFollowUpStatus.resolved => 'به نتیجه رسیده',
        TimelineFollowUpStatus.cancelled => 'لغوشده',
      };

  Widget _buildSubjectCardBody(TimelineItem subject) {
    final followUps = _followUpsFor(subject.id);
    final now = widget.clock();
    final statusEntries = followUps
        .where((item) =>
            item.isFollowUp &&
            item.actualAt != null &&
            item.reminderKind == TimelineReminderKind.standard)
        .toList()
      ..sort((left, right) {
        final actual = left.actualAt!.compareTo(right.actualAt!);
        return actual != 0 ? actual : left.id.compareTo(right.id);
      });
    final latestStatusEntry = statusEntries.isEmpty ? null : statusEntries.last;
    final subjectType = subject.rootSubjectType ?? TrackedSubjectType.followUp;
    final isMedicationSubject =
        subjectType == TrackedSubjectType.medicationReminder;
    final nearestActions = isMedicationSubject
        ? const <TimelineItem>[]
        : nearestFutureTimelineActions(
            followUps,
            now: now,
            parentId: subject.id,
          );
    final showLegacyNextAction = !isMedicationSubject &&
        nearestActions.isEmpty &&
        isFutureTimelinePlannedValue(
          subject.nextActionAt,
          hasTime: subject.nextActionAtHasTime,
          now: now,
          timeZoneId: subject.timeZoneId,
        );
    final latest = isMedicationSubject
        ? latestMedicationConsumptionEntry(followUps)
        : latestTrackedSubjectHomeActivity(followUps, parentId: subject.id);
    final latestAt = latest == null
        ? null
        : isMedicationSubject
            ? latest.actualTakenAt ?? latest.occurredAt!
            : latest.timelineAt;
    final latestAtHasTime = latest == null
        ? false
        : latest.actualAt != null
            ? latest.actualAtHasTime
            : latest.timelineAtHasTime;
    final latestAtLabel = latest == null
        ? ''
        : latest.actualAt == null
            ? 'ثبت: '
            : isMedicationSubject
                ? 'مصرف واقعی: '
                : '';
    // Home and the detail timeline share the same first-dose baseline rule,
    // including legacy events that still carry the original planned time.
    final isFirstDoseBaseline =
        latest != null && isFirstMedicationConsumptionEvent(latest, followUps);
    final latestScheduledAt = isFirstDoseBaseline ? null : latest?.scheduledAt;
    final hasLatestDescription = latest != null &&
        latest.text.trim().isNotEmpty &&
        latest.text.trim() != (isMedicationSubject ? 'مصرف کردم' : 'پیگیری');
    final topicVisual = YadNegarTopicVisualConfig.forType(
      subjectType,
      brightness: Theme.of(context).brightness,
    );

    return InkWell(
      key: Key('tracked-subject-${subject.id}'),
      borderRadius: BorderRadius.circular(YadNegarRadii.card),
      onTap: () => _openSubject(subject),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Decorative category identity stays in the lowest paint layer.
          // The compact icon never owns layout space or intercepts text taps.
          Positioned(
            left: 8,
            top: 8,
            child: IgnorePointer(
              child: Icon(
                topicVisual.icon,
                key: Key('tracked-subject-type-icon-${subject.id}'),
                size: 16,
                color: topicVisual.foreground.withValues(alpha: 1.0),
              ),
            ),
          ),
          // Keep card actions in the lower part of the left rail so the
          // subject-type icon can occupy the top-left corner.
          Positioned(
            left: 8,
            bottom: 8,
            child: YadNegarFloatingMenuButton<_TrackedSubjectHomeAction>(
              key: Key('tracked-subject-actions-${subject.id}'),
              tooltip: 'عملیات موضوع',
              padding: EdgeInsets.zero,
              child: SizedBox(
                width: 36,
                height: 32,
                child: Center(
                  child: Icon(
                    Icons.more_vert,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              onSelected: (action) {
                if (action == _TrackedSubjectHomeAction.archive) {
                  _archiveSubject(subject);
                } else if (action == _TrackedSubjectHomeAction.restore) {
                  _restoreArchivedSubject(subject);
                } else {
                  _openSubject(
                    subject,
                    initialAction: action == _TrackedSubjectHomeAction.edit
                        ? TrackedSubjectDetailInitialAction.edit
                        : TrackedSubjectDetailInitialAction.delete,
                  );
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem<_TrackedSubjectHomeAction>(
                  key: Key('tracked-subject-action-edit'),
                  value: _TrackedSubjectHomeAction.edit,
                  child: Text('ویرایش'),
                ),
                const PopupMenuItem<_TrackedSubjectHomeAction>(
                  key: Key('tracked-subject-action-delete'),
                  value: _TrackedSubjectHomeAction.delete,
                  child: Text('حذف'),
                ),
                if (subject.isArchived)
                  const PopupMenuItem<_TrackedSubjectHomeAction>(
                    key: Key('tracked-subject-action-restore'),
                    value: _TrackedSubjectHomeAction.restore,
                    child: Text('بازگردانی به موضوعات جاری'),
                  )
                else
                  const PopupMenuItem<_TrackedSubjectHomeAction>(
                    key: Key('tracked-subject-action-archive'),
                    value: _TrackedSubjectHomeAction.archive,
                    child: Text('بایگانی'),
                  ),
              ],
            ),
          ),
          // Stack paints this content above the decorative icon rail. The
          // small end inset prevents collisions without reserving empty rows.
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 48, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (subject.isArchived) ...[
                  Text(
                    'بایگانی‌شده',
                    key: Key('tracked-subject-archived-label-${subject.id}'),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: AppFontWeights.semiBold,
                        ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  trackedSubjectHomeTitleLabel(subjectType),
                  key: Key('tracked-subject-title-label-${subject.id}'),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: AppFontWeights.semiBold,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subject.text.trim().isEmpty
                      ? 'بدون عنوان'
                      : subject.text.trim(),
                  key: Key('tracked-subject-title-${subject.id}'),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: AppFontWeights.bold,
                      ),
                ),
                if (subject.occurredAt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subject.occurredAtHasTime
                        ? widget.dateTimeFormatter
                            .formatFullDateTime(subject.occurredAt!)
                        : widget.dateTimeFormatter
                            .formatDate(subject.occurredAt!),
                    key: Key('tracked-subject-planned-date-time-${subject.id}'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
                if (latest == null) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      key: Key(
                          'tracked-subject-add-first-follow-up-${subject.id}'),
                      onPressed: () => _addFollowUpFromHome(subject),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(
                        isMedicationSubject ? 'مصرف کردم' : 'ثبت مورد جدید',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  Text(
                    isMedicationSubject ? 'مصرف کردم' : 'پیگیری',
                    key: Key('tracked-subject-latest-label-${subject.id}'),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: AppFontWeights.bold,
                        ),
                  ),
                  if (hasLatestDescription) ...[
                    const SizedBox(height: 2),
                    Text(
                      latest.text.trim(),
                      key: const Key('full-home-latest-follow-up-text'),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (isMedicationSubject && latestScheduledAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'زمان برنامه‌ریزی‌شده: ${widget.dateTimeFormatter.formatFullDateTime(latestScheduledAt)}',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      key: Key(
                          'tracked-subject-medication-planned-${subject.id}'),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 4),
                  ] else if (hasLatestDescription) ...[
                    const SizedBox(height: 4),
                  ],
                  Text(
                    latestAtLabel +
                        (latestAtHasTime
                            ? widget.dateTimeFormatter
                                .formatFullDateTime(latestAt!)
                            : widget.dateTimeFormatter.formatDate(latestAt!)),
                    key: Key('tracked-subject-latest-date-time-${subject.id}'),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (latestStatusEntry != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'وضعیت: ${_followUpStatusLabel(latestStatusEntry.followUpStatus)}',
                      key:
                          Key('tracked-subject-follow-up-status-${subject.id}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    if (latestStatusEntry.responseTarget != null &&
                        latestStatusEntry.responseTarget!.trim().isNotEmpty)
                      Text(
                        'منتظر پاسخ از: ${latestStatusEntry.responseTarget}',
                        key: Key(
                            'tracked-subject-response-target-${subject.id}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                  ],
                  if (isMedicationSubject)
                    MedicationConsumptionTimingBadge(
                      recordId: 'home-${subject.id}',
                      scheduledAt: latestScheduledAt,
                      actualTakenAt: latest.actualTakenAt ?? latest.occurredAt!,
                      durationFormatter: widget.durationFormatter,
                    ),
                  _ElapsedSinceLatestLabel(
                    key: Key('tracked-subject-relative-${subject.id}'),
                    occurredAt: latestAt,
                    formatter: widget.durationFormatter,
                    now: widget.clock,
                  ),
                ],
                if (nearestActions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'اقدام بعدی',
                    key: Key('tracked-subject-next-action-label-${subject.id}'),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: AppFontWeights.bold,
                        ),
                  ),
                  for (final action in nearestActions)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '${action.text} • ${action.plannedAtHasTime ? widget.dateTimeFormatter.formatFullDateTime(action.plannedAt!) : widget.dateTimeFormatter.formatDate(action.plannedAt!)}',
                        key: Key(
                          'tracked-subject-next-action-${subject.id}-${action.id}',
                        ),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ] else if (showLegacyNextAction) ...[
                  const SizedBox(height: 8),
                  Text(
                    'اقدام بعدی: ${subject.nextActionAtHasTime ? widget.dateTimeFormatter.formatFullDateTime(subject.nextActionAt!) : widget.dateTimeFormatter.formatDate(subject.nextActionAt!)}',
                    key: Key('tracked-subject-next-action-${subject.id}'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Icon(Icons.add_task_rounded, color: _primary, size: 42),
          SizedBox(height: 12),
          Text(
            'هنوز موضوعی ثبت نشده است',
            key: Key('tracked-subject-empty'),
            style: TextStyle(fontWeight: AppFontWeights.bold, fontSize: 16),
          ),
          SizedBox(height: 6),
          Text(
            'اولین موضوع را بسازید و یادداشت‌ها، رویدادها و پیگیری‌های بعدی را در همان موضوع نگه دارید.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20)),
      child: Text(
        'موضوعی مطابق جستجو/فیلتر پیدا نشد.',
        key: Key('tracked-subject-search-empty'),
        textAlign: TextAlign.center,
        style: TextStyle(color: _muted),
      ),
    );
  }
}

class _ElapsedSinceLatestLabel extends StatelessWidget {
  const _ElapsedSinceLatestLabel({
    super.key,
    required this.occurredAt,
    required this.formatter,
    required this.now,
  });

  final DateTime occurredAt;
  final PersianDurationFormatter formatter;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) => Text(
        formatter.relativeAgo(now: now(), value: occurredAt),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: AppFontWeights.semiBold,
            ),
      );
}

class _TodayBucketData {
  const _TodayBucketData(
      this.bucket, this.label, this.icon, this.color, this.tint);

  final TrackedSubjectNextActionBucket bucket;
  final String label;
  final IconData icon;
  final Color color;
  final Color tint;
}

class _TrackedSubjectDraft {
  const _TrackedSubjectDraft({
    required this.title,
    required this.subjectType,
    this.medicationName,
    this.medicationAmount,
    this.medicationUnit,
    this.medicationIntervalHours,
    this.medicationScheduleMode =
        MedicationScheduleMode.fixedFromFirstConsumption,
    this.medicationDailyTimesMinutes = const <int>[],
  });

  final String title;
  final TrackedSubjectType subjectType;
  final String? medicationName;
  final double? medicationAmount;
  final String? medicationUnit;
  final int? medicationIntervalHours;
  final MedicationScheduleMode medicationScheduleMode;
  final List<int> medicationDailyTimesMinutes;
}

class _TrackedSubjectCreateDialog extends StatefulWidget {
  const _TrackedSubjectCreateDialog({
    required this.onCancel,
    required this.onSave,
    this.clock = DateTime.now,
  });

  final VoidCallback onCancel;
  final ValueChanged<_TrackedSubjectDraft> onSave;
  final DateTime Function() clock;

  @override
  State<_TrackedSubjectCreateDialog> createState() =>
      _TrackedSubjectCreateDialogState();
}

class _TrackedSubjectCreateDialogState
    extends State<_TrackedSubjectCreateDialog> {
  static const _units = <String>[
    'عدد',
    'قرص',
    'میلی‌لیتر',
    'قاشق غذاخوری',
    'قاشق چای‌خوری',
  ];

  late final TextEditingController _titleController;
  late final TextEditingController _medicationNameController;
  late final TextEditingController _amountController;
  late final TextEditingController _customUnitController;
  late final TextEditingController _intervalController;
  TrackedSubjectType _subjectType = TrackedSubjectType.followUp;
  String _unit = 'قرص';
  bool _customUnit = false;
  bool _syncingNames = false;
  String? _validationMessage;
  MedicationScheduleMode _medicationScheduleMode =
      MedicationScheduleMode.fixedFromFirstConsumption;
  List<int> _medicationDailyTimesMinutes = <int>[];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _medicationNameController = TextEditingController();
    _amountController = TextEditingController();
    _customUnitController = TextEditingController();
    _intervalController = TextEditingController();
    _titleController.addListener(_syncMedicationNameFromTitle);
    _medicationNameController.addListener(_syncTitleFromMedicationName);
  }

  void _syncMedicationNameFromTitle() {
    if (_subjectType != TrackedSubjectType.medicationReminder ||
        _syncingNames) {
      return;
    }
    _syncingNames = true;
    _medicationNameController.value = _medicationNameController.value.copyWith(
      text: _titleController.text,
      selection: TextSelection.collapsed(offset: _titleController.text.length),
      composing: TextRange.empty,
    );
    _syncingNames = false;
  }

  void _syncTitleFromMedicationName() {
    if (_subjectType != TrackedSubjectType.medicationReminder ||
        _syncingNames) {
      return;
    }
    _syncingNames = true;
    _titleController.value = _titleController.value.copyWith(
      text: _medicationNameController.text,
      selection: TextSelection.collapsed(
          offset: _medicationNameController.text.length),
      composing: TextRange.empty,
    );
    _syncingNames = false;
  }

  void _selectType(TrackedSubjectType? value) {
    if (value == null) return;
    setState(() {
      _subjectType = value;
      _validationMessage = null;
      if (value == TrackedSubjectType.medicationReminder) {
        final title = _titleController.text.trim();
        final medicationName = _medicationNameController.text.trim();
        if (title.isNotEmpty) {
          _medicationNameController.text = title;
        } else if (medicationName.isNotEmpty) {
          _titleController.text = medicationName;
        }
      }
    });
  }

  String _normalizeNumericInput(String value) {
    return value
        .replaceAllMapped(
          RegExp('[۰-۹٠-٩]'),
          (match) {
            final codeUnit = match.group(0)!.codeUnitAt(0);
            final zero =
                codeUnit >= 0x06F0 && codeUnit <= 0x06F9 ? 0x06F0 : 0x0660;
            return String.fromCharCode(0x30 + codeUnit - zero);
          },
        )
        .replaceAll('٫', '.')
        .replaceAll('٬', '')
        .replaceAll(',', '');
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _validationMessage = 'عنوان موضوع را وارد کنید.');
      return;
    }
    if (_subjectType == TrackedSubjectType.medicationReminder) {
      final amount = double.tryParse(
        _normalizeNumericInput(_amountController.text.trim()),
      );
      final interval = int.tryParse(
        _normalizeNumericInput(_intervalController.text.trim()),
      );
      final unit = _customUnit ? _customUnitController.text.trim() : _unit;
      final usesInterval =
          _medicationScheduleMode != MedicationScheduleMode.dailyTimes;
      final invalidInterval =
          usesInterval && (interval == null || interval <= 0);
      final invalidDailyTimes =
          _medicationScheduleMode == MedicationScheduleMode.dailyTimes &&
              _medicationDailyTimesMinutes.isEmpty;
      if (_medicationNameController.text.trim().isEmpty ||
          amount == null ||
          !amount.isFinite ||
          amount <= 0 ||
          unit.isEmpty ||
          invalidInterval ||
          invalidDailyTimes) {
        setState(() => _validationMessage =
            'نام دارو، مقدار، واحد و تنظیمات روش برنامه‌ریزی را کامل کنید.');
        return;
      }
      widget.onSave(_TrackedSubjectDraft(
        title: title,
        subjectType: _subjectType,
        medicationName: _medicationNameController.text.trim(),
        medicationAmount: amount,
        medicationUnit: unit,
        medicationIntervalHours: usesInterval ? interval : null,
        medicationScheduleMode: _medicationScheduleMode,
        medicationDailyTimesMinutes:
            List<int>.unmodifiable(_medicationDailyTimesMinutes),
      ));
      return;
    }
    widget.onSave(_TrackedSubjectDraft(
      title: title,
      subjectType: _subjectType,
    ));
  }

  Future<void> _editCreateTextValue({
    required TextEditingController controller,
    required String title,
    required Key fieldKey,
    required Key cancelKey,
    required Key confirmKey,
    TextInputType? keyboardType,
    TextCapitalization? textCapitalization,
  }) async {
    var editedValue = controller.text;
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          key: fieldKey,
          initialValue: editedValue,
          autofocus: true,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization ?? TextCapitalization.none,
          textDirection: TextDirection.rtl,
          textInputAction: TextInputAction.done,
          onChanged: (value) => editedValue = value,
          decoration: InputDecoration(
            labelText: title,
            border: const OutlineInputBorder(),
          ),
          onFieldSubmitted: (_) {
            Navigator.of(dialogContext).pop(editedValue.trim());
          },
        ),
        actions: [
          TextButton(
            key: cancelKey,
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('لغو'),
          ),
          FilledButton(
            key: confirmKey,
            onPressed: () =>
                Navigator.of(dialogContext).pop(editedValue.trim()),
            child: const Text('تأیید'),
          ),
        ],
      ),
    );
    if (value != null && mounted) {
      setState(() => controller.text = value);
    }
  }

  Future<void> _addMedicationDailyTime() async {
    final selected = await showYadNegarPersianTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(widget.clock()),
    );
    if (selected == null || !mounted) return;
    final minute = selected.hour * 60 + selected.minute;
    if (_medicationDailyTimesMinutes.contains(minute)) return;
    setState(() => _medicationDailyTimesMinutes = [
          ..._medicationDailyTimesMinutes,
          minute
        ]..sort());
  }

  String _formatDailyMinute(int minute) =>
      const PersianDateTimeFormatter().formatMinuteOfDay(minute);

  @override
  void dispose() {
    _titleController.removeListener(_syncMedicationNameFromTitle);
    _medicationNameController.removeListener(_syncTitleFromMedicationName);
    _titleController.dispose();
    _medicationNameController.dispose();
    _amountController.dispose();
    _customUnitController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMedication = _subjectType == TrackedSubjectType.medicationReminder;
    return AlertDialog(
      title: const Text('موضوع جدید'),
      content: SingleChildScrollView(
        key: const Key('tracked-subject-create-dialog-scroll'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            YadNegarGroupedActionList(
              groups: [
                YadNegarActionGroup(
                  title: 'نوع موضوع',
                  icon: Icons.category_outlined,
                  rows: [
                    YadNegarActionRow<TrackedSubjectType>(
                      id: 'tracked-subject-create-type',
                      menuKey: const Key('tracked-subject-create-type'),
                      valueKey: const Key('tracked-subject-create-type-value'),
                      title: 'نوع موضوع',
                      icon: Icons.category_outlined,
                      emptyLabel: 'انتخاب نوع موضوع',
                      value: trackedSubjectTypeLabel(_subjectType),
                      presets: TrackedSubjectType.values
                          .map(
                            (type) => YadNegarActionPreset<TrackedSubjectType>(
                              id: type.name,
                              label: trackedSubjectTypeLabel(type),
                              value: type,
                            ),
                          )
                          .toList(growable: false),
                      includeCustomAction: false,
                      onPresetSelected: (value) => _selectType(value),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            YadNegarGroupedActionList(
              key: const Key('tracked-subject-create-title-list'),
              groups: [
                YadNegarActionGroup(
                  title: 'مشخصات موضوع',
                  icon: Icons.edit_note_outlined,
                  rows: [
                    YadNegarActionRow<String>(
                      id: 'tracked-subject-create-title',
                      menuKey: const Key('tracked-subject-create-title-menu'),
                      valueKey: const Key('tracked-subject-create-title-value'),
                      title: 'عنوان موضوع',
                      icon: Icons.edit_note_outlined,
                      emptyLabel: 'افزودن عنوان موضوع',
                      value: _titleController.text.trim().isEmpty
                          ? null
                          : _titleController.text.trim(),
                      presets: const <YadNegarActionPreset<String>>[],
                      onPresetSelected: (_) {},
                      onCustomSelected: () => _editCreateTextValue(
                        controller: _titleController,
                        title: 'عنوان موضوع',
                        fieldKey: const Key('tracked-subject-input'),
                        cancelKey: const Key('tracked-subject-input-cancel'),
                        confirmKey: const Key('tracked-subject-input-confirm'),
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      customLabel: 'ویرایش عنوان موضوع',
                      onClear: _titleController.text.trim().isEmpty
                          ? null
                          : () => setState(_titleController.clear),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (isMedication) ...[
              const SizedBox(height: 12),
              YadNegarGroupedActionList(
                key: const Key('tracked-subject-create-medication-details'),
                groups: [
                  YadNegarActionGroup(
                    title: 'مشخصات دارو',
                    icon: Icons.medication_outlined,
                    rows: [
                      YadNegarActionRow<String>(
                        id: 'tracked-subject-create-medication-name',
                        menuKey: const Key(
                          'tracked-subject-create-medication-name-menu',
                        ),
                        valueKey: const Key(
                          'tracked-subject-create-medication-name-value',
                        ),
                        title: 'نام دارو',
                        icon: Icons.medication_outlined,
                        emptyLabel: 'افزودن نام دارو',
                        value: _medicationNameController.text.trim().isEmpty
                            ? null
                            : _medicationNameController.text.trim(),
                        presets: const <YadNegarActionPreset<String>>[],
                        onPresetSelected: (_) {},
                        onCustomSelected: () => _editCreateTextValue(
                          controller: _medicationNameController,
                          title: 'نام دارو',
                          fieldKey: const Key(
                            'tracked-subject-create-medication-name',
                          ),
                          cancelKey: const Key(
                            'tracked-subject-create-medication-name-cancel',
                          ),
                          confirmKey: const Key(
                            'tracked-subject-create-medication-name-confirm',
                          ),
                        ),
                        customLabel: 'ویرایش نام دارو',
                        onClear: _medicationNameController.text.trim().isEmpty
                            ? null
                            : () => setState(_medicationNameController.clear),
                      ),
                      YadNegarActionRow<String>(
                        id: 'tracked-subject-create-medication-amount',
                        menuKey: const Key(
                          'tracked-subject-create-medication-amount-menu',
                        ),
                        valueKey: const Key(
                          'tracked-subject-create-medication-amount-value',
                        ),
                        title: 'مقدار مصرف',
                        icon: Icons.scale_outlined,
                        emptyLabel: 'افزودن مقدار مصرف',
                        value: _amountController.text.trim().isEmpty
                            ? null
                            : _amountController.text.trim(),
                        presets: const <YadNegarActionPreset<String>>[],
                        onPresetSelected: (_) {},
                        onCustomSelected: () => _editCreateTextValue(
                          controller: _amountController,
                          title: 'مقدار مصرف',
                          fieldKey: const Key(
                            'tracked-subject-create-medication-amount',
                          ),
                          cancelKey: const Key(
                            'tracked-subject-create-medication-amount-cancel',
                          ),
                          confirmKey: const Key(
                            'tracked-subject-create-medication-amount-confirm',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        customLabel: 'ویرایش مقدار مصرف',
                        onClear: _amountController.text.trim().isEmpty
                            ? null
                            : () => setState(_amountController.clear),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              YadNegarGroupedActionList(
                groups: [
                  YadNegarActionGroup(
                    title: 'واحد مقدار',
                    icon: Icons.straighten_outlined,
                    rows: [
                      YadNegarActionRow<String>(
                        id: 'tracked-subject-create-medication-unit',
                        menuKey:
                            const Key('tracked-subject-create-medication-unit'),
                        valueKey: const Key(
                            'tracked-subject-create-medication-unit-value'),
                        title: 'واحد مقدار',
                        icon: Icons.straighten_outlined,
                        emptyLabel: 'انتخاب واحد مقدار',
                        value: _customUnit ? 'واحد دلخواه' : _unit,
                        presets: [
                          ..._units.map(
                            (unit) => YadNegarActionPreset<String>(
                              id: unit,
                              label: unit,
                              value: unit,
                            ),
                          ),
                          const YadNegarActionPreset<String>(
                            id: 'custom',
                            label: 'واحد دیگر / ورود دستی',
                            value: 'custom',
                          ),
                        ],
                        includeCustomAction: false,
                        onPresetSelected: (value) => setState(() {
                          _customUnit = value == 'custom';
                          if (!_customUnit) _unit = value;
                        }),
                      ),
                    ],
                  ),
                ],
              ),
              if (_customUnit) ...[
                const SizedBox(height: 10),
                YadNegarGroupedActionList(
                  groups: [
                    YadNegarActionGroup(
                      title: 'واحد دلخواه',
                      icon: Icons.edit_outlined,
                      rows: [
                        YadNegarActionRow<String>(
                          id: 'tracked-subject-create-medication-custom-unit',
                          menuKey: const Key(
                            'tracked-subject-create-medication-custom-unit-menu',
                          ),
                          valueKey: const Key(
                            'tracked-subject-create-medication-custom-unit-value',
                          ),
                          title: 'واحد دلخواه',
                          icon: Icons.edit_outlined,
                          emptyLabel: 'ورود واحد دلخواه',
                          value: _customUnitController.text.trim().isEmpty
                              ? null
                              : _customUnitController.text.trim(),
                          presets: const <YadNegarActionPreset<String>>[],
                          onPresetSelected: (_) {},
                          onCustomSelected: () => _editCreateTextValue(
                            controller: _customUnitController,
                            title: 'واحد دلخواه',
                            fieldKey: const Key(
                              'tracked-subject-create-medication-custom-unit',
                            ),
                            cancelKey: const Key(
                              'tracked-subject-create-medication-custom-unit-cancel',
                            ),
                            confirmKey: const Key(
                              'tracked-subject-create-medication-custom-unit-confirm',
                            ),
                          ),
                          customLabel: 'ویرایش واحد دلخواه',
                          onClear: _customUnitController.text.trim().isEmpty
                              ? null
                              : () => setState(_customUnitController.clear),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              YadNegarGroupedActionList(
                groups: [
                  YadNegarActionGroup(
                    title: 'روش برنامه‌ریزی مصرف',
                    icon: Icons.schedule_outlined,
                    rows: [
                      YadNegarActionRow<MedicationScheduleMode>(
                        id: 'tracked-subject-create-medication-schedule-mode',
                        menuKey: const Key(
                            'tracked-subject-create-medication-schedule-mode'),
                        valueKey: const Key(
                            'tracked-subject-create-medication-schedule-mode-value'),
                        title: 'روش برنامه‌ریزی مصرف',
                        icon: Icons.schedule_outlined,
                        emptyLabel: 'انتخاب روش برنامه‌ریزی',
                        value: switch (_medicationScheduleMode) {
                          MedicationScheduleMode.fixedFromFirstConsumption =>
                            'فاصله ثابت از اولین مصرف واقعی',
                          MedicationScheduleMode.fixedInterval ||
                          MedicationScheduleMode.floatingFromLastConsumption =>
                            'فاصله شناور از آخرین مصرف واقعی',
                          MedicationScheduleMode.dailyTimes =>
                            'ساعت‌های مشخص روزانه',
                        },
                        presets: const [
                          YadNegarActionPreset<MedicationScheduleMode>(
                            id: 'fixed',
                            label: 'فاصله ثابت از اولین مصرف واقعی',
                            value: MedicationScheduleMode
                                .fixedFromFirstConsumption,
                          ),
                          YadNegarActionPreset<MedicationScheduleMode>(
                            id: 'floating',
                            label: 'فاصله شناور از آخرین مصرف واقعی',
                            value: MedicationScheduleMode
                                .floatingFromLastConsumption,
                          ),
                          YadNegarActionPreset<MedicationScheduleMode>(
                            id: 'daily',
                            label: 'ساعت‌های مشخص روزانه',
                            value: MedicationScheduleMode.dailyTimes,
                          ),
                        ],
                        includeCustomAction: false,
                        onPresetSelected: (value) =>
                            setState(() => _medicationScheduleMode = value),
                      ),
                    ],
                  ),
                ],
              ),
              if (_medicationScheduleMode !=
                  MedicationScheduleMode.dailyTimes) ...[
                const SizedBox(height: 10),
                YadNegarGroupedActionList(
                  groups: [
                    YadNegarActionGroup(
                      title: 'فاصله مصرف',
                      icon: Icons.schedule_outlined,
                      rows: [
                        YadNegarActionRow<String>(
                          id: 'tracked-subject-create-medication-interval',
                          menuKey: const Key(
                            'tracked-subject-create-medication-interval-menu',
                          ),
                          valueKey: const Key(
                            'tracked-subject-create-medication-interval-value',
                          ),
                          title: 'فاصله مصرف (ساعت)',
                          icon: Icons.schedule_outlined,
                          emptyLabel: 'افزودن فاصله مصرف',
                          value: _intervalController.text.trim().isEmpty
                              ? null
                              : _intervalController.text.trim(),
                          presets: const <YadNegarActionPreset<String>>[],
                          onPresetSelected: (_) {},
                          onCustomSelected: () => _editCreateTextValue(
                            controller: _intervalController,
                            title: 'فاصله مصرف (ساعت)',
                            fieldKey: const Key(
                              'tracked-subject-create-medication-interval',
                            ),
                            cancelKey: const Key(
                              'tracked-subject-create-medication-interval-cancel',
                            ),
                            confirmKey: const Key(
                              'tracked-subject-create-medication-interval-confirm',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          customLabel: 'ویرایش فاصله مصرف',
                          onClear: _intervalController.text.trim().isEmpty
                              ? null
                              : () => setState(_intervalController.clear),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
              if (_medicationScheduleMode ==
                  MedicationScheduleMode.dailyTimes) ...[
                const SizedBox(height: 10),
                const Text('ساعت‌های مصرف روزانه'),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    ..._medicationDailyTimesMinutes.map((minute) => InputChip(
                          key: Key(
                              'tracked-subject-create-medication-daily-time-$minute'),
                          label: Text(_formatDailyMinute(minute)),
                          onDeleted: () => setState(() =>
                              _medicationDailyTimesMinutes.remove(minute)),
                        )),
                    ActionChip(
                      key: const Key(
                          'tracked-subject-create-medication-add-time'),
                      avatar: const Icon(Icons.add, size: 18),
                      label: const Text('افزودن ساعت'),
                      onPressed: _addMedicationDailyTime,
                    ),
                  ],
                ),
              ],
            ],
            if (_validationMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _validationMessage!,
                key: const Key('tracked-subject-create-validation'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onCancel,
          child: const Text('لغو'),
        ),
        FilledButton(
          key: const Key('tracked-subject-save'),
          onPressed: _submit,
          child: const Text('ذخیره'),
        ),
      ],
    );
  }
}
