import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable, listEquals;
import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_item_card.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_menu_button.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/core/presentation/persian_duration_formatter.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/core/time/yadnegar_temporal_engine.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/event_timing_policy.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/presentation/project_scope.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_sheet.dart';
import 'package:yadnegar/features/timeline/presentation/medication_consumption_timing_badge.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_pdf_actions.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_pdf_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_item_type_presentation.dart';
import 'package:yadnegar/features/timeline/application/manage_subject_checklist.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/subject_checklist_section.dart';

typedef TrackedSubjectDetailClock = DateTime Function();

enum TrackedSubjectDetailInitialAction { edit, delete }

class _FollowUpTimelineEntry {
  const _FollowUpTimelineEntry({required this.followUp});
  final TimelineItem followUp;
  DateTime get sortAt => followUp.timelineAt;
}

String _formatMedicationAmount(double? value) {
  if (value == null) return '';
  final wholeValue = value.truncateToDouble();
  return value == wholeValue ? value.toInt().toString() : value.toString();
}

class TrackedSubjectDetail extends StatefulWidget {
  const TrackedSubjectDetail({
    super.key,
    required this.subject,
    required this.loadFollowUps,
    required this.addFollowUp,
    required this.editTimelineItem,
    this.deleteTimelineItem,
    this.restoreTimelineItem,
    this.reminderScheduler,
    this.recordMedicationConsumption,
    this.manageTaxonomy,
    this.loadSubjects,
    this.temporalContextRevision,
    this.initialAction,
    this.clock = DateTime.now,
    this.dateTimeFormatter = const PersianDateTimeFormatter(),
    this.durationFormatter = const PersianDurationFormatter(),
  });

  final TimelineItem subject;
  final LoadTimelineFollowUps loadFollowUps;
  final AddTimelineFollowUp addFollowUp;
  final EditTimelineItem editTimelineItem;
  final DeleteTimelineItem? deleteTimelineItem;
  final RestoreTimelineItem? restoreTimelineItem;
  final TimelineReminderScheduler? reminderScheduler;
  final RecordMedicationConsumption? recordMedicationConsumption;
  final ManageTaxonomy? manageTaxonomy;
  final LoadTrackedSubjects? loadSubjects;
  final ValueListenable<int>? temporalContextRevision;
  final TrackedSubjectDetailInitialAction? initialAction;
  final TrackedSubjectDetailClock clock;
  final PersianDateTimeFormatter dateTimeFormatter;
  final PersianDurationFormatter durationFormatter;

  @override
  State<TrackedSubjectDetail> createState() => _TrackedSubjectDetailState();
}

class _TrackedSubjectDetailState extends State<TrackedSubjectDetail> {
  late TimelineItem _subject;
  List<TimelineItem> _followUps = const <TimelineItem>[];
  YadNegarCategory? _category;
  List<YadNegarCategory> _availableCategories = const <YadNegarCategory>[];
  List<YadNegarTag> _tags = const <YadNegarTag>[];
  bool _categoryLoading = false;
  bool _categoryLoadFailed = false;
  YadNegarProject? _project;
  bool _projectLoadStarted = false;
  bool _isLoading = true;
  final Set<String> _recordingMedicationIds = <String>{};
  final Map<String, GlobalKey<YadNegarFloatingMenuButtonState<String>>>
      _timelineActionMenuKeys = {};
  String? _errorMessage;
  Timer? _relativeTimeRefreshTimer;
  int _loadGeneration = 0;

  TimelineItem? get _latestOrdinaryFollowUp {
    final entries = _followUps
        .where((item) =>
            item.isFollowUp &&
            item.reminderKind == TimelineReminderKind.standard)
        .toList()
      ..sort((left, right) {
        final created = left.createdAt.compareTo(right.createdAt);
        return created != 0 ? created : left.id.compareTo(right.id);
      });
    return entries.isEmpty ? null : entries.last;
  }

  @override
  void initState() {
    super.initState();
    _relativeTimeRefreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    widget.temporalContextRevision?.addListener(_onTemporalContextChanged);
    _subject = widget.subject;
    _reload().then((_) {
      final action = widget.initialAction;
      if (action == null || !mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (action == TrackedSubjectDetailInitialAction.delete &&
            _errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'اطلاعات پیگیری‌ها بارگذاری نشد؛ برای جلوگیری از حذف ناقص، حذف انجام نشد.'),
            ),
          );
          return;
        }
        switch (action) {
          case TrackedSubjectDetailInitialAction.edit:
            _editSubject();
            break;
          case TrackedSubjectDetailInitialAction.delete:
            _deleteSubject();
            break;
        }
      });
    });
    _reloadCategory();
  }

  @override
  void didUpdateWidget(covariant TrackedSubjectDetail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.temporalContextRevision != widget.temporalContextRevision) {
      oldWidget.temporalContextRevision
          ?.removeListener(_onTemporalContextChanged);
      widget.temporalContextRevision?.addListener(_onTemporalContextChanged);
    }
  }

  @override
  void dispose() {
    widget.temporalContextRevision?.removeListener(_onTemporalContextChanged);
    _relativeTimeRefreshTimer?.cancel();
    _timelineActionMenuKeys.clear();
    super.dispose();
  }

  GlobalKey<YadNegarFloatingMenuButtonState<String>> _timelineActionMenuKey(
      String eventId) {
    return _timelineActionMenuKeys.putIfAbsent(
      eventId,
      () => GlobalKey<YadNegarFloatingMenuButtonState<String>>(),
    );
  }

  String _relativeDeadlineLabel({
    required DateTime deadline,
    required DateTime now,
    bool hasTime = true,
    required String futureLabel,
    required String overdueLabel,
    required String nowLabel,
  }) {
    if (!hasTime) {
      final today = DateTime(now.year, now.month, now.day);
      final date = DateTime(deadline.year, deadline.month, deadline.day);
      final days = YadNegarTemporalEngine.calendarDayDifference(today, date);
      if (days == 0) return nowLabel;
      if (days < 0) return '$overdueLabel ${-days} روز گذشته';
      return '$futureLabel $days روز مانده';
    }
    final until = deadline.difference(now);
    if (until.inSeconds.abs() < 60) return nowLabel;
    if (until.isNegative) {
      return '$overdueLabel ${widget.durationFormatter.format(now.difference(deadline))} گذشته';
    }
    return '$futureLabel ${widget.durationFormatter.format(until)} مانده';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_projectLoadStarted) {
      _projectLoadStarted = true;
      _reloadProject();
    }
  }

  Future<void> _reloadProject() async {
    final scope = ProjectScope.maybeOf(context);
    final projectId = _subject.projectId;
    if (scope == null || projectId == null) {
      if (mounted) setState(() => _project = null);
      return;
    }
    try {
      final projects = await scope.manageProjects.list();
      if (!mounted) return;
      YadNegarProject? match;
      for (final project in projects) {
        if (project.id == projectId) {
          match = project;
          break;
        }
      }
      setState(() => _project = match);
    } catch (_) {
      // Project metadata must not block the subject timeline.
    }
  }

  Future<void> _reloadCategory() async {
    final categoryId = _subject.categoryId;
    final taxonomy = widget.manageTaxonomy;
    if (taxonomy == null) {
      if (mounted) {
        setState(() {
          _category = null;
          _availableCategories = const <YadNegarCategory>[];
          _tags = const <YadNegarTag>[];
          _categoryLoading = false;
          _categoryLoadFailed = false;
        });
      }
      return;
    }
    if (mounted) {
      setState(() {
        _categoryLoading = true;
        _categoryLoadFailed = false;
      });
    }
    try {
      final categories = await taxonomy.listCategories();
      final tags = await taxonomy.listTags();
      if (!mounted) return;
      YadNegarCategory? match;
      for (final category in categories) {
        if (category.id == categoryId) {
          match = category;
          break;
        }
      }
      final selectedTags = tags
          .where((tag) => _subject.tagIds.contains(tag.id))
          .toList(growable: false);
      setState(() {
        _category = match;
        _availableCategories = categories;
        _tags = selectedTags;
        _categoryLoading = false;
        _categoryLoadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _categoryLoading = false;
        _categoryLoadFailed = true;
      });
    }
  }

  void _onTemporalContextChanged() {
    unawaited(_reload());
  }

  Future<void> _setReminderEnabled(
    TimelineItem item,
    bool enabled,
  ) async {
    if (item.reminderAt == null || item.isMedicationConsumptionReminder) {
      return;
    }
    try {
      final updated = await widget.editTimelineItem.update(
        id: item.id,
        text: item.text,
        replaceReminderEnabled: true,
        reminderEnabled: enabled,
      );
      await _syncReminder(updated);
      if (!mounted) return;
      setState(() {
        if (_subject.id == updated.id) _subject = updated;
        _followUps = _followUps
            .map(
                (candidate) => candidate.id == updated.id ? updated : candidate)
            .toList(growable: false);
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تغییر وضعیت یادآور انجام نشد.')),
      );
    }
  }

  Future<void> _reload() async {
    final generation = ++_loadGeneration;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final loadSubjects = widget.loadSubjects;
      TimelineItem? refreshedSubject;
      late final List<TimelineItem> followUps;
      if (loadSubjects != null) {
        final homeData = await loadSubjects.loadHomeData();
        for (final candidate in <TimelineItem>[
          ...homeData.subjects,
          ...homeData.archivedSubjects,
        ]) {
          if (candidate.id == _subject.id) {
            refreshedSubject = candidate;
            break;
          }
        }
        followUps = homeData.followUpsBySubject[_subject.id] ??
            homeData.archivedFollowUpsBySubject[_subject.id] ??
            const <TimelineItem>[];
      } else {
        followUps = await widget.loadFollowUps.load(_subject.id);
      }
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        if (refreshedSubject != null) _subject = refreshedSubject;
        _followUps = followUps;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'بارگذاری اطلاعات انجام نشد.';
      });
    }
  }

  void _applyMedicationReminderMirror(TimelineItem active) {
    if (!mounted) return;
    setState(() {
      _subject = TimelineItem(
        id: _subject.id,
        type: _subject.type,
        text: _subject.text,
        createdAt: _subject.createdAt,
        description: _subject.description,
        subjectType: _subject.subjectType,
        projectId: _subject.projectId,
        categoryId: _subject.categoryId,
        tagIds: _subject.tagIds,
        timeZoneId: active.timeZoneId ?? _subject.timeZoneId,
        nextActionAt: _subject.nextActionAt,
        nextActionAtHasTime: _subject.nextActionAtHasTime,
        occurredAt: _subject.occurredAt,
        occurredAtHasTime: _subject.occurredAtHasTime,
        reminderAt: active.reminderAt,
        reminderAtHasTime: active.reminderAtHasTime,
        reminderEnabled: _subject.reminderEnabled,
        reminderRecurrence: _subject.reminderRecurrence,
        reminderKind: _subject.reminderKind,
        followUpStatus: _subject.followUpStatus,
        responseTarget: _subject.responseTarget,
        medicationName: _subject.medicationName,
        medicationAmount: _subject.medicationAmount,
        medicationUnit: _subject.medicationUnit,
        medicationInterval: _subject.medicationInterval,
        medicationScheduleMode: _subject.medicationScheduleMode,
        medicationScheduleAnchorAt: active.medicationScheduleAnchorAt,
        medicationScheduleSourceId: _subject.medicationScheduleSourceId,
        medicationNotificationsEnabled: active.medicationNotificationsEnabled,
        medicationDailyTimesMinutes: _subject.medicationDailyTimesMinutes,
        scheduledAt: active.scheduledAt,
        scheduledAtHasTime: active.scheduledAtHasTime,
        actualTakenAt: active.actualTakenAt,
      );
    });
  }

  Future<bool> _syncReminder(TimelineItem item) async {
    try {
      if (item.reminderAt == null) {
        await widget.reminderScheduler?.cancel(item.id);
        return true;
      }

      final scheduler = widget.reminderScheduler;
      if (scheduler == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('اطلاعات ذخیره شد؛ سرویس یادآور در دسترس نیست.')),
          );
        }
        return false;
      }

      final result = await scheduler.schedule(item);
      if (result == TimelineReminderScheduleResult.skippedDisabled) {
        return true;
      }
      if (result == TimelineReminderScheduleResult.permissionDenied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'اطلاعات ذخیره شد؛ اجازه نمایش اعلان یادآور داده نشد.')),
          );
        }
        return false;
      }
      if (result == TimelineReminderScheduleResult.skippedPast) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'اطلاعات ذخیره شد؛ زمان یادآور گذشته و اعلان زمان‌بندی نشد.')),
          );
        }
        return false;
      }
      return true;
    } catch (_) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('اطلاعات ذخیره شد؛ همگام‌سازی یادآور انجام نشد.')),
      );
      return false;
    }
  }

  Future<bool> _setSubjectMedicationReminder(DateTime? reminderAt) async {
    if (_subject.rootSubjectType != TrackedSubjectType.medicationReminder) {
      return true;
    }
    try {
      final updatedSubject = await widget.editTimelineItem.update(
        id: _subject.id,
        text: _subject.text,
        replaceReminderAt: true,
        reminderAt: reminderAt,
        replaceReminderRecurrence: true,
        reminderRecurrence: TimelineReminderRecurrence.none,
      );
      if (mounted) setState(() => _subject = updatedSubject);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _addFollowUp() async {
    final rootType = _subject.rootSubjectType ?? TrackedSubjectType.followUp;
    final isMedicationSubject =
        rootType == TrackedSubjectType.medicationReminder;

    if (isMedicationSubject) {
      final medicationEntries = _followUps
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
          subject: _subject,
          addFollowUp: widget.addFollowUp,
          editTimelineItem: widget.editTimelineItem,
          existing: medication,
          medicationConsumptionConfirmation: true,
          clock: widget.clock,
          dateTimeFormatter: widget.dateTimeFormatter,
        );
        if (confirmation == null || !mounted) return;
        await _recordMedicationConsumption(
          medication,
          actualTakenAt: confirmation.occurredAt ?? widget.clock(),
        );
        return;
      }
      if (medicationEntries.length > 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'چند یادآور دارو برای این موضوع وجود دارد؛ برای جلوگیری از ثبت تکراری، ابتدا خط زمانی را بررسی کنید.',
            ),
          ),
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
        subject: _subject,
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
        await _recordMedicationConsumption(
          _subject,
          actualTakenAt: actualTakenAt,
          firstDose: true,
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

    await _addOrdinaryFollowUp();
  }

  Future<void> _syncSubjectRemindersAfterArchiveTransition({
    required bool wasArchived,
  }) async {
    if (!_subject.isArchived && !wasArchived) return;
    final linkedItems = <TimelineItem>[_subject, ..._followUps];
    final scheduler = widget.reminderScheduler;
    if (scheduler == null &&
        linkedItems.any((item) => item.reminderAt != null)) {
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
    var allSynced = true;
    for (final item in linkedItems) {
      try {
        if (_subject.isArchived || item.reminderAt == null) {
          await scheduler.cancel(item.id);
        } else {
          await scheduler.schedule(item);
        }
      } catch (_) {
        allSynced = false;
      }
    }
    if (!allSynced && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('همگام‌سازی همه اعلان‌های موضوع کامل نشد.'),
        ),
      );
    }
  }

  Future<void> _addOrdinaryFollowUp() async {
    final wasArchived = _subject.isArchived;
    final initialType =
        (_subject.rootSubjectType ?? TrackedSubjectType.followUp)
            .defaultEntryType;
    final saved = await showSharedTimelineEntrySheet(
      context,
      subject: _subject,
      addFollowUp: widget.addFollowUp,
      editTimelineItem: widget.editTimelineItem,
      initialEntryKind: timelineEntryKindForItemType(initialType),
      clock: widget.clock,
      dateTimeFormatter: widget.dateTimeFormatter,
    );

    if (saved == null || !mounted) return;
    await _syncReminder(saved);
    await _reload();
    await _syncSubjectRemindersAfterArchiveTransition(wasArchived: wasArchived);
  }

  Future<void> _editSubject() async {
    final currentType = _subject.rootSubjectType ?? TrackedSubjectType.followUp;
    final medicationEntries = _followUps
        .where((item) => item.isMedicationConsumptionReminder)
        .toList(growable: false);
    if (currentType == TrackedSubjectType.medicationReminder &&
        medicationEntries.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'چند رکورد دارویی برای این موضوع وجود دارد؛ ابتدا تعارض یادآورها را برطرف کنید.'),
        ),
      );
      return;
    }
    final activeMedicationEntry =
        medicationEntries.length == 1 ? medicationEntries.single : null;
    final useActiveMedicationReminder =
        currentType == TrackedSubjectType.medicationReminder &&
            activeMedicationEntry != null;
    final updated = await Navigator.of(context).push<TimelineItem>(
      MaterialPageRoute<TimelineItem>(
        builder: (context) => TrackedSubjectEditScreen(
          subject: _subject,
          editTimelineItem: widget.editTimelineItem,
          manageTaxonomy: widget.manageTaxonomy,
          initialReminderAt: useActiveMedicationReminder
              ? activeMedicationEntry.reminderAt
              : null,
          useInitialReminderAt: useActiveMedicationReminder,
          clock: widget.clock,
        ),
      ),
    );
    if (updated == null || !mounted) return;

    final updatedType = updated.rootSubjectType ?? TrackedSubjectType.followUp;
    try {
      if (medicationEntries.length == 1) {
        final active = activeMedicationEntry!;
        if (updatedType == TrackedSubjectType.medicationReminder) {
          final activeMode = active.effectiveMedicationScheduleMode;
          final updatedMode = updated.effectiveMedicationScheduleMode;
          // Only an independent actual-consumption event can establish
          // the first-dose anchor. The active reminder's actualTakenAt is the
          // latest dose, not the first; when history has no valid event time,
          // the first-consumption anchor must remain unknown.
          final earliestActualConsumption =
              firstMedicationConsumptionAt(_followUps);
          final nextScheduleAnchorAt =
              updatedMode == MedicationScheduleMode.fixedFromFirstConsumption
                  ? earliestActualConsumption
                  : null;
          final scheduleChanged = activeMode != updatedMode ||
              active.medicationInterval != updated.medicationInterval ||
              active.medicationScheduleAnchorAt != nextScheduleAnchorAt ||
              !listEquals(
                active.medicationDailyTimesMinutes,
                updated.medicationDailyTimesMinutes,
              );
          var nextScheduledAt = active.scheduledAt;
          if (scheduleChanged) {
            final scheduleProbe = TimelineItem(
              id: active.id,
              parentId: active.parentId,
              type: active.type,
              text: active.text,
              createdAt: active.createdAt,
              reminderKind: TimelineReminderKind.medicationConsumption,
              medicationName: updated.medicationName,
              medicationAmount: updated.medicationAmount,
              medicationUnit: updated.medicationUnit,
              medicationInterval: updated.medicationInterval,
              medicationScheduleMode: updatedMode,
              medicationScheduleAnchorAt: nextScheduleAnchorAt,
              medicationDailyTimesMinutes: updated.medicationDailyTimesMinutes,
            );
            switch (updatedMode) {
              case MedicationScheduleMode.dailyTimes:
                nextScheduledAt =
                    scheduleProbe.medicationDueAfter(widget.clock()) ??
                        active.scheduledAt;
                break;
              case MedicationScheduleMode.fixedFromFirstConsumption:
                nextScheduledAt = nextScheduleAnchorAt == null
                    ? active.scheduledAt
                    : scheduleProbe.medicationDueAfter(widget.clock()) ??
                        active.scheduledAt;
                break;
              case MedicationScheduleMode.floatingFromLastConsumption:
              case MedicationScheduleMode.fixedInterval:
                nextScheduledAt = active.actualTakenAt == null
                    ? active.scheduledAt
                    : scheduleProbe.medicationDueAfter(active.actualTakenAt!) ??
                        active.scheduledAt;
                break;
            }
          }
          final updatedEntry = await widget.editTimelineItem.update(
            id: active.id,
            text: active.text,
            replaceReminderAt: true,
            reminderAt: updated.reminderAt,
            reminderAtHasTime: updated.reminderAtHasTime,
            replaceReminderRecurrence: true,
            reminderRecurrence: TimelineReminderRecurrence.none,
            replaceMedication: true,
            reminderKind: TimelineReminderKind.medicationConsumption,
            medicationName: updated.medicationName,
            medicationAmount: updated.medicationAmount,
            medicationUnit: updated.medicationUnit,
            medicationInterval: updated.medicationInterval,
            scheduledAt: nextScheduledAt,
            scheduledAtHasTime: active.scheduledAtHasTime,
            actualTakenAt: active.actualTakenAt,
            medicationScheduleMode: updatedMode,
            medicationScheduleAnchorAt: nextScheduleAnchorAt,
            medicationNotificationsEnabled: updated.reminderAt != null ||
                (active.scheduledAt == null &&
                    active.isMedicationNotificationEnabled),
            medicationDailyTimesMinutes: updated.medicationDailyTimesMinutes,
          );
          await widget.reminderScheduler?.cancel(_subject.id);
          await _syncReminder(updatedEntry);
        } else {
          final clearedEntry = await widget.editTimelineItem.update(
            id: active.id,
            text: active.text,
            replaceReminderAt: true,
            reminderAt: null,
            replaceReminderRecurrence: true,
            reminderRecurrence: TimelineReminderRecurrence.none,
          );
          await widget.reminderScheduler?.cancel(_subject.id);
          await widget.reminderScheduler?.cancel(clearedEntry.id);
          await _syncReminder(updated);
        }
      } else if (medicationEntries.length > 1) {
        // Ambiguous legacy entries are preserved, but their notifications are
        // disabled until the user resolves the duplicate records.
        for (final entry in medicationEntries) {
          await widget.editTimelineItem.update(
            id: entry.id,
            text: entry.text,
            replaceReminderAt: true,
            reminderAt: null,
            replaceReminderRecurrence: true,
            reminderRecurrence: TimelineReminderRecurrence.none,
          );
          await widget.reminderScheduler?.cancel(entry.id);
        }
        await widget.reminderScheduler?.cancel(_subject.id);
        if (updatedType != TrackedSubjectType.medicationReminder) {
          await _syncReminder(updated);
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'اطلاعات موضوع ذخیره شد؛ یادآورها برای جلوگیری از اعلان تکراری موقتاً غیرفعال شدند. سوابق مصرف حفظ شده‌اند.'),
            ),
          );
        }
      } else {
        await _syncReminder(updated);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'موضوع ذخیره شد؛ همگام‌سازی برنامه و یادآور دارو کامل نشد.'),
          ),
        );
      }
    }

    if (!mounted) return;
    setState(() => _subject = updated);
    await _reload();
    await _reloadCategory();
    await _reloadProject();
  }

  Future<void> _recordMedicationConsumption(
    TimelineItem followUp, {
    DateTime? actualTakenAt,
    bool firstDose = false,
  }) async {
    final recorder = widget.recordMedicationConsumption;
    final recordingId = firstDose ? _subject.id : followUp.id;
    if (recorder == null || !_recordingMedicationIds.add(recordingId)) return;
    if (mounted) setState(() {});
    try {
      final takenAt = actualTakenAt ?? widget.clock();
      final updated = firstDose
          ? await recorder.recordFirstDose(
              addFollowUp: widget.addFollowUp,
              subject: _subject,
              actualTakenAt: takenAt,
            )
          : await recorder.call(
              reminder: followUp,
              actualTakenAt: takenAt,
            );
      if (!mounted) return;
      // The reminder and its new dose event are persisted atomically. Reload
      // the canonical child list so both appear as independent timeline rows.
      await _reload();
      final rootMirrorSynced =
          await _setSubjectMedicationReminder(updated.reminderAt);
      _applyMedicationReminderMirror(updated);
      if (updated.parentId != null) {
        await widget.reminderScheduler?.cancel(updated.parentId!);
      }
      final reminderSynced = await _syncReminder(updated);
      if (!mounted || !reminderSynced) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(rootMirrorSynced
              ? 'مصرف ثبت شد و نوبت بعدی زمان‌بندی شد.'
              : 'مصرف ثبت شد؛ همگام‌سازی زمان یادآور موضوع نیاز به بررسی دارد.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ثبت مصرف انجام نشد.')),
      );
    } finally {
      _recordingMedicationIds.remove(recordingId);
      if (mounted) setState(() {});
    }
  }

  Future<void> _editMedicationConsumptionRecord(TimelineItem event) async {
    final recorder = widget.recordMedicationConsumption;
    final actualAt = event.actualTakenAt;
    if (recorder == null || actualAt == null) return;
    final amountController = TextEditingController(
      text: _formatMedicationAmount(event.medicationAmount),
    );
    final unitController =
        TextEditingController(text: event.medicationUnit ?? '');
    var selectedScheduledAt = event.scheduledAt;
    var selectedActualAt = actualAt;
    String? validationError;
    bool? confirmed;

    Future<String?> editTextValue({
      required String title,
      required String initialValue,
      required Key fieldKey,
      TextInputType? keyboardType,
    }) {
      var editedValue = initialValue;
      return showDialog<String>(
        context: context,
        builder: (editContext) => AlertDialog(
          title: Text(title),
          content: TextFormField(
            key: fieldKey,
            initialValue: initialValue,
            autofocus: true,
            keyboardType: keyboardType,
            textDirection: TextDirection.rtl,
            onChanged: (value) => editedValue = value,
            decoration: InputDecoration(
              labelText: title,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(editContext).pop(),
              child: const Text('لغو'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(editContext).pop(editedValue),
              child: const Text('تأیید'),
            ),
          ],
        ),
      );
    }

    try {
      final dialogRoute = DialogRoute<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> pickScheduledAt() async {
              final result = await pickPersianTimelineDateTimeSelection(
                dialogContext,
                selectedScheduledAt ?? selectedActualAt,
                allowClear: false,
                allowDateOnly: false,
                clock: widget.clock,
              );
              if (result is PersianDateTimeWithTimeSelection) {
                setDialogState(() => selectedScheduledAt = result.value);
              }
            }

            Future<void> pickActualAt() async {
              final result = await pickPersianTimelineDateTimeSelection(
                dialogContext,
                selectedActualAt,
                allowClear: false,
                allowDateOnly: false,
                clock: widget.clock,
              );
              if (result is PersianDateTimeWithTimeSelection) {
                setDialogState(() => selectedActualAt = result.value);
              }
            }

            Future<void> editAmount() async {
              final value = await editTextValue(
                title: 'مقدار مصرف',
                initialValue: amountController.text,
                fieldKey: const Key('medication-consumption-edit-amount'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              );
              if (value != null) {
                setDialogState(() => amountController.text = value);
              }
            }

            Future<void> editUnit() async {
              final value = await editTextValue(
                title: 'واحد مصرف',
                initialValue: unitController.text,
                fieldKey: const Key('medication-consumption-edit-unit'),
              );
              if (value != null) {
                setDialogState(() => unitController.text = value);
              }
            }

            return AlertDialog(
              title: const Text('ویرایش سابقه مصرف دارو'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    YadNegarGroupedActionList(
                      key: const Key('medication-consumption-edit-action-list'),
                      groups: [
                        YadNegarActionGroup(
                          title: 'جزئیات همین نوبت مصرف',
                          icon: Icons.medication_outlined,
                          rows: [
                            YadNegarActionRow<DateTime>(
                              id: 'medication-consumption-edit-scheduled',
                              menuKey: const Key(
                                'medication-consumption-edit-scheduled-pick',
                              ),
                              valueKey: const Key(
                                'medication-consumption-edit-scheduled-value',
                              ),
                              clearKey: const Key(
                                'medication-consumption-edit-scheduled-clear',
                              ),
                              title: 'زمان برنامه‌ریزی‌شده',
                              icon: Icons.schedule_outlined,
                              emptyLabel: 'ثبت نشده',
                              value: selectedScheduledAt == null
                                  ? null
                                  : widget.dateTimeFormatter
                                      .formatFullDateTime(selectedScheduledAt!),
                              presets: const <YadNegarActionPreset<DateTime>>[],
                              onPresetSelected: (_) {},
                              onCustomSelected: pickScheduledAt,
                              customLabel: 'تغییر زمان برنامه',
                              onClear: selectedScheduledAt == null
                                  ? null
                                  : () => setDialogState(
                                        () => selectedScheduledAt = null,
                                      ),
                            ),
                            YadNegarActionRow<DateTime>(
                              id: 'medication-consumption-edit-actual',
                              menuKey: const Key(
                                'medication-consumption-edit-actual-pick',
                              ),
                              valueKey: const Key(
                                'medication-consumption-edit-actual-value',
                              ),
                              title: 'زمان واقعی مصرف',
                              icon: Icons.history_outlined,
                              emptyLabel: 'زمان واقعی ثبت نشده',
                              value: widget.dateTimeFormatter
                                  .formatFullDateTime(selectedActualAt),
                              presets: const <YadNegarActionPreset<DateTime>>[],
                              onPresetSelected: (_) {},
                              onCustomSelected: pickActualAt,
                              customLabel: 'تغییر زمان واقعی مصرف',
                            ),
                            YadNegarActionRow<String>(
                              id: 'medication-consumption-edit-amount',
                              menuKey: const Key(
                                'medication-consumption-edit-amount-menu',
                              ),
                              valueKey: const Key(
                                'medication-consumption-edit-amount-value',
                              ),
                              title: 'مقدار مصرف',
                              icon: Icons.scale_outlined,
                              emptyLabel: 'ثبت نشده',
                              value: amountController.text.trim().isEmpty
                                  ? null
                                  : amountController.text.trim(),
                              presets: const <YadNegarActionPreset<String>>[],
                              onPresetSelected: (_) {},
                              onCustomSelected: editAmount,
                              customLabel: 'ویرایش مقدار مصرف',
                              onClear: amountController.text.trim().isEmpty
                                  ? null
                                  : () =>
                                      setDialogState(amountController.clear),
                            ),
                            YadNegarActionRow<String>(
                              id: 'medication-consumption-edit-unit',
                              menuKey: const Key(
                                'medication-consumption-edit-unit-menu',
                              ),
                              valueKey: const Key(
                                'medication-consumption-edit-unit-value',
                              ),
                              title: 'واحد مصرف',
                              icon: Icons.straighten_outlined,
                              emptyLabel: 'ثبت نشده',
                              value: unitController.text.trim().isEmpty
                                  ? null
                                  : unitController.text.trim(),
                              presets: const <YadNegarActionPreset<String>>[],
                              onPresetSelected: (_) {},
                              onCustomSelected: editUnit,
                              customLabel: 'ویرایش واحد مصرف',
                              onClear: unitController.text.trim().isEmpty
                                  ? null
                                  : () => setDialogState(unitController.clear),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (validationError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        validationError!,
                        style: TextStyle(
                          color: Theme.of(dialogContext).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  key: const Key('medication-consumption-edit-cancel'),
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  key: const Key('medication-consumption-edit-save'),
                  onPressed: () {
                    final amount = parseMedicationAmount(amountController.text);
                    final unit = unitController.text.trim();
                    if (amountController.text.trim().isNotEmpty &&
                        (amount == null || !amount.isFinite || amount <= 0)) {
                      setDialogState(() => validationError =
                          'مقدار باید عددی بزرگ‌تر از صفر باشد.');
                      return;
                    }
                    if ((amount == null) != unit.isEmpty) {
                      setDialogState(() => validationError =
                          'برای مقدار مصرف، واحد را هم وارد کنید.');
                      return;
                    }
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('ذخیره'),
                ),
              ],
            );
          },
        ),
      );
      confirmed = await Navigator.of(context).push<bool>(dialogRoute);
      // The route result is delivered as soon as it is popped, but its reverse
      // transition can still keep the row widgets mounted. Wait before the
      // parent-owned controllers are disposed.
      await dialogRoute.completed;
      if (confirmed != true || !mounted) return;
      final amount = parseMedicationAmount(amountController.text);
      final unit = unitController.text.trim();
      await recorder.updateConsumptionRecord(
        event: event,
        scheduledAt: selectedScheduledAt,
        actualTakenAt: selectedActualAt,
        medicationAmount: amount,
        medicationUnit: unit.isEmpty ? null : unit,
      );
      await _reload();
      if (!mounted) return;
      final activeReminders = _followUps
          .where((item) => item.isMedicationConsumptionReminder)
          .toList(growable: false);
      var reminderNeedsAttention = false;
      if (activeReminders.length == 1) {
        final active = activeReminders.single;
        var reminderCancellationFailed = false;
        try {
          await widget.reminderScheduler?.cancel(_subject.id);
        } catch (_) {
          // The Timeline transaction has already committed. A notification
          // cleanup failure must never be reported as a failed data edit.
          reminderCancellationFailed = true;
        }
        final reminderSynced = await _syncReminder(active);
        reminderNeedsAttention = reminderCancellationFailed || !reminderSynced;
        _applyMedicationReminderMirror(active);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(reminderNeedsAttention
              ? 'سابقه ویرایش شد؛ اطلاعات ذخیره شدند، اما همگام‌سازی اعلان نیاز به بررسی دارد.'
              : 'زمان برنامه، زمان مصرف و مقدار همین سابقه ویرایش شد.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('ویرایش سابقه مصرف انجام نشد؛ اطلاعات قبلی حفظ شدند.')),
      );
    } finally {
      amountController.dispose();
      unitController.dispose();
    }
  }

  Future<void> _deleteMedicationConsumptionRecord(TimelineItem event) async {
    final recorder = widget.recordMedicationConsumption;
    if (recorder == null || !event.isMedicationConsumptionEvent) return;
    final actualAt = event.actualTakenAt ?? event.occurredAt;
    final dateLabel = actualAt == null
        ? 'زمان نامشخص'
        : widget.dateTimeFormatter.formatFullDateTime(actualAt);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف سابقه مصرف؟'),
        content: Text(
          'فقط همین سابقه مصرف در «$dateLabel» حذف می‌شود. '
          'سایر سوابق مصرف و پیگیری‌های موضوع حفظ می‌شوند.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            key: Key('medication-consumption-delete-confirm-${event.id}'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    late final TimelineItem updatedActive;
    try {
      updatedActive = await recorder.deleteConsumptionRecord(
        event: event,
        now: widget.clock(),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حذف این سابقه انجام نشد؛ اطلاعات قبلی حفظ شدند.'),
        ),
      );
      return;
    }

    // Persistence is already committed. Notification failures are reported
    // separately and must never be described as a failed data deletion.
    var reminderNeedsAttention = false;
    final scheduler = widget.reminderScheduler;
    if (scheduler == null) {
      reminderNeedsAttention = updatedActive.reminderAt != null;
    } else {
      try {
        await scheduler.cancel(_subject.id);
      } catch (_) {
        reminderNeedsAttention = true;
      }
      if (updatedActive.reminderAt == null) {
        try {
          await scheduler.cancel(updatedActive.id);
        } catch (_) {
          reminderNeedsAttention = true;
        }
      } else {
        try {
          final result = await scheduler.schedule(updatedActive);
          if (result != TimelineReminderScheduleResult.scheduled) {
            reminderNeedsAttention = true;
          }
        } catch (_) {
          reminderNeedsAttention = true;
        }
      }
    }

    await _reload();
    if (!mounted) return;
    _applyMedicationReminderMirror(updatedActive);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          reminderNeedsAttention
              ? 'همین سابقه حذف شد؛ همگام‌سازی اعلان نیاز به بررسی دارد.'
              : 'همین سابقه مصرف حذف شد و زمان‌بندی از سوابق باقی‌مانده محاسبه شد.',
        ),
      ),
    );
  }

  TimelineReminderOccurrence? _previewReminderOccurrence(
    TimelineItem item,
  ) {
    final scheduler = widget.reminderScheduler;
    if (scheduler != null) {
      return scheduler.previewNextOccurrence(item);
    }
    final reminderAt = item.reminderAt;
    if (reminderAt == null) return null;
    return TimelineReminderOccurrence(
      scheduledAt: reminderAt,
      hasTime: item.reminderAtHasTime,
    );
  }

  Future<bool> _completeNextAction(
    TimelineItem action, {
    bool reloadAfter = true,
  }) async {
    if (!isTimelineNextAction(action) ||
        action.followUpStatus.isTerminal ||
        action.actualAt != null) {
      return false;
    }

    var actualAt = widget.clock();
    var resultDescription = action.description ?? '';
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('تأیید و ثبت نتیجه انجام'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('زمان واقعی انجام'),
                TextButton.icon(
                  key: const Key('next-action-completion-actual-at'),
                  onPressed: () async {
                    final selection = await _pickCustomDateTime(
                      initial: actualAt,
                    );
                    if (!mounted || !dialogContext.mounted) return;
                    if (selection is PersianDateTimeWithTimeSelection) {
                      setDialogState(() => actualAt = selection.value);
                    } else if (selection is PersianDateOnlySelection) {
                      setDialogState(
                        () => actualAt = DateTime(
                          selection.value.year,
                          selection.value.month,
                          selection.value.day,
                          actualAt.hour,
                          actualAt.minute,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.edit_calendar_outlined),
                  label: Text(
                    widget.dateTimeFormatter.formatFullDateTime(actualAt),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('next-action-completion-result'),
                  initialValue: resultDescription,
                  onChanged: (value) => resultDescription = value,
                  minLines: 2,
                  maxLines: 4,
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(
                    labelText: 'شرح یا نتیجه انجام',
                    hintText: 'نتیجه انجام اقدام را وارد کنید',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                key: const Key('next-action-completion-cancel'),
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('انصراف'),
              ),
              FilledButton(
                key: const Key('next-action-completion-confirm'),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('تأیید و ثبت'),
              ),
            ],
          ),
        ),
      );
      if (confirmed != true || !mounted) return false;

      final stillOpen = _followUps.any(
        (item) =>
            item.id == action.id &&
            isTimelineNextAction(item) &&
            !item.followUpStatus.isTerminal &&
            item.actualAt == null,
      );
      if (!stillOpen) return false;

      await widget.editTimelineItem.update(
        id: action.id,
        text: action.text,
        replaceDescription: true,
        description:
            resultDescription.trim().isEmpty ? null : resultDescription.trim(),
        replaceOccurredAt: true,
        occurredAt: actualAt,
        occurredAtHasTime: true,
      );
      if (reloadAfter) await _reload();
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تکمیل اقدام ثبت نشد؛ اطلاعات قبلی حفظ شد.'),
          ),
        );
      }
      return false;
    }
  }

  Future<void> _editFollowUp(TimelineItem followUp) async {
    final wasArchived = _subject.isArchived;
    final updated = await showFollowUpEditorSheet(
      context,
      subject: _subject,
      existing: followUp,
      addFollowUp: widget.addFollowUp,
      editTimelineItem: widget.editTimelineItem,
      clock: widget.clock,
      dateTimeFormatter: widget.dateTimeFormatter,
    );
    if (updated != null && mounted) {
      if (followUp.isMedicationConsumptionReminder &&
          _subject.rootSubjectType == TrackedSubjectType.medicationReminder) {
        final mirrored =
            await _setSubjectMedicationReminder(updated.reminderAt);
        await widget.reminderScheduler?.cancel(_subject.id);
        if (!mirrored && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('رکورد ویرایش شد؛ همگام‌سازی یادآور موضوع انجام نشد.'),
            ),
          );
        }
      }
      await _syncReminder(updated);
      await _reload();
      await _syncSubjectRemindersAfterArchiveTransition(
          wasArchived: wasArchived);
    }
  }

  Future<void> _deleteSubject() async {
    final deleteAction = widget.deleteTimelineItem;
    if (deleteAction == null) return;

    final medicationHistoryCount = _followUps
            .where((item) => item.isMedicationConsumptionEvent)
            .length +
        _followUps.fold<int>(0,
            (total, item) => total + item.medicationConsumptionHistory.length);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف کامل موضوع؟'),
        content: Text(
          'موضوع «${_subject.text}» و تمام ${_followUps.length} پیگیری وابسته'
          ' و $medicationHistoryCount سابقه مصرف دارو برای همیشه حذف می‌شوند.'
          '\nاین عملیات قابل بازگردانی نیست.',
          key: const Key('tracked-subject-delete-warning'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            key: const Key('tracked-subject-delete-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف کامل'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final scheduler = widget.reminderScheduler;
    final itemsToCancel = <TimelineItem>[_subject, ..._followUps];
    final cancelledItems = <TimelineItem>[];
    if (scheduler == null &&
        itemsToCancel.any((item) => item.reminderAt != null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'برای لغو اعلان‌های این موضوع، سرویس یادآور در دسترس نیست؛ حذف انجام نشد.'),
        ),
      );
      return;
    }

    try {
      if (scheduler != null) {
        for (final item in itemsToCancel) {
          await scheduler.cancel(item.id);
          cancelledItems.add(item);
        }
      }

      final deleted = await deleteAction.delete(id: _subject.id);
      if (!deleted) {
        throw StateError('Tracked subject was not found for deletion.');
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      // If storage deletion fails after notification cancellation, restore
      // the reminders so the still-existing records keep their behavior.
      if (scheduler != null) {
        for (final item in cancelledItems) {
          if (item.reminderAt == null) continue;
          try {
            await scheduler.schedule(item);
          } catch (_) {
            // Keep attempting to restore the remaining reminders.
          }
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('حذف کامل موضوع انجام نشد؛ اطلاعات حفظ شدند.')),
      );
    }
  }

  Future<void> _deleteFollowUp(TimelineItem followUp) async {
    final wasArchived = _subject.isArchived;
    final deleteAction = widget.deleteTimelineItem;
    if (deleteAction == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف رکورد؟'),
        content: const Text('این رکورد از تاریخچه موضوع حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            key: const Key('follow-up-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final deleted = await deleteAction.delete(id: followUp.id);
      if (!mounted) return;
      if (!deleted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('رکورد برای حذف پیدا نشد.')),
        );
        return;
      }

      String? reminderWarning;
      try {
        // Cancel unconditionally so a stale notification cannot outlive the entry.
        await widget.reminderScheduler?.cancel(followUp.id);
        if (followUp.isMedicationConsumptionReminder &&
            _subject.rootSubjectType == TrackedSubjectType.medicationReminder) {
          final rootCleared = await _setSubjectMedicationReminder(null);
          await widget.reminderScheduler?.cancel(_subject.id);
          if (!rootCleared) {
            reminderWarning = 'رکورد حذف شد؛ پاک‌سازی یادآور اصلی کامل نشد.';
          }
        }
      } catch (_) {
        reminderWarning = 'رکورد حذف شد؛ لغو اعلان انجام نشد.';
      }

      await _reload();
      await _syncSubjectRemindersAfterArchiveTransition(
          wasArchived: wasArchived);
      if (!mounted) return;
      final restoreAction = widget.restoreTimelineItem;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(reminderWarning ?? 'رکورد حذف شد.'),
          action: restoreAction == null
              ? null
              : SnackBarAction(
                  label: 'بازگردانی',
                  onPressed: () async {
                    try {
                      final restored = await restoreAction.restore(followUp);
                      if (!restored) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'این رکورد دیگر قابل بازگردانی نیست.')),
                          );
                        }
                        return;
                      }
                      String? restoreWarning;
                      if (followUp.isMedicationConsumptionReminder &&
                          _subject.rootSubjectType ==
                              TrackedSubjectType.medicationReminder) {
                        final mirrored = await _setSubjectMedicationReminder(
                          followUp.reminderAt,
                        );
                        await widget.reminderScheduler?.cancel(_subject.id);
                        if (!mirrored) {
                          restoreWarning =
                              'رکورد بازگردانده شد؛ همگام‌سازی یادآور اصلی کامل نشد.';
                        }
                      }
                      if (followUp.reminderAt != null) {
                        final scheduler = widget.reminderScheduler;
                        if (scheduler == null) {
                          restoreWarning =
                              'رکورد بازگردانده شد؛ سرویس یادآور در دسترس نیست.';
                        } else {
                          final result = await scheduler.schedule(followUp);
                          if (result ==
                              TimelineReminderScheduleResult.permissionDenied) {
                            restoreWarning =
                                'رکورد بازگردانده شد؛ اجازه اعلان داده نشد.';
                          }
                        }
                      }
                      await _reload();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text(restoreWarning ?? 'رکورد بازگردانده شد.')),
                      );
                    } catch (_) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('بازگردانی رکورد انجام نشد.')),
                        );
                      }
                    }
                  },
                ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حذف رکورد انجام نشد.')),
      );
    }
  }

  String _subjectTypeLabel(TrackedSubjectType type) => switch (type) {
        TrackedSubjectType.followUp => 'پیگیری',
        TrackedSubjectType.medicationReminder => 'یادآور دارو',
        TrackedSubjectType.note => 'یادداشت',
        TrackedSubjectType.reminder => 'یادآور',
        TrackedSubjectType.contact => 'تماس',
        TrackedSubjectType.eventMeeting => 'رویداد/جلسه',
        TrackedSubjectType.idea => 'ایده',
      };

  String _medicationScheduleLabel(TimelineItem subject) {
    final mode = subject.effectiveMedicationScheduleMode;
    if (mode == MedicationScheduleMode.fixedFromFirstConsumption ||
        mode == MedicationScheduleMode.floatingFromLastConsumption ||
        mode == MedicationScheduleMode.fixedInterval) {
      return subject.medicationInterval == null
          ? 'تنظیم نشده'
          : 'هر ${subject.medicationInterval!.inHours} ساعت';
    }
    final times = subject.medicationDailyTimesMinutes.toList()..sort();
    if (times.isEmpty) return 'تنظیم نشده';
    return times.map(widget.dateTimeFormatter.formatMinuteOfDay).join('، ');
  }

  String _followUpStatusLabel(TimelineFollowUpStatus status) =>
      switch (status) {
        TimelineFollowUpStatus.open => 'در جریان',
        TimelineFollowUpStatus.waitingForResponse => 'منتظر پاسخ',
        TimelineFollowUpStatus.needsRevisit => 'نیازمند پیگیری مجدد',
        TimelineFollowUpStatus.resolved => 'به نتیجه رسیده',
        TimelineFollowUpStatus.cancelled => 'لغوشده',
      };

  String _recurrenceLabel(TimelineReminderRecurrence recurrence) =>
      switch (recurrence) {
        TimelineReminderRecurrence.none => 'بدون تکرار',
        TimelineReminderRecurrence.daily => 'هر روز',
        TimelineReminderRecurrence.weekly => 'هر هفته',
      };

  Future<PersianDateTimeSelection> _pickCustomDateTime({
    required DateTime initial,
  }) =>
      pickPersianTimelineDateTimeSelection(
        context,
        initial,
        includeQuickPresets: false,
        clock: widget.clock,
      );

  Future<void> _pickNextActionDateTime() async {
    final result = await _pickCustomDateTime(
      initial: _subject.nextActionAt ?? widget.clock(),
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    try {
      final cleared = result is PersianDateTimeCleared;
      final dateOnly = result is PersianDateOnlySelection;
      final value = switch (result) {
        PersianDateTimeCleared() || PersianDateTimeCancelled() => null,
        PersianDateOnlySelection(:final value) => value,
        PersianDateTimeWithTimeSelection(:final value) => value,
      };
      final updated = await widget.editTimelineItem.update(
        id: _subject.id,
        text: _subject.text,
        replaceNextActionAt: true,
        nextActionAt: value,
        nextActionAtHasTime: !cleared && !dateOnly && value != null,
      );
      if (!mounted) return;
      setState(() => _subject = updated);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تغییر تاریخ اقدام بعدی انجام نشد.')),
      );
    }
  }

  Future<void> _setNextActionDatePreset(
    YadNegarDateTimePreset preset,
  ) async {
    try {
      final updated = await widget.editTimelineItem.update(
        id: _subject.id,
        text: _subject.text,
        replaceNextActionAt: true,
        nextActionAt: preset.value,
        nextActionAtHasTime: preset.hasTime,
      );
      if (!mounted) return;
      setState(() => _subject = updated);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تغییر تاریخ اقدام بعدی انجام نشد.')),
      );
    }
  }

  Future<void> _setOccurredAtDatePreset(
    YadNegarDateTimePreset preset,
  ) async {
    try {
      final updated = await widget.editTimelineItem.update(
        id: _subject.id,
        text: _subject.text,
        replaceOccurredAt: true,
        occurredAt: preset.value,
        occurredAtHasTime: preset.hasTime,
      );
      if (!mounted) return;
      setState(() => _subject = updated);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تغییر زمان رویداد انجام نشد.')),
      );
    }
  }

  Future<void> _pickOccurredAtDateTime() async {
    final result = await _pickCustomDateTime(
      initial: _subject.occurredAt ?? widget.clock(),
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    try {
      final cleared = result is PersianDateTimeCleared;
      final dateOnly = result is PersianDateOnlySelection;
      final value = switch (result) {
        PersianDateTimeCleared() || PersianDateTimeCancelled() => null,
        PersianDateOnlySelection(:final value) => value,
        PersianDateTimeWithTimeSelection(:final value) => value,
      };
      final updated = await widget.editTimelineItem.update(
        id: _subject.id,
        text: _subject.text,
        replaceOccurredAt: true,
        occurredAt: value,
        occurredAtHasTime: !cleared && !dateOnly && value != null,
      );
      if (!mounted) return;
      setState(() => _subject = updated);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تغییر زمان رویداد انجام نشد.')),
      );
    }
  }

  Future<void> _clearOccurredAt() async {
    try {
      final updated = await widget.editTimelineItem.update(
        id: _subject.id,
        text: _subject.text,
        replaceOccurredAt: true,
        occurredAt: null,
        occurredAtHasTime: false,
      );
      if (!mounted) return;
      setState(() => _subject = updated);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حذف تاریخ و ساعت انجام نشد.')),
      );
    }
  }

  Future<void> _clearNextActionDateTime() async {
    try {
      final updated = await widget.editTimelineItem.update(
        id: _subject.id,
        text: _subject.text,
        replaceNextActionAt: true,
        nextActionAt: null,
        nextActionAtHasTime: false,
      );
      if (!mounted) return;
      setState(() => _subject = updated);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حذف تاریخ و ساعت اقدام بعدی انجام نشد.')),
      );
    }
  }

  Future<void> _setCategoryPreset(String categoryId) async {
    try {
      final updated = await widget.editTimelineItem.update(
        id: _subject.id,
        text: _subject.text,
        replaceCategoryId: true,
        categoryId: categoryId,
      );
      if (!mounted) return;
      setState(() => _subject = updated);
      await _reloadCategory();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تغییر دسته‌بندی انجام نشد.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPdfActions = TrackedSubjectPdfScope.maybeOf(context) != null;
    final description = _subject.description;
    final nextActionAt = _subject.nextActionAt;
    final now = widget.clock();
    final rootType = _subject.rootSubjectType ?? TrackedSubjectType.followUp;
    final nearestActions = rootType == TrackedSubjectType.medicationReminder
        ? const <TimelineItem>[]
        : nearestFutureTimelineActions(
            _followUps,
            now: now,
            parentId: _subject.id,
          );
    final nearestReminders =
        rootType == TrackedSubjectType.medicationReminder
            ? const <TimelineItem>[]
            : nearestActiveTimelineReminders(
                _followUps,
                now: now,
                nextOccurrence: _previewReminderOccurrence,
                parentId: _subject.id,
              );
    final medicationReminderEntries = _followUps
        .where((item) => item.isMedicationConsumptionReminder)
        .toList(growable: false);
    final activeMedicationReminder = medicationReminderEntries.length == 1
        ? medicationReminderEntries.single
        : null;
    final medicationEntries = _followUps
        .where(
          (item) =>
              item.isMedicationConsumptionEvent && item.actualTakenAt != null,
        )
        .toList()
      ..sort(
          (left, right) => right.actualTakenAt!.compareTo(left.actualTakenAt!));
    final latestMedication =
        medicationEntries.isEmpty ? null : medicationEntries.first;
    final reminderAt = rootType == TrackedSubjectType.medicationReminder
        ? medicationReminderEntries.isEmpty
            ? _subject.reminderAt ?? latestMedication?.scheduledAt
            : activeMedicationReminder?.scheduledAt == null
                ? null
                : activeMedicationReminder?.reminderAt
        : null;
    final reminderAtHasTime = rootType == TrackedSubjectType.medicationReminder
        ? activeMedicationReminder?.reminderAtHasTime ??
            _subject.reminderAtHasTime
        : true;
    final nextMedicationDueAt = latestMedication?.medicationNextDueAt ??
        activeMedicationReminder?.scheduledAt ??
        _subject.medicationNextDueAt;
    DateTime? latestActivityAt;
    var latestActivityHasTime = true;
    for (final item in _followUps) {
      final occurredAt = item.isMedicationConsumptionEvent
          ? item.actualTakenAt
          : item.isFollowUp
              ? item.timelineAt
              : null;
      if (occurredAt != null &&
          (latestActivityAt == null || occurredAt.isAfter(latestActivityAt))) {
        latestActivityAt = occurredAt;
        latestActivityHasTime =
            item.isMedicationConsumptionEvent || item.timelineAtHasTime;
      }
    }

    final actionRows = <Widget>[];
    final nextActionRows = <Widget>[];
    actionRows.add(
      YadNegarActionRow<String>(
        id: 'tracked-subject-start-date',
        title: 'زمان ایجاد',
        icon: Icons.calendar_today_outlined,
        emptyLabel: 'زمان ایجاد',
        value: widget.dateTimeFormatter.formatFullDateTime(_subject.createdAt),
        presets: const <YadNegarActionPreset<String>>[],
        onPresetSelected: (_) {},
        includeCustomAction: false,
        readOnly: true,
        valueKey: const Key('tracked-subject-start-date'),
      ),
    );
    actionRows.add(
      YadNegarActionRow<String>(
        id: 'tracked-subject-description',
        title: 'یادداشت',
        icon: Icons.notes_outlined,
        emptyLabel: 'افزودن یادداشت',
        value:
            description?.trim().isNotEmpty == true ? description!.trim() : null,
        presets: const <YadNegarActionPreset<String>>[],
        onPresetSelected: (_) {},
        onCustomSelected: _editSubject,
        customLabel: 'ویرایش یادداشت',
        valueKey: const Key('tracked-subject-description'),
      ),
    );

    if (rootType == TrackedSubjectType.contact ||
        rootType == TrackedSubjectType.eventMeeting) {
      final occurredAtPresets = buildYadNegarDatePresets(
        now: now,
        current: _subject.occurredAt,
        hasTime: _subject.occurredAt != null && _subject.occurredAtHasTime,
        firstWeekday: CalendarWeekStartScope.of(context),
      );
      actionRows.add(
        YadNegarActionRow<YadNegarDateTimePreset>(
          id: 'tracked-subject-root-occurred-at',
          title: rootType == TrackedSubjectType.contact
              ? 'زمان تماس'
              : 'زمان رویداد',
          icon: Icons.event_outlined,
          emptyLabel: 'افزودن زمان',
          value: _subject.occurredAt == null
              ? null
              : _subject.occurredAtHasTime
                  ? widget.dateTimeFormatter
                      .formatFullDateTime(_subject.occurredAt!)
                  : widget.dateTimeFormatter.formatDate(_subject.occurredAt!),
          presets: occurredAtPresets
              .map(
                (preset) => YadNegarActionPreset<YadNegarDateTimePreset>(
                  id: preset.id,
                  label: preset.label,
                  value: preset,
                ),
              )
              .toList(growable: false),
          onPresetSelected: _setOccurredAtDatePreset,
          onCustomSelected: _pickOccurredAtDateTime,
          customLabel: 'تاریخ و ساعت را انتخاب کنید',
          onClear: _subject.occurredAt == null ? null : _clearOccurredAt,
          clearLabel: 'حذف تاریخ و ساعت',
          valueKey: const Key('tracked-subject-root-occurred-at'),
        ),
      );
    }

    if (rootType == TrackedSubjectType.medicationReminder) {
      final medicationRows = <Widget>[
        YadNegarActionRow<String>(
          id: 'tracked-subject-medication-name',
          title: 'نام دارو',
          icon: Icons.medication_outlined,
          emptyLabel: 'افزودن نام دارو',
          value: _subject.medicationName?.trim().isNotEmpty == true
              ? _subject.medicationName!.trim()
              : null,
          presets: const <YadNegarActionPreset<String>>[],
          onPresetSelected: (_) {},
          onCustomSelected: _editSubject,
          customLabel: 'ویرایش مشخصات دارو',
          valueKey: const Key('tracked-subject-medication-name-value'),
        ),
        YadNegarActionRow<String>(
          id: 'tracked-subject-medication-dose',
          title: 'مقدار مصرف',
          icon: Icons.medication_liquid_outlined,
          emptyLabel: 'افزودن مقدار مصرف',
          value: _subject.medicationAmount == null &&
                  (_subject.medicationUnit?.trim().isNotEmpty != true)
              ? null
              : '${_formatMedicationAmount(_subject.medicationAmount)} ${_subject.medicationUnit ?? ''}'
                  .trim(),
          presets: const <YadNegarActionPreset<String>>[],
          onPresetSelected: (_) {},
          onCustomSelected: _editSubject,
          customLabel: 'ویرایش مقدار مصرف',
          valueKey: const Key('tracked-subject-medication-dose-value'),
        ),
        YadNegarActionRow<String>(
          id: 'tracked-subject-medication-interval',
          title: 'برنامه مصرف',
          icon: Icons.repeat_rounded,
          emptyLabel: 'تنظیم برنامه مصرف',
          value: _subject.medicationInterval == null &&
                  _subject.medicationDailyTimesMinutes.isEmpty
              ? null
              : _medicationScheduleLabel(_subject),
          presets: const <YadNegarActionPreset<String>>[],
          onPresetSelected: (_) {},
          onCustomSelected: _editSubject,
          customLabel: 'ویرایش برنامه مصرف',
          valueKey: const Key('tracked-subject-medication-interval-value'),
        ),
        if (nextMedicationDueAt != null)
          KeyedSubtree(
            key: const Key('tracked-subject-medication-next-dose-card'),
            child: YadNegarActionRow<String>(
              id: 'tracked-subject-medication-next-dose-card',
              title: 'مصرف بعدی',
              icon: Icons.schedule_rounded,
              emptyLabel: 'زمان مصرف بعدی ثبت نشده',
              value: widget.dateTimeFormatter
                  .formatFullDateTime(nextMedicationDueAt),
              subtitle: _relativeDeadlineLabel(
                deadline: nextMedicationDueAt,
                now: now,
                futureLabel: 'تا مصرف بعدی:',
                overdueLabel: 'از موعد مصرف:',
                nowLabel: 'موعد مصرف همین حالاست',
              ),
              subtitleKey: const Key(
                'tracked-subject-medication-next-dose-relative',
              ),
              presets: const <YadNegarActionPreset<String>>[],
              onPresetSelected: (_) {},
              includeCustomAction: false,
              readOnly: true,
              valueKey: const Key('tracked-subject-medication-next-due'),
            ),
          ),
        YadNegarActionRow<String>(
          id: 'tracked-subject-medication-reminder',
          title: 'یادآور مصرف دارو',
          icon: Icons.notifications_outlined,
          emptyLabel: 'تنظیم یادآور مصرف دارو',
          value: reminderAt == null
              ? null
              : reminderAtHasTime
                  ? widget.dateTimeFormatter.formatFullDateTime(reminderAt)
                  : widget.dateTimeFormatter.formatDate(reminderAt),
          presets: const <YadNegarActionPreset<String>>[],
          onPresetSelected: (_) {},
          onCustomSelected: _editSubject,
          customLabel: 'ویرایش برنامه یادآور دارو',
          valueKey: const Key('tracked-subject-reminder-value'),
        ),
      ];
      actionRows.add(
        KeyedSubtree(
          key: const Key('tracked-subject-medication-summary'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < medicationRows.length; index++) ...[
                if (index > 0)
                  const Divider(height: 1, indent: 44, endIndent: 12),
                medicationRows[index],
              ],
            ],
          ),
        ),
      );
    }

    if (ProjectScope.maybeOf(context) != null || _project != null) {
      actionRows.add(
        YadNegarActionRow<String>(
          id: 'tracked-subject-detail-project',
          title: 'پروژه',
          icon: Icons.folder_outlined,
          emptyLabel: 'انتخاب پروژه',
          value: _project?.title,
          presets: const <YadNegarActionPreset<String>>[],
          onPresetSelected: (_) {},
          onCustomSelected: _editSubject,
          customLabel: 'انتخاب یا مدیریت پروژه',
          valueKey: const Key('tracked-subject-detail-project'),
        ),
      );
    }
    if (widget.manageTaxonomy != null || _category != null) {
      final categoryPresets = <YadNegarActionPreset<String>>[
        YadNegarActionPreset<String>(
          id: 'none',
          label: 'بدون دسته‌بندی',
          value: '',
        ),
        ..._availableCategories.map(
          (category) => YadNegarActionPreset<String>(
            id: category.id,
            label: category.title,
            value: category.id,
          ),
        ),
      ];
      actionRows.add(
        YadNegarActionRow<String>(
          id: 'tracked-subject-detail-category',
          title: 'دسته‌بندی',
          icon: Icons.label_outline_rounded,
          emptyLabel: _categoryLoading
              ? 'در حال بارگذاری دسته‌بندی‌ها'
              : _categoryLoadFailed
                  ? 'بارگذاری ناموفق؛ تلاش دوباره'
                  : 'انتخاب دسته‌بندی',
          value: _category?.title,
          presets: categoryPresets,
          onPresetSelected: _setCategoryPreset,
          onCustomSelected:
              _categoryLoadFailed ? _reloadCategory : _editSubject,
          customLabel:
              _categoryLoadFailed ? 'تلاش دوباره' : 'مدیریت دسته‌بندی‌ها',
          loading: _categoryLoading,
          errorText:
              _categoryLoadFailed ? 'بارگذاری دسته‌بندی‌ها ناموفق بود.' : null,
          menuKey: const Key('tracked-subject-category-presets'),
          valueKey: const Key('tracked-subject-detail-category'),
          onClear: _category == null ? null : () => _setCategoryPreset(''),
          clearLabel: 'حذف دسته‌بندی',
        ),
      );
    }
    if (widget.manageTaxonomy != null || _tags.isNotEmpty) {
      actionRows.add(
        YadNegarActionRow<String>(
          id: 'tracked-subject-detail-tags',
          title: 'برچسب‌ها',
          icon: Icons.sell_outlined,
          emptyLabel: 'افزودن برچسب',
          value:
              _tags.isEmpty ? null : _tags.map((tag) => tag.title).join('، '),
          presets: const <YadNegarActionPreset<String>>[],
          onPresetSelected: (_) {},
          onCustomSelected: _editSubject,
          customLabel: 'انتخاب چند برچسب',
          valueKey: const Key('tracked-subject-detail-tags'),
        ),
      );
    }

    if (rootType != TrackedSubjectType.medicationReminder) {
      if (nearestActions.isNotEmpty) {
        for (var index = 0; index < nearestActions.length; index++) {
          final action = nearestActions[index];
          final plannedAt = action.plannedAt!;
          nextActionRows.add(
            YadNegarActionRow<String>(
              id: 'tracked-subject-next-action-${action.id}',
              title: 'اقدام بعدی',
              icon: Icons.event_available_outlined,
              emptyLabel: 'اقدام بعدی ثبت نشده',
              value: action.text,
              subtitle: action.plannedAtHasTime
                  ? widget.dateTimeFormatter.formatFullDateTime(plannedAt)
                  : widget.dateTimeFormatter.formatDate(plannedAt),
              subtitleKey: Key(
                'tracked-subject-next-action-time-${action.id}',
              ),
              presets: const <YadNegarActionPreset<String>>[],
              onPresetSelected: (_) {},
              includeCustomAction: false,
              readOnly: true,
              valueKey: index == 0
                  ? const Key('tracked-subject-next-action')
                  : Key('tracked-subject-next-action-${action.id}'),
            ),
          );
        }
      } else {
        final nextActionPresets = buildYadNegarDatePresets(
          now: now,
          current: nextActionAt,
          hasTime: nextActionAt != null && _subject.nextActionAtHasTime,
          firstWeekday: CalendarWeekStartScope.of(context),
        );
        nextActionRows.add(
          KeyedSubtree(
            key: const Key('tracked-subject-next-action-presets'),
            child: YadNegarActionRow<YadNegarDateTimePreset>(
              id: 'tracked-subject-next-action',
              title: 'اقدام بعدی',
              icon: Icons.event_available_outlined,
              emptyLabel: 'افزودن اقدام بعدی',
              value: nextActionAt == null
                  ? null
                  : _subject.nextActionAtHasTime
                      ? widget.dateTimeFormatter
                          .formatFullDateTime(nextActionAt)
                      : widget.dateTimeFormatter.formatDate(nextActionAt),
              subtitle: nextActionAt == null
                  ? null
                  : _relativeDeadlineLabel(
                      deadline: nextActionAt,
                      now: now,
                      futureLabel: 'تا اقدام بعدی:',
                      overdueLabel: 'از موعد اقدام بعدی:',
                      nowLabel: 'موعد اقدام بعدی همین حالاست',
                    ),
              subtitleKey: const Key('tracked-subject-next-action-relative'),
              presets: nextActionPresets
                  .map(
                    (preset) => YadNegarActionPreset<YadNegarDateTimePreset>(
                      id: preset.id,
                      label: preset.label,
                      value: preset,
                    ),
                  )
                  .toList(growable: false),
              onPresetSelected: _setNextActionDatePreset,
              onCustomSelected: _pickNextActionDateTime,
              customLabel: 'تاریخ و ساعت را انتخاب کنید',
              onClear: nextActionAt == null ? null : _clearNextActionDateTime,
              clearLabel: 'حذف تاریخ و ساعت',
              valueKey: const Key('tracked-subject-next-action'),
              menuKey: const Key('tracked-subject-next-action-menu'),
            ),
          ),
        );
      }
    }

    final metadataGroup = YadNegarActionGroup(
      key: const Key('tracked-subject-metadata-group'),
      title: rootType == TrackedSubjectType.medicationReminder
          ? 'اطلاعات موضوع و دارو'
          : 'اطلاعات موضوع',
      icon: rootType == TrackedSubjectType.medicationReminder
          ? Icons.medication_outlined
          : Icons.info_outline_rounded,
      rows: actionRows,
    );
    final reminderSummaryRows = <Widget>[];
    for (final reminder in nearestReminders) {
      final occurrence = _previewReminderOccurrence(reminder);
      if (occurrence == null) continue;
      reminderSummaryRows.add(
        YadNegarActionRow<String>(
          id: 'tracked-subject-reminder-summary-${reminder.id}',
          title: 'یادآور',
          icon: Icons.notifications_outlined,
          emptyLabel: 'یادآور',
          value: reminder.text,
          subtitle: occurrence.hasTime
              ? widget.dateTimeFormatter
                  .formatFullDateTime(occurrence.scheduledAt)
              : widget.dateTimeFormatter.formatDate(occurrence.scheduledAt),
          subtitleKey: Key(
            'tracked-subject-reminder-summary-time-${reminder.id}',
          ),
          presets: const <YadNegarActionPreset<String>>[],
          onPresetSelected: (_) {},
          includeCustomAction: false,
          readOnly: true,
          valueKey: Key(
            'tracked-subject-reminder-summary-${reminder.id}',
          ),
        ),
      );
    }
    final summaryGroups = <YadNegarActionGroup>[metadataGroup];
    if (reminderSummaryRows.isNotEmpty) {
      summaryGroups.add(
        YadNegarActionGroup(
          key: const Key('tracked-subject-reminder-summary-group'),
          title: 'یادآور بعدی',
          icon: Icons.notifications_outlined,
          rows: reminderSummaryRows,
        ),
      );
    }
    if (nextActionRows.isNotEmpty) {
      summaryGroups.add(
        YadNegarActionGroup(
          key: const Key('tracked-subject-next-action-summary-group'),
          title: 'اقدام بعدی',
          icon: Icons.event_available_outlined,
          rows: nextActionRows,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('جزئیات موضوع',
            key: Key('tracked-subject-detail-title')),
        actions: [
          if (hasPdfActions)
            IconButton(
              key: const Key('tracked-subject-pdf-open'),
              tooltip: 'گزارش PDF',
              onPressed: () async {
                await TrackedSubjectPdfActions.open(context,
                    currentSubjectId: _subject.id);
              },
              icon: const Icon(Icons.picture_as_pdf_outlined),
            ),
        ],
      ),
      body: SingleChildScrollView(
        key: const Key('tracked-subject-detail-scroll'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: YadNegarFloatingItemCard(
                accentColor: YadNegarSubjectTypeColors.forType(
                  rootType,
                  brightness: Theme.of(context).brightness,
                ).border,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        key: const Key('tracked-subject-header-icon'),
                        radius: 34,
                        backgroundColor:
                            Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(
                          trackedSubjectTypeIcon(rootType),
                          size: 30,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _subject.text,
                              key: const Key('tracked-subject-card-title'),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: AppFontWeights.bold),
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: YadNegarSubjectTypeColors.forType(
                                    rootType,
                                    brightness: Theme.of(context).brightness,
                                  ).background,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: YadNegarSubjectTypeColors.forType(
                                      rootType,
                                      brightness: Theme.of(context).brightness,
                                    ).border,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        trackedSubjectTypeIcon(rootType),
                                        size: 16,
                                        color:
                                            YadNegarSubjectTypeColors.forType(
                                                    rootType)
                                                .foreground,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          _subjectTypeLabel(rootType),
                                          key: const Key(
                                              'tracked-subject-root-type'),
                                          maxLines: 1,
                                          softWrap: false,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: YadNegarSubjectTypeColors
                                                        .forType(rootType)
                                                    .foreground,
                                                fontWeight: AppFontWeights.bold,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (latestActivityAt != null) ...[
                              const SizedBox(height: 10),
                              Text(
                                'آخرین فعالیت: ${latestActivityHasTime ? widget.dateTimeFormatter.formatFullDateTime(latestActivityAt) : widget.dateTimeFormatter.formatDate(latestActivityAt)}',
                                key: const Key(
                                    'tracked-subject-latest-activity'),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                            if (_latestOrdinaryFollowUp != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _followUpStatusLabel(
                                  _latestOrdinaryFollowUp!.followUpStatus,
                                ),
                                key: const Key('tracked-subject-status'),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      fontWeight: AppFontWeights.bold,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      YadNegarFloatingMenuButton<String>(
                        key: const Key('tracked-subject-card-actions'),
                        tooltip: 'مدیریت موضوع',
                        onSelected: (action) {
                          if (action == 'edit') {
                            _editSubject();
                          } else if (action == 'delete') {
                            _deleteSubject();
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem<String>(
                            value: 'edit',
                            child: Text('ویرایش موضوع'),
                          ),
                          if (widget.deleteTimelineItem != null)
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: Text('حذف موضوع'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: YadNegarGroupedActionList(
                groups: summaryGroups,
              ),
            ),
            if (_subject.rootSubjectType ==
                TrackedSubjectType.medicationReminder) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  'خط زمانی موضوع',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: AppFontWeights.semiBold,
                      ),
                ),
              ),
              _buildFollowUpList(
                items: _followUps,
                listKey: 'tracked-subject-medication-timeline',
                emptyKey: 'tracked-subject-medication-timeline-empty',
              ),
            ] else ...[
              if (widget.loadFollowUps.repository
                  is ChecklistTimelineRepository)
                SubjectChecklistSection(
                  subject: _subject,
                  manageChecklist: ManageSubjectChecklist(
                    repository: widget.loadFollowUps.repository
                        as ChecklistTimelineRepository,
                    clock: widget.clock,
                    idGenerator: widget.addFollowUp.idGenerator,
                  ),
                ),
              ExpansionTile(
                key: const PageStorageKey<String>('tracked-subject-activities'),
                title: const Text('خط زمانی فعالیت‌ها'),
                children: [
                  _buildFollowUpList(
                    items: completedTimelineActivities(
                      _followUps,
                      parentId: _subject.id,
                    ),
                    listKey: 'tracked-subject-activity-list',
                    emptyKey: 'tracked-subject-activity-empty',
                  ),
                ],
              ),
              ExpansionTile(
                key: const PageStorageKey<String>('tracked-subject-reminders'),
                initiallyExpanded: false,
                title: const Text('یادآورها'),
                children: [
                  _buildFollowUpList(
                    items: _followUps
                        .where((item) =>
                            item.parentId == _subject.id &&
                            item.reminderAt != null &&
                            !item.isMedicationConsumptionReminder)
                        .toList(growable: false),
                    listKey: 'tracked-subject-reminder-list',
                    emptyKey: 'tracked-subject-reminder-empty',
                    isReminderList: true,
                  ),
                ],
              ),
              ExpansionTile(
                key: const PageStorageKey<String>(
                    'tracked-subject-next-actions'),
                initiallyExpanded: false,
                title: const Text('اقدامات بعدی'),
                children: [
                  _buildFollowUpList(
                    items: timelineNextActions(
                      _followUps,
                      parentId: _subject.id,
                    ),
                    listKey: 'tracked-subject-next-action-list',
                    emptyKey: 'tracked-subject-next-action-empty',
                    isNextActions: true,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
          child: Theme(
            data: Theme.of(context).copyWith(
              shadowColor: Theme.of(context).colorScheme.shadow.withValues(
                    alpha: Theme.of(context).brightness == Brightness.light
                        ? YadNegarShadowOpacity.floatingActionLight
                        : YadNegarShadowOpacity.floatingActionDark,
                  ),
            ),
            child: Row(
              children: [
                IconButton(
                  key: const Key('tracked-subject-edit-action'),
                  tooltip: 'ویرایش موضوع',
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: _editSubject,
                  icon: const Icon(Icons.edit_outlined),
                ),
                const SizedBox(width: 8),
                if (rootType == TrackedSubjectType.medicationReminder) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('tracked-subject-add-follow-up'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(64, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: _recordingMedicationIds.isNotEmpty
                          ? null
                          : _addFollowUp,
                      icon: const Icon(Icons.medication_outlined, size: 18),
                      label: Text(
                        _recordingMedicationIds.isNotEmpty
                            ? 'در حال ثبت...'
                            : 'مصرف کردم',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('tracked-subject-add-ordinary-follow-up'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: _recordingMedicationIds.isNotEmpty
                          ? null
                          : _addOrdinaryFollowUp,
                      icon: const Icon(Icons.note_add_outlined, size: 18),
                      label: const Text('ثبت مورد جدید'),
                    ),
                  ),
                ] else
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('tracked-subject-add-follow-up'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: _addFollowUp,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('ثبت مورد جدید'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isMissedMedicationDose(TimelineItem followUp) {
    if (_subject.rootSubjectType != TrackedSubjectType.medicationReminder ||
        !followUp.isMedicationConsumptionReminder ||
        followUp.scheduledAt == null ||
        followUp.actualTakenAt != null ||
        !followUp.scheduledAt!.isBefore(widget.clock())) {
      return false;
    }

    // Only classify a dose when the subject has exactly one unambiguous
    // medication reminder. Ambiguous legacy records fail closed.
    final medicationEntries = _followUps
        .where((item) => item.isMedicationConsumptionReminder)
        .toList(growable: false);
    return medicationEntries.length == 1 &&
        medicationEntries.single.id == followUp.id;
  }

  Widget _buildMedicationConsumptionCard(TimelineItem event) {
    final theme = Theme.of(context);
    final actualAt = event.actualTakenAt!;
    final isFirstDoseBaseline =
        isFirstMedicationConsumptionEvent(event, _followUps);
    final actionMenuKey = _timelineActionMenuKey(event.id);
    return GestureDetector(
      onLongPress: widget.recordMedicationConsumption == null
          ? null
          : () => actionMenuKey.currentState?.showMenu(),
      child: YadNegarFloatingItemCard(
        key: Key('tracked-subject-medication-history-card-${event.id}'),
        accentColor: YadNegarSubjectTypeColors.forType(
                TrackedSubjectType.medicationReminder)
            .border,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 10, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.medication_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('مصرف دارو',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: AppFontWeights.bold)),
                    const SizedBox(height: 4),
                    Text(
                      widget.dateTimeFormatter.formatDateTime(actualAt),
                      key:
                          Key('tracked-subject-medication-history-${event.id}'),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: AppFontWeights.semiBold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      event.scheduledAt == null
                          ? 'برنامه: ثبت نشده'
                          : isFirstDoseBaseline
                              ? 'برنامه اولیه (صرفاً سابقه): ${widget.dateTimeFormatter.formatFullDateTime(event.scheduledAt!)}'
                              : 'برنامه: ${widget.dateTimeFormatter.formatFullDateTime(event.scheduledAt!)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      'مصرف واقعی: ${widget.dateTimeFormatter.formatFullDateTime(actualAt)}'
                      '${event.medicationAmount == null ? '' : ' • مقدار: ${event.medicationAmount} ${event.medicationUnit ?? ''}'}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    if (!isFirstDoseBaseline) ...[
                      const SizedBox(height: 6),
                      MedicationConsumptionTimingBadge(
                        recordId: event.id,
                        scheduledAt: event.scheduledAt,
                        actualTakenAt: actualAt,
                        durationFormatter: widget.durationFormatter,
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.recordMedicationConsumption == null)
                const Icon(Icons.edit_outlined)
              else
                YadNegarFloatingMenuButton<String>(
                  key: actionMenuKey,
                  buttonKey: Key('medication-consumption-actions-${event.id}'),
                  tooltip: 'عملیات سابقه مصرف',
                  onSelected: (action) {
                    if (action == 'edit') {
                      _editMedicationConsumptionRecord(event);
                    } else if (action == 'delete') {
                      _deleteMedicationConsumptionRecord(event);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Text('ویرایش'),
                    ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('حذف'),
                    ),
                  ],
                  child: Icon(
                    Icons.more_vert,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompleteActionSwipeBackground() {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.primaryContainer,
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline_rounded,
              color: colors.onPrimaryContainer),
          const SizedBox(width: 8),
          Text(
            'ثبت انجام',
            style: TextStyle(
              color: colors.onPrimaryContainer,
              fontWeight: AppFontWeights.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowUpList({
    required List<TimelineItem> items,
    required String listKey,
    required String emptyKey,
    bool isNextActions = false,
    bool isReminderList = false,
  }) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) return Center(child: Text(_errorMessage!));
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'هنوز موردی ثبت نشده است',
            key: Key(emptyKey),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final entries = items
        .map((followUp) => _FollowUpTimelineEntry(followUp: followUp))
        .toList(growable: false)
      ..sort((left, right) {
        final leftAt = isReminderList
            ? _previewReminderOccurrence(left.followUp)?.scheduledAt ??
                left.followUp.reminderAt ??
                left.sortAt
            : isNextActions
                ? left.followUp.plannedAt ?? left.followUp.createdAt
                : left.sortAt;
        final rightAt = isReminderList
            ? _previewReminderOccurrence(right.followUp)?.scheduledAt ??
                right.followUp.reminderAt ??
                right.sortAt
            : isNextActions
                ? right.followUp.plannedAt ?? right.followUp.createdAt
                : right.sortAt;
        final byTime = rightAt.compareTo(leftAt);
        return byTime != 0
            ? byTime
            : left.followUp.id.compareTo(right.followUp.id);
      });
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        key: PageStorageKey<String>(listKey),
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < entries.length; index++) ...[
            if (index > 0) const SizedBox(height: YadNegarFloatingItemCard.gap),
            Builder(
              builder: (context) {
                final entry = entries[index];
                final followUp = entry.followUp;
                if (followUp.isMedicationConsumptionEvent) {
                  return _buildMedicationConsumptionCard(followUp);
                }
                final isActiveMedicationSchedule =
                    followUp.isMedicationConsumptionReminder;
                final reminderAt = followUp.reminderAt;
                final plannedAt =
                    isActiveMedicationSchedule ? null : followUp.plannedAt;
                final actualAt = followUp.actualAt ??
                    (isActiveMedicationSchedule
                        ? followUp.actualTakenAt
                        : null);
                final reminderOccurrence = isReminderList
                    ? _previewReminderOccurrence(followUp)
                    : null;
                final displayAt = isReminderList
                    ? reminderOccurrence?.scheduledAt ??
                        reminderAt ??
                        followUp.timelineAt
                    : isNextActions
                        ? plannedAt ?? followUp.timelineAt
                        : actualAt ?? followUp.timelineAt;
                final displayHasTime = isReminderList
                    ? reminderOccurrence?.hasTime ?? followUp.reminderAtHasTime
                    : isNextActions && plannedAt != null
                        ? followUp.plannedAtHasTime
                        : followUp.timelineAtHasTime;
                final displayTimeLabel = isReminderList
                    ? 'یادآور: '
                    : isNextActions && plannedAt != null
                        ? 'موعد: '
                        : actualAt == null
                            ? (isActiveMedicationSchedule
                                ? 'ثبت یادآور: '
                                : 'ثبت: ')
                            : '';
                final elapsedTimeLabelPrefix = actualAt == null
                    ? (isActiveMedicationSchedule
                        ? 'از ثبت یادآور: '
                        : 'از ثبت: ')
                    : '';
                final timingStatus = isReminderList || plannedAt == null
                    ? null
                    : EventTimingPolicy.classify(
                        plannedAt: plannedAt,
                        plannedAtHasTime: followUp.plannedAtHasTime,
                        actualAt: actualAt,
                        actualAtHasTime: followUp.actualAtHasTime,
                        now: widget.clock(),
                        timeZoneId: followUp.timeZoneId,
                      );
                final timingStatusLabel = switch (timingStatus) {
                  EventTimingStatus.early => 'زودتر از موعد',
                  EventTimingStatus.onTime => 'به‌موقع',
                  EventTimingStatus.late => 'دیرتر از موعد',
                  EventTimingStatus.pending => 'در انتظار انجام',
                  EventTimingStatus.overdue => 'عقب‌افتاده',
                  EventTimingStatus.unscheduled => 'بدون برنامه',
                  EventTimingStatus.unknown =>
                    actualAt != null && !followUp.actualAtHasTime
                        ? 'ساعت دقیق نامشخص'
                        : 'وضعیت زمانی نامشخص',
                  null => null,
                };
                final actionMenuKey =
                    _timelineActionMenuKey('$listKey:${followUp.id}');
                final card = GestureDetector(
                  onLongPress: widget.deleteTimelineItem == null
                      ? null
                      : () => actionMenuKey.currentState?.showMenu(),
                  child: YadNegarFloatingItemCard(
                    key: Key('follow-up-${followUp.id}'),
                    accentColor: YadNegarSubjectTypeColors.forType(
                      _subject.rootSubjectType ?? TrackedSubjectType.followUp,
                    ).border,
                    child: InkWell(
                      onTap: _recordingMedicationIds.contains(followUp.id)
                          ? null
                          : () => _editFollowUp(followUp),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _ExpandableFollowUpText(
                                    key: Key('follow-up-text-${followUp.id}'),
                                    text: followUp.text,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _subject.text,
                                    key:
                                        Key('follow-up-subject-${followUp.id}'),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  Text(
                                    elapsedTimeLabelPrefix +
                                        widget.durationFormatter.elapsedSince(
                                          now: widget.clock(),
                                          latest: followUp.timelineAt,
                                        ),
                                    key:
                                        Key('follow-up-elapsed-${followUp.id}'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                          fontWeight: AppFontWeights.semiBold,
                                        ),
                                  ),
                                  KeyedSubtree(
                                    key: Key('follow-up-date-${followUp.id}'),
                                    child: KeyedSubtree(
                                      key: Key('follow-up-time-${followUp.id}'),
                                      child: Text(
                                        displayTimeLabel +
                                            (displayHasTime
                                                ? widget.dateTimeFormatter
                                                    .formatFullDateTime(
                                                        displayAt)
                                                : widget.dateTimeFormatter
                                                    .formatDate(displayAt)),
                                        key: Key(
                                            'follow-up-date-time-${followUp.id}'),
                                        maxLines: 1,
                                        softWrap: false,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ),
                                  ),
                                  if (plannedAt != null && !isReminderList) ...[
                                    if (!isNextActions)
                                      Text(
                                        'برنامه: ${followUp.plannedAtHasTime ? widget.dateTimeFormatter.formatFullDateTime(plannedAt) : widget.dateTimeFormatter.formatDate(plannedAt)}',
                                        key: Key(
                                            'follow-up-planned-at-${followUp.id}'),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    if (timingStatusLabel != null &&
                                        (!isNextActions ||
                                            (timingStatus ==
                                                    EventTimingStatus.overdue &&
                                                followUp.followUpStatus !=
                                                    TimelineFollowUpStatus
                                                        .cancelled)))
                                      Text(
                                        timingStatusLabel,
                                        key: Key(
                                            'follow-up-timing-status-${followUp.id}'),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                  ],
                                  if (!isReminderList &&
                                      followUp.reminderKind ==
                                          TimelineReminderKind.standard) ...[
                                    Text(
                                      _followUpStatusLabel(
                                          followUp.followUpStatus),
                                      key: Key(
                                          'follow-up-status-${followUp.id}'),
                                    ),
                                    if (followUp.responseTarget != null &&
                                        followUp.responseTarget!
                                            .trim()
                                            .isNotEmpty)
                                      Text(
                                        'منتظر پاسخ از: ${followUp.responseTarget}',
                                        key: Key(
                                            'follow-up-response-target-${followUp.id}'),
                                      ),
                                    if (followUp.nextFollowUpAt != null)
                                      Text(
                                        'پیگیری بعدی: ${followUp.nextFollowUpAtHasTime ? widget.dateTimeFormatter.formatFullDateTime(followUp.nextFollowUpAt!) : widget.dateTimeFormatter.formatDate(followUp.nextFollowUpAt!)}',
                                        key: Key(
                                            'follow-up-next-follow-up-${followUp.id}'),
                                      ),
                                  ],
                                  if (reminderAt != null && !isReminderList)
                                    Text(
                                      'یادآور: ${followUp.reminderAtHasTime ? widget.dateTimeFormatter.formatFullDateTime(reminderAt) : widget.dateTimeFormatter.formatDate(reminderAt)} • ${_recurrenceLabel(followUp.reminderRecurrence)}',
                                      key: Key(
                                          'follow-up-reminder-${followUp.id}'),
                                    ),
                                  if (reminderAt != null && isReminderList) ...[
                                    Text(
                                      'تکرار: ${_recurrenceLabel(followUp.reminderRecurrence)}',
                                      key: Key(
                                          'follow-up-reminder-recurrence-${followUp.id}'),
                                    ),
                                    Text(
                                      followUp.reminderEnabled
                                          ? 'فعال'
                                          : 'غیرفعال',
                                      key: Key(
                                          'follow-up-reminder-status-${followUp.id}'),
                                    ),
                                  ],
                                  if (_isMissedMedicationDose(followUp)) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      'مصرف ثبت‌نشده • برنامه: ${widget.dateTimeFormatter.formatFullDateTime(followUp.scheduledAt!)}',
                                      key: Key(
                                          'tracked-subject-medication-missed-dose-${followUp.id}'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color:
                                                YadNegarTheme.semanticColorsOf(
                                                        context)
                                                    .dangerForeground,
                                            fontWeight: AppFontWeights.bold,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isReminderList &&
                                !followUp.isMedicationConsumptionReminder)
                              Switch(
                                key: Key(
                                  'follow-up-reminder-enabled-${followUp.id}',
                                ),
                                value: followUp.reminderEnabled,
                                onChanged: (value) =>
                                    _setReminderEnabled(followUp, value),
                              ),
                            if (widget.deleteTimelineItem == null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.edit_outlined,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              )
                            else
                              YadNegarFloatingMenuButton<String>(
                                key: actionMenuKey,
                                buttonKey:
                                    Key('follow-up-actions-${followUp.id}'),
                                tooltip: 'عملیات رکورد',
                                onSelected: (action) {
                                  if (action == 'edit') {
                                    _editFollowUp(followUp);
                                  } else if (action == 'delete') {
                                    _deleteFollowUp(followUp);
                                  } else if (action == 'complete') {
                                    _completeNextAction(followUp);
                                  }
                                },
                                itemBuilder: (context) => [
                                  if (isNextActions &&
                                      !followUp.followUpStatus.isTerminal)
                                    const PopupMenuItem<String>(
                                      value: 'complete',
                                      child: Text('انجام شد'),
                                    ),
                                  const PopupMenuItem<String>(
                                    value: 'edit',
                                    child: Text('ویرایش'),
                                  ),
                                  const PopupMenuItem<String>(
                                    value: 'delete',
                                    child: Text('حذف'),
                                  ),
                                ],
                                child: Icon(
                                  Icons.more_vert,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
                if (isTimelineNextAction(followUp) &&
                    !followUp.isMedicationConsumptionEvent &&
                    !followUp.followUpStatus.isTerminal &&
                    followUp.actualAt == null) {
                  return Dismissible(
                    key: Key('next-action-swipe-${followUp.id}'),
                    direction: DismissDirection.horizontal,
                    background: _buildCompleteActionSwipeBackground(),
                    secondaryBackground: _buildCompleteActionSwipeBackground(),
                    confirmDismiss: (_) => _completeNextAction(
                      followUp,
                      reloadAfter: false,
                    ),
                    onDismissed: (_) => _reload(),
                    child: card,
                  );
                }
                return card;
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _ExpandableFollowUpText extends StatefulWidget {
  const _ExpandableFollowUpText({
    super.key,
    required this.text,
  });

  final String text;

  @override
  State<_ExpandableFollowUpText> createState() =>
      _ExpandableFollowUpTextState();
}

class _ExpandableFollowUpTextState extends State<_ExpandableFollowUpText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _expanded = !_expanded),
        child: Text(
          widget.text,
          maxLines: _expanded ? null : 2,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: AppFontWeights.bold,
              ),
        ),
      );
}
