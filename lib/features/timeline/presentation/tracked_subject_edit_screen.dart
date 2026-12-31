import 'package:flutter/material.dart';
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
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_item_type_presentation.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_reminder_recurrence_action_row.dart';

typedef TrackedSubjectEditClock = DateTime Function();

class TrackedSubjectEditScreen extends StatefulWidget {
  const TrackedSubjectEditScreen({
    super.key,
    required this.subject,
    required this.editTimelineItem,
    this.manageTaxonomy,
    this.initialReminderAt,
    this.useInitialReminderAt = false,
    this.clock = DateTime.now,
  });

  final TimelineItem subject;
  final EditTimelineItem editTimelineItem;
  final ManageTaxonomy? manageTaxonomy;
  final DateTime? initialReminderAt;
  final bool useInitialReminderAt;
  final TrackedSubjectEditClock clock;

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

    // The title is rendered by a Grouped Action Row rather than a TextField.
    // Updating its controller does not rebuild that row, so refresh the
    // presentation when the medication-name field changes.
    if (mounted) {
      setState(() {});
    }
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

  Future<void> _pickReminder() async {
    final selection = await pickPersianFutureReminderDateTimeSelection(
      context,
      _reminderAt ?? widget.clock().add(const Duration(hours: 1)),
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

  List<YadNegarActionPreset<DateTime>> _actionDateTimePresets(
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

  List<YadNegarActionPreset<DateTime>> _reminderDateTimePresets(
    BuildContext context,
  ) {
    final contextual = buildYadNegarReminderDateTimePresets(
      now: widget.clock(),
      plannedAt: _occurredAt,
      plannedAtHasTime: _occurredAtHasTime,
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
      _occurredAt ?? widget.clock(),
      includeQuickPresets: false,
      clock: widget.clock,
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
      _nextActionAt ?? widget.clock(),
      includeQuickPresets: false,
      clock: widget.clock,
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

  String _formatDailyMinute(int minute) => _formatter.formatMinuteOfDay(minute);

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

  Future<String?> _editTextValue({
    required String title,
    required String initialValue,
    required Key fieldKey,
    bool multiline = false,
    TextInputType? keyboardType,
  }) async {
    var editedValue = initialValue;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          key: fieldKey,
          initialValue: initialValue,
          autofocus: true,
          minLines: multiline ? 3 : 1,
          maxLines: multiline ? 6 : 1,
          keyboardType: keyboardType,
          textInputAction:
              multiline ? TextInputAction.newline : TextInputAction.done,
          onChanged: (value) => editedValue = value,
          decoration: InputDecoration(
            hintText: title,
            border: const OutlineInputBorder(),
            alignLabelWithHint: multiline,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('لغو'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(editedValue.trim()),
            child: const Text('تأیید'),
          ),
        ],
      ),
    );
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
            YadNegarGroupedActionList(
              key: const Key('tracked-subject-edit-identity-section'),
              groups: [
                YadNegarActionGroup(
                  title: 'مشخصات موضوع',
                  icon: Icons.subject_outlined,
                  rows: [
                    YadNegarActionRow<String>(
                      id: 'tracked-subject-edit-title',
                      menuKey: const Key('tracked-subject-edit-title'),
                      valueKey: const Key('tracked-subject-edit-title-value'),
                      title: 'عنوان موضوع',
                      icon: Icons.title_outlined,
                      emptyLabel: 'افزودن عنوان موضوع',
                      value: _titleController.text.trim().isEmpty
                          ? null
                          : _titleController.text.trim(),
                      presets: const <YadNegarActionPreset<String>>[],
                      onPresetSelected: (_) {},
                      onCustomSelected: () async {
                        final value = await _editTextValue(
                          title: 'عنوان موضوع',
                          initialValue: _titleController.text,
                          fieldKey: const Key(
                              'tracked-subject-edit-title-dialog-input'),
                        );
                        if (value == null || !mounted) return;
                        setState(() => _titleController.text = value);
                      },
                    ),
                    YadNegarActionRow<TrackedSubjectType>(
                      id: 'tracked-subject-edit-type',
                      menuKey: const Key('tracked-subject-edit-type'),
                      valueKey: const Key('tracked-subject-edit-type-value'),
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
                      onPresetSelected: _selectSubjectType,
                      includeCustomAction: false,
                    ),
                  ],
                ),
              ],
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
                    YadNegarGroupedActionList(
                      key: const Key('tracked-subject-edit-medication-details'),
                      groups: [
                        YadNegarActionGroup(
                          title: 'مشخصات دارو',
                          icon: Icons.medication_outlined,
                          rows: [
                            YadNegarActionRow<String>(
                              id: 'tracked-subject-edit-medication-name',
                              menuKey: const Key(
                                'tracked-subject-edit-medication-name-menu-button',
                              ),
                              valueKey: const Key(
                                'tracked-subject-edit-medication-name-value',
                              ),
                              title: 'نام دارو',
                              icon: Icons.medication_outlined,
                              emptyLabel: 'افزودن نام دارو',
                              value:
                                  _medicationNameController.text.trim().isEmpty
                                      ? null
                                      : _medicationNameController.text.trim(),
                              presets: const <YadNegarActionPreset<String>>[],
                              onPresetSelected: (_) {},
                              onCustomSelected: () async {
                                final value = await _editTextValue(
                                  title: 'نام دارو',
                                  initialValue: _medicationNameController.text,
                                  fieldKey: const Key(
                                    'tracked-subject-edit-medication-name',
                                  ),
                                );
                                if (value == null || !mounted) return;
                                setState(() =>
                                    _medicationNameController.text = value);
                              },
                              customLabel: 'ویرایش نام دارو',
                              onClear: _medicationNameController.text
                                      .trim()
                                      .isEmpty
                                  ? null
                                  : () => setState(
                                        () => _medicationNameController.clear(),
                                      ),
                            ),
                            YadNegarActionRow<String>(
                              id: 'tracked-subject-edit-medication-amount',
                              menuKey: const Key(
                                'tracked-subject-edit-medication-amount-menu-button',
                              ),
                              valueKey: const Key(
                                'tracked-subject-edit-medication-amount-value',
                              ),
                              title: 'مقدار مصرف',
                              icon: Icons.scale_outlined,
                              emptyLabel: 'افزودن مقدار مصرف',
                              value: _medicationAmountController.text
                                      .trim()
                                      .isEmpty
                                  ? null
                                  : _medicationAmountController.text.trim(),
                              presets: const <YadNegarActionPreset<String>>[],
                              onPresetSelected: (_) {},
                              onCustomSelected: () async {
                                final value = await _editTextValue(
                                  title: 'مقدار مصرف',
                                  initialValue:
                                      _medicationAmountController.text,
                                  fieldKey: const Key(
                                    'tracked-subject-edit-medication-amount',
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                );
                                if (value == null || !mounted) return;
                                setState(() =>
                                    _medicationAmountController.text = value);
                              },
                              customLabel: 'ویرایش مقدار مصرف',
                              onClear: _medicationAmountController.text
                                      .trim()
                                      .isEmpty
                                  ? null
                                  : () => setState(
                                        () =>
                                            _medicationAmountController.clear(),
                                      ),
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
                              id: 'tracked-subject-edit-medication-unit',
                              menuKey: const Key(
                                  'tracked-subject-edit-medication-unit'),
                              valueKey: const Key(
                                  'tracked-subject-edit-medication-unit-value'),
                              title: 'واحد مقدار',
                              icon: Icons.straighten_outlined,
                              emptyLabel: 'انتخاب واحد مقدار',
                              value: _useCustomMedicationUnit
                                  ? 'واحد دلخواه'
                                  : _medicationUnitSelection,
                              presets: [
                                ..._medicationUnits.map(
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
                                _useCustomMedicationUnit = value == 'custom';
                                if (!_useCustomMedicationUnit) {
                                  _medicationUnitSelection = value;
                                }
                              }),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (_useCustomMedicationUnit) ...[
                      const SizedBox(height: 10),
                      YadNegarGroupedActionList(
                        groups: [
                          YadNegarActionGroup(
                            title: 'واحد دلخواه',
                            icon: Icons.edit_outlined,
                            rows: [
                              YadNegarActionRow<String>(
                                id: 'tracked-subject-edit-medication-custom-unit',
                                menuKey: const Key(
                                  'tracked-subject-edit-medication-custom-unit-menu-button',
                                ),
                                valueKey: const Key(
                                  'tracked-subject-edit-medication-custom-unit-value',
                                ),
                                title: 'واحد دلخواه',
                                icon: Icons.edit_outlined,
                                emptyLabel: 'ورود واحد دلخواه',
                                value: _medicationCustomUnitController.text
                                        .trim()
                                        .isEmpty
                                    ? null
                                    : _medicationCustomUnitController.text
                                        .trim(),
                                presets: const <YadNegarActionPreset<String>>[],
                                onPresetSelected: (_) {},
                                onCustomSelected: () async {
                                  final value = await _editTextValue(
                                    title: 'واحد دلخواه',
                                    initialValue:
                                        _medicationCustomUnitController.text,
                                    fieldKey: const Key(
                                      'tracked-subject-edit-medication-custom-unit',
                                    ),
                                  );
                                  if (value == null || !mounted) return;
                                  setState(
                                    () => _medicationCustomUnitController.text =
                                        value,
                                  );
                                },
                                customLabel: 'ویرایش واحد دلخواه',
                                onClear: _medicationCustomUnitController.text
                                        .trim()
                                        .isEmpty
                                    ? null
                                    : () => setState(
                                          () => _medicationCustomUnitController
                                              .clear(),
                                        ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    YadNegarGroupedActionList(
                      groups: [
                        YadNegarActionGroup(
                          title: 'روش برنامه‌ریزی مصرف',
                          icon: Icons.schedule_outlined,
                          rows: [
                            YadNegarActionRow<MedicationScheduleMode>(
                              id: 'tracked-subject-edit-medication-schedule-mode',
                              menuKey: const Key(
                                  'tracked-subject-edit-medication-schedule-mode'),
                              valueKey: const Key(
                                  'tracked-subject-edit-medication-schedule-mode-value'),
                              title: 'روش برنامه‌ریزی مصرف',
                              icon: Icons.schedule_outlined,
                              emptyLabel: 'انتخاب روش برنامه‌ریزی',
                              value: switch (_medicationScheduleMode) {
                                MedicationScheduleMode
                                      .fixedFromFirstConsumption =>
                                  'فاصله ثابت از اولین مصرف واقعی',
                                MedicationScheduleMode.fixedInterval ||
                                MedicationScheduleMode
                                      .floatingFromLastConsumption =>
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
                              onPresetSelected: (value) => setState(
                                  () => _medicationScheduleMode = value),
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
                              YadNegarActionRow<int>(
                                id: 'tracked-subject-edit-medication-interval',
                                menuKey: const Key(
                                    'tracked-subject-edit-medication-interval'),
                                valueKey: const Key(
                                    'tracked-subject-edit-medication-interval-value'),
                                title: 'فاصله مصرف',
                                icon: Icons.schedule_outlined,
                                emptyLabel: 'انتخاب فاصله مصرف',
                                value: _medicationIntervalHours == null
                                    ? null
                                    : '$_medicationIntervalHours ساعت',
                                presets: _medicationIntervalOptions
                                    .map(
                                      (hours) => YadNegarActionPreset<int>(
                                        id: hours.toString(),
                                        label: '$hours ساعت',
                                        value: hours,
                                      ),
                                    )
                                    .toList(growable: false),
                                includeCustomAction: false,
                                onPresetSelected: (value) => setState(
                                    () => _medicationIntervalHours = value),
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
            YadNegarGroupedActionList(
              key: const Key('tracked-subject-edit-description-section'),
              groups: [
                YadNegarActionGroup(
                  title: 'اطلاعات تکمیلی',
                  icon: Icons.notes_outlined,
                  rows: [
                    YadNegarActionRow<String>(
                      id: 'tracked-subject-edit-description',
                      menuKey: const Key('tracked-subject-edit-description'),
                      valueKey:
                          const Key('tracked-subject-edit-description-value'),
                      title: 'توضیحات',
                      icon: Icons.notes_outlined,
                      emptyLabel: 'افزودن توضیحات',
                      value: _descriptionController.text.trim().isEmpty
                          ? null
                          : _descriptionController.text.trim(),
                      subtitle: _descriptionController.text.trim().isEmpty
                          ? null
                          : 'توضیحات موضوع',
                      presets: const <YadNegarActionPreset<String>>[],
                      onPresetSelected: (_) {},
                      onCustomSelected: () async {
                        final value = await _editTextValue(
                          title: 'توضیحات موضوع',
                          initialValue: _descriptionController.text,
                          fieldKey: const Key(
                              'tracked-subject-edit-description-dialog-input'),
                          multiline: true,
                        );
                        if (value == null || !mounted) return;
                        setState(() => _descriptionController.text = value);
                      },
                      onClear: _descriptionController.text.trim().isEmpty
                          ? null
                          : () =>
                              setState(() => _descriptionController.clear()),
                    ),
                  ],
                ),
              ],
            ),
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
            if (_subjectType == TrackedSubjectType.followUp ||
                _subjectType == TrackedSubjectType.reminder ||
                _subjectType == TrackedSubjectType.medicationReminder ||
                _subjectType == TrackedSubjectType.contact ||
                _subjectType == TrackedSubjectType.eventMeeting) ...[
              const SizedBox(height: 16),
              YadNegarGroupedActionList(
                key: const Key('tracked-subject-edit-grouped-action-list'),
                groups: [
                  if (_subjectType == TrackedSubjectType.contact ||
                      _subjectType == TrackedSubjectType.eventMeeting)
                    YadNegarActionGroup(
                      key: const Key('tracked-subject-edit-event-time-group'),
                      title: 'زمان رویداد',
                      icon: Icons.event_outlined,
                      rows: [
                        YadNegarActionRow<DateTime>(
                          id: 'tracked-subject-edit-occurrence',
                          menuKey: const Key('tracked-subject-edit-occurrence'),
                          valueKey: const Key(
                              'tracked-subject-edit-occurrence-value'),
                          title: 'زمان تماس / رویداد',
                          icon: Icons.event_outlined,
                          emptyLabel: 'افزودن زمان رویداد',
                          value: _occurredAt == null
                              ? null
                              : _occurredAtHasTime
                                  ? _formatter.formatFullDateTime(_occurredAt!)
                                  : _formatter.formatDate(_occurredAt!),
                          presets: _actionDateTimePresets(
                            context,
                            _occurredAt,
                            preserveCurrentTime: _occurredAtHasTime,
                          ),
                          onPresetSelected: (value) => setState(() {
                            _occurredAt = value;
                            _occurredAtHasTime = true;
                          }),
                          onCustomSelected: _pickOccurredAtDateTime,
                          onClear: _occurredAt == null
                              ? null
                              : () => setState(() {
                                    _occurredAt = null;
                                    _occurredAtHasTime = false;
                                  }),
                        ),
                      ],
                    ),
                  if (_subjectType == TrackedSubjectType.followUp)
                    YadNegarActionGroup(
                      key: const Key('tracked-subject-edit-next-action-group'),
                      title: 'اقدام‌ها',
                      icon: Icons.flag_outlined,
                      rows: [
                        YadNegarActionRow<DateTime>(
                          id: 'tracked-subject-edit-next-action',
                          menuKey:
                              const Key('tracked-subject-edit-next-action'),
                          valueKey: const Key(
                              'tracked-subject-edit-next-action-value'),
                          title: 'تاریخ اقدام بعدی',
                          icon: Icons.flag_outlined,
                          emptyLabel: 'افزودن تاریخ اقدام بعدی',
                          value: _nextActionAt == null
                              ? null
                              : _nextActionAtHasTime
                                  ? _formatter
                                      .formatFullDateTime(_nextActionAt!)
                                  : _formatter.formatDate(_nextActionAt!),
                          presets: _actionDateTimePresets(
                            context,
                            _nextActionAt,
                            preserveCurrentTime: _nextActionAtHasTime,
                          ),
                          onPresetSelected: (value) => setState(() {
                            _nextActionAt = value;
                            _nextActionAtHasTime = true;
                          }),
                          onCustomSelected: _pickNextActionDateTime,
                          onClear: _nextActionAt == null
                              ? null
                              : () => setState(() {
                                    _nextActionAt = null;
                                    _nextActionAtHasTime = false;
                                  }),
                        ),
                      ],
                    ),
                  if (_subjectType == TrackedSubjectType.followUp ||
                      _subjectType == TrackedSubjectType.reminder ||
                      _subjectType == TrackedSubjectType.medicationReminder ||
                      _subjectType == TrackedSubjectType.contact ||
                      _subjectType == TrackedSubjectType.eventMeeting)
                    YadNegarActionGroup(
                      key: const Key('tracked-subject-edit-reminder-group'),
                      title: 'یادآورها',
                      icon: Icons.notifications_active_outlined,
                      rows: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            YadNegarActionRow<DateTime>(
                              id: 'tracked-subject-edit-reminder',
                              menuKey:
                                  const Key('tracked-subject-edit-reminder'),
                              valueKey: const Key(
                                  'tracked-subject-edit-reminder-value'),
                              clearKey: const Key(
                                  'tracked-subject-edit-reminder-clear'),
                              title: 'یادآور',
                              icon: Icons.notifications_active_outlined,
                              emptyLabel: 'افزودن یادآور',
                              value: _reminderAt == null
                                  ? null
                                  : _reminderAtHasTime
                                      ? _formatter
                                          .formatFullDateTime(_reminderAt!)
                                      : _formatter.formatDate(_reminderAt!),
                              presets: _subjectType ==
                                      TrackedSubjectType.medicationReminder
                                  ? const <YadNegarActionPreset<DateTime>>[]
                                  : _reminderDateTimePresets(context),
                              onPresetSelected: (value) => setState(() {
                                _reminderAt = value;
                                _reminderAtHasTime = true;
                              }),
                              onCustomSelected: _pickReminder,
                              onClear:
                                  _reminderAt == null ? null : _clearReminder,
                            ),
                            if (_reminderAt != null &&
                                _subjectType !=
                                    TrackedSubjectType.medicationReminder) ...[
                              const SizedBox(height: YadNegarSpacing.sm),
                              TimelineReminderRecurrenceActionRow(
                                value: _reminderRecurrence,
                                menuKey: const Key(
                                  'tracked-subject-edit-reminder-recurrence',
                                ),
                                onChanged: (value) =>
                                    setState(() => _reminderRecurrence = value),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                ],
              ),
            ],
            if (projectScope != null) ...[
              const SizedBox(height: 16),
              FutureBuilder<List<YadNegarProject>>(
                future: projectScope.manageProjects.list(),
                builder: (context, snapshot) {
                  final projects = snapshot.data ?? const <YadNegarProject>[];
                  YadNegarProject? selectedProject;
                  for (final project in projects) {
                    if (project.id == _projectId) {
                      selectedProject = project;
                      break;
                    }
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      YadNegarGroupedActionList(
                        key: const Key('tracked-subject-edit-project-list'),
                        groups: [
                          YadNegarActionGroup(
                            title: 'پروژه',
                            icon: Icons.folder_outlined,
                            rows: [
                              YadNegarActionRow<String?>(
                                id: 'tracked-subject-edit-project',
                                menuKey: const Key(
                                  'tracked-subject-edit-project',
                                ),
                                valueKey: const Key(
                                  'tracked-subject-edit-project-value',
                                ),
                                title: 'پروژه',
                                icon: Icons.folder_outlined,
                                emptyLabel: 'بدون پروژه',
                                value: selectedProject?.title,
                                presets: [
                                  const YadNegarActionPreset<String?>(
                                    id: 'none',
                                    label: 'بدون پروژه',
                                    value: null,
                                  ),
                                  ...projects.map(
                                    (project) => YadNegarActionPreset<String?>(
                                      id: project.id,
                                      label: project.title,
                                      value: project.id,
                                    ),
                                  ),
                                ],
                                includeCustomAction: false,
                                onPresetSelected: snapshot.hasData
                                    ? (value) =>
                                        setState(() => _projectId = value)
                                    : (_) {},
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'پروژه با تگ متفاوت است',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (snapshot.hasError)
                        const Text('بارگذاری پروژه‌ها ناموفق بود.'),
                    ],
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
