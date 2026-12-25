import 'dart:async';

import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/yadnegar_outlined_item_card.dart';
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

typedef TrackedSubjectHomeClock = DateTime Function();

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
  List<YadNegarProject> _projects = const <YadNegarProject>[];
  List<YadNegarCategory> _categories = const <YadNegarCategory>[];
  List<YadNegarTag> _tags = const <YadNegarTag>[];
  bool _projectsLoaded = false;
  bool _isLoading = true;
  String? _errorMessage;
  String _query = '';
  TrackedSubjectType? _selectedSubjectType;
  TrackedSubjectNextActionBucket? _selectedNextActionBucket;
  String? _selectedProjectId;
  String? _selectedCategoryId;
  String? _selectedTagId;
  bool _isBottomNavigationVisible = true;
  double _bottomNavigationScrollDistance = 0;
  int _bottomNavigationScrollDirection = 0;
  static const double _bottomNavigationScrollThreshold = 28;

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
    _reload();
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
    return _searchTrackedSubjects.search(
      subjects: visible,
      followUpsBySubject: _followUps,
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

      if (!mounted) {
        return;
      }
      setState(() {
        _subjects = List<TimelineItem>.unmodifiable(sorted);
        _followUps = Map<String, List<TimelineItem>>.unmodifiable(followUps);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _errorMessage = 'بارگذاری موضوعات و ثبت‌ها انجام نشد.';
      });
    }
  }

  Future<void> _createSubject() async {
    final draft = await showDialog<_TrackedSubjectDraft>(
      context: context,
      builder: (dialogContext) => _TrackedSubjectCreateDialog(
        onCancel: () => Navigator.of(dialogContext).pop(),
        onSave: (value) => Navigator.of(dialogContext).pop(value),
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
        replaceReminderRecurrence: true,
        reminderRecurrence: TimelineReminderRecurrence.none,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _addFollowUpFromHome(TimelineItem subject) async {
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
    final saved = await showFollowUpEditorSheet(
      context,
      subject: subject,
      addFollowUp: widget.addFollowUp,
      editTimelineItem: widget.editTimelineItem,
      initialType: rootType.defaultEntryType,
      initialReminderKind: rootType.defaultReminderKind,
      initialReminderAt: isMedication || rootType == TrackedSubjectType.reminder
          ? subject.reminderAt
          : null,
      initialScheduledAt: isMedication
          ? subject.medicationNextDueAt ??
              (subject.effectiveMedicationScheduleMode ==
                      MedicationScheduleMode.dailyTimes
                  ? subject.medicationDueAfter(widget.clock())
                  : null)
          : null,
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
        reminderSynced = result == TimelineReminderScheduleResult.scheduled;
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
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    child: Text('نوع موضوع',
                        style: TextStyle(
                            color: _muted, fontWeight: FontWeight.w700)),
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
                            color: _muted, fontWeight: FontWeight.w700)),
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
                                  color: _muted, fontWeight: FontWeight.w700),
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
                              color: _muted, fontWeight: FontWeight.w700)),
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
                              color: _muted, fontWeight: FontWeight.w700)),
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
                              color: _muted, fontWeight: FontWeight.w700)),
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
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: ClipRect(
        child: AnimatedContainer(
          key: const Key('tracked-subject-bottom-navigation-container'),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: _isBottomNavigationVisible
              ? 144 + MediaQuery.viewPaddingOf(context).bottom
              : 0,
          color: theme.colorScheme.surface,
          child: _isBottomNavigationVisible
              ? SafeArea(
                  top: false,
                  maintainBottomViewPadding: true,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 64,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Theme(
                              data: theme.copyWith(
                                  shadowColor: Colors.transparent),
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
                          ),
                        ),
                      ),
                      Expanded(
                        child: NavigationBar(
                          key: const Key('tracked-subject-bottom-navigation'),
                          selectedIndex: 0,
                          backgroundColor: theme.colorScheme.surface,
                          elevation: 1,
                          destinations: const [
                            NavigationDestination(
                              icon: Icon(Icons.event_note_outlined),
                              selectedIcon: Icon(Icons.event_note),
                              label: 'موضوعات',
                            ),
                            NavigationDestination(
                              icon: Icon(Icons.timeline_outlined),
                              selectedIcon: Icon(Icons.timeline),
                              label: 'خط زمانی',
                            ),
                            NavigationDestination(
                              icon: Icon(Icons.more_horiz),
                              label: 'بیشتر',
                            ),
                          ],
                          onDestinationSelected: (index) {
                            switch (index) {
                              case 0:
                                return;
                              case 1:
                                _openTimeline();
                                return;
                              case 2:
                                _showMore();
                                return;
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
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
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth != 0 ||
            notification.metrics.axis != Axis.vertical) {
          return false;
        }
        if (notification.metrics.pixels <=
            notification.metrics.minScrollExtent + 1) {
          _bottomNavigationScrollDistance = 0;
          _bottomNavigationScrollDirection = 0;
          if (!_isBottomNavigationVisible && mounted) {
            setState(() => _isBottomNavigationVisible = true);
          }
          return false;
        }
        if (notification is! ScrollUpdateNotification) return false;
        final delta = notification.scrollDelta ?? 0;
        if (delta.abs() < 0.5) return false;
        final direction = delta > 0 ? 1 : -1;
        if (direction != _bottomNavigationScrollDirection) {
          _bottomNavigationScrollDirection = direction;
          _bottomNavigationScrollDistance = delta.abs();
        } else {
          _bottomNavigationScrollDistance += delta.abs();
        }
        if (_bottomNavigationScrollDistance >=
            _bottomNavigationScrollThreshold) {
          final shouldShow = direction < 0;
          if (_isBottomNavigationVisible != shouldShow && mounted) {
            setState(() => _isBottomNavigationVisible = shouldShow);
          }
          _bottomNavigationScrollDistance = 0;
        }
        return false;
      },
      child: RefreshIndicator(
        color: _primary,
        onRefresh: () async {
          await _reload();
          await _reloadProjects();
        },
        child: ListView(
          key: const Key('tracked-subject-home-scroll'),
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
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
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF007A55),
                    ),
                  ),
                ),
                Text(
                  widget.dateTimeFormatter
                      .persianDigits('${visibleSubjects.length} موضوع'),
                  style:
                      TextStyle(color: _primary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_subjects.isEmpty)
              _buildEmptyState()
            else if (visibleSubjects.isEmpty)
              _buildSearchEmptyState()
            else
              for (final subject in visibleSubjects) ...[
                _buildSubjectCard(subject),
                const SizedBox(height: YadNegarOutlinedItemCard.gap),
              ],
          ],
        ),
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
                fontWeight: FontWeight.w700,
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
    return YadNegarOutlinedItemCard(
      child: Dismissible(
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
      TrackedSubjectType.followUp => 'افزودن پیگیری',
      TrackedSubjectType.medicationReminder => 'مصرف کردم',
      TrackedSubjectType.note => 'افزودن یادداشت',
      TrackedSubjectType.reminder => 'افزودن یادآور',
      TrackedSubjectType.contact => 'ثبت تماس',
      TrackedSubjectType.eventMeeting => 'ثبت رویداد',
      TrackedSubjectType.idea => 'افزودن ایده',
    };
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add_comment_outlined, color: _primary),
          SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(color: _primary, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCardBody(TimelineItem subject) {
    final followUps = _followUps[subject.id] ?? const <TimelineItem>[];
    final subjectType = subject.rootSubjectType ?? TrackedSubjectType.followUp;
    final isMedicationSubject =
        subjectType == TrackedSubjectType.medicationReminder;
    final visual = YadNegarTopicVisualConfig.forType(
      subjectType,
      brightness: Theme.of(context).brightness,
    );
    final latest = isMedicationSubject
        ? latestMedicationConsumptionEntry(followUps)
        : latestTrackedSubjectHomeActivity(followUps, parentId: subject.id);
    final latestAt = latest == null
        ? null
        : isMedicationSubject
            ? latest.actualTakenAt ?? latest.occurredAt!
            : latest.timelineAt;
    TimelineItem? activeMedicationReminder;
    if (isMedicationSubject) {
      for (final entry in followUps) {
        if (entry.isMedicationConsumptionReminder &&
            entry.parentId == subject.id) {
          activeMedicationReminder = entry;
          break;
        }
      }
    }
    // Older builds may have persisted the setup reminder's planned time on
    // the first dose event. The active schedule's frozen anchor identifies
    // that event as the baseline, so Home must not call it early/late.
    final firstDoseAt = firstMedicationConsumptionAt(followUps);
    // The earliest actual dose is the anchor for the medication schedule.
    // Never compare that baseline dose with the setup-time plan on Home,
    // including legacy records whose event still carries the old planned time.
    final isFirstDoseBaseline = latest != null &&
        firstDoseAt != null &&
        (latest.actualTakenAt ?? latest.occurredAt) == firstDoseAt;
    final latestScheduledAt = isFirstDoseBaseline ? null : latest?.scheduledAt;

    return InkWell(
      key: Key('tracked-subject-${subject.id}'),
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openSubject(subject),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 12),
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    subject.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    trackedSubjectTypeLabel(subjectType),
                    key: Key('tracked-subject-category-label-${subject.id}'),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  if (latest == null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        key: Key(
                            'tracked-subject-add-first-follow-up-${subject.id}'),
                        onPressed: () => _addFollowUpFromHome(subject),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          isMedicationSubject ? 'مصرف کردم' : 'ثبت پیگیری',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                  else ...[
                    Text(
                      isMedicationSubject ? 'مصرف کردم' : 'پیگیری',
                      key: Key('tracked-subject-latest-label-${subject.id}'),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    if (latest.text.trim().isNotEmpty &&
                        latest.text.trim() !=
                            (isMedicationSubject ? 'مصرف کردم' : 'پیگیری')) ...[
                      const SizedBox(height: 2),
                      Text(
                        latest.text.trim(),
                        key: const Key('full-home-latest-follow-up-text'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 4),
                    if (isMedicationSubject)
                      Text(
                        latestScheduledAt == null
                            ? 'زمان برنامه‌ریزی‌شده: ثبت نشده'
                            : 'زمان برنامه‌ریزی‌شده: ${widget.dateTimeFormatter.formatFullDateTime(latestScheduledAt)}',
                        key: Key(
                            'tracked-subject-medication-planned-${subject.id}'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    Text(
                      isMedicationSubject
                          ? 'مصرف واقعی: ${widget.dateTimeFormatter.formatFullDateTime(latestAt!)}'
                          : widget.dateTimeFormatter
                              .formatFullDateTime(latestAt!),
                      key:
                          Key('tracked-subject-latest-date-time-${subject.id}'),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (isMedicationSubject)
                      MedicationConsumptionTimingBadge(
                        recordId: 'home-${subject.id}',
                        scheduledAt: latestScheduledAt,
                        actualTakenAt:
                            latest.actualTakenAt ?? latest.occurredAt!,
                        durationFormatter: widget.durationFormatter,
                      ),
                    _ElapsedSinceLatestLabel(
                      key: Key('tracked-subject-relative-${subject.id}'),
                      occurredAt: latestAt,
                      formatter: widget.durationFormatter,
                      now: widget.clock,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: 'نوع موضوع: ${trackedSubjectTypeLabel(subjectType)}',
                  image: true,
                  child: Container(
                    key: Key('tracked-subject-type-icon-${subject.id}'),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: visual.background,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      visual.icon,
                      size: 30,
                      color: visual.foreground,
                    ),
                  ),
                ),
                PopupMenuButton<TrackedSubjectDetailInitialAction>(
                  key: Key('tracked-subject-actions-${subject.id}'),
                  tooltip: 'عملیات موضوع',
                  padding: EdgeInsets.zero,
                  child: SizedBox(
                    width: 56,
                    height: 40,
                    child: Center(
                      child: Icon(
                        Icons.more_vert,
                        size: 20,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  onSelected: (action) =>
                      _openSubject(subject, initialAction: action),
                  itemBuilder: (context) => [
                    const PopupMenuItem<TrackedSubjectDetailInitialAction>(
                      key: Key('tracked-subject-action-edit'),
                      value: TrackedSubjectDetailInitialAction.edit,
                      child: Text('ویرایش'),
                    ),
                    const PopupMenuItem<TrackedSubjectDetailInitialAction>(
                      key: Key('tracked-subject-action-delete'),
                      value: TrackedSubjectDetailInitialAction.delete,
                      child: Text('حذف'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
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
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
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
              color: Colors.green.shade700,
              fontWeight: FontWeight.w600,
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
  });

  final VoidCallback onCancel;
  final ValueChanged<_TrackedSubjectDraft> onSave;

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

  Future<void> _addMedicationDailyTime() async {
    final selected = await showYadNegarPersianTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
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
      '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<TrackedSubjectType>(
              key: const Key('tracked-subject-create-type'),
              initialValue: _subjectType,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'نوع موضوع',
                border: OutlineInputBorder(),
              ),
              items: TrackedSubjectType.values
                  .map(
                    (type) => DropdownMenuItem<TrackedSubjectType>(
                      value: type,
                      child: TrackedSubjectTypeOption(type: type),
                    ),
                  )
                  .toList(),
              onChanged: _selectType,
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('tracked-subject-input'),
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'عنوان موضوع',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
            if (isMedication) ...[
              const SizedBox(height: 12),
              TextField(
                key: const Key('tracked-subject-create-medication-name'),
                controller: _medicationNameController,
                decoration: const InputDecoration(
                  labelText: 'نام دارو',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('tracked-subject-create-medication-amount'),
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'مقدار مصرف',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                key: const Key('tracked-subject-create-medication-unit'),
                initialValue: _customUnit ? 'custom' : _unit,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'واحد مقدار',
                  border: OutlineInputBorder(),
                ),
                items: [
                  ..._units.map((unit) =>
                      DropdownMenuItem(value: unit, child: Text(unit))),
                  const DropdownMenuItem(
                    value: 'custom',
                    child: Text('واحد دیگر / ورود دستی'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _customUnit = value == 'custom';
                    if (!_customUnit) _unit = value;
                  });
                },
              ),
              if (_customUnit) ...[
                const SizedBox(height: 10),
                TextField(
                  key: const Key(
                      'tracked-subject-create-medication-custom-unit'),
                  controller: _customUnitController,
                  decoration: const InputDecoration(
                    labelText: 'واحد دلخواه',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              DropdownButtonFormField<MedicationScheduleMode>(
                key: const Key(
                    'tracked-subject-create-medication-schedule-mode'),
                initialValue: _medicationScheduleMode,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'روش برنامه‌ریزی مصرف',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: MedicationScheduleMode.fixedFromFirstConsumption,
                    child: Text('فاصله ثابت از اولین مصرف واقعی'),
                  ),
                  DropdownMenuItem(
                    value: MedicationScheduleMode.floatingFromLastConsumption,
                    child: Text('فاصله شناور از آخرین مصرف واقعی'),
                  ),
                  DropdownMenuItem(
                    value: MedicationScheduleMode.dailyTimes,
                    child: Text('ساعت‌های مشخص روزانه'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _medicationScheduleMode = value);
                  }
                },
              ),
              if (_medicationScheduleMode !=
                  MedicationScheduleMode.dailyTimes) ...[
                const SizedBox(height: 10),
                TextField(
                  key: const Key('tracked-subject-create-medication-interval'),
                  controller: _intervalController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'فاصله مصرف (ساعت)',
                    hintText: 'مثلاً ۸',
                    border: OutlineInputBorder(),
                  ),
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
