import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_duration_formatter.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';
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
import 'package:yadnegar/features/timeline/presentation/category_selection_field.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_sheet.dart';
import 'package:yadnegar/features/timeline/presentation/project_management_sheet.dart';
import 'package:yadnegar/features/timeline/presentation/project_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_backup_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_item_type_presentation.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';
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
  Color get _surfaceTint => Theme.of(context).colorScheme.surfaceContainerHighest;
  Color get _background => Theme.of(context).scaffoldBackgroundColor;
  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _outline => Theme.of(context).colorScheme.outlineVariant;
  Color get _error => Theme.of(context).colorScheme.error;
  static const _classifyNextAction = ClassifyTrackedSubjectNextAction();
  static const _searchTrackedSubjects = SearchTrackedSubjects();

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<TimelineItem> _subjects = const <TimelineItem>[];
  Map<String, List<TimelineItem>> _followUps = const <String, List<TimelineItem>>{};
  List<YadNegarProject> _projects = const <YadNegarProject>[];
  List<YadNegarCategory> _categories = const <YadNegarCategory>[];
  List<YadNegarTag> _tags = const <YadNegarTag>[];
  bool _projectsLoaded = false;
  bool _isLoading = true;
  String? _errorMessage;
  String _query = '';
  TrackedSubjectNextActionBucket? _selectedNextActionBucket;
  String? _selectedProjectId;
  String? _selectedCategoryId;
  String? _selectedTagId;
  bool _isBottomNavigationVisible = true;

  bool get _hasActiveFilters =>
      _selectedNextActionBucket != null ||
      _selectedProjectId != null ||
      _selectedCategoryId != null ||
      _selectedTagId != null;

  @override
  void initState() {
    super.initState();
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
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<TimelineItem> get _visibleSubjects {
    final visible = _subjects.where((subject) {
      if (_selectedNextActionBucket != null &&
          _classifyNextAction(subject: subject, now: widget.clock()) !=
              _selectedNextActionBucket) {
        return false;
      }
      if (_selectedProjectId != null && subject.projectId != _selectedProjectId) {
        return false;
      }
      if (_selectedCategoryId != null && subject.categoryId != _selectedCategoryId) {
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
        .where((subject) => _classifyNextAction(subject: subject, now: now) == bucket)
        .length;
  }

  YadNegarProject? _projectFor(String? projectId) {
    if (projectId == null) {
      return null;
    }
    for (final project in _projects) {
      if (project.id == projectId) {
        return project;
      }
    }
    return null;
  }

  YadNegarCategory? _categoryFor(String? categoryId) {
    if (categoryId == null) return null;
    for (final category in _categories) {
      if (category.id == categoryId) return category;
    }
    return null;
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

      final sorted = List<TimelineItem>.of(subjects)
        ..sort((left, right) {
          final leftFollowUps = followUps[left.id] ?? const <TimelineItem>[];
          final rightFollowUps = followUps[right.id] ?? const <TimelineItem>[];
          final leftAt = leftFollowUps.isEmpty ? left.timelineAt : leftFollowUps.first.timelineAt;
          final rightAt = rightFollowUps.isEmpty ? right.timelineAt : rightFollowUps.first.timelineAt;
          return rightAt.compareTo(leftAt);
        });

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
    final selectedKind = await showModalBottomSheet<TimelineReminderKind>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text('نوع موضوع را انتخاب کنید',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
            ),
            ListTile(
              key: const Key('tracked-subject-kind-work'),
              leading: const Icon(Icons.task_alt_outlined),
              title: const Text('یادآور کار'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.of(sheetContext).pop(TimelineReminderKind.standard),
            ),
            ListTile(
              key: const Key('tracked-subject-kind-medication'),
              leading: const Icon(Icons.medication_outlined),
              title: const Text('یادآور دارو'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.of(sheetContext).pop(TimelineReminderKind.medicationConsumption),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (selectedKind == null || !mounted) return;
    var draft = '';
    var descriptionDraft = '';
    const selectedType = TimelineItemType.activity;
    String? selectedProjectId;
    String? selectedCategoryId;
    DateTime? selectedNextActionAt;
    DateTime? selectedReminderAt;
    var selectedReminderRecurrence = TimelineReminderRecurrence.none;
    var medicationNameDraft = '';
    var medicationAmountDraft = '';
    var medicationUnitDraft = '';
    int? medicationIntervalHours;
    final result = await showDialog<_TrackedSubjectDraft>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('موضوع جدید'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const Key('tracked-subject-input'),
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'عنوان موضوع',
                    hintText: 'مثلاً تماس با علی',
                    filled: true,
                    fillColor: _surfaceTint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) => draft = value,
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('tracked-subject-description-input'),
                  minLines: 2,
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    labelText: 'شرح یا خلاصه (اختیاری)',
                    hintText: 'جزئیات مهم این موضوع',
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: _surfaceTint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) => descriptionDraft = value,
                ),
                if (widget.manageTaxonomy != null) ...[
                  const SizedBox(height: 12),
                  CategorySelectionField(
                    key: const Key('tracked-subject-category-field'),
                    manageTaxonomy: widget.manageTaxonomy!,
                    value: selectedCategoryId,
                    onChanged: (value) => setDialogState(
                      () => selectedCategoryId = value,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  key: const Key('tracked-subject-next-action-input'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _surfaceTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('اقدام بعدی (اختیاری)', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(
                        selectedNextActionAt == null
                            ? 'زمانی تعیین نشده است'
                            : widget.dateTimeFormatter.formatDateTime(selectedNextActionAt!),
                        key: const Key('tracked-subject-next-action-input-value'),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            key: const Key('tracked-subject-next-action-date'),
                            onPressed: () async {
                              final initial = selectedNextActionAt ?? widget.clock();
                              final selected = await showYadNegarPersianDatePicker(
                                context: dialogContext,
                                initialDate: initial,
                              );
                              if (selected == null) return;
                              final current = selectedNextActionAt ?? initial;
                              setDialogState(() {
                                selectedNextActionAt = DateTime(
                                  selected.year,
                                  selected.month,
                                  selected.day,
                                  current.hour,
                                  current.minute,
                                );
                              });
                            },
                            icon: const Icon(Icons.calendar_month_outlined),
                            label: const Text('تاریخ'),
                          ),
                          OutlinedButton.icon(
                            key: const Key('tracked-subject-next-action-time'),
                            onPressed: () async {
                              final initial = selectedNextActionAt ?? widget.clock();
                              final selected = await showYadNegarPersianTimePicker(
                                context: dialogContext,
                                initialTime: TimeOfDay.fromDateTime(initial),
                              );
                              if (selected == null) return;
                              final current = selectedNextActionAt ?? initial;
                              setDialogState(() {
                                selectedNextActionAt = DateTime(
                                  current.year,
                                  current.month,
                                  current.day,
                                  selected.hour,
                                  selected.minute,
                                );
                              });
                            },
                            icon: const Icon(Icons.schedule_outlined),
                            label: const Text('ساعت'),
                          ),
                          if (selectedNextActionAt != null)
                            TextButton.icon(
                              key: const Key('tracked-subject-next-action-clear'),
                              onPressed: () => setDialogState(() => selectedNextActionAt = null),
                              icon: const Icon(Icons.close),
                              label: const Text('پاک کردن'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  key: const Key('tracked-subject-reminder-input'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _surfaceTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('یادآور (اختیاری)', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(
                        selectedReminderAt == null
                            ? 'یادآوری تعیین نشده است'
                            : widget.dateTimeFormatter.formatDateTime(selectedReminderAt!),
                        key: const Key('tracked-subject-reminder-input-value'),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            key: const Key('tracked-subject-reminder-pick'),
                            onPressed: () async {
                              final selected = await pickPersianFutureReminderDateTime(
                                dialogContext,
                                selectedReminderAt ?? widget.clock().add(const Duration(hours: 1)),
                              );
                              if (selected == null) return;
                              setDialogState(() => selectedReminderAt = selected);
                            },
                            icon: const Icon(Icons.notifications_active_outlined),
                            label: Text(selectedReminderAt == null ? 'تنظیم یادآور' : 'تغییر زمان'),
                          ),
                          if (selectedReminderAt != null)
                            TextButton.icon(
                              key: const Key('tracked-subject-reminder-clear'),
                              onPressed: () => setDialogState(() {
                                selectedReminderAt = null;
                                selectedReminderRecurrence = TimelineReminderRecurrence.none;
                              }),
                              icon: const Icon(Icons.notifications_off_outlined),
                              label: const Text('پاک کردن'),
                            ),
                        ],
                      ),
                      if (selectedReminderAt != null) ...[
                        const SizedBox(height: 10),
                        DropdownButtonFormField<TimelineReminderRecurrence>(
                          key: const Key('tracked-subject-reminder-recurrence'),
                          initialValue: selectedReminderRecurrence,
                          decoration: const InputDecoration(
                            labelText: 'تکرار یادآور',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: TimelineReminderRecurrence.none, child: Text('بدون تکرار')),
                            DropdownMenuItem(value: TimelineReminderRecurrence.daily, child: Text('روزانه')),
                            DropdownMenuItem(value: TimelineReminderRecurrence.weekly, child: Text('هفتگی')),
                          ],
                          onChanged: (value) {
                            if (value != null) setDialogState(() => selectedReminderRecurrence = value);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                if (_projects.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    key: const Key('tracked-subject-project'),
                    initialValue: selectedProjectId,
                    decoration: InputDecoration(
                      labelText: 'پروژه',
                      helperText: 'پروژه با تگ متفاوت است',
                      filled: true,
                      fillColor: _surfaceTint,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: <DropdownMenuItem<String?>>[
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('بدون پروژه'),
                      ),
                      ..._projects.map(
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
                              Text(project.title),
                            ],
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        setDialogState(() => selectedProjectId = value),
                  ),
                ],
                const SizedBox(height: 12),
                if (selectedKind == TimelineReminderKind.medicationConsumption) ...[
                  Container(
                    key: const Key('tracked-subject-medication-options'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _surfaceTint,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('اطلاعات دارو', style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        TextField(
                          key: const Key('tracked-subject-medication-name'),
                          decoration: const InputDecoration(labelText: 'نام دارو', border: OutlineInputBorder()),
                          onChanged: (value) => medicationNameDraft = value,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                key: const Key('tracked-subject-medication-amount'),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(labelText: 'میزان مصرف', border: OutlineInputBorder()),
                                onChanged: (value) => medicationAmountDraft = value,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                key: const Key('tracked-subject-medication-unit'),
                                decoration: const InputDecoration(labelText: 'واحد', hintText: 'قرص، میلی‌لیتر…', border: OutlineInputBorder()),
                                onChanged: (value) => medicationUnitDraft = value,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<int>(
                          key: const Key('tracked-subject-medication-interval'),
                          initialValue: medicationIntervalHours,
                          decoration: const InputDecoration(labelText: 'فاصله مصرف', border: OutlineInputBorder()),
                          items: List<int>.generate(24, (index) => index + 1)
                              .map((hours) => DropdownMenuItem<int>(
                                    value: hours,
                                    child: Text('$hours ساعت'),
                                  )).toList(growable: false),
                          onChanged: (value) => setDialogState(() => medicationIntervalHours = value),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('لغو'),
            ),
            FilledButton(
              key: const Key('tracked-subject-save'),
              style: FilledButton.styleFrom(backgroundColor: _primary),
              onPressed: () {
                final normalized = draft.trim();
                if (normalized.isEmpty) {
                  return;
                }
                final normalizedDescription = descriptionDraft.trim();
                Navigator.of(dialogContext).pop(
                  _TrackedSubjectDraft(
                    text: normalized,
                    description: normalizedDescription.isEmpty
                        ? null
                        : normalizedDescription,
                    projectId: selectedProjectId,
                    categoryId: selectedCategoryId,
                    nextActionAt: selectedNextActionAt,
                    reminderAt: selectedReminderAt,
                    reminderRecurrence: selectedReminderRecurrence,
                    medicationName: medicationNameDraft.trim().isEmpty ? null : medicationNameDraft.trim(),
                    medicationAmount: double.tryParse(medicationAmountDraft.trim()),
                    medicationUnit: medicationUnitDraft.trim().isEmpty ? null : medicationUnitDraft.trim(),
                    medicationInterval: medicationIntervalHours == null ? null : Duration(hours: medicationIntervalHours!),
                    scheduledAt: selectedReminderAt,
                    type: selectedType,
                  ),
                );
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );

    if (result == null || !mounted) {
      return;
    }

    try {
      final saved = await widget.quickCapture.capture(
        text: result.text,
        description: result.description,
        projectId: result.projectId,
        categoryId: result.categoryId,
        nextActionAt: result.nextActionAt,
        reminderAt: result.reminderAt,
        reminderRecurrence: result.reminderRecurrence,
        type: result.type,
        reminderKind: selectedKind,
        medicationName: result.medicationName,
        medicationAmount: result.medicationAmount,
        medicationUnit: result.medicationUnit,
        medicationInterval: result.medicationInterval,
        scheduledAt: result.scheduledAt,
      );
      if (saved.reminderAt != null && widget.reminderScheduler != null) {
        try {
          await widget.reminderScheduler!.schedule(saved);
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('کار ذخیره شد؛ همگام‌سازی یادآور انجام نشد.')),
            );
          }
        }
      }
      await _reload();
      await _reloadTaxonomy();
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ایجاد کار انجام نشد.')),
      );
    }
  }

  Future<void> _addFollowUpFromHome(TimelineItem subject) async {
    final saved = await showFollowUpEditorSheet(
      context,
      subject: subject,
      addFollowUp: widget.addFollowUp,
      editTimelineItem: widget.editTimelineItem,
      clock: widget.clock,
      dateTimeFormatter: widget.dateTimeFormatter,
    );
    if (saved != null && mounted) {
      try {
        if (saved.reminderAt == null) {
          await widget.reminderScheduler?.cancel(saved.id);
        } else {
          await widget.reminderScheduler?.schedule(saved);
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('پیگیری ذخیره شد؛ همگام‌سازی یادآور انجام نشد.')),
          );
        }
      }
      await _reload();
    }
  }

  Future<void> _openSubject(TimelineItem subject) async {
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
        const SnackBar(content: Text('بازیابی پشتیبان رمزگذاری‌شده انجام نشد.')),
      );
    }
  }

  Future<void> _openProjects() async {
    final scope = ProjectScope.maybeOf(context);
    if (scope == null) {
      return;
    }
    await ProjectManagementSheet.open(
      context,
      manageProjects: scope.manageProjects,
    );
    if (mounted) {
      await _reloadProjects();
    }
  }

  void _openTimeline() {
    final timeline = widget.timeline;
    if (timeline == null) return;
    Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: (_) => timeline));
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
      _TodayBucketData(TrackedSubjectNextActionBucket.today, 'امروز', Icons.today_outlined, scheme.primary, scheme.primaryContainer),
      _TodayBucketData(TrackedSubjectNextActionBucket.overdue, 'عقب‌افتاده', Icons.warning_amber_rounded, scheme.error, scheme.errorContainer),
      _TodayBucketData(TrackedSubjectNextActionBucket.upcoming, 'آینده', Icons.upcoming_outlined, scheme.tertiary, scheme.tertiaryContainer),
      _TodayBucketData(TrackedSubjectNextActionBucket.noNextAction, 'بدون اقدام', Icons.event_busy_outlined, scheme.onSurfaceVariant, scheme.surfaceContainerHighest),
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
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                  ListTile(
                    key: const Key('tracked-subject-filter-clear'),
                    leading: const Icon(Icons.filter_alt_off_outlined),
                    title: const Text('نمایش همه موضوعات'),
                    subtitle: const Text('پاک کردن تمام فیلترها'),
                    trailing: _hasActiveFilters ? Icon(Icons.check_circle, color: _primary) : null,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      if (mounted) {
                        setState(() {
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
                    padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                    child: Text('اقدام بعدی', style: TextStyle(color: _muted, fontWeight: FontWeight.w700)),
                  ),
                  for (final filter in nextActionFilters)
                    ListTile(
                      key: Key('tracked-subject-filter-next-action-${filter.bucket.name}'),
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
                                _nextActionBucketCount(filter.bucket).toString(),
                              ),
                              style: TextStyle(color: _muted, fontWeight: FontWeight.w700),
                            ),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        if (mounted) {
                          setState(() {
                            _selectedNextActionBucket =
                                _selectedNextActionBucket == filter.bucket ? null : filter.bucket;
                          });
                        }
                      },
                    ),
                  if (_projects.isNotEmpty) ...[
                    const Divider(height: 12),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                      child: Text('پروژه', style: TextStyle(color: _muted, fontWeight: FontWeight.w700)),
                    ),
                    ListTile(
                      key: const Key('tracked-subject-filter-project-all'),
                      dense: true,
                      leading: const Icon(Icons.folder_open_outlined),
                      title: const Text('همه پروژه‌ها'),
                      trailing: _selectedProjectId == null ? Icon(Icons.check, color: _primary) : null,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        if (mounted) setState(() => _selectedProjectId = null);
                      },
                    ),
                    for (final project in _projects)
                      ListTile(
                        key: Key('tracked-subject-filter-project-${project.id}'),
                        dense: true,
                        leading: Icon(Icons.folder_outlined, color: Color(project.colorValue)),
                        title: Text(project.title),
                        trailing: _selectedProjectId == project.id
                            ? Icon(Icons.check, color: _primary)
                            : null,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          if (mounted) {
                            setState(() {
                              _selectedProjectId =
                                  _selectedProjectId == project.id ? null : project.id;
                            });
                          }
                        },
                      ),
                  ],
                  if (_categories.isNotEmpty) ...[
                    const Divider(height: 12),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                      child: Text('دسته‌بندی', style: TextStyle(color: _muted, fontWeight: FontWeight.w700)),
                    ),
                    ListTile(
                      key: const Key('tracked-subject-filter-category-all'),
                      dense: true,
                      leading: const Icon(Icons.category_outlined),
                      title: const Text('همه دسته‌بندی‌ها'),
                      trailing: _selectedCategoryId == null ? Icon(Icons.check, color: _primary) : null,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        if (mounted) setState(() => _selectedCategoryId = null);
                      },
                    ),
                    for (final category in _categories)
                      ListTile(
                        key: Key('tracked-subject-filter-category-${category.id}'),
                        dense: true,
                        leading: Icon(Icons.label_outline, color: Color(category.colorValue)),
                        title: Text(category.title),
                        trailing: _selectedCategoryId == category.id
                            ? Icon(Icons.check, color: _primary)
                            : null,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          if (mounted) {
                            setState(() {
                              _selectedCategoryId =
                                  _selectedCategoryId == category.id ? null : category.id;
                            });
                          }
                        },
                      ),
                  ],
                  if (_tags.isNotEmpty) ...[
                    const Divider(height: 12),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
                      child: Text('برچسب', style: TextStyle(color: _muted, fontWeight: FontWeight.w700)),
                    ),
                    ListTile(
                      key: const Key('tracked-subject-filter-tag-all'),
                      dense: true,
                      leading: const Icon(Icons.sell_outlined),
                      title: const Text('همه برچسب‌ها'),
                      trailing: _selectedTagId == null ? Icon(Icons.check, color: _primary) : null,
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
                              _selectedTagId = _selectedTagId == tag.id ? null : tag.id;
                            });
                          }
                        },
                      ),
                  ],
                  const Divider(height: 16),
                  if (ProjectScope.maybeOf(context) != null)
                    ListTile(
                      key: const Key('tracked-subject-projects-menu'),
                      leading: Icon(Icons.folder_copy_outlined, color: _primary),
                      title: const Text('مدیریت پروژه‌ها'),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _openProjects();
                      },
                    ),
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
                  if (TimelineBackupScope.maybeOf(context)?.encryptedBackupAction != null)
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
                  if (TimelineBackupScope.maybeOf(context)?.encryptedRestoreAction != null)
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
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(child: _buildBody()),
      floatingActionButton: Theme(
        // Flutter 3.35 RawMaterialButton uses Theme.shadowColor for the M3
        // FAB Material shadow; keep this local so other surfaces retain depth.
        data: Theme.of(context).copyWith(shadowColor: Colors.transparent),
        child: FloatingActionButton(
          key: const Key('tracked-subject-add'),
          tooltip: 'موضوع جدید',
          onPressed: _createSubject,
          backgroundColor: _primary,
          foregroundColor: Theme.of(context).colorScheme.surface,
          elevation: 2,
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      bottomNavigationBar: ClipRect(
        child: AnimatedContainer(
          key: const Key('tracked-subject-bottom-navigation-container'),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: _isBottomNavigationVisible
              ? 80 + MediaQuery.viewPaddingOf(context).bottom
              : 0,
          color: Theme.of(context).colorScheme.surface,
          child: IgnorePointer(
            ignoring: !_isBottomNavigationVisible,
            child: SafeArea(
              top: false,
              maintainBottomViewPadding: true,
              child: NavigationBar(
                  key: const Key('tracked-subject-bottom-navigation'),
                  selectedIndex: 0,
                  backgroundColor: Theme.of(context).colorScheme.surface,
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
          ),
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
    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
          return false;
        }
        final shouldShow = notification.direction == ScrollDirection.forward;
        final shouldHide = notification.direction == ScrollDirection.reverse;
        if ((shouldShow && !_isBottomNavigationVisible) ||
            (shouldHide && _isBottomNavigationVisible)) {
          setState(() => _isBottomNavigationVisible = shouldShow);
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
          Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Center(
              child: Text(
                'بسم الله الرحمن الرحیم',
                key: Key('tracked-subject-bismillah'),
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          _buildHeader(),
          const SizedBox(height: 12),
          _buildSearch(),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'موضوعات',
                  key: Key('tracked-subject-section-title'),
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                widget.dateTimeFormatter.persianDigits('${visibleSubjects.length} مورد'),
                style: TextStyle(color: _primary, fontWeight: FontWeight.w600),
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
              const SizedBox(height: 10),
            ],
        ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final hasBackup = TimelineBackupScope.maybeOf(context) != null;
    return Row(
      children: [
        IconButton.filledTonal(
          key: const Key('tracked-subject-menu'),
          tooltip: 'منو',
          onPressed: _showMore,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(Icons.menu, color: _primary),
              if (_hasActiveFilters)
                Positioned(
                  top: -2,
                  left: -2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: _error, shape: BoxShape.circle),
                    child: const SizedBox(width: 8, height: 8),
                  ),
                ),
            ],
          ),
          style: IconButton.styleFrom(backgroundColor: _surfaceTint),
        ),
        const SizedBox(width: 12),
        const Spacer(),
        if (hasBackup)
          IconButton(
            key: const Key('tracked-subject-backup'),
            tooltip: 'پشتیبان‌گیری',
            onPressed: _runBackup,
            icon: Icon(Icons.backup_outlined, color: _primary),
          ),
      ],
    );
  }

  Widget _buildSearch() {
    return TextField(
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
        fillColor: Theme.of(context).colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: _outline),
        ),
      ),
    );
  }

  Widget _buildSubjectCard(TimelineItem subject) {
    return Dismissible(
      key: Key('tracked-subject-swipe-${subject.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (_) async {
        await _addFollowUpFromHome(subject);
        return false;
      },
      background: _buildFollowUpSwipeBackground(Alignment.centerRight),
      secondaryBackground: _buildFollowUpSwipeBackground(Alignment.centerLeft),
      child: _buildSubjectCardBody(subject),
    );
  }

  Widget _buildFollowUpSwipeBackground(Alignment alignment) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add_comment_outlined, color: _primary),
          SizedBox(width: 8),
          Text(
            'افزودن پیگیری',
            style: TextStyle(color: _primary, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCardBody(TimelineItem subject) {
    final followUps = _followUps[subject.id] ?? const <TimelineItem>[];
    final latest = followUps.isEmpty ? null : followUps.first;
    final project = _projectFor(subject.projectId);
    final category = _categoryFor(subject.categoryId);
    final nextActionAt = subject.nextActionAt;
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      key: Key('tracked-subject-${subject.id}'),
      onTap: () => _openSubject(subject),
      contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      minLeadingWidth: 38,
      horizontalTitleGap: 12,
      minVerticalPadding: 8,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: project == null
              ? colors.secondaryContainer
              : Color(project.colorValue).withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          timelineItemTypeIcon(subject.type),
          color: project == null ? colors.primary : Color(project.colorValue),
          size: 19,
        ),
      ),
      title: Text(
        subject.text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: colors.onSurface,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (category != null)
              Row(
                key: Key('tracked-subject-category-${subject.id}'),
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: Color(category.colorValue),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    category.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            if (nextActionAt != null)
              Row(
                key: Key('tracked-subject-next-action-${subject.id}'),
                children: [
                  Icon(Icons.event_available_outlined, size: 14, color: colors.primary),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'اقدام بعدی: ${_compactDateTime(nextActionAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            if (latest == null)
              Text(
                'هنوز موردی ثبت نشده است',
                key: const Key('tracked-subject-no-follow-up'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              )
            else ...[
              Row(
                children: [
                  Icon(Icons.history_rounded, size: 14, color: colors.onSurfaceVariant),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'آخرین ثبت: ${_compactDateTime(latest.timelineAt)}',
                      key: Key('tracked-subject-last-${subject.id}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 19),
                child: Text(
                  widget.durationFormatter.relativeAgo(
                    now: widget.clock(),
                    value: latest.timelineAt,
                  ),
                  key: Key('tracked-subject-relative-${subject.id}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      trailing: Icon(Icons.chevron_left_rounded, color: colors.onSurfaceVariant),
    );
  }

  String _compactDateTime(DateTime value) {
    return '${widget.dateTimeFormatter.formatDate(value)} ${widget.dateTimeFormatter.formatTime(value)}';
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(20)),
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
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(20)),
      child: Text(
        'موردی مطابق جستجو/فیلتر پیدا نشد.',
        key: Key('tracked-subject-search-empty'),
        textAlign: TextAlign.center,
        style: TextStyle(color: _muted),
      ),
    );
  }
}

class _TrackedSubjectDraft {
  const _TrackedSubjectDraft({
    required this.text,
    required this.type,
    this.description,
    this.projectId,
    this.categoryId,
    this.nextActionAt,
    this.reminderAt,
    this.reminderRecurrence = TimelineReminderRecurrence.none,
    this.medicationName,
    this.medicationAmount,
    this.medicationUnit,
    this.medicationInterval,
    this.scheduledAt,
  });

  final String text;
  final String? description;
  final String? projectId;
  final String? categoryId;
  final DateTime? nextActionAt;
  final DateTime? reminderAt;
  final TimelineReminderRecurrence reminderRecurrence;
  final String? medicationName;
  final double? medicationAmount;
  final String? medicationUnit;
  final Duration? medicationInterval;
  final DateTime? scheduledAt;
  final TimelineItemType type;
}

class _TodayBucketData {
  const _TodayBucketData(this.bucket, this.label, this.icon, this.color, this.tint);

  final TrackedSubjectNextActionBucket bucket;
  final String label;
  final IconData icon;
  final Color color;
  final Color tint;
}
