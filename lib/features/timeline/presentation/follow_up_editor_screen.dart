import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/core/presentation/yadnegar_form_components.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_editor_fields.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_reminder_recurrence_action_row.dart';

typedef FollowUpEditorClock = DateTime Function();

class FollowUpEditorScreen extends StatefulWidget {
  const FollowUpEditorScreen({
    super.key,
    required this.subject,
    required this.addFollowUp,
    required this.editTimelineItem,
    this.existing,
    this.initialType,
    this.initialEntryKind,
    this.initialLifecycle,
    this.initialReminderKind = TimelineReminderKind.standard,
    this.initialReminderAt,
    this.initialReminderEnabled,
    this.initialScheduledAt,
    this.initialNextFollowUpAt,
    this.medicationConsumptionConfirmation = false,
    this.embeddedInSheet = false,
    this.clock = DateTime.now,
    this.dateTimeFormatter = const PersianDateTimeFormatter(),
  });

  final TimelineItem subject;
  final TimelineItem? existing;
  final TimelineItemType? initialType;
  final TimelineEntryKind? initialEntryKind;
  final TimelineEntryLifecycle? initialLifecycle;
  final TimelineReminderKind initialReminderKind;
  final DateTime? initialReminderAt;
  final bool? initialReminderEnabled;
  final DateTime? initialScheduledAt;
  final DateTime? initialNextFollowUpAt;
  final bool medicationConsumptionConfirmation;
  final bool embeddedInSheet;
  final AddTimelineFollowUp addFollowUp;
  final EditTimelineItem editTimelineItem;
  final FollowUpEditorClock clock;
  final PersianDateTimeFormatter dateTimeFormatter;

  @override
  State<FollowUpEditorScreen> createState() => _FollowUpEditorScreenState();
}

class _FollowUpEditorScreenState extends State<FollowUpEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _responseTargetController;
  late final TextEditingController _nextActionTitleController;
  late TimelineEntryKind _selectedEntryKind;
  late TimelineEntryLifecycle _entryLifecycle;
  late DateTime? _selectedDateTime;
  late bool _selectedDateTimeHasTime;
  late DateTime? _scheduledAt;
  late bool _scheduledAtHasTime;
  late DateTime? _nextFollowUpAt;
  late bool _nextFollowUpAtHasTime;
  late DateTime? _reminderAt;
  late bool _reminderAtHasTime;
  late bool _reminderEnabled;
  late TimelineReminderRecurrence _reminderRecurrence;
  late TimelineFollowUpStatus _followUpStatus;
  late TimelineReminderKind _reminderKind;
  late final TextEditingController _medicationNameController;
  late final TextEditingController _medicationAmountController;
  late final TextEditingController _medicationUnitController;
  late Duration? _medicationInterval;
  late MedicationScheduleMode _medicationScheduleMode;
  late List<int> _medicationDailyTimesMinutes;
  bool _saving = false;
  bool _showOptionalNextAction = false;
  bool _consumptionDateTimeManuallyEdited = false;

  bool get _isEditing => widget.existing != null;

  TimelineItemType get _entryType => _showSharedEntryFields
      ? _selectedEntryKind.timelineItemType
      : widget.existing?.type ?? widget.initialType ?? widget.subject.type;

  bool get _isMedicationScheduleSetup =>
      widget.existing == null &&
      _reminderKind == TimelineReminderKind.medicationConsumption &&
      !widget.medicationConsumptionConfirmation;

  bool get _isMedicationEntry =>
      _reminderKind == TimelineReminderKind.medicationConsumption ||
      _reminderKind == TimelineReminderKind.medicationConsumptionEvent;

  bool get _showGenericFollowUpFields =>
      !_isMedicationEntry &&
      !_isMedicationScheduleSetup &&
      !widget.medicationConsumptionConfirmation;

  bool get _showFollowUpStatusFields =>
      _showGenericFollowUpFields &&
      _reminderKind == TimelineReminderKind.standard;

  bool get _showSharedEntryFields => _showFollowUpStatusFields;

  String get _entryLabel {
    if (_showSharedEntryFields) return _selectedEntryKind.label;
    return switch (_entryType) {
      TimelineItemType.note => 'یادداشت',
      TimelineItemType.event => 'رویداد / جلسه',
      TimelineItemType.call => 'تماس',
      TimelineItemType.idea => 'ایده',
      TimelineItemType.activity => switch (_reminderKind) {
          TimelineReminderKind.general => 'یادآور',
          TimelineReminderKind.medicationConsumption => 'مصرف دارو',
          TimelineReminderKind.medicationConsumptionEvent => 'مصرف دارو',
          TimelineReminderKind.standard => 'پیگیری',
        },
    };
  }

  String get _formTitle {
    if (_showSharedEntryFields) {
      return _isEditing ? 'ویرایش مورد' : 'ثبت مورد جدید';
    }
    if (widget.medicationConsumptionConfirmation) return 'ثبت مصرف دارو';
    if (_isMedicationScheduleSetup) return 'تنظیم نوبت اول دارو';
    return _isEditing ? 'ویرایش $_entryLabel' : 'ثبت $_entryLabel';
  }

  String get _entryTextLabel {
    if (_showSharedEntryFields) return 'عنوان ${_selectedEntryKind.label}';
    return switch (_entryType) {
      TimelineItemType.note => 'عنوان یادداشت',
      TimelineItemType.event => 'عنوان رویداد',
      TimelineItemType.call => 'عنوان تماس',
      TimelineItemType.idea => 'عنوان ایده',
      TimelineItemType.activity => switch (_reminderKind) {
          TimelineReminderKind.general => 'عنوان یادآور',
          TimelineReminderKind.medicationConsumption => 'عنوان مصرف دارو',
          TimelineReminderKind.medicationConsumptionEvent => 'عنوان مصرف دارو',
          TimelineReminderKind.standard => 'عنوان پیگیری',
        },
    };
  }

  String get _occurrenceSectionTitle {
    if (widget.medicationConsumptionConfirmation) return 'زمان واقعی مصرف';
    if (_showSharedEntryFields) return 'زمان واقعی';
    return switch (_entryType) {
      TimelineItemType.activity => 'زمان ثبت',
      TimelineItemType.event => 'زمان رویداد',
      TimelineItemType.call => 'زمان تماس',
      TimelineItemType.note || TimelineItemType.idea => 'زمان ثبت',
    };
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.text ?? '');
    _descriptionController =
        TextEditingController(text: widget.existing?.description ?? '');
    _responseTargetController =
        TextEditingController(text: widget.existing?.responseTarget ?? '');
    _nextActionTitleController = TextEditingController();
    _reminderKind = widget.existing?.reminderKind ?? widget.initialReminderKind;
    _selectedEntryKind = widget.existing?.effectiveEntryKind ??
        widget.initialEntryKind ??
        timelineEntryKindForItemType(widget.initialType ?? widget.subject.type);
    _entryLifecycle = widget.existing == null
        ? widget.initialLifecycle ?? TimelineEntryLifecycle.completedActivity
        : widget.existing!.actualAt == null
            ? TimelineEntryLifecycle.nextAction
            : TimelineEntryLifecycle.completedActivity;
    final now = widget.clock();
    if (widget.medicationConsumptionConfirmation ||
        (widget.existing == null &&
            _reminderKind == TimelineReminderKind.medicationConsumptionEvent)) {
      _selectedDateTime = now;
      _selectedDateTimeHasTime = true;
    } else if (widget.existing != null) {
      _selectedDateTime = widget.existing!.occurredAt;
      _selectedDateTimeHasTime = widget.existing!.occurredAtHasTime;
    } else if (_reminderKind == TimelineReminderKind.standard) {
      _selectedDateTime =
          _entryLifecycle == TimelineEntryLifecycle.nextAction ? null : now;
      _selectedDateTimeHasTime = _selectedDateTime != null;
    } else {
      _selectedDateTime = null;
      _selectedDateTimeHasTime = false;
    }
    _reminderAt = widget.existing?.reminderAt ?? widget.initialReminderAt;
    _reminderAtHasTime = widget.existing?.reminderAtHasTime ?? true;
    _reminderEnabled = widget.existing?.reminderEnabled ??
        (widget.initialReminderAt != null &&
            (widget.initialReminderEnabled ?? true));
    // Preserve an explicitly stored null when editing an existing entry.
    // For a new entry, derive a planned time only from an actual schedule:
    // daily clock times may provide the next configured slot, while interval
    // schedules remain unset until there is an actual-dose anchor or an
    // explicitly selected planned time. Never invent an 8-hour first dose.
    _scheduledAt = widget.existing != null
        ? widget.existing!.scheduledAt
        : widget.initialScheduledAt ??
            (_showSharedEntryFields
                ? null
                : widget.subject.effectiveMedicationScheduleMode ==
                        MedicationScheduleMode.dailyTimes
                    ? widget.subject.medicationDueAfter(widget.clock())
                    : widget.subject.medicationNextDueAt);
    _scheduledAtHasTime = widget.existing?.scheduledAtHasTime ?? true;
    _nextFollowUpAt =
        widget.existing?.nextFollowUpAt ?? widget.initialNextFollowUpAt;
    _nextFollowUpAtHasTime = widget.existing?.nextFollowUpAtHasTime ?? true;
    _reminderRecurrence =
        widget.existing?.reminderRecurrence ?? TimelineReminderRecurrence.none;
    _followUpStatus =
        widget.existing?.followUpStatus ?? TimelineFollowUpStatus.open;
    _medicationNameController = TextEditingController(
      text: widget.existing?.medicationName ??
          widget.subject.medicationName ??
          '',
    );
    _medicationAmountController = TextEditingController(
      text:
          (widget.existing?.medicationAmount ?? widget.subject.medicationAmount)
                  ?.toString() ??
              '',
    );
    _medicationUnitController = TextEditingController(
        text: widget.existing?.medicationUnit ??
            widget.subject.medicationUnit ??
            '');
    _medicationInterval = widget.existing?.medicationInterval ??
        widget.subject.medicationInterval;
    _medicationScheduleMode = widget.existing?.medicationScheduleMode ??
        widget.subject.medicationScheduleMode ??
        (widget.subject.medicationDailyTimesMinutes.isNotEmpty
            ? MedicationScheduleMode.dailyTimes
            : MedicationScheduleMode.fixedFromFirstConsumption);
    _medicationDailyTimesMinutes = List<int>.of(
      widget.existing?.medicationDailyTimesMinutes.isNotEmpty == true
          ? widget.existing!.medicationDailyTimesMinutes
          : widget.subject.medicationDailyTimesMinutes,
    )..sort();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _responseTargetController.dispose();
    _nextActionTitleController.dispose();
    _medicationNameController.dispose();
    _medicationAmountController.dispose();
    _medicationUnitController.dispose();
    super.dispose();
  }

  Future<void> _editResponseTarget() async {
    var editedTarget = _responseTargetController.text;
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('شخص / محیط پاسخ'),
        content: TextFormField(
          key: const Key('follow-up-response-target'),
          initialValue: editedTarget,
          autofocus: true,
          textDirection: TextDirection.rtl,
          textInputAction: TextInputAction.done,
          onChanged: (value) => editedTarget = value,
          decoration: const InputDecoration(
            labelText: 'شخص / محیطی که منتظر پاسخ آن هستید',
            hintText: 'نام شخص یا سازمان',
            border: OutlineInputBorder(),
          ),
          onFieldSubmitted: (_) {
            final target = editedTarget.trim();
            if (target.isNotEmpty) Navigator.of(dialogContext).pop(target);
          },
        ),
        actions: [
          TextButton(
            key: const Key('follow-up-response-target-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('لغو'),
          ),
          FilledButton(
            key: const Key('follow-up-response-target-confirm'),
            onPressed: () {
              final target = editedTarget.trim();
              if (target.isNotEmpty) Navigator.of(dialogContext).pop(target);
            },
            child: const Text('تأیید'),
          ),
        ],
      ),
    );
    if (value != null && mounted) {
      setState(() => _responseTargetController.text = value);
    }
  }

  Future<void> _editNextActionTitle() async {
    var editedTitle = _nextActionTitleController.text;
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('عنوان اقدام بعدی'),
        content: TextFormField(
          key: const Key('follow-up-next-action-title-input'),
          initialValue: editedTitle,
          autofocus: true,
          textDirection: TextDirection.rtl,
          textInputAction: TextInputAction.done,
          onChanged: (value) => editedTitle = value,
          decoration: const InputDecoration(
            labelText: 'عنوان اقدام بعدی',
            hintText: 'چه کاری باید انجام شود؟',
            border: OutlineInputBorder(),
          ),
          onFieldSubmitted: (_) {
            final title = editedTitle.trim();
            if (title.isNotEmpty) Navigator.of(dialogContext).pop(title);
          },
        ),
        actions: [
          TextButton(
            key: const Key('follow-up-next-action-title-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('لغو'),
          ),
          FilledButton(
            key: const Key('follow-up-next-action-title-confirm'),
            onPressed: () {
              final title = editedTitle.trim();
              if (title.isNotEmpty) Navigator.of(dialogContext).pop(title);
            },
            child: const Text('تأیید'),
          ),
        ],
      ),
    );
    if (value != null && mounted) {
      setState(() => _nextActionTitleController.text = value);
    }
  }

  Future<void> _pickDateTime() async {
    final result = await pickPersianTimelineDateTimeSelection(
      context,
      _selectedDateTime ?? widget.clock(),
      allowDateOnly: !widget.medicationConsumptionConfirmation,
      includeQuickPresets: false,
      clock: widget.clock,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    setState(() {
      _consumptionDateTimeManuallyEdited = true;
      switch (result) {
        case PersianDateTimeCleared():
          _selectedDateTime = null;
          _selectedDateTimeHasTime = false;
          break;
        case PersianDateOnlySelection(:final value):
          _selectedDateTime = value;
          _selectedDateTimeHasTime = false;
          break;
        case PersianDateTimeWithTimeSelection(:final value):
          _selectedDateTime = value;
          _selectedDateTimeHasTime = true;
          break;
        case PersianDateTimeCancelled():
          break;
      }
    });
  }

  Future<void> _pickScheduledDateTime() async {
    final result = await pickPersianTimelineDateTimeSelection(
      context,
      _scheduledAt ?? widget.clock(),
      allowDateOnly: !_isMedicationEntry,
      includeQuickPresets: false,
      clock: widget.clock,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    setState(() {
      switch (result) {
        case PersianDateTimeCleared():
          _scheduledAt = null;
          _scheduledAtHasTime = false;
          break;
        case PersianDateOnlySelection(:final value):
          _scheduledAt = value;
          _scheduledAtHasTime = false;
          break;
        case PersianDateTimeWithTimeSelection(:final value):
          _scheduledAt = value;
          _scheduledAtHasTime = true;
          break;
        case PersianDateTimeCancelled():
          break;
      }
    });
  }

  Future<void> _pickNextFollowUpDateTime() async {
    final result = await pickPersianTimelineDateTimeSelection(
      context,
      _nextFollowUpAt ?? widget.clock(),
      allowDateOnly: false,
      includeQuickPresets: false,
      clock: widget.clock,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    if (result case PersianDateTimeWithTimeSelection(:final value)) {
      setState(() {
        _nextFollowUpAt = value;
        _nextFollowUpAtHasTime = true;
      });
    } else if (result is PersianDateTimeCleared) {
      setState(() {
        _nextFollowUpAt = null;
        _nextFollowUpAtHasTime = false;
      });
    }
  }

  void _clearNextFollowUp() {
    setState(() {
      _nextFollowUpAt = null;
      _nextFollowUpAtHasTime = false;
    });
  }

  Future<void> _pickReminder() async {
    final selection = await pickPersianFutureReminderDateTimeSelection(
      context,
      _reminderAt ?? widget.clock(),
      allowDateOnly: true,
      includeQuickPresets: false,
      clock: widget.clock,
    );
    if (!mounted || selection is PersianDateTimeCancelled) return;
    setState(() {
      switch (selection) {
        case PersianDateTimeCancelled():
          return;
        case PersianDateTimeCleared():
          _reminderAt = null;
          _reminderEnabled = false;
          _reminderAtHasTime = false;
          _reminderRecurrence = TimelineReminderRecurrence.none;
        case PersianDateOnlySelection(:final value):
          if (_reminderAt == null) _reminderEnabled = true;
          _reminderAt = value;
          _reminderAtHasTime = false;
        case PersianDateTimeWithTimeSelection(:final value):
          if (_reminderAt == null) _reminderEnabled = true;
          _reminderAt = value;
          _reminderAtHasTime = true;
      }
    });
  }

  void _clearReminder() {
    setState(() {
      _reminderAt = null;
      _reminderEnabled = false;
      _reminderAtHasTime = false;
      _reminderRecurrence = TimelineReminderRecurrence.none;
    });
  }

  void _setEntryLifecycle(TimelineEntryLifecycle value) {
    setState(() {
      if (value != _entryLifecycle && !_isEditing) {
        _showOptionalNextAction = false;
        _nextActionTitleController.clear();
        _scheduledAt = null;
        _scheduledAtHasTime = false;
        _reminderAt = null;
        _reminderAtHasTime = false;
        _reminderEnabled = false;
        _reminderRecurrence = TimelineReminderRecurrence.none;
      }
      _entryLifecycle = value;
      if (value == TimelineEntryLifecycle.nextAction) {
        _selectedDateTime = null;
        _selectedDateTimeHasTime = false;
      } else if (_selectedDateTime == null) {
        _selectedDateTime = widget.clock();
        _selectedDateTimeHasTime = true;
      }
    });
  }

  List<YadNegarActionGroup> _sharedEntryOptionGroups() => [
        YadNegarActionGroup(
          key: const Key('follow-up-entry-lifecycle-group'),
          title: 'وضعیت ثبت',
          icon: Icons.swap_horiz_outlined,
          rows: [
            YadNegarActionRow<TimelineEntryLifecycle>(
              id: 'follow-up-entry-lifecycle',
              menuKey: const Key('follow-up-entry-lifecycle-field'),
              valueKey: const Key('follow-up-entry-lifecycle-value'),
              title: 'وضعیت ثبت',
              icon: Icons.swap_horiz_outlined,
              emptyLabel: 'انتخاب وضعیت ثبت',
              value: _entryLifecycle.label,
              includeCustomAction: false,
              presets: TimelineEntryLifecycle.values
                  .map(
                    (value) => YadNegarActionPreset<TimelineEntryLifecycle>(
                      id: value.name,
                      label: value.label,
                      value: value,
                    ),
                  )
                  .toList(growable: false),
              onPresetSelected: _setEntryLifecycle,
            ),
          ],
        ),
        YadNegarActionGroup(
          key: const Key('follow-up-entry-kind-group'),
          title: 'نوع مورد',
          icon: Icons.category_outlined,
          rows: [
            YadNegarActionRow<TimelineEntryKind>(
              id: 'follow-up-entry-kind',
              menuKey: const Key('follow-up-entry-kind-field'),
              valueKey: const Key('follow-up-entry-kind-value'),
              title: 'نوع مورد',
              icon: Icons.category_outlined,
              emptyLabel: 'انتخاب نوع مورد',
              value: _selectedEntryKind.label,
              includeCustomAction: false,
              presets: TimelineEntryKind.values
                  .map(
                    (value) => YadNegarActionPreset<TimelineEntryKind>(
                      id: value.name,
                      label: value.label,
                      value: value,
                    ),
                  )
                  .toList(growable: false),
              onPresetSelected: (value) =>
                  setState(() => _selectedEntryKind = value),
            ),
          ],
        ),
      ];

  String _medicationScheduleSummary() {
    switch (_medicationScheduleMode) {
      case MedicationScheduleMode.fixedInterval:
      case MedicationScheduleMode.floatingFromLastConsumption:
        return _medicationInterval == null
            ? 'فاصله زمانی تنظیم نشده'
            : 'هر ${_medicationInterval!.inHours} ساعت؛ شناور از آخرین مصرف';
      case MedicationScheduleMode.fixedFromFirstConsumption:
        return _medicationInterval == null
            ? 'فاصله زمانی تنظیم نشده'
            : 'هر ${_medicationInterval!.inHours} ساعت؛ ثابت از اولین مصرف';
      case MedicationScheduleMode.dailyTimes:
        final times = _medicationDailyTimesMinutes
            .map(widget.dateTimeFormatter.formatMinuteOfDay)
            .join('، ');
        return times.isEmpty ? 'ساعت روزانه تنظیم نشده' : times;
    }
  }

  void _toggleOptionalNextAction() {
    setState(() {
      _showOptionalNextAction = !_showOptionalNextAction;
      if (!_showOptionalNextAction) {
        _nextActionTitleController.clear();
        _scheduledAt = null;
        _scheduledAtHasTime = false;
        _reminderAt = null;
        _reminderEnabled = false;
        _reminderAtHasTime = false;
        _reminderRecurrence = TimelineReminderRecurrence.none;
      }
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (widget.medicationConsumptionConfirmation) {
        final source = widget.existing ?? widget.subject;
        if (!source.isMedicationConsumptionReminder) {
          throw StateError(
              'Medication confirmation requires a medication subject or reminder.');
        }
        // Return a draft only. The repository is untouched until the recorder
        // appends the consumption event after the user confirms this sheet.
        final confirmedActualAt = _consumptionDateTimeManuallyEdited
            ? _selectedDateTime
            : widget.clock();
        final draft = TimelineItem(
          id: widget.existing?.id ?? 'draft-first-dose-${widget.subject.id}',
          type: source.type,
          entryKind: source.entryKind,
          text: widget.existing?.text ?? 'مصرف کردم',
          createdAt: source.createdAt,
          description: source.description,
          subjectType: source.subjectType,
          projectId: source.projectId,
          categoryId: source.categoryId,
          tagIds: source.tagIds,
          timeZoneId: source.timeZoneId,
          nextActionAt: source.nextActionAt,
          nextActionAtHasTime: source.nextActionAtHasTime,
          parentId: widget.existing?.parentId ?? widget.subject.id,
          occurredAt: confirmedActualAt,
          reminderAt: source.reminderAt,
          reminderAtHasTime: source.reminderAtHasTime,
          reminderEnabled: source.reminderEnabled,
          reminderRecurrence: source.reminderRecurrence,
          reminderKind: source.reminderKind,
          followUpStatus: source.followUpStatus,
          medicationName: source.medicationName,
          medicationAmount: source.medicationAmount,
          medicationUnit: source.medicationUnit,
          medicationInterval: source.medicationInterval,
          medicationScheduleMode: source.medicationScheduleMode,
          medicationScheduleSourceId: source.medicationScheduleSourceId,
          medicationDailyTimesMinutes: source.medicationDailyTimesMinutes,
          scheduledAt: source.scheduledAt,
          scheduledAtHasTime: source.scheduledAtHasTime,
          actualTakenAt: source.actualTakenAt,
          medicationConsumptionHistory: const <MedicationConsumptionRecord>[],
        );
        if (mounted) Navigator.of(context).pop(draft);
        return;
      }
      final isSharedEntry = _showSharedEntryFields;
      final isNextAction =
          isSharedEntry && _entryLifecycle == TimelineEntryLifecycle.nextAction;
      if (isNextAction && _scheduledAt == null && widget.existing == null) {
        throw const FormatException(
            'برای اقدام بعدی، موعد انجام را مشخص کنید.');
      }
      if (isSharedEntry && !isNextAction && _selectedDateTime == null) {
        throw const FormatException('زمان واقعی فعالیت را مشخص کنید.');
      }
      if (isSharedEntry &&
          !isNextAction &&
          _showOptionalNextAction &&
          _nextActionTitleController.text.trim().isEmpty) {
        throw const FormatException('عنوان اقدام بعدی را وارد کنید.');
      }
      if (isSharedEntry &&
          !isNextAction &&
          _showOptionalNextAction &&
          _scheduledAt == null) {
        throw const FormatException('موعد اقدام بعدی را مشخص کنید.');
      }
      final rawTitle = _titleController.text;
      if (!_isEditing &&
          isSharedEntry &&
          !isNextAction &&
          _showOptionalNextAction) {
        final activity = await widget.addFollowUp.add(
          subject: widget.subject,
          type: _selectedEntryKind.timelineItemType,
          entryKind: _selectedEntryKind,
          text: rawTitle,
          description: _descriptionController.text,
          occurredAt: _selectedDateTime,
          occurredAtHasTime: _selectedDateTimeHasTime,
          reminderAt: null,
          reminderEnabled: false,
          reminderRecurrence: TimelineReminderRecurrence.none,
          followUpStatus: TimelineFollowUpStatus.open,
          responseTarget: null,
          nextFollowUpAt: null,
          scheduledAt: null,
          persist: false,
        );
        final nextAction = await widget.addFollowUp.add(
          subject: widget.subject,
          type: _selectedEntryKind.timelineItemType,
          entryKind: _selectedEntryKind,
          text: _nextActionTitleController.text,
          description: null,
          clearOccurredAt: true,
          reminderAt: _reminderAt,
          reminderAtHasTime: _reminderAtHasTime,
          reminderEnabled: _reminderEnabled,
          reminderRecurrence: _reminderRecurrence,
          followUpStatus: TimelineFollowUpStatus.open,
          responseTarget: null,
          nextFollowUpAt: null,
          scheduledAt:
              isSharedEntry && !isNextAction ? null : _scheduledAt,
          scheduledAtHasTime: isSharedEntry && !isNextAction
              ? false
              : _scheduledAtHasTime,
          persist: false,
        );
        await widget.addFollowUp.addCompletedActivityWithNextAction(
          activity: activity,
          nextAction: nextAction,
        );
        if (mounted) Navigator.of(context).pop(activity);
        return;
      }
      final TimelineItem saved;
      if (_isEditing) {
        final medicationAmount =
            parseMedicationAmount(_medicationAmountController.text);
        if (_reminderKind == TimelineReminderKind.medicationConsumption) {
          final invalidInterval =
              _medicationScheduleMode != MedicationScheduleMode.dailyTimes &&
                  _medicationInterval != null &&
                  _medicationInterval! <= Duration.zero;
          final invalidDailyTimes =
              _medicationScheduleMode == MedicationScheduleMode.dailyTimes &&
                  (_medicationDailyTimesMinutes.any(
                        (minute) => minute < 0 || minute >= 1440,
                      ) ||
                      _medicationDailyTimesMinutes.toSet().length !=
                          _medicationDailyTimesMinutes.length);
          if (_medicationNameController.text.trim().isEmpty ||
              medicationAmount == null ||
              medicationAmount <= 0 ||
              _medicationUnitController.text.trim().isEmpty ||
              invalidInterval ||
              invalidDailyTimes) {
            throw const FormatException(
                'Medication reminder fields are incomplete.');
          }
        }
        saved = await widget.editTimelineItem.update(
          id: widget.existing!.id,
          text: rawTitle,
          type: isSharedEntry ? _selectedEntryKind.timelineItemType : null,
          replaceEntryKind: isSharedEntry,
          entryKind: isSharedEntry ? _selectedEntryKind : null,
          replaceDescription: true,
          description: _descriptionController.text,
          replaceOccurredAt: true,
          occurredAt: isNextAction ? null : _selectedDateTime,
          occurredAtHasTime: isNextAction ? false : _selectedDateTimeHasTime,
          replaceReminderAt: true,
          reminderAt: _reminderAt,
          reminderAtHasTime: _reminderAtHasTime,
          replaceReminderEnabled: true,
          reminderEnabled: _reminderEnabled,
          replaceReminderRecurrence: true,
          reminderRecurrence:
              _reminderKind == TimelineReminderKind.medicationConsumption
                  ? TimelineReminderRecurrence.none
                  : _reminderRecurrence,
          replaceFollowUpStatus: true,
          followUpStatus: _followUpStatus,
          replaceResponseTarget: true,
          responseTarget: _followUpStatus.requiresResponseTarget
              ? _responseTargetController.text
              : null,
          replaceMedication:
              _reminderKind == TimelineReminderKind.medicationConsumption,
          reminderKind: _reminderKind,
          medicationName: _medicationNameController.text,
          medicationAmount: medicationAmount,
          medicationUnit: _medicationUnitController.text,
          medicationInterval: _medicationInterval,
          medicationScheduleMode: _medicationScheduleMode,
          medicationDailyTimesMinutes: _medicationDailyTimesMinutes,
          // Planned time is independent from Actual time, status and Reminder.
          replaceScheduledAt: true,
          scheduledAt: _scheduledAt,
          scheduledAtHasTime: _scheduledAtHasTime,
          replaceNextFollowUpAt: _showFollowUpStatusFields,
          nextFollowUpAt: _nextFollowUpAt,
          nextFollowUpAtHasTime: _nextFollowUpAtHasTime,
          actualTakenAt: widget.existing?.actualTakenAt,
        );
      } else {
        final medicationAmount =
            double.tryParse(_medicationAmountController.text.trim());
        saved = await widget.addFollowUp.add(
          subject: widget.subject,
          type: isSharedEntry
              ? _selectedEntryKind.timelineItemType
              : widget.initialType,
          entryKind: isSharedEntry ? _selectedEntryKind : null,
          text: _isMedicationScheduleSetup ? 'نوبت مصرف' : rawTitle,
          description: _descriptionController.text,
          occurredAt: isNextAction
              ? null
              : _reminderKind == TimelineReminderKind.medicationConsumption
                  ? null
                  : _selectedDateTime,
          clearOccurredAt: isNextAction ||
              _reminderKind == TimelineReminderKind.medicationConsumption ||
              _selectedDateTime == null,
          reminderAt: isSharedEntry && !isNextAction ? null : _reminderAt,
          reminderAtHasTime:
              isSharedEntry && !isNextAction ? false : _reminderAtHasTime,
          reminderEnabled:
              isSharedEntry && !isNextAction ? false : _reminderEnabled,
          occurredAtHasTime: isNextAction ? false : _selectedDateTimeHasTime,
          reminderRecurrence: isSharedEntry && !isNextAction ||
                  _reminderKind == TimelineReminderKind.medicationConsumption
              ? TimelineReminderRecurrence.none
              : _reminderRecurrence,
          reminderKind: _reminderKind,
          followUpStatus: _followUpStatus,
          responseTarget: _responseTargetController.text,
          nextFollowUpAt: _nextFollowUpAt,
          nextFollowUpAtHasTime: _nextFollowUpAtHasTime,
          medicationName: _medicationNameController.text,
          medicationAmount: medicationAmount,
          medicationUnit: _medicationUnitController.text,
          medicationInterval: _medicationInterval,
          medicationScheduleMode: _medicationScheduleMode,
          medicationDailyTimesMinutes: _medicationDailyTimesMinutes,
          scheduledAt: _scheduledAt,
          scheduledAtHasTime: _scheduledAtHasTime,
        );
      }
      if (mounted) Navigator.of(context).pop(saved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ذخیره اطلاعات انجام نشد.')),
      );
    }
  }

  List<YadNegarActionPreset<DateTime>> _dateTimeActionPresets(
    BuildContext context,
    DateTime? current, {
    required bool preserveCurrentTime,
  }) {
    final presets = buildYadNegarDateTimePresets(
      now: widget.clock(),
      firstWeekday: CalendarWeekStartScope.of(context),
      preserveTimeFrom: preserveCurrentTime ? current : null,
    );
    return presets
        .map(
          (preset) => YadNegarActionPreset<DateTime>(
            id: preset.id,
            label: preset.label,
            value: preset.value,
          ),
        )
        .toList(growable: false);
  }

  List<YadNegarActionPreset<DateTime>> _reminderActionPresets(
    BuildContext context,
  ) {
    final contextual = buildYadNegarReminderDateTimePresets(
      now: widget.clock(),
      plannedAt: _scheduledAt,
      plannedAtHasTime: _scheduledAtHasTime,
    );
    final presets = contextual.isNotEmpty
        ? contextual
        : buildYadNegarDateTimePresets(
            now: widget.clock(),
            firstWeekday: CalendarWeekStartScope.of(context),
            preserveTimeFrom: _reminderAtHasTime ? _reminderAt : null,
          );
    return presets
        .map(
          (preset) => YadNegarActionPreset<DateTime>(
            id: preset.id,
            label: preset.label,
            value: preset.value,
          ),
        )
        .toList(growable: false);
  }

  void _clearOccurrence() {
    setState(() {
      _selectedDateTime = null;
      _selectedDateTimeHasTime = false;
      _consumptionDateTimeManuallyEdited = true;
    });
  }

  void _clearScheduledAt() {
    setState(() {
      _scheduledAt = null;
      _scheduledAtHasTime = false;
    });
  }

  YadNegarActionGroup _occurrenceActionGroup(BuildContext context) {
    return YadNegarActionGroup(
      key: const Key('follow-up-occurrence-fields'),
      title: _showSharedEntryFields ? 'زمان واقعی' : 'زمان‌بندی',
      icon: Icons.event_note_outlined,
      rows: [
        YadNegarActionRow<DateTime>(
          id: 'follow-up-occurrence',
          menuKey: const Key('follow-up-date-time-field'),
          valueKey: const Key('follow-up-occurrence-value'),
          title: _occurrenceSectionTitle,
          icon: Icons.event_note_outlined,
          emptyLabel: 'افزودن زمان',
          value: _selectedDateTime == null
              ? null
              : _selectedDateTimeHasTime
                  ? widget.dateTimeFormatter
                      .formatFullDateTime(_selectedDateTime!)
                  : widget.dateTimeFormatter.formatDate(_selectedDateTime!),
          presets: _dateTimeActionPresets(
            context,
            _selectedDateTime,
            preserveCurrentTime: _selectedDateTimeHasTime,
          ),
          onPresetSelected: (value) => setState(() {
            _selectedDateTime = value;
            _selectedDateTimeHasTime = true;
            _consumptionDateTimeManuallyEdited = true;
          }),
          onCustomSelected: _pickDateTime,
          onClear: _selectedDateTime == null || _showSharedEntryFields
              ? null
              : _clearOccurrence,
        ),
      ],
    );
  }

  YadNegarActionGroup _scheduledActionGroup(BuildContext context) {
    final isMedicationSchedule =
        _reminderKind == TimelineReminderKind.medicationConsumption;
    final groupTitle = isMedicationSchedule
        ? 'زمان برنامه‌ریزی‌شده مصرف'
        : _showSharedEntryFields &&
                (_entryLifecycle == TimelineEntryLifecycle.nextAction ||
                    _showOptionalNextAction)
            ? 'موعد اقدام بعدی'
            : 'زمان برنامه‌ریزی‌شده';
    final rowTitle = isMedicationSchedule
        ? 'زمان نوبت'
        : _showSharedEntryFields &&
                (_entryLifecycle == TimelineEntryLifecycle.nextAction ||
                    _showOptionalNextAction)
            ? 'موعد انجام'
            : 'زمان برنامه‌ریزی‌شده (اختیاری)';
    return YadNegarActionGroup(
      key: const Key('follow-up-scheduled-at-fields'),
      title: groupTitle,
      icon: Icons.schedule_outlined,
      rows: [
        YadNegarActionRow<DateTime>(
          id: 'follow-up-scheduled-at',
          menuKey: const Key('follow-up-scheduled-date-time-field'),
          valueKey: const Key('follow-up-scheduled-at-value'),
          clearKey: const Key('follow-up-scheduled-at-clear'),
          title: rowTitle,
          icon: Icons.schedule_outlined,
          emptyLabel: 'تعیین نشده است',
          value: _scheduledAt == null
              ? null
              : _scheduledAtHasTime
                  ? widget.dateTimeFormatter.formatFullDateTime(_scheduledAt!)
                  : widget.dateTimeFormatter.formatDate(_scheduledAt!),
          presets: _dateTimeActionPresets(
            context,
            _scheduledAt,
            preserveCurrentTime: _scheduledAtHasTime,
          ),
          onPresetSelected: (value) => setState(() {
            _scheduledAt = value;
            _scheduledAtHasTime = true;
          }),
          onCustomSelected: _pickScheduledDateTime,
          onClear: _scheduledAt == null ||
                  (_showSharedEntryFields &&
                      _entryLifecycle == TimelineEntryLifecycle.nextAction)
              ? null
              : _clearScheduledAt,
        ),
      ],
    );
  }

  YadNegarActionGroup _nextFollowUpActionGroup(BuildContext context) {
    return YadNegarActionGroup(
      key: const Key('follow-up-next-follow-up-fields'),
      title: 'تاریخ اقدام بعدی',
      icon: Icons.schedule_outlined,
      rows: [
        YadNegarActionRow<DateTime>(
          id: 'follow-up-next-follow-up',
          menuKey: const Key('follow-up-next-follow-up-date-time-field'),
          valueKey: const Key('follow-up-next-follow-up-value'),
          clearKey: const Key('follow-up-next-follow-up-clear'),
          title: 'تاریخ اقدام بعدی',
          icon: Icons.schedule_outlined,
          emptyLabel: 'افزودن تاریخ اقدام بعدی',
          value: _nextFollowUpAt == null
              ? null
              : _nextFollowUpAtHasTime
                  ? widget.dateTimeFormatter
                      .formatFullDateTime(_nextFollowUpAt!)
                  : widget.dateTimeFormatter.formatDate(_nextFollowUpAt!),
          presets: _dateTimeActionPresets(
            context,
            _nextFollowUpAt,
            preserveCurrentTime: _nextFollowUpAtHasTime,
          ),
          onPresetSelected: (value) => setState(() {
            _nextFollowUpAt = value;
            _nextFollowUpAtHasTime = true;
          }),
          onCustomSelected: _pickNextFollowUpDateTime,
          onClear: _nextFollowUpAt == null ? null : _clearNextFollowUp,
        ),
      ],
    );
  }

  YadNegarActionGroup _reminderActionGroup(BuildContext context) {
    return YadNegarActionGroup(
      key: const Key('follow-up-reminder'),
      title: 'یادآور',
      icon: Icons.notifications_active_outlined,
      rows: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            YadNegarActionRow<DateTime>(
              id: 'follow-up-reminder',
              menuKey: const Key('follow-up-reminder-pick'),
              valueKey: const Key('follow-up-reminder-value'),
              clearKey: const Key('follow-up-reminder-clear'),
              title: 'یادآور',
              icon: Icons.notifications_active_outlined,
              emptyLabel: 'یادآوری تعیین نشده است',
              value: _reminderAt == null
                  ? null
                  : _reminderAtHasTime
                      ? widget.dateTimeFormatter
                          .formatFullDateTime(_reminderAt!)
                      : widget.dateTimeFormatter.formatDate(_reminderAt!),
              presets: _reminderActionPresets(context),
              onPresetSelected: (value) => setState(() {
                if (_reminderAt == null) _reminderEnabled = true;
                _reminderAt = value;
                _reminderAtHasTime = true;
              }),
              onCustomSelected: _pickReminder,
              onClear: _reminderAt == null ? null : _clearReminder,
            ),
            if (_reminderAt != null &&
                _reminderKind !=
                    TimelineReminderKind.medicationConsumption) ...[
              const SizedBox(height: 8),
              TimelineReminderRecurrenceActionRow(
                value: _reminderRecurrence,
                menuKey: const Key('follow-up-reminder-recurrence'),
                onChanged: (value) =>
                    setState(() => _reminderRecurrence = value),
              ),
              SwitchListTile.adaptive(
                key: const Key('follow-up-reminder-enabled'),
                contentPadding: EdgeInsets.zero,
                title: const Text('فعال‌سازی یادآور'),
                subtitle: Text(
                  _reminderEnabled
                      ? 'یادآور فعال است'
                      : 'زمان یادآور حفظ می‌شود؛ اعلان ارسال نمی‌شود',
                ),
                value: _reminderEnabled,
                onChanged: (value) => setState(() => _reminderEnabled = value),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildFields() {
    final plannedAt = widget.existing == null
        ? widget.subject.scheduledAt
        : widget.existing!.scheduledAt;
    return SingleChildScrollView(
      key: const Key('follow-up-editor-scroll'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_showSharedEntryFields) ...[
            YadNegarGroupedActionList(
              key: const Key('follow-up-shared-entry-options'),
              groups: _sharedEntryOptionGroups(),
            ),
            const SizedBox(height: 12),
          ],
          if (!widget.medicationConsumptionConfirmation &&
              !_isMedicationScheduleSetup) ...[
            TimelineEditorSection(
              key: const Key('follow-up-text-section'),
              title: _entryTextLabel,
              icon: Icons.notes_outlined,
              child: TextField(
                key: const Key('follow-up-title-input'),
                controller: _titleController,
                autofocus: !_isEditing,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: '$_entryTextLabel (اختیاری)',
                  hintText: 'عنوان مورد را بنویسید…',
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TimelineEditorSection(
              key: const Key('follow-up-description-section'),
              title: 'شرح / نتیجه',
              icon: Icons.notes_outlined,
              child: TextField(
                key: const Key('follow-up-description-input'),
                controller: _descriptionController,
                minLines: 2,
                maxLines: 5,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: 'شرح / نتیجه (اختیاری)',
                  hintText: 'جزئیات یا نتیجه را بنویسید…',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
          if (_showSharedEntryFields &&
              _entryLifecycle == TimelineEntryLifecycle.completedActivity) ...[
            const SizedBox(height: 12),
            YadNegarGroupedActionList(
              key: const Key('follow-up-occurrence-action-list'),
              groups: [_occurrenceActionGroup(context)],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('follow-up-add-next-action'),
              onPressed: _toggleOptionalNextAction,
              icon: Icon(_showOptionalNextAction
                  ? Icons.remove_circle_outline
                  : Icons.add_circle_outline),
              label: Text(_showOptionalNextAction
                  ? 'حذف اقدام بعدی'
                  : '+ افزودن اقدام بعدی'),
            ),
            if (_showOptionalNextAction) ...[
              const SizedBox(height: 8),
              YadNegarGroupedActionList(
                key: const Key('follow-up-next-action-title-action-list'),
                groups: [
                  YadNegarActionGroup(
                    title: 'اقدام بعدی',
                    icon: Icons.arrow_forward_outlined,
                    rows: [
                      YadNegarActionRow<String>(
                        id: 'follow-up-next-action-title',
                        menuKey: const Key('follow-up-next-action-title-menu'),
                        valueKey:
                            const Key('follow-up-next-action-title-value'),
                        title: 'عنوان اقدام بعدی',
                        icon: Icons.title_outlined,
                        emptyLabel: 'افزودن عنوان اقدام بعدی',
                        value: _nextActionTitleController.text.trim().isEmpty
                            ? null
                            : _nextActionTitleController.text.trim(),
                        presets: const <YadNegarActionPreset<String>>[],
                        onPresetSelected: (_) {},
                        onCustomSelected: _editNextActionTitle,
                        customLabel: 'ویرایش عنوان اقدام بعدی',
                        onClear: _nextActionTitleController.text.trim().isEmpty
                            ? null
                            : () => setState(_nextActionTitleController.clear),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              YadNegarGroupedActionList(
                key: const Key('follow-up-next-action-planned-list'),
                groups: [_scheduledActionGroup(context)],
              ),
              const SizedBox(height: 8),
              YadNegarGroupedActionList(
                key: const Key('follow-up-next-action-reminder-list'),
                groups: [_reminderActionGroup(context)],
              ),
            ],
          ],
          if (!widget.medicationConsumptionConfirmation &&
              _reminderKind == TimelineReminderKind.medicationConsumption) ...[
            const SizedBox(height: 12),
            TimelineEditorSection(
              key: const Key('follow-up-medication-summary'),
              title: 'اطلاعات دارو',
              icon: Icons.medication_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('دارو: ${_medicationNameController.text}'),
                  Text(
                      'مقدار: ${_medicationAmountController.text} ${_medicationUnitController.text}'),
                  Text('برنامه مصرف: ${_medicationScheduleSummary()}'),
                ],
              ),
            ),
          ],
          if (widget.medicationConsumptionConfirmation) ...[
            const SizedBox(height: 12),
            TimelineEditorSection(
              key: const Key('follow-up-scheduled-at-summary-section'),
              title: _reminderKind == TimelineReminderKind.medicationConsumption
                  ? 'زمان برنامه‌ریزی‌شده مصرف'
                  : 'زمان برنامه‌ریزی‌شده',
              icon: Icons.schedule_outlined,
              child: Text(
                plannedAt == null
                    ? 'برای این نوبت زمان برنامه‌ریزی‌شده تعیین نشده است'
                    : widget.dateTimeFormatter.formatFullDateTime(plannedAt),
                key: const Key('follow-up-scheduled-at-summary'),
              ),
            ),
          ],
          if (widget.medicationConsumptionConfirmation) ...[
            const SizedBox(height: 12),
            YadNegarGroupedActionList(
              key: const Key('follow-up-medication-occurrence-action-list'),
              groups: [_occurrenceActionGroup(context)],
            ),
          ],
          if (!widget.medicationConsumptionConfirmation &&
              !(widget.existing?.isMedicationConsumptionEvent ?? false) &&
              (_isMedicationScheduleSetup ||
                  (_showSharedEntryFields
                      ? _entryLifecycle == TimelineEntryLifecycle.nextAction ||
                          _scheduledAt != null
                      : _scheduledAt != null))) ...[
            const SizedBox(height: 12),
            YadNegarGroupedActionList(
              key: const Key('follow-up-scheduled-action-list'),
              groups: [_scheduledActionGroup(context)],
            ),
          ],
          const SizedBox(height: 12),
          if (_showFollowUpStatusFields &&
              (!_showSharedEntryFields ||
                  (_isEditing &&
                      _entryLifecycle ==
                          TimelineEntryLifecycle.completedActivity)))
            YadNegarGroupedActionList(
              key: const Key('follow-up-status'),
              groups: [
                YadNegarActionGroup(
                  title: 'وضعیت پیگیری',
                  icon: Icons.flag_outlined,
                  rows: [
                    YadNegarActionRow<TimelineFollowUpStatus>(
                      id: 'follow-up-status',
                      menuKey: const Key('follow-up-status-field'),
                      valueKey: const Key('follow-up-status-value'),
                      title: 'وضعیت پیگیری',
                      icon: Icons.flag_outlined,
                      emptyLabel: 'انتخاب وضعیت پیگیری',
                      value: switch (_followUpStatus) {
                        TimelineFollowUpStatus.open => 'در جریان',
                        TimelineFollowUpStatus.waitingForResponse =>
                          'منتظر پاسخ',
                        TimelineFollowUpStatus.needsRevisit =>
                          'نیازمند پیگیری مجدد',
                        TimelineFollowUpStatus.resolved => 'به نتیجه رسیده',
                        TimelineFollowUpStatus.cancelled => 'لغوشده',
                      },
                      presets: const [
                        YadNegarActionPreset<TimelineFollowUpStatus>(
                          id: 'open',
                          label: 'در جریان',
                          value: TimelineFollowUpStatus.open,
                        ),
                        YadNegarActionPreset<TimelineFollowUpStatus>(
                          id: 'waiting-for-response',
                          label: 'منتظر پاسخ',
                          value: TimelineFollowUpStatus.waitingForResponse,
                        ),
                        YadNegarActionPreset<TimelineFollowUpStatus>(
                          id: 'needs-revisit',
                          label: 'نیازمند پیگیری مجدد',
                          value: TimelineFollowUpStatus.needsRevisit,
                        ),
                        YadNegarActionPreset<TimelineFollowUpStatus>(
                          id: 'resolved',
                          label: 'به نتیجه رسیده',
                          value: TimelineFollowUpStatus.resolved,
                        ),
                        YadNegarActionPreset<TimelineFollowUpStatus>(
                          id: 'cancelled',
                          label: 'لغوشده',
                          value: TimelineFollowUpStatus.cancelled,
                        ),
                      ],
                      includeCustomAction: false,
                      onPresetSelected: (value) =>
                          setState(() => _followUpStatus = value),
                    ),
                  ],
                ),
              ],
            ),
          if (_showFollowUpStatusFields &&
              _followUpStatus.requiresResponseTarget) ...[
            const SizedBox(height: 8),
            YadNegarGroupedActionList(
              key: const Key('follow-up-response-target-action-list'),
              groups: [
                YadNegarActionGroup(
                  title: 'اطلاعات پاسخ',
                  icon: Icons.reply_outlined,
                  rows: [
                    YadNegarActionRow<String>(
                      id: 'follow-up-response-target',
                      menuKey: const Key('follow-up-response-target-menu'),
                      valueKey: const Key('follow-up-response-target-value'),
                      title: 'شخص / محیط پاسخ',
                      icon: Icons.reply_outlined,
                      emptyLabel: 'افزودن شخص یا سازمان',
                      value: _responseTargetController.text.trim().isEmpty
                          ? null
                          : _responseTargetController.text.trim(),
                      presets: const <YadNegarActionPreset<String>>[],
                      onPresetSelected: (_) {},
                      onCustomSelected: _editResponseTarget,
                      customLabel: 'ویرایش مقصد پاسخ',
                      onClear: _responseTargetController.text.trim().isEmpty
                          ? null
                          : () => setState(_responseTargetController.clear),
                    ),
                  ],
                ),
              ],
            ),
          ],
          if (_showFollowUpStatusFields &&
              _followUpStatus.requiresNextFollowUp) ...[
            const SizedBox(height: 12),
            YadNegarGroupedActionList(
              key: const Key('follow-up-next-follow-up-action-list'),
              groups: [_nextFollowUpActionGroup(context)],
            ),
          ],
          if (_reminderKind == TimelineReminderKind.medicationConsumption ||
              _reminderKind == TimelineReminderKind.general ||
              (_showGenericFollowUpFields &&
                  (!_showSharedEntryFields ||
                      _isEditing ||
                      _entryLifecycle ==
                          TimelineEntryLifecycle.nextAction))) ...[
            const SizedBox(height: 12),
            YadNegarGroupedActionList(
              key: const Key('follow-up-reminder-action-list'),
              groups: [_reminderActionGroup(context)],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActions() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const Key('follow-up-editor-cancel'),
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
                child: const Text('لغو'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton(
                key: const Key('follow-up-editor-confirm'),
                onPressed: _saving ? null : _save,
                child: Text(
                  _saving
                      ? 'در حال ذخیره…'
                      : _showSharedEntryFields
                          ? 'ثبت مورد'
                          : 'ذخیره',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSheetHeader() {
    return YadNegarFormHeader(
      title: _formTitle,
      subtitle: widget.subject.text,
      titleKey: const Key('follow-up-editor-title'),
      subtitleKey: const Key('follow-up-editor-subject'),
      onClose: _saving ? null : () => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embeddedInSheet) {
      return Column(
        children: [
          _buildSheetHeader(),
          const Divider(height: 1),
          Expanded(child: _buildFields()),
          _buildActions(),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_formTitle),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildFields()),
            _buildActions(),
          ],
        ),
      ),
    );
  }
}
