import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/filter_timeline_by_date_range.dart';
import 'package:yadnegar/features/timeline/application/load_timeline.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/search_timeline.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';

import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_repository.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_item_type_presentation.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_screen.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_snapshot_restore_action.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_detail.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_reminder_recurrence_action_row.dart';

typedef TimelineHomeClock = DateTime Function();

typedef TimelineDateRangePicker = Future<DateTimeRange?> Function(
  BuildContext context,
  DateTimeRange? initialRange,
);

typedef TimelineOccurredAtPicker = Future<PersianDateTimeSelection> Function(
  BuildContext context,
  DateTime initialDateTime,
);

typedef TimelineReminderAtPicker = Future<PersianDateTimeSelection> Function(
  BuildContext context,
  DateTime initialDateTime,
);

class _QuickCaptureDraft {
  const _QuickCaptureDraft({
    required this.text,
    required this.type,
    this.occurredAt,
    this.occurredAtHasTime = true,
    this.reminderAt,
    this.reminderAtHasTime = true,
    this.reminderRecurrence = TimelineReminderRecurrence.none,
  });

  final String text;
  final TimelineItemType type;
  final DateTime? occurredAt;
  final bool occurredAtHasTime;
  final DateTime? reminderAt;
  final bool reminderAtHasTime;
  final TimelineReminderRecurrence reminderRecurrence;
}

class _EditTimelineDraft {
  const _EditTimelineDraft({
    required this.text,
    required this.replaceOccurredAt,
    required this.replaceReminderAt,
    required this.replaceReminderRecurrence,
    this.replacementType,
    this.occurredAt,
    this.occurredAtHasTime = true,
    this.reminderAt,
    this.reminderAtHasTime = true,
    this.reminderRecurrence = TimelineReminderRecurrence.none,
    this.deleteRequested = false,
  });

  final String text;
  final TimelineItemType? replacementType;
  final bool replaceOccurredAt;
  final DateTime? occurredAt;
  final bool occurredAtHasTime;
  final bool replaceReminderAt;
  final DateTime? reminderAt;
  final bool reminderAtHasTime;
  final bool replaceReminderRecurrence;
  final TimelineReminderRecurrence reminderRecurrence;
  final bool deleteRequested;
}

class TimelineHome extends StatefulWidget {
  const TimelineHome({
    super.key,
    required this.quickCapture,
    required this.loadTimeline,
    this.editTimelineItem,
    this.deleteTimelineItem,
    this.restoreTimelineItem,
    this.restoreTimelineSnapshot,
    this.searchTimeline,
    this.filterTimelineByDateRange,
    this.dateRangePicker,
    this.occurredAtPicker,
    this.reminderAtPicker,
    this.reminderScheduler,
    this.loadTrackedSubjects,
    this.loadFollowUps,
    this.addFollowUp,
    this.recordMedicationConsumption,
    this.clock = DateTime.now,
    this.temporalContextRevision,
  });

  final QuickCapture quickCapture;
  final LoadTimeline loadTimeline;
  final EditTimelineItem? editTimelineItem;
  final DeleteTimelineItem? deleteTimelineItem;
  final RestoreTimelineItem? restoreTimelineItem;
  final TimelineSnapshotRestoreAction? restoreTimelineSnapshot;
  final SearchTimeline? searchTimeline;
  final FilterTimelineByDateRange? filterTimelineByDateRange;
  final TimelineDateRangePicker? dateRangePicker;
  final TimelineOccurredAtPicker? occurredAtPicker;
  final TimelineReminderAtPicker? reminderAtPicker;
  final TimelineReminderScheduler? reminderScheduler;
  final LoadTrackedSubjects? loadTrackedSubjects;
  final LoadTimelineFollowUps? loadFollowUps;
  final AddTimelineFollowUp? addFollowUp;
  final RecordMedicationConsumption? recordMedicationConsumption;
  final TimelineHomeClock clock;
  final ValueListenable<int>? temporalContextRevision;

  @override
  State<TimelineHome> createState() => _TimelineHomeState();
}

class _TimelineHomeState extends State<TimelineHome> {
  final TextEditingController _searchController = TextEditingController();

  List<TimelineItem> _items = const <TimelineItem>[];
  Map<String, TimelineItem> _subjectsById = const <String, TimelineItem>{};
  bool _isLoading = true;
  String? _errorMessage;
  String _query = '';
  DateTime? _dateStart;
  DateTime? _dateEndExclusive;
  int _loadGeneration = 0;

  bool get _hasSearchQuery => _query.trim().isNotEmpty;

  bool get _hasDateRange => _dateStart != null && _dateEndExclusive != null;

  bool get _hasActiveSearch => _hasSearchQuery || _hasDateRange;

  DateTimeRange? get _selectedDateRange {
    if (!_hasDateRange) {
      return null;
    }
    return DateTimeRange(
      start: _dateStart!,
      end: _dateEndExclusive!.subtract(const Duration(days: 1)),
    );
  }

  final PersianDateTimeFormatter _dateTimeFormatter =
      const PersianDateTimeFormatter();

  String? get _dateRangeLabel {
    final range = _selectedDateRange;
    if (range == null) {
      return null;
    }
    return _dateTimeFormatter.formatDateRange(range.start, range.end);
  }

  @override
  void initState() {
    super.initState();
    widget.temporalContextRevision?.addListener(_onTemporalContextChanged);
    _reload();
  }

  @override
  void didUpdateWidget(covariant TimelineHome oldWidget) {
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
    _searchController.dispose();
    super.dispose();
  }

  void _onTemporalContextChanged() {
    unawaited(_reload());
  }

  Future<void> _reload() async {
    final generation = ++_loadGeneration;

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final searchTimeline = widget.searchTimeline;
      final dateFilter = widget.filterTimelineByDateRange;
      final trackedSubjects =
          await widget.loadTrackedSubjects?.load() ?? const <TimelineItem>[];
      late final List<TimelineItem> items;

      if (_hasDateRange && dateFilter != null) {
        final dateItems = await dateFilter.filter(
          start: _dateStart,
          end: _dateEndExclusive,
        );

        if (_hasSearchQuery && searchTimeline != null) {
          final searchItems = await searchTimeline.search(
            query: _query,
          );
          final dateIds = dateItems.map((item) => item.id).toSet();
          items = List<TimelineItem>.unmodifiable(
            searchItems.where((item) => dateIds.contains(item.id)),
          );
        } else {
          items = dateItems;
        }
      } else if (searchTimeline != null) {
        items = await searchTimeline.search(query: _query);
      } else {
        items = await widget.loadTimeline.load();
      }

      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _items = items;
        _subjectsById = <String, TimelineItem>{
          for (final subject in trackedSubjects) subject.id: subject,
        };
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _isLoading = false;
        _errorMessage = 'بارگذاری Timeline انجام نشد.';
      });
    }
  }

  void _onSearchChanged(String value) {
    _query = value;
    _reload();
  }

  Future<void> _openDateRangeFilter() async {
    final picker = widget.dateRangePicker ?? _showDateRangePicker;
    final range = await picker(context, _selectedDateRange);
    if (range == null || !mounted) {
      return;
    }

    setState(() {
      _dateStart = _startOfDay(range.start);
      _dateEndExclusive = _startOfDay(range.end).add(const Duration(days: 1));
    });
    await _reload();
  }

  void _clearDateRange() {
    setState(() {
      _dateStart = null;
      _dateEndExclusive = null;
    });
    _reload();
  }

  Future<DateTimeRange?> _showDateRangePicker(
    BuildContext context,
    DateTimeRange? initialRange,
  ) {
    return pickPersianTimelineDateRange(context, initialRange);
  }

  DateTime _startOfDay(DateTime value) {
    if (value.isUtc) {
      return DateTime.utc(value.year, value.month, value.day);
    }
    return DateTime(value.year, value.month, value.day);
  }

  String _formatDateTime(DateTime value, {bool hasTime = true}) {
    final formatter = const PersianDateTimeFormatter();
    return hasTime
        ? formatter.formatFullDateTime(value)
        : formatter.formatDate(value);
  }

  Future<PersianDateTimeSelection> _pickOccurredAtWithCalendar(
    BuildContext context,
    DateTime initialDateTime,
  ) {
    final picker = widget.occurredAtPicker;
    if (picker != null) {
      return picker(context, initialDateTime);
    }
    return pickPersianTimelineDateTimeSelection(
      context,
      initialDateTime,
      clock: widget.clock,
    );
  }

  Future<PersianDateTimeSelection> _pickReminderAtWithCalendar(
    BuildContext context,
    DateTime initialDateTime,
  ) {
    final picker = widget.reminderAtPicker;
    if (picker != null) {
      return picker(context, initialDateTime);
    }
    return pickPersianFutureReminderDateTimeSelection(
      context,
      initialDateTime,
      clock: widget.clock,
    );
  }

  bool _supportsOccurredAt(TimelineItemType type) {
    return type == TimelineItemType.event ||
        type == TimelineItemType.activity ||
        type == TimelineItemType.call;
  }

  bool _isFutureReminder(DateTime? value) {
    return value == null || value.isAfter(widget.clock());
  }

  Future<String?> _scheduleReminder(TimelineItem item) async {
    final scheduler = widget.reminderScheduler;
    if (scheduler == null || item.reminderAt == null) {
      return null;
    }

    try {
      final result = await scheduler.schedule(item);
      return switch (result) {
        TimelineReminderScheduleResult.scheduled => null,
        TimelineReminderScheduleResult.permissionDenied =>
          'موضوع ذخیره شد، اما اجازه نمایش اعلان یادآور داده نشد.',
        TimelineReminderScheduleResult.skippedPast =>
          'موضوع ذخیره شد، اما زمان یادآور باید در آینده باشد.',
        TimelineReminderScheduleResult.skippedDisabled => null,
        TimelineReminderScheduleResult.skippedUnconfigured =>
          'موضوع ذخیره شد، اما برای یادآور بدون ساعت باید زمان اجرا را در تنظیمات تعیین کنید.',
      };
    } catch (_) {
      return 'موضوع ذخیره شد، اما تنظیم اعلان یادآور انجام نشد.';
    }
  }

  Future<String?> _cancelReminder(String timelineItemId) async {
    final scheduler = widget.reminderScheduler;
    if (scheduler == null) {
      return null;
    }
    try {
      await scheduler.cancel(timelineItemId);
      return null;
    } catch (_) {
      return 'تغییر ذخیره شد، اما همگام‌سازی یادآور کامل نشد.';
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _clearSearch() {
    _searchController.clear();
    _query = '';
    _dateStart = null;
    _dateEndExclusive = null;
    _reload();
  }

  Future<void> _openSnapshotRestore() async {
    final restoreTimelineSnapshot = widget.restoreTimelineSnapshot;
    if (restoreTimelineSnapshot == null) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('بازیابی فایل پشتیبان؟'),
        content: const Text(
          'اطلاعات فعلی یادنگار با محتوای فایل پشتیبان جایگزین می‌شود. فایل پیش از جایگزینی اعتبارسنجی خواهد شد.',
        ),
        actions: [
          TextButton(
            key: const Key('timeline-restore-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            key: const Key('timeline-restore-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('انتخاب و بازیابی'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    try {
      final result = await restoreTimelineSnapshot();
      if (!mounted) {
        return;
      }

      switch (result) {
        case TimelineSnapshotRestoreResult.cancelled:
          return;
        case TimelineSnapshotRestoreResult.restored:
          await _reload();
          if (!mounted) {
            return;
          }
          _showMessage('فایل پشتیبان با موفقیت بازیابی شد.');
          return;
        case TimelineSnapshotRestoreResult.restoredWithReminderSyncFailure:
          await _reload();
          if (!mounted) {
            return;
          }
          _showMessage(
              'اطلاعات بازیابی شد؛ اما همگام‌سازی یادآورها انجام نشد.');
          return;
        case TimelineSnapshotRestoreResult.invalidBackup:
          _showMessage('فایل پشتیبان معتبر نیست.');
          return;
        case TimelineSnapshotRestoreResult.unsupportedSchema:
          _showMessage('نسخه این فایل پشتیبان پشتیبانی نمی‌شود.');
          return;
        case TimelineSnapshotRestoreResult.duplicateId:
          _showMessage('فایل پشتیبان شامل شناسه‌های تکراری است.');
          return;
      }
    } catch (_) {
      _showMessage('بازیابی فایل پشتیبان انجام نشد.');
    }
  }

  Future<void> _openQuickCapture() async {
    var draft = '';
    var selectedType = TimelineItemType.note;
    DateTime? occurredAt;
    var occurredAtHasTime = true;
    DateTime? reminderAt;
    var reminderAtHasTime = true;
    var reminderRecurrence = TimelineReminderRecurrence.none;

    final captureDraft = await showDialog<_QuickCaptureDraft>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('ثبت سریع'),
          content: SingleChildScrollView(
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
                        YadNegarActionRow<TimelineItemType>(
                          id: 'quick-capture-type',
                          menuKey: const Key('quick-capture-type'),
                          valueKey: const Key('quick-capture-type-value'),
                          title: 'نوع موضوع',
                          icon: Icons.category_outlined,
                          emptyLabel: 'انتخاب نوع موضوع',
                          value: timelineItemTypeLabel(selectedType),
                          presets: TimelineItemType.values
                              .map(
                                (type) =>
                                    YadNegarActionPreset<TimelineItemType>(
                                  id: type.name,
                                  label: timelineItemTypeLabel(type),
                                  value: type,
                                ),
                              )
                              .toList(growable: false),
                          includeCustomAction: false,
                          onPresetSelected: (type) {
                            setDialogState(() {
                              selectedType = type;
                              if (!_supportsOccurredAt(type)) {
                                occurredAt = null;
                                occurredAtHasTime = false;
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('quick-capture-input'),
                  autofocus: true,
                  minLines: 1,
                  maxLines: 4,
                  onChanged: (value) => draft = value,
                  decoration: const InputDecoration(
                    hintText: 'چه چیزی را می‌خواهید به خاطر بسپارید؟',
                  ),
                ),
                if (_supportsOccurredAt(selectedType)) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('quick-capture-occurred-at'),
                    onPressed: () async {
                      final selection = await _pickOccurredAtWithCalendar(
                        dialogContext,
                        occurredAt ?? widget.clock(),
                      );
                      if (!dialogContext.mounted) return;
                      switch (selection) {
                        case PersianDateTimeCancelled():
                          return;
                        case PersianDateTimeCleared():
                          setDialogState(() {
                            occurredAt = null;
                            occurredAtHasTime = false;
                          });
                        case PersianDateOnlySelection(:final value):
                          setDialogState(() {
                            occurredAt = value;
                            occurredAtHasTime = false;
                          });
                        case PersianDateTimeWithTimeSelection(:final value):
                          setDialogState(() {
                            occurredAt = value;
                            occurredAtHasTime = true;
                          });
                      }
                    },
                    icon: const Icon(Icons.event),
                    label: Text(
                      occurredAt == null
                          ? 'تاریخ و زمان (اختیاری)'
                          : _formatDateTime(occurredAt!,
                              hasTime: occurredAtHasTime),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('quick-capture-reminder-at'),
                  onPressed: () async {
                    final selection = await _pickReminderAtWithCalendar(
                      dialogContext,
                      reminderAt ??
                          widget.clock().add(const Duration(hours: 1)),
                    );
                    if (!dialogContext.mounted) return;
                    switch (selection) {
                      case PersianDateTimeCancelled():
                        return;
                      case PersianDateTimeCleared():
                        setDialogState(() {
                          reminderAt = null;
                          reminderAtHasTime = false;
                        });
                      case PersianDateOnlySelection(:final value):
                        setDialogState(() {
                          reminderAt = value;
                          reminderAtHasTime = false;
                        });
                      case PersianDateTimeWithTimeSelection(:final value):
                        setDialogState(() {
                          reminderAt = value;
                          reminderAtHasTime = true;
                        });
                    }
                  },
                  icon: const Icon(Icons.notifications_none),
                  label: Text(
                    reminderAt == null
                        ? 'یادآور (اختیاری)'
                        : _formatDateTime(reminderAt!,
                            hasTime: reminderAtHasTime),
                  ),
                ),
                if (reminderAt != null) ...[
                  const SizedBox(height: 8),
                  TimelineReminderRecurrenceActionList(
                    value: reminderRecurrence,
                    menuKey: const Key('quick-capture-reminder-recurrence'),
                    onChanged: (recurrence) =>
                        setDialogState(() => reminderRecurrence = recurrence),
                  ),
                  TextButton(
                    key: const Key('quick-capture-reminder-at-clear'),
                    onPressed: () => setDialogState(() {
                      reminderAt = null;
                      reminderAtHasTime = false;
                      reminderRecurrence = TimelineReminderRecurrence.none;
                    }),
                    child: const Text('پاک کردن یادآور'),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('انصراف'),
            ),
            FilledButton(
              key: const Key('quick-capture-save'),
              onPressed: () => Navigator.of(dialogContext).pop(
                _QuickCaptureDraft(
                  text: draft,
                  type: selectedType,
                  occurredAt: occurredAt,
                  occurredAtHasTime: occurredAtHasTime,
                  reminderAt: reminderAt,
                  reminderAtHasTime: reminderAtHasTime,
                  reminderRecurrence: reminderRecurrence,
                ),
              ),
              child: const Text('ثبت'),
            ),
          ],
        ),
      ),
    );

    if (captureDraft == null) {
      return;
    }
    if (!_isFutureReminder(captureDraft.reminderAt)) {
      _showMessage('زمان یادآور باید در آینده باشد.');
      return;
    }

    late final TimelineItem item;
    try {
      item = await widget.quickCapture.capture(
        text: captureDraft.text,
        type: captureDraft.type,
        subjectType: trackedSubjectTypeForTimelineItemType(captureDraft.type),
        occurredAt: captureDraft.occurredAt,
        occurredAtHasTime: captureDraft.occurredAtHasTime,
        reminderAt: captureDraft.reminderAt,
        reminderAtHasTime: captureDraft.reminderAtHasTime,
        reminderRecurrence: captureDraft.reminderRecurrence,
      );
    } on ArgumentError {
      _showMessage('متن ثبت سریع نمی‌تواند خالی باشد.');
      return;
    } catch (_) {
      _showMessage('ثبت موضوع جدید انجام نشد.');
      return;
    }

    final reminderWarning = await _scheduleReminder(item);
    await _reload();
    if (reminderWarning != null) {
      _showMessage(reminderWarning);
    }
  }

  Future<void> _openTimelineItem(TimelineItem item) async {
    final parentId = item.parentId;
    if (parentId == null) {
      await _openEdit(item);
      return;
    }

    final subject = _subjectsById[parentId];
    final loadFollowUps = widget.loadFollowUps;
    final addFollowUp = widget.addFollowUp;
    final editTimelineItem = widget.editTimelineItem;
    if (subject == null ||
        loadFollowUps == null ||
        addFollowUp == null ||
        editTimelineItem == null) {
      _showMessage(
          'موضوع اصلی این پیگیری در دسترس نیست. اطلاعات را دوباره بارگذاری کنید.');
      await _reload();
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TrackedSubjectDetail(
          subject: subject,
          loadFollowUps: loadFollowUps,
          addFollowUp: addFollowUp,
          editTimelineItem: editTimelineItem,
          reminderScheduler: widget.reminderScheduler,
          recordMedicationConsumption: widget.recordMedicationConsumption,
          loadSubjects: widget.loadTrackedSubjects,
          temporalContextRevision: widget.temporalContextRevision,
        ),
      ),
    );
    if (mounted) {
      await _reload();
    }
  }

  Future<void> _openEdit(TimelineItem item) async {
    final editTimelineItem = widget.editTimelineItem;
    if (editTimelineItem == null) {
      return;
    }

    var draft = item.text;
    var selectedType = item.type;
    var occurredAt = item.occurredAt;
    var occurredAtHasTime = item.occurredAtHasTime;
    var reminderAt = item.reminderAt;
    var reminderAtHasTime = item.reminderAtHasTime;
    var reminderRecurrence = item.reminderRecurrence;

    final editDraft = await showDialog<_EditTimelineDraft>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final supportsOccurredAt = _supportsOccurredAt(selectedType);
          return AlertDialog(
            title: Text('ویرایش ${timelineItemTypeLabel(selectedType)}'),
            content: SingleChildScrollView(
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
                          YadNegarActionRow<TimelineItemType>(
                            id: 'timeline-edit-type',
                            menuKey: const Key('timeline-edit-type'),
                            valueKey: const Key('timeline-edit-type-value'),
                            title: 'نوع موضوع',
                            icon: Icons.category_outlined,
                            emptyLabel: 'انتخاب نوع موضوع',
                            value: timelineItemTypeLabel(selectedType),
                            presets: TimelineItemType.values
                                .map(
                                  (type) =>
                                      YadNegarActionPreset<TimelineItemType>(
                                    id: type.name,
                                    label: timelineItemTypeLabel(type),
                                    value: type,
                                  ),
                                )
                                .toList(growable: false),
                            includeCustomAction: false,
                            onPresetSelected: (type) {
                              setDialogState(() {
                                selectedType = type;
                                if (!_supportsOccurredAt(type)) {
                                  occurredAt = null;
                                  occurredAtHasTime = false;
                                }
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('timeline-edit-input'),
                    initialValue: item.text,
                    autofocus: true,
                    minLines: 1,
                    maxLines: 6,
                    onChanged: (value) => draft = value,
                    decoration: const InputDecoration(labelText: 'متن'),
                  ),
                  if (supportsOccurredAt) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const Key('timeline-edit-occurred-at'),
                      onPressed: () async {
                        final selection = await _pickOccurredAtWithCalendar(
                          dialogContext,
                          occurredAt ?? item.createdAt,
                        );
                        if (!dialogContext.mounted) return;
                        switch (selection) {
                          case PersianDateTimeCancelled():
                            return;
                          case PersianDateTimeCleared():
                            setDialogState(() {
                              occurredAt = null;
                              occurredAtHasTime = false;
                            });
                          case PersianDateOnlySelection(:final value):
                            setDialogState(() {
                              occurredAt = value;
                              occurredAtHasTime = false;
                            });
                          case PersianDateTimeWithTimeSelection(:final value):
                            setDialogState(() {
                              occurredAt = value;
                              occurredAtHasTime = true;
                            });
                        }
                      },
                      icon: const Icon(Icons.event),
                      label: Text(
                        occurredAt == null
                            ? 'تاریخ و زمان (اختیاری)'
                            : _formatDateTime(occurredAt!,
                                hasTime: occurredAtHasTime),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('timeline-edit-reminder-at'),
                    onPressed: () async {
                      final selection = await _pickReminderAtWithCalendar(
                        dialogContext,
                        reminderAt ??
                            widget.clock().add(const Duration(hours: 1)),
                      );
                      if (!dialogContext.mounted) return;
                      switch (selection) {
                        case PersianDateTimeCancelled():
                          return;
                        case PersianDateTimeCleared():
                          setDialogState(() {
                            reminderAt = null;
                            reminderAtHasTime = false;
                          });
                        case PersianDateOnlySelection(:final value):
                          setDialogState(() {
                            reminderAt = value;
                            reminderAtHasTime = false;
                          });
                        case PersianDateTimeWithTimeSelection(:final value):
                          setDialogState(() {
                            reminderAt = value;
                            reminderAtHasTime = true;
                          });
                      }
                    },
                    icon: const Icon(Icons.notifications_none),
                    label: Text(
                      reminderAt == null
                          ? 'یادآور (اختیاری)'
                          : _formatDateTime(reminderAt!,
                              hasTime: reminderAtHasTime),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (reminderAt != null) ...[
                    const SizedBox(height: 8),
                    TimelineReminderRecurrenceActionList(
                      value: reminderRecurrence,
                      menuKey: const Key('timeline-edit-reminder-recurrence'),
                      onChanged: (recurrence) =>
                          setDialogState(() => reminderRecurrence = recurrence),
                    ),
                    TextButton(
                      key: const Key('timeline-edit-reminder-at-clear'),
                      onPressed: () => setDialogState(() {
                        reminderAt = null;
                        reminderAtHasTime = false;
                        reminderRecurrence = TimelineReminderRecurrence.none;
                      }),
                      child: const Text('پاک کردن یادآور'),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              if (widget.deleteTimelineItem != null)
                TextButton(
                  key: const Key('timeline-edit-delete'),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: dialogContext,
                      builder: (confirmContext) => AlertDialog(
                        title: const Text('حذف این موضوع؟'),
                        content: Text(
                          widget.restoreTimelineItem == null
                              ? 'این موضوع از یادنگار حذف می‌شود. این کار قابل بازگشت نیست.'
                              : 'این موضوع از یادنگار حذف می‌شود. پس از حذف می‌توانید آن را بازگردانید.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.of(confirmContext).pop(false),
                            child: const Text('انصراف'),
                          ),
                          FilledButton(
                            key: const Key('timeline-delete-confirm'),
                            onPressed: () =>
                                Navigator.of(confirmContext).pop(true),
                            child: const Text('حذف'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true || !dialogContext.mounted) {
                      return;
                    }
                    Navigator.of(dialogContext).pop(
                      _EditTimelineDraft(
                        text: draft,
                        replacementType:
                            selectedType == item.type ? null : selectedType,
                        replaceOccurredAt: supportsOccurredAt,
                        occurredAt: occurredAt,
                        occurredAtHasTime: occurredAtHasTime,
                        replaceReminderAt: false,
                        reminderAt: reminderAt,
                        reminderAtHasTime: reminderAtHasTime,
                        replaceReminderRecurrence: false,
                        reminderRecurrence: reminderRecurrence,
                        deleteRequested: true,
                      ),
                    );
                  },
                  child: const Text('حذف'),
                ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('انصراف'),
              ),
              FilledButton(
                key: const Key('timeline-edit-save'),
                onPressed: () => Navigator.of(dialogContext).pop(
                  _EditTimelineDraft(
                    text: draft,
                    replacementType:
                        selectedType == item.type ? null : selectedType,
                    replaceOccurredAt: supportsOccurredAt,
                    occurredAt: occurredAt,
                    occurredAtHasTime: occurredAtHasTime,
                    replaceReminderAt: reminderAt != item.reminderAt ||
                        reminderAtHasTime != item.reminderAtHasTime,
                    reminderAt: reminderAt,
                    reminderAtHasTime: reminderAtHasTime,
                    replaceReminderRecurrence:
                        reminderRecurrence != item.reminderRecurrence,
                    reminderRecurrence: reminderRecurrence,
                  ),
                ),
                child: const Text('ذخیره'),
              ),
            ],
          );
        },
      ),
    );

    if (editDraft == null) {
      return;
    }

    if (editDraft.deleteRequested) {
      final deleteTimelineItem = widget.deleteTimelineItem;
      if (deleteTimelineItem == null) {
        return;
      }
      try {
        final deleted = await deleteTimelineItem.delete(id: item.id);
        if (!mounted) {
          return;
        }
        if (!deleted) {
          _showMessage('موضوع برای حذف پیدا نشد.');
          return;
        }
        final reminderWarning = await _cancelReminder(item.id);
        await _reload();
        if (!mounted) {
          return;
        }
        final restoreTimelineItem = widget.restoreTimelineItem;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(reminderWarning ?? 'موضوع حذف شد.'),
            action: restoreTimelineItem == null
                ? null
                : SnackBarAction(
                    label: 'بازگردانی',
                    onPressed: () async {
                      try {
                        final restored =
                            await restoreTimelineItem.restore(item);
                        if (!mounted) {
                          return;
                        }
                        if (!restored) {
                          _showMessage('این موضوع دیگر قابل بازگردانی نیست.');
                          return;
                        }
                        final warning = await _scheduleReminder(item);
                        await _reload();
                        if (!mounted) {
                          return;
                        }
                        _showMessage(warning ?? 'موضوع بازگردانده شد.');
                      } catch (_) {
                        _showMessage('بازگردانی موضوع انجام نشد.');
                      }
                    },
                  ),
          ),
        );
      } on TimelineItemHasFollowUpsException {
        _showMessage('ابتدا پیگیری‌های این موضوع را منتقل یا حذف کنید.');
      } catch (_) {
        _showMessage('حذف موضوع انجام نشد.');
      }
      return;
    }

    if (editDraft.replaceReminderAt &&
        !_isFutureReminder(editDraft.reminderAt)) {
      _showMessage('زمان یادآور باید در آینده باشد.');
      return;
    }

    late final TimelineItem updated;
    try {
      updated = await editTimelineItem.update(
        id: item.id,
        text: editDraft.text,
        type: editDraft.replacementType,
        replaceEntryKind: editDraft.replacementType != null,
        entryKind: editDraft.replacementType == null
            ? null
            : timelineEntryKindForItemType(editDraft.replacementType!),
        replaceOccurredAt: editDraft.replaceOccurredAt,
        occurredAt: editDraft.occurredAt,
        occurredAtHasTime: editDraft.occurredAtHasTime,
        replaceReminderAt: editDraft.replaceReminderAt,
        reminderAt: editDraft.reminderAt,
        reminderAtHasTime: editDraft.reminderAtHasTime,
        replaceReminderRecurrence: editDraft.replaceReminderRecurrence,
        reminderRecurrence: editDraft.reminderRecurrence,
      );
    } on ArgumentError {
      _showMessage('متن ویرایش نمی‌تواند خالی باشد.');
      return;
    } catch (_) {
      _showMessage('ویرایش موضوع انجام نشد.');
      return;
    }

    String? reminderWarning;
    if (updated.reminderAt != null) {
      reminderWarning = await _scheduleReminder(updated);
    } else if (item.reminderAt != null) {
      reminderWarning = await _cancelReminder(item.id);
    }
    await _reload();
    if (reminderWarning != null) {
      _showMessage(reminderWarning);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TimelineScreen(
      items: _items,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onQuickCapture: _isLoading ? null : _openQuickCapture,
      onItemTap: _openTimelineItem,
      subjectTitlesById: <String, String>{
        for (final entry in _subjectsById.entries) entry.key: entry.value.text,
      },
      searchController:
          widget.searchTimeline == null ? null : _searchController,
      hasActiveSearch: _hasActiveSearch,
      onSearchChanged: widget.searchTimeline == null ? null : _onSearchChanged,
      onClearSearch: _hasActiveSearch ? _clearSearch : null,
      dateRangeLabel: _dateRangeLabel,
      onDateRangeTap: widget.filterTimelineByDateRange == null
          ? null
          : _openDateRangeFilter,
      onDateRangeClear: _hasDateRange ? _clearDateRange : null,
      onRestoreSnapshot:
          widget.restoreTimelineSnapshot == null ? null : _openSnapshotRestore,
    );
  }
}
