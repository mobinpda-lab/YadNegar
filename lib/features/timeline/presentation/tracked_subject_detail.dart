import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_duration_formatter.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/presentation/project_scope.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_sheet.dart';
import 'package:yadnegar/features/timeline/presentation/medication_consumption_timing_badge.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_pdf_actions.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_pdf_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';

typedef TrackedSubjectDetailClock = DateTime Function();

enum TrackedSubjectDetailInitialAction { edit, delete }

class _FollowUpTimelineEntry {
  const _FollowUpTimelineEntry({
    required this.followUp,
    this.consumptionRecord,
  });

  final TimelineItem followUp;
  final MedicationConsumptionRecord? consumptionRecord;

  DateTime get occurredAt => consumptionRecord?.actualTakenAt ?? followUp.timelineAt;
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
  List<YadNegarTag> _tags = const <YadNegarTag>[];
  YadNegarProject? _project;
  bool _projectLoadStarted = false;
  bool _isLoading = true;
  final Set<String> _recordingMedicationIds = <String>{};
  String? _errorMessage;
  Timer? _relativeTimeRefreshTimer;

  @override
  void initState() {
    super.initState();
    _relativeTimeRefreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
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
              content: Text('اطلاعات پیگیری‌ها بارگذاری نشد؛ برای جلوگیری از حذف ناقص، حذف انجام نشد.'),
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
  void dispose() {
    _relativeTimeRefreshTimer?.cancel();
    super.dispose();
  }

  String _relativeDeadlineLabel({
    required DateTime deadline,
    required DateTime now,
    required String futureLabel,
    required String overdueLabel,
    required String nowLabel,
  }) {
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
          _tags = const <YadNegarTag>[];
        });
      }
      return;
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
        _tags = selectedTags;
      });
    } catch (_) {
      // Taxonomy metadata must never block the subject timeline.
    }
  }

  Future<void> _reload() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final followUps = await widget.loadFollowUps.load(_subject.id);
      if (!mounted) return;
      setState(() {
        _followUps = followUps;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'بارگذاری اطلاعات انجام نشد.';
      });
    }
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
            const SnackBar(content: Text('اطلاعات ذخیره شد؛ سرویس یادآور در دسترس نیست.')),
          );
        }
        return false;
      }

      final result = await scheduler.schedule(item);
      if (result == TimelineReminderScheduleResult.permissionDenied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('اطلاعات ذخیره شد؛ اجازه نمایش اعلان یادآور داده نشد.')),
          );
        }
        return false;
      }
      if (result == TimelineReminderScheduleResult.skippedPast) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('اطلاعات ذخیره شد؛ زمان یادآور گذشته و اعلان زمان‌بندی نشد.')),
          );
        }
        return false;
      }
      return true;
    } catch (_) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اطلاعات ذخیره شد؛ همگام‌سازی یادآور انجام نشد.')),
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
            const SnackBar(content: Text('ثبت مصرف دارو در دسترس نیست؛ اطلاعات تغییری نکرد.')),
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
          const SnackBar(content: Text('ثبت مصرف دارو در دسترس نیست؛ اطلاعات تغییری نکرد.')),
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
          const SnackBar(content: Text('ثبت اولین مصرف دارو انجام نشد. اطلاعات قبلی حفظ شد.')),
        );
      }
      return;
    }

    final isMedicationEntry = isMedicationSubject;
    final isGeneralReminder =
        rootType.defaultReminderKind == TimelineReminderKind.general;
    final saved = await showFollowUpEditorSheet(
      context,
      subject: _subject,
      addFollowUp: widget.addFollowUp,
      editTimelineItem: widget.editTimelineItem,
      initialType: rootType.defaultEntryType,
      initialReminderKind: rootType.defaultReminderKind,
      initialReminderAt: isMedicationEntry
          ? _subject.reminderAt
          : isGeneralReminder
              ? widget.clock()
              : null,
      initialScheduledAt: isMedicationEntry
          ? _subject.medicationNextDueAt ??
              _subject.medicationDueAfter(widget.clock()) ??
              widget.clock().add(_subject.medicationInterval ?? Duration.zero)
          : null,
      clock: widget.clock,
      dateTimeFormatter: widget.dateTimeFormatter,
    );

    if (saved == null || !mounted) return;

    if (isMedicationSubject) {
      try {
        await widget.reminderScheduler?.cancel(_subject.id);
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'یادآور قبلی لغو نشد؛ ممکن است اعلان تکراری باقی بماند.',
            ),
          ),
        );
      }
      if (!mounted) return;
      final mirrored = await _setSubjectMedicationReminder(saved.reminderAt);
      if (!mirrored && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('یادآور ثبت شد؛ همگام‌سازی زمان روی موضوع انجام نشد.'),
          ),
        );
      }
    }

    await _syncReminder(saved);
    await _reload();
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
          content: Text('چند رکورد دارویی برای این موضوع وجود دارد؛ ابتدا تعارض یادآورها را برطرف کنید.'),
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
        ),
      ),
    );
    if (updated == null || !mounted) return;

    final updatedType =
        updated.rootSubjectType ?? TrackedSubjectType.followUp;
    try {
      if (medicationEntries.length == 1) {
        final active = activeMedicationEntry!;
        if (updatedType == TrackedSubjectType.medicationReminder) {
          final activeMode = active.medicationScheduleMode ??
              (active.medicationDailyTimesMinutes.isNotEmpty
                  ? MedicationScheduleMode.dailyTimes
                  : MedicationScheduleMode.fixedInterval);
          final updatedMode = updated.medicationScheduleMode ??
              (updated.medicationDailyTimesMinutes.isNotEmpty
                  ? MedicationScheduleMode.dailyTimes
                  : MedicationScheduleMode.fixedInterval);
          final scheduleChanged = activeMode != updatedMode ||
              active.medicationInterval != updated.medicationInterval ||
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
              medicationDailyTimesMinutes:
                  updated.medicationDailyTimesMinutes,
            );
            nextScheduledAt =
                scheduleProbe.medicationDueAfter(widget.clock()) ??
                    active.scheduledAt;
          }
          final updatedEntry = await widget.editTimelineItem.update(
            id: active.id,
            text: active.text,
            replaceReminderAt: true,
            reminderAt: updated.reminderAt,
            replaceReminderRecurrence: true,
            reminderRecurrence: TimelineReminderRecurrence.none,
            replaceMedication: true,
            reminderKind: TimelineReminderKind.medicationConsumption,
            medicationName: updated.medicationName,
            medicationAmount: updated.medicationAmount,
            medicationUnit: updated.medicationUnit,
            medicationInterval: updated.medicationInterval,
            scheduledAt: nextScheduledAt,
            actualTakenAt: active.actualTakenAt,
            medicationScheduleMode: updatedMode,
            medicationDailyTimesMinutes:
                updated.medicationDailyTimesMinutes,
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
              content: Text('اطلاعات موضوع ذخیره شد؛ یادآورها برای جلوگیری از اعلان تکراری موقتاً غیرفعال شدند. سوابق مصرف حفظ شده‌اند.'),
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
            content: Text('موضوع ذخیره شد؛ همگام‌سازی برنامه و یادآور دارو کامل نشد.'),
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
      // The recorder persists the updated canonical item before returning.
      // Replace only that item in the current list so its new history is shown
      // without temporarily clearing/reloading every follow-up.
      final updatedIndex = _followUps.indexWhere((item) => item.id == updated.id);
      final refreshedFollowUps = List<TimelineItem>.of(_followUps);
      if (updatedIndex == -1) {
        refreshedFollowUps.add(updated);
      } else {
        refreshedFollowUps[updatedIndex] = updated;
      }
      setState(() {
        _followUps = List<TimelineItem>.unmodifiable(refreshedFollowUps);
      });
      final rootMirrorSynced =
          await _setSubjectMedicationReminder(updated.reminderAt);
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

  Future<void> _editMedicationConsumptionRecord(
    TimelineItem reminder,
    MedicationConsumptionRecord record,
  ) async {
    final recorder = widget.recordMedicationConsumption;
    if (recorder == null) return;
    final selected = await pickPersianTimelineDateTime(
      context,
      record.actualTakenAt,
    );
    if (selected == null || !mounted) return;
    try {
      await recorder.updateConsumptionRecord(
        reminder: reminder,
        recordId: record.id,
        actualTakenAt: selected,
      );
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('زمان همین سابقه مصرف ویرایش شد.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ویرایش سابقه مصرف انجام نشد؛ اطلاعات قبلی حفظ شدند.'),
        ),
      );
    }
  }

  Future<void> _editFollowUp(TimelineItem followUp) async {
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
        final mirrored = await _setSubjectMedicationReminder(updated.reminderAt);
        await widget.reminderScheduler?.cancel(_subject.id);
        if (!mirrored && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('رکورد ویرایش شد؛ همگام‌سازی یادآور موضوع انجام نشد.'),
            ),
          );
        }
      }
      await _syncReminder(updated);
      await _reload();
    }
  }

  Future<void> _deleteSubject() async {
    final deleteAction = widget.deleteTimelineItem;
    if (deleteAction == null) return;

    final medicationHistoryCount = _followUps.fold<int>(
      0,
      (total, item) => total + item.medicationConsumptionHistory.length,
    );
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
          content: Text('برای لغو اعلان‌های این موضوع، سرویس یادآور در دسترس نیست؛ حذف انجام نشد.'),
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
        const SnackBar(content: Text('حذف کامل موضوع انجام نشد؛ اطلاعات حفظ شدند.')),
      );
    }
  }

  Future<void> _deleteFollowUp(TimelineItem followUp) async {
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
            _subject.rootSubjectType ==
                TrackedSubjectType.medicationReminder) {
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
                            const SnackBar(content: Text('این رکورد دیگر قابل بازگردانی نیست.')),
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
                          restoreWarning = 'رکورد بازگردانده شد؛ سرویس یادآور در دسترس نیست.';
                        } else {
                          final result = await scheduler.schedule(followUp);
                          if (result == TimelineReminderScheduleResult.permissionDenied) {
                            restoreWarning = 'رکورد بازگردانده شد؛ اجازه اعلان داده نشد.';
                          }
                        }
                      }
                      await _reload();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(restoreWarning ?? 'رکورد بازگردانده شد.')),
                      );
                    } catch (_) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('بازگردانی رکورد انجام نشد.')),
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
    final mode = subject.medicationScheduleMode ??
        (subject.medicationDailyTimesMinutes.isNotEmpty
            ? MedicationScheduleMode.dailyTimes
            : MedicationScheduleMode.fixedInterval);
    if (mode == MedicationScheduleMode.fixedInterval) {
      return subject.medicationInterval == null
          ? 'تنظیم نشده'
          : 'هر ${subject.medicationInterval!.inHours} ساعت';
    }
    final times = subject.medicationDailyTimesMinutes.toList()..sort();
    if (times.isEmpty) return 'تنظیم نشده';
    return times.map((minute) =>
      '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}',
    ).join('، ');
  }

  String _followUpStatusLabel(TimelineFollowUpStatus status) => switch (status) {
        TimelineFollowUpStatus.open => 'پیگیری باز',
        TimelineFollowUpStatus.waitingForResponse => 'منتظر پاسخ',
      };

  String _recurrenceLabel(TimelineReminderRecurrence recurrence) => switch (recurrence) {
        TimelineReminderRecurrence.none => 'بدون تکرار',
        TimelineReminderRecurrence.daily => 'هر روز',
        TimelineReminderRecurrence.weekly => 'هر هفته',
      };

  @override
  Widget build(BuildContext context) {
    final hasPdfActions = TrackedSubjectPdfScope.maybeOf(context) != null;
    final description = _subject.description;
    final nextActionAt = _subject.nextActionAt;
    final now = widget.clock();
    final rootType = _subject.rootSubjectType ?? TrackedSubjectType.followUp;
    final medicationReminderEntries = _followUps
        .where((item) => item.isMedicationConsumptionReminder)
        .toList(growable: false);
    final activeMedicationReminder = medicationReminderEntries.length == 1
        ? medicationReminderEntries.single
        : null;
    final reminderAt = rootType == TrackedSubjectType.medicationReminder
        ? medicationReminderEntries.isEmpty
            ? _subject.reminderAt
            : activeMedicationReminder?.reminderAt
        : _subject.reminderAt;
    final medicationEntries = medicationReminderEntries
        .where((item) => item.actualTakenAt != null)
        .toList()
      ..sort((left, right) => right.actualTakenAt!.compareTo(left.actualTakenAt!));
    final latestMedication = medicationEntries.isEmpty ? null : medicationEntries.first;
    final nextMedicationDueAt = latestMedication?.medicationNextDueAt ??
        activeMedicationReminder?.scheduledAt ??
        _subject.medicationNextDueAt;
    return Scaffold(
      appBar: AppBar(
        title: Text(_subject.text, key: const Key('tracked-subject-detail-title')),
        actions: [
          if (widget.deleteTimelineItem != null)
            IconButton(
              key: const Key('tracked-subject-delete'),
              tooltip: 'حذف کامل موضوع',
              onPressed: _deleteSubject,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          if (hasPdfActions)
            IconButton(
              key: const Key('tracked-subject-pdf-open'),
              tooltip: 'گزارش PDF',
              onPressed: () async {
                await TrackedSubjectPdfActions.open(context, currentSubjectId: _subject.id);
              },
              icon: const Icon(Icons.picture_as_pdf_outlined),
            ),
          TextButton(
            key: const Key('tracked-subject-edit'),
            onPressed: _editSubject,
            child: const Text('ویرایش'),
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
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('شرح کار', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                      description == null || description.isEmpty ? 'شرحی برای این کار ثبت نشده است.' : description,
                      key: const Key('tracked-subject-description'),
                      softWrap: true,
                    ),
                    Text(
                      'نوع موضوع: ${_subjectTypeLabel(rootType)}',
                      key: const Key('tracked-subject-root-type'),
                    ),
                    if ((rootType == TrackedSubjectType.contact ||
                            rootType == TrackedSubjectType.eventMeeting) &&
                        _subject.occurredAt != null)
                      Text(
                        'زمان تماس / رویداد: ${widget.dateTimeFormatter.formatDateTime(_subject.occurredAt!)}',
                        key: const Key('tracked-subject-root-occurred-at'),
                      ),
                    if (rootType == TrackedSubjectType.medicationReminder) ...[
                      const SizedBox(height: 14),
                      Padding(
                        key: const Key('tracked-subject-medication-summary'),
                        padding: EdgeInsets.zero,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const Icon(Icons.medication_outlined, size: 18),
                              const SizedBox(width: 8),
                              Text('اطلاعات دارو', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                            ]),
                            const SizedBox(height: 8),
                            Text('نام دارو: ${_subject.medicationName ?? 'ثبت نشده'}', key: const Key('tracked-subject-medication-name-value')),
                            Text('میزان مصرف: ${_subject.medicationAmount ?? 'ثبت نشده'} ${_subject.medicationUnit ?? ''}', key: const Key('tracked-subject-medication-dose-value')),
                            Text('برنامه مصرف: ${_medicationScheduleLabel(_subject)}', key: const Key('tracked-subject-medication-interval-value')),
                            if (nextMedicationDueAt != null)
                              Container(
                                key: const Key('tracked-subject-medication-next-dose-card'),
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.schedule_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'مصرف بعدی',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            widget.dateTimeFormatter.formatDateTime(nextMedicationDueAt),
                                            key: const Key('tracked-subject-medication-next-due'),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _relativeDeadlineLabel(
                                              deadline: nextMedicationDueAt,
                                              now: now,
                                              futureLabel: 'تا مصرف بعدی:',
                                              overdueLabel: 'از موعد مصرف:',
                                              nowLabel: 'موعد مصرف همین حالاست',
                                            ),
                                            key: const Key('tracked-subject-medication-next-dose-relative'),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    if (_project != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        key: const Key('tracked-subject-detail-project'),
                        children: [
                          Icon(Icons.folder_outlined, size: 16, color: Color(_project!.colorValue)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _project!.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_category != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        key: const Key('tracked-subject-detail-category'),
                        children: [
                          Icon(Icons.label_outline, size: 16, color: Color(_category!.colorValue)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _category!.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_tags.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        key: const Key('tracked-subject-detail-tags'),
                        spacing: 6,
                        runSpacing: 4,
                        children: _tags.map((tag) => Chip(
                          avatar: Icon(Icons.sell_outlined, size: 14, color: Color(tag.colorValue)),
                          label: Text(tag.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                          visualDensity: VisualDensity.compact,
                        )).toList(growable: false),
                      ),
                    ],
                    if (rootType != TrackedSubjectType.medicationReminder && nextActionAt != null) ...[
                      const SizedBox(height: 14),
                      Text('اقدام بعدی', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Row(
                        key: const Key('tracked-subject-next-action'),
                        children: [
                          const Icon(Icons.event_available_outlined, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.dateTimeFormatter.formatDateTime(nextActionAt),
                              key: const Key('tracked-subject-next-action-value'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _relativeDeadlineLabel(
                          deadline: nextActionAt,
                          now: now,
                          futureLabel: 'تا اقدام بعدی:',
                          overdueLabel: 'از موعد اقدام بعدی:',
                          nowLabel: 'موعد اقدام بعدی همین حالاست',
                        ),
                        key: const Key('tracked-subject-next-action-countdown'),
                      ),
                    ],
                    if (reminderAt != null) ...[
                      const SizedBox(height: 14),
                      Text('یادآور', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(
                        '${widget.dateTimeFormatter.formatDateTime(reminderAt)} • ${_recurrenceLabel(_subject.reminderRecurrence)}',
                        key: const Key('tracked-subject-reminder-value'),
                      ),
                    ],
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              'خط زمانی موضوع',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          _buildFollowUpList(),
        ],
        ),
      ),
      floatingActionButton: Theme(
        // Keep the action surface flat without changing focus or splash feedback.
        data: Theme.of(context).copyWith(shadowColor: Colors.transparent),
        child: FloatingActionButton.extended(
          key: const Key('tracked-subject-add-follow-up'),
          tooltip: rootType == TrackedSubjectType.medicationReminder
              ? 'مصرف کردم'
              : 'ثبت پیگیری',
          onPressed: _recordingMedicationIds.isNotEmpty ? null : _addFollowUp,
          icon: Icon(
            rootType == TrackedSubjectType.medicationReminder
                ? Icons.medication_outlined
                : Icons.add,
          ),
          label: Text(
            _recordingMedicationIds.isNotEmpty
                ? 'در حال ثبت...'
                : rootType == TrackedSubjectType.medicationReminder
                    ? 'مصرف کردم'
                    : 'افزودن پیگیری',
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
   Widget _buildMedicationConsumptionCard(
    TimelineItem followUp,
    MedicationConsumptionRecord record,
  ) {
    final theme = Theme.of(context);
    return Card(
      key: Key('tracked-subject-medication-history-card-${record.id}'),
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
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
                  Text(
                    'مصرف دارو',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.dateTimeFormatter.formatDate(record.actualTakenAt)} • ${widget.dateTimeFormatter.formatTime(record.actualTakenAt)}',
                    key: Key('tracked-subject-medication-history-${record.id}'),
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    record.scheduledAt == null
                        ? 'برنامه: ثبت نشده'
                        : 'برنامه: ${widget.dateTimeFormatter.formatDateTime(record.scheduledAt!)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    'مصرف واقعی: ${widget.dateTimeFormatter.formatDateTime(record.actualTakenAt)}'
                    '${record.medicationAmount == null ? '' : ' • مقدار: ${record.medicationAmount} ${record.medicationUnit ?? ''}'}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 6),
                  MedicationConsumptionTimingBadge(
                    recordId: record.id,
                    scheduledAt: record.scheduledAt,
                    actualTakenAt: record.actualTakenAt,
                    durationFormatter: widget.durationFormatter,
                  ),
                ],
              ),
            ),
            IconButton(
              key: Key('medication-consumption-edit-${record.id}'),
              tooltip: 'ویرایش این مصرف',
              onPressed: widget.recordMedicationConsumption == null
                  ? null
                  : () => _editMedicationConsumptionRecord(followUp, record),
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFollowUpList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) return Center(child: Text(_errorMessage!));
    if (_followUps.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('هنوز موردی ثبت نشده است', key: Key('tracked-subject-follow-up-empty'), textAlign: TextAlign.center),
        ),
      );
    }

    // Flatten follow-ups and their medication events into one chronological
    // stream. Each consumption is a sibling timeline card, never nested inside
    // the medication reminder/follow-up card.
    final entries = <_FollowUpTimelineEntry>[];
    for (final followUp in _followUps) {
      entries.add(_FollowUpTimelineEntry(followUp: followUp));
      for (final record in followUp.medicationConsumptionHistory) {
        entries.add(_FollowUpTimelineEntry(
          followUp: followUp,
          consumptionRecord: record,
        ));
      }
    }
    entries.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

    return ListView.separated(
      key: const Key('tracked-subject-follow-up-list'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: entries.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final record = entry.consumptionRecord;
        if (record != null) {
          return _buildMedicationConsumptionCard(entry.followUp, record);
        }
        final followUp = entry.followUp;
        final reminderAt = followUp.reminderAt;
        return
                      Card(
                    key: Key('follow-up-${followUp.id}'),
                    clipBehavior: Clip.antiAlias,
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
                                    key: Key('follow-up-subject-${followUp.id}'),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  Text(
                                    widget.durationFormatter.elapsedSince(
                                      now: widget.clock(),
                                      latest: followUp.timelineAt,
                                    ),
                                    key: Key('follow-up-elapsed-${followUp.id}'),
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          color: Colors.green.shade700,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  Wrap(
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 6,
                                    children: [
                                      Text(
                                        widget.dateTimeFormatter.formatDate(followUp.timelineAt),
                                        key: Key('follow-up-date-${followUp.id}'),
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                      DecoratedBox(
                                        key: Key('follow-up-time-capsule-${followUp.id}'),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                          child: Text(
                                            widget.dateTimeFormatter.formatTime(
                                              followUp.timelineAt,
                                            ),
                                            key: Key('follow-up-time-${followUp.id}'),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (followUp.isWaitingForResponse)
                                    Text(
                                      _followUpStatusLabel(followUp.followUpStatus),
                                      key: Key('follow-up-status-${followUp.id}'),
                                    ),
                                  if (reminderAt != null)
                                    Text(
                                      'یادآور: ${widget.dateTimeFormatter.formatDateTime(reminderAt)} • ${_recurrenceLabel(followUp.reminderRecurrence)}',
                                      key: Key('follow-up-reminder-${followUp.id}'),
                                    ),
                                  if (_isMissedMedicationDose(followUp)) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      'مصرف ثبت‌نشده • برنامه: ${widget.dateTimeFormatter.formatDateTime(followUp.scheduledAt!)}',
                                      key: Key('tracked-subject-medication-missed-dose-${followUp.id}'),
                                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                            color: Colors.red.shade700,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ],
          
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (widget.deleteTimelineItem == null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.edit_outlined,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              )
                            else
                              PopupMenuButton<String>(
                                key: Key('follow-up-actions-${followUp.id}'),
                                tooltip: 'عملیات رکورد',
                                onSelected: (action) {
                                  if (action == 'edit') {
                                    _editFollowUp(followUp);
                                  } else if (action == 'delete') {
                                    _deleteFollowUp(followUp);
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
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                      ),;
      },
    );
  }                  : () => _editMedicationConsumptionRecord(followUp, record),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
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
                fontWeight: FontWeight.w700,
              ),
        ),
      );
  }
}
