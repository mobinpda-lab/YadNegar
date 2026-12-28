import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_editor_fields.dart';
import 'package:yadnegar/core/presentation/yadnegar_form_components.dart';

typedef FollowUpEditorClock = DateTime Function();

class FollowUpEditorScreen extends StatefulWidget {
  const FollowUpEditorScreen({
    super.key,
    required this.subject,
    required this.addFollowUp,
    required this.editTimelineItem,
    this.existing,
    this.initialType,
    this.initialReminderKind = TimelineReminderKind.standard,
    this.initialReminderAt,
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
  final TimelineReminderKind initialReminderKind;
  final DateTime? initialReminderAt;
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
  late final TextEditingController _responseTargetController;
  late DateTime? _selectedDateTime;
  late bool _selectedDateTimeHasTime;
  late DateTime? _scheduledAt;
  late bool _scheduledAtHasTime;
  late DateTime? _nextFollowUpAt;
  late bool _nextFollowUpAtHasTime;
  late DateTime? _reminderAt;
  late bool _reminderAtHasTime;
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
  bool _consumptionDateTimeManuallyEdited = false;

  bool get _isEditing => widget.existing != null;

  TimelineItemType get _entryType =>
      widget.existing?.type ?? widget.initialType ?? widget.subject.type;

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

  String get _entryLabel => switch (_entryType) {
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

  String get _entryTextLabel => switch (_entryType) {
        TimelineItemType.note => 'متن یادداشت',
        TimelineItemType.event => 'شرح رویداد',
        TimelineItemType.call => 'نتیجه تماس',
        TimelineItemType.idea => 'شرح ایده',
        TimelineItemType.activity => switch (_reminderKind) {
            TimelineReminderKind.general => 'شرح یادآور',
            TimelineReminderKind.medicationConsumption => 'شرح مصرف دارو',
            TimelineReminderKind.medicationConsumptionEvent => 'شرح مصرف دارو',
            TimelineReminderKind.standard => 'شرح پیگیری',
          },
      };

  String get _occurredDateLabel => switch (_entryType) {
        TimelineItemType.activity => widget.medicationConsumptionConfirmation
            ? 'زمان واقعی مصرف'
            : _reminderKind == TimelineReminderKind.standard
                ? 'تاریخ پیگیری'
                : 'تاریخ ثبت',
        TimelineItemType.event => 'تاریخ رویداد',
        TimelineItemType.call => 'تاریخ تماس',
        TimelineItemType.note || TimelineItemType.idea => 'تاریخ ثبت',
      };

  String get _occurredTimeLabel => switch (_entryType) {
        TimelineItemType.activity => widget.medicationConsumptionConfirmation
            ? 'ساعت مصرف'
            : _reminderKind == TimelineReminderKind.standard
                ? 'ساعت پیگیری'
                : 'ساعت ثبت',
        TimelineItemType.event => 'ساعت رویداد',
        TimelineItemType.call => 'ساعت تماس',
        TimelineItemType.note || TimelineItemType.idea => 'ساعت ثبت',
      };

  String get _occurrenceSectionTitle {
    if (widget.medicationConsumptionConfirmation) return 'زمان واقعی مصرف';
    return switch (_entryType) {
      TimelineItemType.activity =>
        _reminderKind == TimelineReminderKind.standard
            ? 'زمان پیگیری'
            : 'زمان ثبت',
      TimelineItemType.event => 'زمان رویداد',
      TimelineItemType.call => 'زمان تماس',
      TimelineItemType.note || TimelineItemType.idea => 'زمان ثبت',
    };
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.text ?? '');
    _responseTargetController =
        TextEditingController(text: widget.existing?.responseTarget ?? '');
    _reminderKind = widget.existing?.reminderKind ?? widget.initialReminderKind;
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
      // Ordinary follow-ups default to a calendar date. The user can opt in
      // to a precise time independently of the subject's next-action value.
      _selectedDateTime = DateTime(now.year, now.month, now.day);
      _selectedDateTimeHasTime = false;
    } else {
      _selectedDateTime = null;
      _selectedDateTimeHasTime = false;
    }
    _reminderAt = widget.existing?.reminderAt ?? widget.initialReminderAt;
    _reminderAtHasTime = widget.existing?.reminderAtHasTime ?? true;
    // Preserve an explicitly stored null when editing an existing entry.
    // For a new entry, derive a planned time only from an actual schedule:
    // daily clock times may provide the next configured slot, while interval
    // schedules remain unset until there is an actual-dose anchor or an
    // explicitly selected planned time. Never invent an 8-hour first dose.
    _scheduledAt = widget.existing != null
        ? widget.existing!.scheduledAt
        : widget.initialScheduledAt ??
            (widget.subject.effectiveMedicationScheduleMode ==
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
    _responseTargetController.dispose();
    _medicationNameController.dispose();
    _medicationAmountController.dispose();
    _medicationUnitController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final result = await pickPersianTimelineDateTimeSelection(
      context,
      _selectedDateTime ?? widget.clock(),
      allowDateOnly: !widget.medicationConsumptionConfirmation,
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
      allowDateOnly:
          _reminderKind != TimelineReminderKind.medicationConsumption &&
              !_followUpStatus.requiresNextFollowUp,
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

  Future<void> _pickNextFollowUpDate() async {
    final current = _nextFollowUpAt;
    final result = await pickPersianTimelineDateSelection(
      context,
      current ?? widget.clock(),
      formatter: widget.dateTimeFormatter,
      preserveTime: current != null && _nextFollowUpAtHasTime,
      clock: widget.clock,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    switch (result) {
      case PersianDateTimeCancelled():
        return;
      case PersianDateTimeCleared():
        setState(() {
          _nextFollowUpAt = null;
          _nextFollowUpAtHasTime = false;
        });
      case PersianDateOnlySelection(:final value):
        setState(() {
          _nextFollowUpAt = value;
          _nextFollowUpAtHasTime = false;
        });
      case PersianDateTimeWithTimeSelection(:final value):
        setState(() {
          _nextFollowUpAt = value;
          _nextFollowUpAtHasTime = true;
        });
    }
  }

  Future<void> _pickNextFollowUpTime() async {
    final result = await pickPersianTimelineTimeSelection(
      context,
      _nextFollowUpAt,
      fallbackDateTime: widget.clock(),
      allowDateOnly: false,
      formatter: widget.dateTimeFormatter,
      clock: widget.clock,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    if (result case PersianDateTimeWithTimeSelection(:final value)) {
      setState(() {
        _nextFollowUpAt = value;
        _nextFollowUpAtHasTime = true;
      });
    }
  }

  void _clearNextFollowUp() {
    setState(() {
      _nextFollowUpAt = null;
      _nextFollowUpAtHasTime = false;
    });
  }

  Future<void> _pickDate() async {
    final current = _selectedDateTime;
    final result = await pickPersianTimelineDateSelection(
      context,
      current ?? widget.clock(),
      formatter: widget.dateTimeFormatter,
      preserveTime: current != null && _selectedDateTimeHasTime,
      clock: widget.clock,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    setState(() {
      _consumptionDateTimeManuallyEdited = true;
      switch (result) {
        case PersianDateTimeCancelled():
          break;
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
      }
    });
  }

  Future<void> _pickTime() async {
    final result = await pickPersianTimelineTimeSelection(
      context,
      _selectedDateTime,
      fallbackDateTime: widget.clock(),
      allowDateOnly: !widget.medicationConsumptionConfirmation,
      formatter: widget.dateTimeFormatter,
      clock: widget.clock,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    setState(() {
      _consumptionDateTimeManuallyEdited = true;
      switch (result) {
        case PersianDateTimeCancelled():
        case PersianDateTimeCleared():
          break;
        case PersianDateOnlySelection(:final value):
          _selectedDateTime = value;
          _selectedDateTimeHasTime = false;
          break;
        case PersianDateTimeWithTimeSelection(:final value):
          _selectedDateTime = value;
          _selectedDateTimeHasTime = true;
          break;
      }
    });
  }

  Future<void> _pickScheduledDate() async {
    final initial = _scheduledAt ?? widget.clock();
    final result = await pickPersianTimelineDateSelection(
      context,
      initial,
      formatter: widget.dateTimeFormatter,
      preserveTime: _scheduledAt != null && _scheduledAtHasTime,
      clock: widget.clock,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    setState(() {
      switch (result) {
        case PersianDateTimeCancelled():
          break;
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
      }
    });
  }

  Future<void> _pickScheduledTime() async {
    final result = await pickPersianTimelineTimeSelection(
      context,
      _scheduledAt,
      fallbackDateTime: widget.clock(),
      allowDateOnly: false,
      formatter: widget.dateTimeFormatter,
      clock: widget.clock,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    setState(() {
      switch (result) {
        case PersianDateTimeCancelled():
        case PersianDateTimeCleared():
        case PersianDateOnlySelection():
          break;
        case PersianDateTimeWithTimeSelection(:final value):
          _scheduledAt = value;
          _scheduledAtHasTime = true;
      }
    });
  }

  Future<void> _pickReminder() async {
    final selection = await pickPersianFutureReminderDateTimeSelection(
      context,
      _reminderAt ?? widget.clock(),
      allowDateOnly:
          !_showFollowUpStatusFields || !_followUpStatus.allowsReminder,
      clock: widget.clock,
    );
    if (!mounted || selection is PersianDateTimeCancelled) return;
    setState(() {
      switch (selection) {
        case PersianDateTimeCancelled():
          return;
        case PersianDateTimeCleared():
          _reminderAt = null;
          _reminderAtHasTime = false;
          _reminderRecurrence = TimelineReminderRecurrence.none;
        case PersianDateOnlySelection(:final value):
          _reminderAt = value;
          _reminderAtHasTime = false;
        case PersianDateTimeWithTimeSelection(:final value):
          _reminderAt = value;
          _reminderAtHasTime = true;
      }
    });
  }

  void _clearReminder() {
    setState(() {
      _reminderAt = null;
      _reminderAtHasTime = false;
      _reminderRecurrence = TimelineReminderRecurrence.none;
    });
  }

  String _recurrenceLabel(TimelineReminderRecurrence value) {
    return switch (value) {
      TimelineReminderRecurrence.none => 'بدون تکرار',
      TimelineReminderRecurrence.daily => 'روزانه',
      TimelineReminderRecurrence.weekly => 'هفتگی',
    };
  }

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
      final rawTitle = _titleController.text;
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
          replaceOccurredAt: true,
          occurredAt: _selectedDateTime,
          occurredAtHasTime: _selectedDateTimeHasTime,
          replaceReminderAt: true,
          reminderAt:
              _showFollowUpStatusFields && !_followUpStatus.allowsReminder
                  ? null
                  : _reminderAt,
          reminderAtHasTime: _reminderAtHasTime,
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
          // Planned event time is independent from actual occurrence and reminders.
          // Planned time remains editable independently of status and Actual time.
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
          type: widget.initialType,
          text: _isMedicationScheduleSetup ? 'نوبت مصرف' : rawTitle,
          occurredAt:
              _reminderKind == TimelineReminderKind.medicationConsumption
                  ? null
                  : _selectedDateTime,
          clearOccurredAt:
              _reminderKind == TimelineReminderKind.medicationConsumption ||
                  _selectedDateTime == null,
          reminderAt: _reminderAt,
          reminderAtHasTime: _reminderAtHasTime,
          occurredAtHasTime: _selectedDateTimeHasTime,
          reminderRecurrence:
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

  Widget _buildFields() {
    final plannedAt = widget.existing == null
        ? widget.subject.scheduledAt
        : widget.existing!.scheduledAt;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        if (!widget.medicationConsumptionConfirmation &&
            !_isMedicationScheduleSetup)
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
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                labelText: '$_entryTextLabel (اختیاری)',
                hintText: 'شرح یا جزئیات را بنویسید…',
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        if (_showGenericFollowUpFields) ...[
          const SizedBox(height: 12),
          TimelineDateTimeFieldGroup(
            key: const Key('follow-up-occurrence-fields'),
            title: _occurrenceSectionTitle,
            icon: Icons.event_note_outlined,
            dateKey: const Key('follow-up-date-field'),
            timeKey: const Key('follow-up-time-field'),
            dateTimeKey: const Key('follow-up-date-time-field'),
            dateLabel: _occurredDateLabel,
            dateValue: _selectedDateTime == null
                ? 'بدون تاریخ'
                : widget.dateTimeFormatter.formatDate(_selectedDateTime!),
            timeLabel: _occurredTimeLabel,
            timeValue: _selectedDateTime == null || !_selectedDateTimeHasTime
                ? 'بدون ساعت'
                : widget.dateTimeFormatter.formatTime(_selectedDateTime!),
            dateTimeValue: _selectedDateTime == null
                ? 'بدون تاریخ و ساعت'
                : _selectedDateTimeHasTime
                    ? widget.dateTimeFormatter
                        .formatFullDateTime(_selectedDateTime!)
                    : widget.dateTimeFormatter.formatDate(_selectedDateTime!),
            onPickDate: _pickDate,
            onPickTime: _pickTime,
            onPickDateTime: _pickDateTime,
          ),
        ],
        if (!widget.medicationConsumptionConfirmation &&
            _reminderKind !=
                TimelineReminderKind.medicationConsumptionEvent) ...[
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
          TimelineDateTimeFieldGroup(
            key: const Key('follow-up-occurrence-fields'),
            title: _occurrenceSectionTitle,
            icon: Icons.event_note_outlined,
            dateKey: const Key('follow-up-date-field'),
            timeKey: const Key('follow-up-time-field'),
            dateTimeKey: const Key('follow-up-date-time-field'),
            dateLabel: _occurredDateLabel,
            dateValue: _selectedDateTime == null
                ? 'بدون تاریخ'
                : widget.dateTimeFormatter.formatDate(_selectedDateTime!),
            timeLabel: _occurredTimeLabel,
            timeValue: _selectedDateTime == null
                ? 'بدون ساعت'
                : widget.dateTimeFormatter.formatTime(_selectedDateTime!),
            dateTimeValue: _selectedDateTime == null
                ? 'بدون تاریخ و ساعت'
                : widget.dateTimeFormatter
                    .formatFullDateTime(_selectedDateTime!),
            onPickDate: _pickDate,
            onPickTime: _pickTime,
            onPickDateTime: _pickDateTime,
          ),
        ],
        if (!widget.medicationConsumptionConfirmation &&
            !(widget.existing?.isMedicationConsumptionEvent ?? false)) ...[
          const SizedBox(height: 12),
          TimelineDateTimeFieldGroup(
            key: const Key('follow-up-scheduled-at-fields'),
            title: _reminderKind == TimelineReminderKind.medicationConsumption
                ? 'زمان برنامه‌ریزی‌شده مصرف'
                : 'زمان برنامه‌ریزی‌شده',
            icon: Icons.schedule_outlined,
            dateTimeValue: _scheduledAt == null
                ? _reminderKind == TimelineReminderKind.medicationConsumption
                    ? 'زمان نوبت تعیین نشده است'
                    : 'زمان برنامه‌ریزی‌شده تعیین نشده است'
                : _scheduledAtHasTime
                    ? widget.dateTimeFormatter.formatFullDateTime(_scheduledAt!)
                    : widget.dateTimeFormatter.formatDate(_scheduledAt!),
            summaryKey: const Key('follow-up-scheduled-at-value'),
            dateKey: const Key('follow-up-scheduled-date-field'),
            timeKey: const Key('follow-up-scheduled-time-field'),
            dateTimeKey: const Key('follow-up-scheduled-date-time-field'),
            dateLabel: _reminderKind == TimelineReminderKind.medicationConsumption
                ? 'تاریخ نوبت'
                : 'تاریخ برنامه‌ریزی‌شده',
            dateValue: _scheduledAt == null
                ? 'تعیین نشده'
                : widget.dateTimeFormatter.formatDate(_scheduledAt!),
            timeLabel: _reminderKind == TimelineReminderKind.medicationConsumption
                ? 'ساعت نوبت'
                : 'ساعت برنامه‌ریزی‌شده',
            timeValue: _scheduledAt == null || !_scheduledAtHasTime
                ? 'تعیین نشده'
                : widget.dateTimeFormatter.formatTime(_scheduledAt!),
            onPickDate: _pickScheduledDate,
            onPickTime: _pickScheduledTime,
            onPickDateTime: _pickScheduledDateTime,
          ),
        ],
        const SizedBox(height: 12),
        if (_showFollowUpStatusFields)
          TimelineEditorSection(
            key: const Key('follow-up-status'),
            title: 'وضعیت پیگیری',
            icon: Icons.flag_outlined,
            child: DropdownButtonFormField<TimelineFollowUpStatus>(
              key: const Key('follow-up-status-field'),
              isExpanded: true,
              initialValue: _followUpStatus,
              decoration: const InputDecoration(
                labelText: 'وضعیت',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem<TimelineFollowUpStatus>(
                  value: TimelineFollowUpStatus.open,
                  child: Text('در جریان'),
                ),
                DropdownMenuItem<TimelineFollowUpStatus>(
                  value: TimelineFollowUpStatus.waitingForResponse,
                  child: Text('منتظر پاسخ'),
                ),
                DropdownMenuItem<TimelineFollowUpStatus>(
                  value: TimelineFollowUpStatus.needsRevisit,
                  child: Text('نیازمند پیگیری مجدد'),
                ),
                DropdownMenuItem<TimelineFollowUpStatus>(
                  value: TimelineFollowUpStatus.resolved,
                  child: Text('به نتیجه رسیده'),
                ),
                DropdownMenuItem<TimelineFollowUpStatus>(
                  value: TimelineFollowUpStatus.cancelled,
                  child: Text('لغوشده'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _followUpStatus = value);
              },
            ),
          ),
        if (_showFollowUpStatusFields &&
            _followUpStatus.requiresResponseTarget) ...[
          const SizedBox(height: 8),
          TextField(
            key: const Key('follow-up-response-target'),
            controller: _responseTargetController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'شخص / محیطی که منتظر پاسخ آن هستید',
              hintText: 'نام شخص یا سازمان',
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_showFollowUpStatusFields &&
            _followUpStatus.requiresNextFollowUp) ...[
          const SizedBox(height: 12),
          TimelineDateTimeFieldGroup(
            key: const Key('follow-up-next-follow-up-fields'),
            title: 'زمان پیگیری بعدی',
            icon: Icons.schedule_outlined,
            summaryKey: const Key('follow-up-next-follow-up-value'),
            dateKey: const Key('follow-up-next-follow-up-date-field'),
            timeKey: const Key('follow-up-next-follow-up-time-field'),
            dateTimeKey: const Key('follow-up-next-follow-up-date-time-field'),
            dateTimeValue: _nextFollowUpAt == null
                ? 'تعیین نشده'
                : _nextFollowUpAtHasTime
                    ? widget.dateTimeFormatter
                        .formatFullDateTime(_nextFollowUpAt!)
                    : widget.dateTimeFormatter.formatDate(_nextFollowUpAt!),
            dateLabel: 'تاریخ پیگیری بعدی',
            dateValue: _nextFollowUpAt == null
                ? 'تعیین نشده'
                : widget.dateTimeFormatter.formatDate(_nextFollowUpAt!),
            timeLabel: 'ساعت پیگیری بعدی',
            timeValue: _nextFollowUpAt == null || !_nextFollowUpAtHasTime
                ? 'تعیین نشده'
                : widget.dateTimeFormatter.formatTime(_nextFollowUpAt!),
            onPickDate: _pickNextFollowUpDate,
            onPickTime: _pickNextFollowUpTime,
            onPickDateTime: _pickNextFollowUpDateTime,
            clearKey: const Key('follow-up-next-follow-up-clear'),
            onClear: _nextFollowUpAt == null ? null : _clearNextFollowUp,
          ),
        ],
        if (_reminderKind == TimelineReminderKind.medicationConsumption ||
            (_reminderKind == TimelineReminderKind.general ||
                (_showFollowUpStatusFields &&
                    _followUpStatus.allowsReminder))) ...[
          const SizedBox(height: 12),
          TimelineReminderFieldGroup(
            sectionKey: const Key('follow-up-reminder'),
            valueKey: const Key('follow-up-reminder-value'),
            pickKey: const Key('follow-up-reminder-pick'),
            clearKey: const Key('follow-up-reminder-clear'),
            value: _reminderAt == null
                ? null
                : _reminderAtHasTime
                    ? widget.dateTimeFormatter.formatFullDateTime(_reminderAt!)
                    : widget.dateTimeFormatter.formatDate(_reminderAt!),
            emptyLabel: 'یادآوری تعیین نشده است',
            pickLabel: 'تنظیم یادآور',
            changeLabel: 'تغییر زمان',
            onPick: _pickReminder,
            onClear: _reminderAt == null ? null : _clearReminder,
            recurrenceControl: _reminderAt != null &&
                    _reminderKind != TimelineReminderKind.medicationConsumption
                ? DropdownButtonFormField<TimelineReminderRecurrence>(
                    key: const Key('follow-up-reminder-recurrence'),
                    initialValue: _reminderRecurrence,
                    decoration: const InputDecoration(
                      labelText: 'تکرار یادآور',
                      border: OutlineInputBorder(),
                    ),
                    items: TimelineReminderRecurrence.values
                        .map(
                          (value) =>
                              DropdownMenuItem<TimelineReminderRecurrence>(
                            value: value,
                            child: Text(_recurrenceLabel(value)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _reminderRecurrence = value);
                      }
                    },
                  )
                : null,
          ),
        ],
      ],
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
                child: Text(_saving ? 'در حال ذخیره…' : 'ذخیره'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSheetHeader() {
    return YadNegarFormHeader(
      title: widget.medicationConsumptionConfirmation
          ? 'ثبت مصرف دارو'
          : _isMedicationScheduleSetup
              ? 'تنظیم نوبت اول دارو'
              : _isEditing
                  ? 'ویرایش $_entryLabel'
                  : 'ثبت $_entryLabel',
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
        title: Text(widget.medicationConsumptionConfirmation
            ? 'ثبت مصرف دارو'
            : _isMedicationScheduleSetup
                ? 'تنظیم نوبت اول دارو'
                : _isEditing
                    ? 'ویرایش $_entryLabel'
                    : 'ثبت $_entryLabel'),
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
