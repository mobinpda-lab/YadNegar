import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/presentation/category_selection_field.dart';
import 'package:yadnegar/features/timeline/presentation/tag_selection_field.dart';
import 'package:yadnegar/features/timeline/presentation/project_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_editor_fields.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_item_type_presentation.dart';

class TrackedSubjectEditScreen extends StatefulWidget {
  const TrackedSubjectEditScreen({
    super.key,
    required this.subject,
    required this.editTimelineItem,
    this.manageTaxonomy,
    this.initialReminderAt,
    this.useInitialReminderAt = false,
  });

  final TimelineItem subject;
  final EditTimelineItem editTimelineItem;
  final ManageTaxonomy? manageTaxonomy;
  final DateTime? initialReminderAt;
  final bool useInitialReminderAt;

  @override
  State<TrackedSubjectEditScreen> createState() =>
      _TrackedSubjectEditScreenState();
}

class _TrackedSubjectEditScreenState extends State<TrackedSubjectEditScreen> {
  static const _formatter = PersianDateTimeFormatter();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late String? _projectId;
  late String? _categoryId;
  late List<String> _tagIds;
  late DateTime? _nextActionAt;
  late bool _nextActionAtHasTime;
  late DateTime? _reminderAt;
  late bool _reminderAtHasTime;
  late TimelineReminderRecurrence _reminderRecurrence;
  late TrackedSubjectType _subjectType;
  DateTime? _occurredAt;
  late bool _occurredAtHasTime;
  late final TextEditingController _medicationNameController;
  late final TextEditingController _medicationAmountController;
  late final TextEditingController _medicationCustomUnitController;
  late String _medicationUnitSelection;
  late bool _useCustomMedicationUnit;
  late MedicationScheduleMode _medicationScheduleMode;
  late int? _medicationIntervalHours;
  late List<int> _medicationDailyTimesMinutes;
  bool _saving = false;
  bool _syncingMedicationNames = false;

  static const _medicationUnits = <String>[
    'عدد',
    'قرص',
    'میلی‌لیتر',
    'قاشق غذاخوری',
    'قاشق چای‌خوری',
  ];

  String get _editTitle => switch (_subjectType) {
        TrackedSubjectType.contact => 'ویرایش تماس',
        TrackedSubjectType.eventMeeting => 'ویرایش رویداد',
        TrackedSubjectType.note => 'ویرایش یادداشت',
        TrackedSubjectType.reminder => 'ویرایش یادآور',
        TrackedSubjectType.medicationReminder => 'ویرایش دارو',
        TrackedSubjectType.idea => 'ویرایش ایده',
        TrackedSubjectType.followUp => 'ویرایش موضوع',
      };

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.subject.text);
    _descriptionController = TextEditingController(
      text: widget.subject.description ?? '',
    );
    _projectId = widget.subject.projectId;
    _categoryId = widget.subject.categoryId;
    _tagIds = List<String>.of(widget.subject.tagIds);
    _nextActionAt = widget.subject.nextActionAt;
    _nextActionAtHasTime = widget.subject.nextActionAtHasTime;
    _reminderAt = widget.useInitialReminderAt
        ? widget.initialReminderAt
        : widget.subject.reminderAt;
    _reminderAtHasTime =
        widget.useInitialReminderAt ? true : widget.subject.reminderAtHasTime;
    _reminderRecurrence = widget.useInitialReminderAt
        ? TimelineReminderRecurrence.none
        : widget.subject.reminderRecurrence;
    _subjectType =
        widget.subject.rootSubjectType ?? TrackedSubjectType.followUp;
    _occurredAt = widget.subject.occurredAt;
    _occurredAtHasTime = widget.subject.occurredAtHasTime;
    _medicationNameController =
        TextEditingController(text: widget.subject.medicationName ?? '');
    if (_subjectType == TrackedSubjectType.medicationReminder) {
      final medicationName = _medicationNameController.text.trim();
      if (medicationName.isNotEmpty) {
        _titleController.text = medicationName;
      } else {
        _medicationNameController.text = _titleController.text;
      }
    }
    _titleController.addListener(_syncMedicationNameFromTitle);
    _medicationNameController.addListener(_syncTitleFromMedicationName);
    _medicationAmountController = TextEditingController(
        text: widget.subject.medicationAmount?.toString() ?? '');
    final storedUnit = widget.subject.medicationUnit ?? '';
    _useCustomMedicationUnit =
        storedUnit.isNotEmpty && !_medicationUnits.contains(storedUnit);
    _medicationUnitSelection = _useCustomMedicationUnit
        ? 'custom'
        : storedUnit.isEmpty
            ? 'قرص'
            : storedUnit;
    _medicationCustomUnitController =
        TextEditingController(text: _useCustomMedicationUnit ? storedUnit : '');
    final storedScheduleMode = widget.subject.medicationScheduleMode ??
        (widget.subject.medicationDailyTimesMinutes.isNotEmpty
            ? MedicationScheduleMode.dailyTimes
            : MedicationScheduleMode.fixedFromFirstConsumption);
    _medicationScheduleMode =
        storedScheduleMode == MedicationScheduleMode.fixedInterval
            ? MedicationScheduleMode.floatingFromLastConsumption
            : storedScheduleMode;
    final intervalHours = widget.subject.medicationInterval?.inHours;
    _medicationIntervalHours =
        intervalHours == null || intervalHours <= 0 ? 8 : intervalHours;
    _medicationDailyTimesMinutes =
        List<int>.of(widget.subject.medicationDailyTimesMinutes)..sort();
  }

  void _syncMedicationNameFromTitle() {
    if (_subjectType != TrackedSubjectType.medicationReminder ||
        _syncingMedicationNames) {
      return;
    }
    _syncingMedicationNames = true;
    _medicationNameController.value = _medicationNameController.value.copyWith(
      text: _titleController.text,
      selection: TextSelection.collapsed(offset: _titleController.text.length),
      composing: TextRange.empty,
    );
    _syncingMedicationNames = false;
  }

  void _syncTitleFromMedicationName() {
    if (_subjectType != TrackedSubjectType.medicationReminder ||
        _syncingMedicationNames) {
      return;
    }
    _syncingMedicationNames = true;
    _titleController.value = _titleController.value.copyWith(
      text: _medicationNameController.text,
      selection: TextSelection.collapsed(
          offset: _medicationNameController.text.length),
      composing: TextRange.empty,
    );
    _syncingMedicationNames = false;
  }

  void _selectSubjectType(TrackedSubjectType? value) {
    if (value == null) return;
    setState(() {
      _subjectType = value;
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

  @override
  void dispose() {
    _titleController.removeListener(_syncMedicationNameFromTitle);
    _medicationNameController.removeListener(_syncTitleFromMedicationName);
    _titleController.dispose();
    _descriptionController.dispose();
    _medicationNameController.dispose();
    _medicationAmountController.dispose();
    _medicationCustomUnitController.dispose();
    super.dispose();
  }

  Future<void> _pickNextActionDate() async {
    final current = _nextActionAt;
    final result = await pickPersianTimelineDateSelection(
      context,
      current ?? DateTime.now(),
      preserveTime: current != null && _nextActionAtHasTime,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    setState(() {
      switch (result) {
        case PersianDateTimeCancelled():
          break;
        case PersianDateTimeCleared():
          _nextActionAt = null;
          _nextActionAtHasTime = false;
          break;
        case PersianDateOnlySelection(:final value):
          _nextActionAt = value;
          _nextActionAtHasTime = false;
          break;
        case PersianDateTimeWithTimeSelection(:final value):
          _nextActionAt = value;
          _nextActionAtHasTime = true;
          break;
      }
    });
  }

  Future<void> _pickNextActionTime() async {
    // Keep the date as a local draft until the time picker is confirmed.
    // Cancelling the second dialog must not persist the date selected in the
    // first dialog as a partial edit.
    DateTime? draft = _nextActionAt;
    if (draft == null) {
      final date = await showYadNegarPersianDatePicker(
        context: context,
        initialDate: DateTime.now(),
      );
      if (date == null || !mounted) return;
      draft = DateTime(date.year, date.month, date.day);
    }

    var selectedWithoutTime = false;
    final selected = await showYadNegarPersianTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(draft),
      onWithoutTime: () => selectedWithoutTime = true,
    );
    if (!mounted) return;
    if (selectedWithoutTime) {
      setState(() {
        _nextActionAt = DateTime(draft!.year, draft.month, draft.day);
        _nextActionAtHasTime = false;
      });
      return;
    }
    if (selected == null) return;
    setState(() {
      _nextActionAt = DateTime(
        draft!.year,
        draft.month,
        draft.day,
        selected.hour,
        selected.minute,
      );
      _nextActionAtHasTime = true;
    });
  }

  Future<void> _pickReminder() async {
    final selection = await pickPersianFutureReminderDateTimeSelection(
      context,
      _reminderAt ?? DateTime.now().add(const Duration(hours: 1)),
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

  List<int> get _medicationIntervalOptions {
    final options = List<int>.generate(168, (index) => index + 1);
    final current = _medicationIntervalHours;
    if (current != null && !options.contains(current)) options.add(current);
    options.sort();
    return options;
  }

  Future<void> _pickOccurredAtDateTime() async {
    final result = await pickPersianTimelineDateTimeSelection(
      context,
      _occurredAt ?? DateTime.now(),
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    setState(() {
      switch (result) {
        case PersianDateTimeCleared():
          _occurredAt = null;
          _occurredAtHasTime = false;
          break;
        case PersianDateOnlySelection(:final value):
          _occurredAt = value;
          _occurredAtHasTime = false;
          break;
        case PersianDateTimeWithTimeSelection(:final value):
          _occurredAt = value;
          _occurredAtHasTime = true;
          break;
        case PersianDateTimeCancelled():
          break;
      }
    });
  }

  Future<void> _pickNextActionDateTime() async {
    final result = await pickPersianTimelineDateTimeSelection(
      context,
      _nextActionAt ?? DateTime.now(),
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    setState(() {
      switch (result) {
        case PersianDateTimeCleared():
          _nextActionAt = null;
          _nextActionAtHasTime = false;
          break;
        case PersianDateOnlySelection(:final value):
          _nextActionAt = value;
          _nextActionAtHasTime = false;
          break;
        case PersianDateTimeWithTimeSelection(:final value):
          _nextActionAt = value;
          _nextActionAtHasTime = true;
          break;
        case PersianDateTimeCancelled():
          break;
      }
    });
  }

  Future<void> _pickOccurredAtDate() async {
    final current = _occurredAt;
    final result = await pickPersianTimelineDateSelection(
      context,
      current ?? DateTime.now(),
      preserveTime: current != null && _occurredAtHasTime,
    );
    if (!mounted || result is PersianDateTimeCancelled) return;
    setState(() {
      switch (result) {
        case PersianDateTimeCancelled():
          break;
        case PersianDateTimeCleared():
          _occurredAt = null;
          _occurredAtHasTime = false;
          break;
        case PersianDateOnlySelection(:final value):
          _occurredAt = value;
          _occurredAtHasTime = false;
          break;
        case PersianDateTimeWithTimeSelection(:final value):
          _occurredAt = value;
          _occurredAtHasTime = true;
          break;
      }
    });
  }

  Future<void> _pickOccurredAtTime() async {
    // Date and time form one user operation when no date exists. Do not
    // commit the first dialog's date unless the time picker is confirmed.
    DateTime? draft = _occurredAt;
    if (draft == null) {
      final date = await showYadNegarPersianDatePicker(
        context: context,
        initialDate: DateTime.now(),
      );
      if (date == null || !mounted) return;
      draft = DateTime(date.year, date.month, date.day);
    }

    var selectedWithoutTime = false;
    final selected = await showYadNegarPersianTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(draft),
      onWithoutTime: () => selectedWithoutTime = true,
    );
    if (!mounted) return;
    if (selectedWithoutTime) {
      setState(() {
        _occurredAt = DateTime(draft!.year, draft.month, draft.day);
        _occurredAtHasTime = false;
      });
      return;
    }
    if (selected == null) return;
    setState(() {
      _occurredAt = DateTime(
        draft!.year,
        draft.month,
        draft.day,
        selected.hour,
        selected.minute,
      );
      _occurredAtHasTime = true;
    });
  }

  String _formatDailyMinute(int minute) => _formatter.formatMinuteOfDay(minute);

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

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final updated = await widget.editTimelineItem.update(
        id: widget.subject.id,
        text: title,
        subjectType: _subjectType,
        replaceOccurredAt: _subjectType == TrackedSubjectType.contact ||
            _subjectType == TrackedSubjectType.eventMeeting,
        occurredAt: _occurredAt,
        occurredAtHasTime: _occurredAtHasTime,
        replaceMedication:
            _subjectType == TrackedSubjectType.medicationReminder,
        reminderKind: TimelineReminderKind.medicationConsumption,
        medicationName: _medicationNameController.text.trim(),
        medicationAmount:
            parseMedicationAmount(_medicationAmountController.text),
        medicationUnit: _useCustomMedicationUnit
            ? _medicationCustomUnitController.text.trim()
            : _medicationUnitSelection,
        medicationInterval: _medicationIntervalHours == null
            ? null
            : Duration(hours: _medicationIntervalHours!),
        medicationScheduleMode: _medicationScheduleMode,
        medicationDailyTimesMinutes: _medicationDailyTimesMinutes,
        scheduledAt: widget.subject.scheduledAt,
        actualTakenAt: widget.subject.actualTakenAt,
        replaceDescription: true,
        description: _descriptionController.text,
        replaceProjectId: ProjectScope.maybeOf(context) != null,
        projectId: _projectId,
        replaceCategoryId: widget.manageTaxonomy != null,
        categoryId: _categoryId,
        replaceTagIds: widget.manageTaxonomy != null,
        tagIds: _tagIds,
        replaceNextActionAt: true,
        nextActionAt: _nextActionAt,
        nextActionAtHasTime: _nextActionAtHasTime,
        replaceReminderAt: true,
        reminderAtHasTime: _reminderAtHasTime,
        reminderAt: _subjectType == TrackedSubjectType.note ||
                _subjectType == TrackedSubjectType.idea
            ? null
            : _reminderAt,
        replaceReminderRecurrence: true,
        reminderRecurrence:
            _subjectType == TrackedSubjectType.medicationReminder
                ? TimelineReminderRecurrence.none
                : _reminderRecurrence,
      );
      if (mounted) Navigator.of(context).pop(updated);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ویرایش موضوع انجام نشد.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectScope = ProjectScope.maybeOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(_editTitle)),
      body: SafeArea(
        child: ListView(
          key: const Key('tracked-subject-edit-scroll'),
          padding: const EdgeInsets.all(16),
          children: [
            TimelineEditorSection(
              key: const Key('tracked-subject-edit-identity-section'),
              title: 'مشخصات موضوع',
              icon: Icons.subject_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const Key('tracked-subject-edit-title'),
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'عنوان موضوع',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<TrackedSubjectType>(
                    key: const Key('tracked-subject-edit-type'),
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
                    onChanged: _selectSubjectType,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            if (_subjectType == TrackedSubjectType.medicationReminder) ...[
              const SizedBox(height: 16),
              TimelineEditorSection(
                key: const Key('tracked-subject-edit-medication'),
                title: 'اطلاعات دارو',
                icon: Icons.medication_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('tracked-subject-edit-medication-name'),
                      controller: _medicationNameController,
                      decoration: const InputDecoration(
                          labelText: 'نام دارو', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const Key('tracked-subject-edit-medication-amount'),
                      controller: _medicationAmountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                          labelText: 'مقدار مصرف',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      key: const Key('tracked-subject-edit-medication-unit'),
                      initialValue: _useCustomMedicationUnit
                          ? 'custom'
                          : _medicationUnitSelection,
                      isExpanded: true,
                      decoration: const InputDecoration(
                          labelText: 'واحد مقدار',
                          border: OutlineInputBorder()),
                      items: [
                        ..._medicationUnits.map((unit) => DropdownMenuItem(
                            value: unit,
                            child: Text(unit,
                                maxLines: 1, overflow: TextOverflow.ellipsis))),
                        const DropdownMenuItem(
                            value: 'custom',
                            child: Text('واحد دیگر / ورود دستی',
                                maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _useCustomMedicationUnit = value == 'custom';
                          if (!_useCustomMedicationUnit) {
                            _medicationUnitSelection = value;
                          }
                        });
                      },
                    ),
                    if (_useCustomMedicationUnit) ...[
                      const SizedBox(height: 10),
                      TextField(
                        key: const Key(
                            'tracked-subject-edit-medication-custom-unit'),
                        controller: _medicationCustomUnitController,
                        decoration: const InputDecoration(
                            labelText: 'واحد دلخواه',
                            border: OutlineInputBorder()),
                      ),
                    ],
                    const SizedBox(height: 12),
                    DropdownButtonFormField<MedicationScheduleMode>(
                      key: const Key(
                          'tracked-subject-edit-medication-schedule-mode'),
                      initialValue: _medicationScheduleMode,
                      isExpanded: true,
                      decoration: const InputDecoration(
                          labelText: 'روش برنامه‌ریزی مصرف',
                          border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(
                            value: MedicationScheduleMode
                                .fixedFromFirstConsumption,
                            child: Text('فاصله ثابت از اولین مصرف واقعی',
                                maxLines: 1, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(
                            value: MedicationScheduleMode
                                .floatingFromLastConsumption,
                            child: Text('فاصله شناور از آخرین مصرف واقعی',
                                maxLines: 1, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(
                            value: MedicationScheduleMode.dailyTimes,
                            child: Text('ساعت‌های مشخص روزانه',
                                maxLines: 1, overflow: TextOverflow.ellipsis)),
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
                      DropdownButtonFormField<int>(
                        key: const Key(
                            'tracked-subject-edit-medication-interval'),
                        initialValue: _medicationIntervalHours,
                        isExpanded: true,
                        decoration: const InputDecoration(
                            labelText: 'فاصله مصرف',
                            border: OutlineInputBorder()),
                        items: _medicationIntervalOptions
                            .map((hours) => DropdownMenuItem(
                                value: hours, child: Text('$hours ساعت')))
                            .toList(growable: false),
                        onChanged: (value) =>
                            setState(() => _medicationIntervalHours = value),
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
                          ..._medicationDailyTimesMinutes
                              .map((minute) => InputChip(
                                    key: Key('medication-daily-time-$minute'),
                                    label: Text(_formatDailyMinute(minute)),
                                    onDeleted: () => setState(() =>
                                        _medicationDailyTimesMinutes
                                            .remove(minute)),
                                  )),
                          ActionChip(
                            key: const Key(
                                'tracked-subject-edit-medication-add-time'),
                            avatar: const Icon(Icons.add, size: 18),
                            label: const Text('افزودن ساعت'),
                            onPressed: _addMedicationDailyTime,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            TimelineEditorSection(
              key: const Key('tracked-subject-edit-description-section'),
              title: 'شرح موضوع',
              icon: Icons.notes_outlined,
              child: TextField(
                key: const Key('tracked-subject-edit-description'),
                controller: _descriptionController,
                minLines: 3,
                maxLines: 6,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: 'شرح یا خلاصه کار (اختیاری)',
                  hintText: 'جزئیات مهم، زمینه یا نتیجه مورد انتظار',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            if (_subjectType == TrackedSubjectType.contact ||
                _subjectType == TrackedSubjectType.eventMeeting) ...[
              const SizedBox(height: 16),
              TimelineDateTimeFieldGroup(
                key: const Key('tracked-subject-edit-occurrence-input'),
                title: 'زمان تماس / رویداد',
                icon: Icons.event_outlined,
                dateTimeValue: _occurredAt == null
                    ? 'بدون تاریخ و ساعت'
                    : _occurredAtHasTime
                        ? _formatter.formatFullDateTime(_occurredAt!)
                        : _formatter.formatDate(_occurredAt!),
                summaryKey: const Key('tracked-subject-edit-occurrence-value'),
                onPickDateTime: _pickOccurredAtDateTime,
                dateTimeKey:
                    const Key('tracked-subject-edit-occurrence-date-time'),
                dateKey: const Key('tracked-subject-edit-occurrence-date'),
                timeKey: const Key('tracked-subject-edit-occurrence-time'),
                dateLabel: 'تاریخ',
                dateValue: _occurredAt == null
                    ? 'بدون تاریخ'
                    : _formatter.formatDate(_occurredAt!),
                timeLabel: 'ساعت',
                timeValue: _occurredAt == null || !_occurredAtHasTime
                    ? 'بدون ساعت'
                    : _formatter.formatTime(_occurredAt!),
                onPickDate: _pickOccurredAtDate,
                onPickTime: _pickOccurredAtTime,
              ),
            ],
            if (widget.manageTaxonomy != null) ...[
              const SizedBox(height: 16),
              CategorySelectionField(
                key: const Key('tracked-subject-edit-category-field'),
                manageTaxonomy: widget.manageTaxonomy!,
                value: _categoryId,
                onChanged: (value) => setState(() => _categoryId = value),
              ),
            ],
            if (widget.manageTaxonomy != null) ...[
              const SizedBox(height: 12),
              TagSelectionField(
                key: const Key('tracked-subject-edit-tags'),
                manageTaxonomy: widget.manageTaxonomy!,
                selectedIds: _tagIds,
                onChanged: (value) => setState(() => _tagIds = value),
              ),
            ],
            if (_subjectType == TrackedSubjectType.followUp) ...[
              const SizedBox(height: 16),
              TimelineDateTimeFieldGroup(
                key: const Key('tracked-subject-edit-next-action'),
                title: 'اقدام بعدی',
                icon: Icons.flag_outlined,
                dateTimeValue: _nextActionAt == null
                    ? 'بدون تاریخ و ساعت'
                    : _nextActionAtHasTime
                        ? _formatter.formatFullDateTime(_nextActionAt!)
                        : _formatter.formatDate(_nextActionAt!),
                summaryKey: const Key('tracked-subject-edit-next-action-value'),
                onPickDateTime: _pickNextActionDateTime,
                dateTimeKey:
                    const Key('tracked-subject-edit-next-action-date-time'),
                dateKey: const Key('tracked-subject-edit-next-action-date'),
                timeKey: const Key('tracked-subject-edit-next-action-time'),
                dateLabel: 'تاریخ',
                dateValue: _nextActionAt == null
                    ? 'بدون تاریخ'
                    : _formatter.formatDate(_nextActionAt!),
                timeLabel: 'ساعت',
                timeValue: _nextActionAt == null || !_nextActionAtHasTime
                    ? 'بدون ساعت'
                    : _formatter.formatTime(_nextActionAt!),
                onPickDate: _pickNextActionDate,
                onPickTime: _pickNextActionTime,
              ),
            ],
            if (_subjectType == TrackedSubjectType.followUp ||
                _subjectType == TrackedSubjectType.reminder ||
                _subjectType == TrackedSubjectType.medicationReminder ||
                _subjectType == TrackedSubjectType.contact ||
                _subjectType == TrackedSubjectType.eventMeeting) ...[
              const SizedBox(height: 16),
              TimelineReminderFieldGroup(
                sectionKey: const Key('tracked-subject-edit-reminder'),
                valueKey: const Key('tracked-subject-edit-reminder-value'),
                pickKey: const Key('tracked-subject-edit-reminder-pick'),
                clearKey: const Key('tracked-subject-edit-reminder-clear'),
                value: _reminderAt == null
                    ? null
                    : _reminderAtHasTime
                        ? _formatter.formatFullDateTime(_reminderAt!)
                        : _formatter.formatDate(_reminderAt!),
                emptyLabel: 'یادآوری تعیین نشده است',
                pickLabel: 'تنظیم یادآور',
                changeLabel: 'تغییر زمان',
                onPick: _pickReminder,
                onClear: _reminderAt == null ? null : _clearReminder,
                recurrenceControl: _reminderAt != null &&
                        _subjectType != TrackedSubjectType.medicationReminder
                    ? DropdownButtonFormField<TimelineReminderRecurrence>(
                        key: const Key(
                            'tracked-subject-edit-reminder-recurrence'),
                        isExpanded: true,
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
            if (projectScope != null) ...[
              const SizedBox(height: 16),
              FutureBuilder<List<YadNegarProject>>(
                future: projectScope.manageProjects.list(),
                builder: (context, snapshot) {
                  final projects = snapshot.data ?? const <YadNegarProject>[];
                  final validProjectId = projects.any((p) => p.id == _projectId)
                      ? _projectId
                      : null;
                  return DropdownButtonFormField<String?>(
                    key: const Key('tracked-subject-edit-project'),
                    isExpanded: true,
                    initialValue: validProjectId,
                    decoration: const InputDecoration(
                      labelText: 'پروژه',
                      helperText: 'پروژه با تگ متفاوت است',
                      border: OutlineInputBorder(),
                    ),
                    items: <DropdownMenuItem<String?>>[
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('بدون پروژه'),
                      ),
                      ...projects.map(
                        (project) => DropdownMenuItem<String?>(
                          value: project.id,
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Color(project.colorValue),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  project.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    onChanged: snapshot.hasData
                        ? (value) => setState(() => _projectId = value)
                        : null,
                  );
                },
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('tracked-subject-edit-confirm'),
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'در حال ذخیره…' : 'ذخیره'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
