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
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_pdf_actions.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_pdf_scope.dart';

typedef TrackedSubjectDetailClock = DateTime Function();


class _TimelineEntrySelection {
  const _TimelineEntrySelection({
    required this.type,
    this.reminderKind = TimelineReminderKind.standard,
  });

  final TimelineItemType type;
  final TimelineReminderKind reminderKind;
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

  @override
  void initState() {
    super.initState();
    _subject = widget.subject;
    _reload();
    _reloadCategory();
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


  Widget _entryTypeChoice(
    BuildContext sheetContext,
    String title,
    IconData icon,
    _TimelineEntrySelection selection,
  ) {
    final key = switch (selection.reminderKind) {
      TimelineReminderKind.general => 'general-reminder',
      TimelineReminderKind.medicationConsumption => 'medication-reminder',
      TimelineReminderKind.standard => switch (selection.type) {
          TimelineItemType.activity => 'follow-up',
          TimelineItemType.note => 'note',
          TimelineItemType.call => 'call',
          TimelineItemType.event => 'event',
          TimelineItemType.idea => 'idea',
        },
    };
    return ListTile(
      key: Key('timeline-entry-choice-$key'),
      leading: Icon(icon),
      title: Text(title),
      onTap: () => Navigator.of(sheetContext).pop(selection),
    );
  }

  Future<void> _addFollowUp() async {
    final rootType = _subject.rootSubjectType ?? TrackedSubjectType.followUp;
    final isMedicationSubject = rootType == TrackedSubjectType.medicationReminder;
    if (isMedicationSubject) {
      final medicationEntries = _followUps
          .where((item) => item.isMedicationConsumptionReminder)
          .toList(growable: false);
      if (medicationEntries.length == 1) {
        await _recordMedicationConsumption(medicationEntries.single);
        return;
      }
      if (medicationEntries.length > 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('چند یادآور دارو برای این موضوع وجود دارد؛ برای جلوگیری از ثبت تکراری، ابتدا خط زمانی را بررسی کنید.')),
        );
        return;
      }
    }
    final selection = await showModalBottomSheet<_TimelineEntrySelection>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('نوع ثبت را انتخاب کنید', style: Theme.of(sheetContext).textTheme.titleMedium),
              const SizedBox(height: 8),
              _entryTypeChoice(sheetContext, 'پیگیری', Icons.checklist_outlined,
                  const _TimelineEntrySelection(type: TimelineItemType.activity)),
              _entryTypeChoice(sheetContext, 'یادداشت', Icons.notes_outlined,
                  const _TimelineEntrySelection(type: TimelineItemType.note)),
              _entryTypeChoice(sheetContext, 'یادآور', Icons.notifications_active_outlined,
                  const _TimelineEntrySelection(type: TimelineItemType.activity, reminderKind: TimelineReminderKind.general)),
              _entryTypeChoice(sheetContext, 'تماس', Icons.call_outlined,
                  const _TimelineEntrySelection(type: TimelineItemType.call)),
              _entryTypeChoice(sheetContext, 'رویداد یا جلسه', Icons.event_outlined,
                  const _TimelineEntrySelection(type: TimelineItemType.event)),
              _entryTypeChoice(sheetContext, 'ایده', Icons.lightbulb_outline,
                  const _TimelineEntrySelection(type: TimelineItemType.idea)),
              if (rootType == TrackedSubjectType.medicationReminder)
                _entryTypeChoice(sheetContext, 'یادآور دارو', Icons.medication_outlined,
                    const _TimelineEntrySelection(type: TimelineItemType.activity, reminderKind: TimelineReminderKind.medicationConsumption)),
            ],
          ),
        ),
      ),
    );
    if (selection == null || !mounted) return;
    final isMedicationEntry =
        selection.reminderKind == TimelineReminderKind.medicationConsumption;
    final isGeneralReminder =
        selection.reminderKind == TimelineReminderKind.general;
    final saved = await showFollowUpEditorSheet(
      context,
      subject: _subject,
      addFollowUp: widget.addFollowUp,
      editTimelineItem: widget.editTimelineItem,
      initialType: selection.type,
      initialReminderKind: selection.reminderKind,
      initialReminderAt: isMedicationEntry || isGeneralReminder
          ? widget.clock()
          : null,
      initialScheduledAt: isMedicationEntry
          ? _subject.medicationNextDueAt ??
              _subject.medicationDueAfter(widget.clock()) ??
              widget.clock()
          : null,
      clock: widget.clock,
      dateTimeFormatter: widget.dateTimeFormatter,
    );
    if (saved != null && mounted) {
      if (isMedicationSubject) {
        try {
          await widget.reminderScheduler?.cancel(_subject.id);
        } catch (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('یادآور قبلی لغو نشد؛ ممکن است اعلان تکراری باقی بماند.'),
            ),
          );
        }
      }
      if (isMedicationSubject) {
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
              ? activeMedicationEntry?.reminderAt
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
        } else {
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

  Future<void> _recordMedicationConsumption(TimelineItem followUp) async {
    final recorder = widget.recordMedicationConsumption;
    if (recorder == null || !_recordingMedicationIds.add(followUp.id)) return;
    if (mounted) setState(() {});
    try {
      final updated = await recorder.call(
        reminder: followUp,
        actualTakenAt: widget.clock(),
      );
      if (!mounted) return;
      // The recorder persists the updated canonical item before returning.
      // Replace only that item in the current list so its new history is shown
      // without temporarily clearing/reloading every follow-up.
      final updatedIndex = _followUps.indexWhere((item) => item.id == updated.id);
      if (updatedIndex == -1) {
        await _reload();
        if (!mounted) return;
      } else {
        final refreshedFollowUps = List<TimelineItem>.of(_followUps);
        refreshedFollowUps[updatedIndex] = updated;
        setState(() {
          _followUps = List<TimelineItem>.unmodifiable(refreshedFollowUps);
        });
      }
      final rootMirrorSynced =
          await _setSubjectMedicationReminder(updated.reminderAt);
      if (followUp.parentId != null) {
        await widget.reminderScheduler?.cancel(followUp.parentId!);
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
      _recordingMedicationIds.remove(followUp.id);
      if (mounted) setState(() {});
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
        _subject.medicationNextDueAt ??
        _subject.medicationDueAfter(widget.clock());
    return Scaffold(
      appBar: AppBar(
        title: Text(_subject.text, key: const Key('tracked-subject-detail-title')),
        actions: [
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
      body: Column(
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
                              Text(
                                'نوبت بعدی: ${widget.dateTimeFormatter.formatDateTime(nextMedicationDueAt)}',
                                key: const Key('tracked-subject-medication-next-due'),
                              ),
                            if (latestMedication != null) ...[
                              Text(
                                'آخرین مصرف: ${widget.dateTimeFormatter.formatDateTime(latestMedication.actualTakenAt!)}',
                                key: const Key('tracked-subject-medication-last-taken'),
                              ),
                              Text(
                                'از آخرین مصرف: ${widget.durationFormatter.elapsedSince(now: widget.clock(), latest: latestMedication.actualTakenAt!)}',
                                key: const Key('tracked-subject-medication-elapsed'),
                              ),
                            ],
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
                          Text(_project!.title),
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
                          Text(_category!.title),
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
                          label: Text(tag.title),
                          visualDensity: VisualDensity.compact,
                        )).toList(growable: false),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text('اقدام بعدی', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Row(
                      key: const Key('tracked-subject-next-action'),
                      children: [
                        Icon(nextActionAt == null ? Icons.event_busy_outlined : Icons.event_available_outlined, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            nextActionAt == null ? 'اقدام بعدی تعیین نشده است' : widget.dateTimeFormatter.formatDateTime(nextActionAt),
                            key: const Key('tracked-subject-next-action-value'),
                          ),
                        ),
                      ],
                    ),
                    if (nextActionAt != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        nextActionAt.isAfter(widget.clock())
                            ? 'تا اقدام بعدی: ${widget.durationFormatter.format(nextActionAt.difference(widget.clock()))} مانده'
                            : 'از موعد اقدام بعدی: ${widget.durationFormatter.format(widget.clock().difference(nextActionAt))} گذشته',
                        key: const Key('tracked-subject-next-action-countdown'),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text('یادآور', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(
                      reminderAt == null
                          ? 'یادآوری تعیین نشده است'
                          : '${widget.dateTimeFormatter.formatDateTime(reminderAt)} • ${_recurrenceLabel(_subject.reminderRecurrence)}',
                      key: const Key('tracked-subject-reminder-value'),
                    ),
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
          Expanded(child: _buildFollowUpList()),
        ],
      ),
      floatingActionButton: Theme(
        // Keep the FAB surface flat without changing focus or splash feedback.
        data: Theme.of(context).copyWith(shadowColor: Colors.transparent),
        child: FloatingActionButton(
          key: const Key('tracked-subject-add-follow-up'),
          tooltip: rootType == TrackedSubjectType.medicationReminder ? 'ثبت مصرف دارو' : 'ثبت مورد جدید',
          onPressed: _addFollowUp,
          child: const Icon(Icons.add),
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

    return ListView.separated(
      key: const Key('tracked-subject-follow-up-list'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: _followUps.length,
      separatorBuilder: (context, index) => const SizedBox(height: 1),
      itemBuilder: (context, index) {
        final followUp = _followUps[index];
        final previous = index + 1 < _followUps.length ? _followUps[index + 1] : null;
        final reminderAt = followUp.reminderAt;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 22,
                child: Column(
                  children: [
                    Container(
                      key: Key('timeline-entry-marker-${followUp.id}'),
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    if (index < _followUps.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.only(top: 4),
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Card(
                  key: Key('follow-up-${followUp.id}'),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    onTap: _recordingMedicationIds.contains(followUp.id) ? null : () => _editFollowUp(followUp),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    minLeadingWidth: 40,
                    horizontalTitleGap: 12,
                    minVerticalPadding: 10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    tileColor: Theme.of(context).colorScheme.surfaceContainerLow,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.history,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    title: Text(
                      followUp.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.dateTimeFormatter.formatDateTime(followUp.timelineAt),
                            key: Key('follow-up-time-${followUp.id}'),
                          ),
                          if (followUp.isWaitingForResponse)
                            Text(
                              _followUpStatusLabel(followUp.followUpStatus),
                              key: Key('follow-up-status-${followUp.id}'),
                            ),
                          if (followUp.isMedicationConsumptionReminder &&
                                  _subject.rootSubjectType ==
                                      TrackedSubjectType.medicationReminder) ...[
                            Text(
                              'دارو: ${followUp.medicationName ?? followUp.text} • ${followUp.medicationAmount ?? ''} ${followUp.medicationUnit ?? ''}',
                              key: Key('follow-up-medication-${followUp.id}'),
                            ),
                            if (followUp.actualTakenAt != null)
                              Text(
                                'آخرین مصرف: ${widget.dateTimeFormatter.formatDateTime(followUp.actualTakenAt!)}',
                                key: Key('follow-up-medication-taken-${followUp.id}'),
                              ),
                            if (followUp.medicationConsumptionHistory.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              const Text('سوابق مصرف:'),
                              ...followUp.medicationConsumptionHistory.reversed.map(
                                (record) => Text(
                                  '${widget.dateTimeFormatter.formatDateTime(record.actualTakenAt)} • ${record.medicationAmount == null ? '' : '${record.medicationAmount} '}${record.medicationUnit ?? ''}',
                                  key: Key('follow-up-medication-history-${followUp.id}-${record.id}'),
                                ),
                              ),
                            ],
                            const SizedBox(height: 6),
                            OutlinedButton(
                              key: Key('follow-up-medication-take-${followUp.id}'),
                              onPressed: _recordingMedicationIds.contains(followUp.id)
                                  ? null
                                  : () => _recordMedicationConsumption(followUp),
                              child: Text(
                                _recordingMedicationIds.contains(followUp.id)
                                    ? 'در حال ثبت...'
                                    : 'مصرف کردم',
                              ),
                            ),
                          ],
                          if (reminderAt != null)
                            Text(
                              'یادآور: ${widget.dateTimeFormatter.formatDateTime(reminderAt)} • ${_recurrenceLabel(followUp.reminderRecurrence)}',
                              key: Key('follow-up-reminder-${followUp.id}'),
                            ),
                          if (previous != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              widget.durationFormatter.intervalBetween(
                                newer: followUp.timelineAt,
                                older: previous.timelineAt,
                              ),
                              key: Key('follow-up-interval-${followUp.id}'),
                            ),
                          ],
                        ],
                      ),
                    ),
                    trailing: widget.deleteTimelineItem == null
                        ? Icon(
                            Icons.edit_outlined,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          )
                        : PopupMenuButton<String>(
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
                          ),                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
