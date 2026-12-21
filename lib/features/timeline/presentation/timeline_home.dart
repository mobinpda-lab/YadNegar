import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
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

typedef TimelineDateRangePicker = Future<DateTimeRange?> Function(
  BuildContext context,
  DateTimeRange? initialRange,
);

typedef TimelineOccurredAtPicker = Future<DateTime?> Function(
  BuildContext context,
  DateTime initialDateTime,
);

typedef TimelineReminderAtPicker = Future<DateTime?> Function(
  BuildContext context,
  DateTime initialDateTime,
);

class _QuickCaptureDraft {
  const _QuickCaptureDraft({
    required this.text,
    required this.type,
    this.occurredAt,
    this.reminderAt,
    this.reminderRecurrence = TimelineReminderRecurrence.none,
  });

  final String text;
  final TimelineItemType type;
  final DateTime? occurredAt;
  final DateTime? reminderAt;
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
    this.reminderAt,
    this.reminderRecurrence = TimelineReminderRecurrence.none,
    this.deleteRequested = false,
  });

  final String text;
  final TimelineItemType? replacementType;
  final bool replaceOccurredAt;
  final DateTime? occurredAt;
  final bool replaceReminderAt;
  final DateTime? reminderAt;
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
    _reload();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
      final trackedSubjects = await widget.loadTrackedSubjects?.load() ??
          const <TimelineItem>[];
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

  String _formatDateTime(DateTime value) =>
      const PersianDateTimeFormatter().formatFullDateTime(value);

  TrackedSubjectType _subjectTypeForTimelineType(TimelineItemType type) =>
      switch (type) {
        TimelineItemType.note => TrackedSubjectType.note,
        TimelineItemType.event => TrackedSubjectType.eventMeeting,
        TimelineItemType.call => TrackedSubjectType.contact,
        TimelineItemType.idea => TrackedSubjectType.idea,
        TimelineItemType.activity => TrackedSubjectType.followUp,
      };

  bool _supportsOccurredAt(TimelineItemType type) {
    return type == TimelineItemType.event ||
        type == TimelineItemType.activity ||
        type == TimelineItemType.call;
  }

  bool _isFutureReminder(DateTime? value) {
    return value == null || value.isAfter(DateTime.now());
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
          'مورد ذخیره شد، اما اجازه نمایش اعلان یادآور داده نشد.',
        TimelineReminderScheduleResult.skippedPast =>
          'مورد ذخیره شد، اما زمان یادآور باید در آینده باشد.',
      };
    } catch (_) {
      return 'مورد ذخیره شد، اما تنظیم اعلان یادآور انجام نشد.';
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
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
          _showMessage('اطلاعات بازیابی شد؛ اما همگام‌سازی یادآورها انجام نشد.');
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
    DateTime? reminderAt;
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
                const Text('نوع موضوع'),
                const SizedBox(height: 4),
                DropdownButton<TimelineItemType>(
                  key: const Key('quick-capture-type'),
                  value: selectedType,
                  isExpanded: true,
                  items: TimelineItemType.values
                      .map(
                        (type) => DropdownMenuItem<TimelineItemType>(
                          value: type,
                          child: TrackedSubjectTypeOption(
                            type: _subjectTypeForTimelineType(type),
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (type) {
                    if (type == null) {
                      return;
                    }
                    setDialogState(() {
                      selectedType = type;
                      if (!_supportsOccurredAt(type)) {
                        occurredAt = null;
                      }
                    });
                  },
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
                      if (!mounted || !dialogContext.mounted) {
                        return;
                      }
                      final initial = occurredAt ?? DateTime.now();
                      final picker = widget.occurredAtPicker;
                      final selection = picker != null
                          ? picker(this.context, initial)
                          : pickPersianTimelineDateTime(
                              this.context,
                              initial,
                              onClear: () =>
                                  setDialogState(() => occurredAt = null),
                            );
                      final value = await selection;
                      if (value == null || !mounted || !dialogContext.mounted) {
                        return;
                      }
                      setDialogState(() => occurredAt = value);
                    },
                    icon: const Icon(Icons.event),
                    label: Text(
                      occurredAt == null
                          ? 'تاریخ و زمان (اختیاری)'
                          : _formatDateTime(occurredAt!),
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
                    if (!mounted || !dialogContext.mounted) {
                      return;
                    }
                    final initial =
                        reminderAt ?? DateTime.now().add(const Duration(hours: 1));
                    final picker = widget.reminderAtPicker;
                    final selection = picker != null
                        ? picker(this.context, initial)
                        : pickPersianFutureReminderDateTime(
                            this.context,
                            initial,
                            onClear: () =>
                                setDialogState(() => reminderAt = null),
                          );
                    final value = await selection;
                    if (value == null || !mounted || !dialogContext.mounted) {
                      return;
                    }
                    setDialogState(() => reminderAt = value);
                  },
                  icon: const Icon(Icons.notifications_none),
                  label: Text(
                    reminderAt == null
                        ? 'یادآور (اختیاری)'
                        : _formatDateTime(reminderAt!),
                  ),
                ),
                if (reminderAt != null) ...[
                  const SizedBox(height: 8),
                  const Text('تکرار یادآور'),
                  DropdownButton<TimelineReminderRecurrence>(
                    key: const Key('quick-capture-reminder-recurrence'),
                    value: reminderRecurrence,
                    isExpanded: true,
                    items: TimelineReminderRecurrence.values
                        .map(
                          (recurrence) => DropdownMenuItem<TimelineReminderRecurrence>(
                            value: recurrence,
                            child: Text(_recurrenceLabel(recurrence)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (recurrence) {
                      if (recurrence == null) {
                        return;
                      }
                      setDialogState(() => reminderRecurrence = recurrence);
                    },
                  ),
                  TextButton(
                    key: const Key('quick-capture-reminder-at-clear'),
                    onPressed: () => setDialogState(() {
                      reminderAt = null;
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
                  reminderAt: reminderAt,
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
        subjectType: _subjectTypeForTimelineType(captureDraft.type),
        occurredAt: captureDraft.occurredAt,
        reminderAt: captureDraft.reminderAt,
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
      _showMessage('موضوع اصلی این پیگیری در دسترس نیست. اطلاعات را دوباره بارگذاری کنید.');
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
    var reminderAt = item.reminderAt;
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
                  const Text('نوع مورد'),
                  const SizedBox(height: 4),
                  DropdownButton<TimelineItemType>(
                    key: const Key('timeline-edit-type'),
                    value: selectedType,
                    isExpanded: true,
                    items: TimelineItemType.values
                        .map(
                          (type) => DropdownMenuItem<TimelineItemType>(
                            value: type,
                            child: TimelineItemTypeOption(type: type),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (type) {
                      if (type == null) {
                        return;
                      }
                      setDialogState(() {
                        selectedType = type;
                        if (!_supportsOccurredAt(type)) {
                          occurredAt = null;
                        }
                      });
                    },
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
                        if (!mounted || !dialogContext.mounted) {
                          return;
                        }
                        final initial = occurredAt ?? item.createdAt;
                        final picker = widget.occurredAtPicker;
                        final selection = picker != null
                            ? picker(this.context, initial)
                            : pickPersianTimelineDateTime(
                                this.context,
                                initial,
                                onClear: () =>
                                    setDialogState(() => occurredAt = null),
                              );
                        final value = await selection;
                        if (value == null || !mounted || !dialogContext.mounted) {
                          return;
                        }
                        setDialogState(() => occurredAt = value);
                      },
                      icon: const Icon(Icons.event),
                      label: Text(
                        occurredAt == null
                            ? 'تاریخ و زمان (اختیاری)'
                            : _formatDateTime(occurredAt!),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('timeline-edit-reminder-at'),
                    onPressed: () async {
                      if (!mounted || !dialogContext.mounted) {
                        return;
                      }
                      final initial =
                          reminderAt ?? DateTime.now().add(const Duration(hours: 1));
                      final picker = widget.reminderAtPicker;
                      final selection = picker != null
                          ? picker(this.context, initial)
                          : pickPersianFutureReminderDateTime(
                              this.context,
                              initial,
                              onClear: () =>
                                  setDialogState(() => reminderAt = null),
                            );
                      final value = await selection;
                      if (value == null || !mounted || !dialogContext.mounted) {
                        return;
                      }
                      setDialogState(() => reminderAt = value);
                    },
                    icon: const Icon(Icons.notifications_none),
                    label: Text(
                      reminderAt == null
                          ? 'یادآور (اختیاری)'
                          : _formatDateTime(reminderAt!),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (reminderAt != null) ...[
                    const SizedBox(height: 8),
                    const Text('تکرار یادآور'),
                    DropdownButton<TimelineReminderRecurrence>(
                      key: const Key('timeline-edit-reminder-recurrence'),
                      value: reminderRecurrence,
                      isExpanded: true,
                      items: TimelineReminderRecurrence.values
                          .map(
                            (recurrence) => DropdownMenuItem<TimelineReminderRecurrence>(
                              value: recurrence,
                              child: Text(_recurrenceLabel(recurrence)),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (recurrence) {
                        if (recurrence == null) {
                          return;
                        }
                        setDialogState(() => reminderRecurrence = recurrence);
                      },
                    ),
                    TextButton(
                      key: const Key('timeline-edit-reminder-at-clear'),
                      onPressed: () => setDialogState(() {
                        reminderAt = null;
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
                        title: const Text('حذف این مورد؟'),
                        content: Text(
                          widget.restoreTimelineItem == null
                              ? 'این مورد از یادنگار حذف می‌شود. این کار قابل بازگشت نیست.'
                              : 'این مورد از یادنگار حذف می‌شود. پس از حذف می‌توانید آن را بازگردانید.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(confirmContext).pop(false),
                            child: const Text('انصراف'),
                          ),
                          FilledButton(
                            key: const Key('timeline-delete-confirm'),
                            onPressed: () => Navigator.of(confirmContext).pop(true),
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
                        replacementType: selectedType == item.type ? null : selectedType,
                        replaceOccurredAt: supportsOccurredAt,
                        occurredAt: occurredAt,
                        replaceReminderAt: false,
                        reminderAt: reminderAt,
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
                    replacementType: selectedType == item.type ? null : selectedType,
                    replaceOccurredAt: supportsOccurredAt,
                    occurredAt: occurredAt,
                    replaceReminderAt: reminderAt != item.reminderAt,
                    reminderAt: reminderAt,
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
          _showMessage('مورد برای حذف پیدا نشد.');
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
            content: Text(reminderWarning ?? 'مورد حذف شد.'),
            action: restoreTimelineItem == null
                ? null
                : SnackBarAction(
                    label: 'بازگردانی',
                    onPressed: () async {
                      try {
                        final restored = await restoreTimelineItem.restore(item);
                        if (!mounted) {
                          return;
                        }
                        if (!restored) {
                          _showMessage('این مورد دیگر قابل بازگردانی نیست.');
                          return;
                        }
                        final warning = await _scheduleReminder(item);
                        await _reload();
                        if (!mounted) {
                          return;
                        }
                        _showMessage(warning ?? 'مورد بازگردانده شد.');
                      } catch (_) {
                        _showMessage('بازگردانی مورد انجام نشد.');
                      }
                    },
                  ),
          ),
        );
      } on TimelineItemHasFollowUpsException {
        _showMessage('ابتدا پیگیری‌های این موضوع را منتقل یا حذف کنید.');
      } catch (_) {
        _showMessage('حذف مورد انجام نشد.');
      }
      return;
    }

    if (editDraft.replaceReminderAt && !_isFutureReminder(editDraft.reminderAt)) {
      _showMessage('زمان یادآور باید در آینده باشد.');
      return;
    }

    late final TimelineItem updated;
    try {
      updated = await editTimelineItem.update(
        id: item.id,
        text: editDraft.text,
        type: editDraft.replacementType,
        replaceOccurredAt: editDraft.replaceOccurredAt,
        occurredAt: editDraft.occurredAt,
        replaceReminderAt: editDraft.replaceReminderAt,
        reminderAt: editDraft.reminderAt,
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

  String _recurrenceLabel(TimelineReminderRecurrence recurrence) {
    return switch (recurrence) {
      TimelineReminderRecurrence.none => 'بدون تکرار',
      TimelineReminderRecurrence.daily => 'روزانه',
      TimelineReminderRecurrence.weekly => 'هفتگی',
    };
  }

  @override
  Widget build(BuildContext context) {
    return TimelineScreen(
      items: _items,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onQuickCapture: _isLoading ? null : _openQuickCapture,
      onItemTap: widget.editTimelineItem == null ? null : _openTimelineItem,
      subjectTitlesById: <String, String>{
        for (final entry in _subjectsById.entries) entry.key: entry.value.text,
      },
      searchController: widget.searchTimeline == null ? null : _searchController,
      hasActiveSearch: _hasActiveSearch,
      onSearchChanged: widget.searchTimeline == null ? null : _onSearchChanged,
      onClearSearch: _hasActiveSearch ? _clearSearch : null,
      dateRangeLabel: _dateRangeLabel,
      onDateRangeTap:
          widget.filterTimelineByDateRange == null ? null : _openDateRangeFilter,
      onDateRangeClear: _hasDateRange ? _clearDateRange : null,
      onRestoreSnapshot:
          widget.restoreTimelineSnapshot == null ? null : _openSnapshotRestore,
    );
  }
}
