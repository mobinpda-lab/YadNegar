import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:yadnegar/core/presentation/calendar_system_preference.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/time/local_timezone_initializer.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/build_tracked_subject_export.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/filter_timeline_by_date_range.dart';
import 'package:yadnegar/features/timeline/application/load_timeline.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/manage_projects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/application/quick_capture.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/application/reconcile_timeline_reminders.dart';
import 'package:yadnegar/features/timeline/application/search_timeline.dart';
import 'package:yadnegar/features/timeline/application/tracked_subject_pdf_document.dart';
import 'package:yadnegar/features/timeline/data/android_local_timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/data/android_widget_projection.dart';
import 'package:yadnegar/features/timeline/data/encrypted_timeline_backup_service.dart';
import 'package:yadnegar/features/timeline/data/json_file_timeline_repository.dart';
import 'package:yadnegar/features/timeline/data/sqlite_timeline_repository.dart';
import 'package:yadnegar/features/timeline/data/json_timeline_backup_service.dart';
import 'package:yadnegar/features/timeline/presentation/project_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_backup_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_home.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_screen.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_snapshot_restore_action.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_tools_hub.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_home.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_pdf_scope.dart';
import 'package:yadnegar/features/timeline/presentation/widget_task_router.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/theme/theme_mode_preference.dart';

final Random _secureRandom = Random.secure();
const MethodChannel _widgetChannel = MethodChannel(
  'com.mobinpda.lab.yadnegar/widget',
);
const MethodChannel _platformPreferencesChannel = MethodChannel(
  'com.mobinpda.lab.yadnegar/platform_preferences',
);
const EventChannel _systemTimeChangesChannel = EventChannel(
  'com.mobinpda.lab.yadnegar/system_time_changes',
);
final GlobalKey<ScaffoldMessengerState> _appScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();

  var localTimezoneReady = false;
  Future<bool> ensureLocalTimezone() async {
    localTimezoneReady = await initializeLocalTimezone(
      loadIdentifier: () async =>
          (await FlutterTimezone.getLocalTimezone()).identifier,
      applyIdentifier: (identifier) =>
          tz.setLocalLocation(tz.getLocation(identifier)),
      onFailure: (error, stackTrace) {
        debugPrint('YadNegar: device timezone initialization failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      },
    );
    return localTimezoneReady;
  }

  String? currentTimeZoneId() => localTimezoneReady ? tz.local.name : null;

  await ensureLocalTimezone();

  final notifications = FlutterLocalNotificationsPlugin();
  await notifications.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );
  final supportDirectory = await getApplicationSupportDirectory();
  final themePreference = await ThemeModePreference.load(
    File('${supportDirectory.path}/settings/theme_mode'),
  );
  final dateOnlyReminderTimePreference =
      await DateOnlyReminderTimePreference.load(
    File('${supportDirectory.path}/settings/date_only_reminder_time'),
  );
  final calendarWeekStartPreference = await CalendarWeekStartPreference.load(
    File('${supportDirectory.path}/settings/calendar_week_start'),
  );
  final calendarSystemPreference = await CalendarSystemPreference.load(
    File('${supportDirectory.path}/settings/calendar_system'),
    loadSystemCalendar: () => _platformPreferencesChannel
        .invokeMethod<String>('getSystemCalendarType'),
  );
  YadNegarCalendarRuntime.configure(
    () => calendarSystemPreference.effectiveCalendar,
  );
  final repository = SqliteTimelineRepository(
    databasePath: '${supportDirectory.path}/yadnegar.sqlite3',
    legacyJsonFile: File('${supportDirectory.path}/timeline.json'),
  );
  await repository.initialize();
  final widgetProjection = AndroidWidgetProjection(
    timelineRepository: repository,
    projectRepository: repository,
    taxonomyRepository: repository,
  );
  repository.onStorageChanged = widgetProjection.scheduleRefresh;
  final widgetTaskRequest = ValueNotifier<String?>(null);
  final temporalContextRevision = ValueNotifier<int>(0);
  _widgetChannel.setMethodCallHandler((call) async {
    if (call.method == 'refreshProjection') {
      await widgetProjection.refresh();
      return;
    }
    if (call.method == 'openTask') {
      final taskId = (call.arguments as String?)?.trim();
      if (taskId != null && taskId.isNotEmpty) {
        widgetTaskRequest.value = null;
        widgetTaskRequest.value = taskId;
      }
    }
  });
  try {
    await widgetProjection.refresh();
  } catch (_) {}
  try {
    final pendingTask = await _widgetChannel.invokeMethod<String>(
      'takePendingTask',
    );
    final taskId = pendingTask?.trim();
    if (taskId != null && taskId.isNotEmpty) {
      widgetTaskRequest.value = taskId;
    }
  } catch (_) {}
  final encryptedBackupService = EncryptedTimelineBackupService(
    repository: repository,
  );
  final backupService = JsonTimelineBackupService(
    repository: repository,
    clock: DateTime.now,
  );
  Future<String?> requestBackupPassword(
    BuildContext context, {
    required bool confirmation,
  }) async {
    final passwordController = TextEditingController();
    final confirmationController = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            confirmation
                ? 'پشتیبان رمزگذاری‌شده'
                : 'بازیابی پشتیبان رمزگذاری‌شده',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: passwordController,
                autofocus: true,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'رمز عبور',
                  helperText: 'حداقل ۸ نویسه',
                ),
              ),
              if (confirmation) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: confirmationController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'تکرار رمز عبور',
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('لغو'),
            ),
            FilledButton(
              onPressed: () {
                final password = passwordController.text;
                if (password.trim().length < 8) return;
                if (confirmation && confirmationController.text != password) {
                  return;
                }
                Navigator.of(dialogContext).pop(password);
              },
              child: const Text('ادامه'),
            ),
          ],
        ),
      );
    } finally {
      passwordController.dispose();
      confirmationController.dispose();
    }
  }

  final reminderScheduler = AndroidLocalTimelineReminderScheduler(
    notifications: notifications,
    clock: DateTime.now,
    localTimezoneReady: localTimezoneReady,
    ensureLocalTimezone: ensureLocalTimezone,
    dateOnlyReminderTime: () => dateOnlyReminderTimePreference.time,
  );

  dateOnlyReminderTimePreference.addListener(() {
    unawaited(() async {
      try {
        await reminderScheduler.reconcile(await repository.listNewestFirst());
      } catch (_) {
        _appScaffoldMessengerKey.currentState?.showSnackBar(
          const SnackBar(
            content: Text('به‌روزرسانی یادآورهای بدون ساعت انجام نشد.'),
          ),
        );
      }
    }());
  });

  final startupReminderSyncSucceeded = await reconcileTimelineReminders(
    scheduler: reminderScheduler,
    loadItems: repository.listNewestFirst,
  );

  final quickCapture = QuickCapture(
    repository: repository,
    clock: DateTime.now,
    idGenerator: _generateTimelineId,
    currentTimeZoneId: currentTimeZoneId,
  );
  final loadTimeline = LoadTimeline(repository: repository);
  final editTimelineItem = EditTimelineItem(
    repository: repository,
    currentTimeZoneId: currentTimeZoneId,
  );
  final deleteTimelineItem = DeleteTimelineItem(repository: repository);
  final restoreTimelineItem = RestoreTimelineItem(repository: repository);
  final searchTimeline = SearchTimeline(repository: repository);
  final dateFilter = FilterTimelineByDateRange(repository: repository);
  final loadSubjects = LoadTrackedSubjects(repository: repository);
  final loadFollowUps = LoadTimelineFollowUps(repository: repository);
  final addFollowUp = AddTimelineFollowUp(
    repository: repository,
    clock: DateTime.now,
    idGenerator: _generateTimelineId,
    currentTimeZoneId: currentTimeZoneId,
  );
  final recordMedicationConsumption = RecordMedicationConsumption(repository);
  final manageProjects = ManageProjects(
    projectRepository: repository,
    timelineRepository: repository,
    idGenerator: _generateTimelineId,
  );
  final manageTaxonomy = ManageTaxonomy(
    taxonomyRepository: repository,
    timelineRepository: repository,
    idGenerator: _generateTimelineId,
  );
  final buildTrackedSubjectExport = BuildTrackedSubjectExport(
    repository: repository,
  );
  const trackedSubjectPdfDocument = TrackedSubjectPdfDocument();

  Future<Uint8List> buildTrackedSubjectPdf(Set<String>? subjectIds) async {
    final export = await buildTrackedSubjectExport.build(
      subjectIds: subjectIds,
    );
    final regular = await rootBundle.load(
      'assets/fonts/vazirmatn/Vazirmatn-UI-FD-Regular.ttf',
    );
    final bold = await rootBundle.load(
      'assets/fonts/vazirmatn/Vazirmatn-UI-FD-Bold.ttf',
    );
    return trackedSubjectPdfDocument.build(
      export: export,
      regularFontBytes: regular.buffer.asUint8List(
        regular.offsetInBytes,
        regular.lengthInBytes,
      ),
      boldFontBytes: bold.buffer.asUint8List(
        bold.offsetInBytes,
        bold.lengthInBytes,
      ),
    );
  }

  Future<File> createTrackedSubjectPdfFile(Set<String>? subjectIds) async {
    final bytes = await buildTrackedSubjectPdf(subjectIds);
    final temporaryDirectory = await getTemporaryDirectory();
    final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch;
    final file = File(
      '${temporaryDirectory.path}/yadnegar-report-$timestamp.pdf',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<void> shareTrackedSubjectPdf(Set<String>? subjectIds) async {
    final file = await createTrackedSubjectPdfFile(subjectIds);
    await Share.shareXFiles(
      <XFile>[XFile(file.path, mimeType: 'application/pdf')],
      subject: 'گزارش یادنگار',
      text: 'گزارش کارها و پیگیری‌های یادنگار',
    );
  }

  Future<void> printTrackedSubjectPdf(Set<String>? subjectIds) async {
    final bytes = await buildTrackedSubjectPdf(subjectIds);
    await Printing.layoutPdf(
      name: 'yadnegar-report.pdf',
      onLayout: (_) async => bytes,
    );
  }

  Future<TimelineSnapshotRestoreResult> restoreTimelineSnapshot() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['json'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) {
      return TimelineSnapshotRestoreResult.cancelled;
    }
    final selected = result.files.single;
    final bytes = selected.bytes ??
        (selected.path == null
            ? null
            : await File(selected.path!).readAsBytes());
    if (bytes == null) return TimelineSnapshotRestoreResult.invalidBackup;
    try {
      await repository.restoreValidatedSnapshotBytes(bytes);
      var reminderSyncFailed = false;
      try {
        await reminderScheduler.reconcile(await repository.listNewestFirst());
      } catch (_) {
        reminderSyncFailed = true;
      }
      try {
        await widgetProjection.refresh();
      } catch (_) {}
      return reminderSyncFailed
          ? TimelineSnapshotRestoreResult.restoredWithReminderSyncFailure
          : TimelineSnapshotRestoreResult.restored;
    } on UnsupportedTimelineStorageSchemaException {
      return TimelineSnapshotRestoreResult.unsupportedSchema;
    } on DuplicateTimelineItemIdException {
      return TimelineSnapshotRestoreResult.duplicateId;
    } on DuplicateProjectIdException {
      return TimelineSnapshotRestoreResult.duplicateId;
    } on DuplicateCategoryIdException {
      return TimelineSnapshotRestoreResult.duplicateId;
    } on DuplicateTagIdException {
      return TimelineSnapshotRestoreResult.duplicateId;
    } on FormatException {
      return TimelineSnapshotRestoreResult.invalidBackup;
    }
  }

  final legacyTimelineHome = TimelineHome(
    quickCapture: quickCapture,
    temporalContextRevision: temporalContextRevision,
    loadTimeline: loadTimeline,
    editTimelineItem: editTimelineItem,
    loadTrackedSubjects: loadSubjects,
    loadFollowUps: loadFollowUps,
    addFollowUp: addFollowUp,
    recordMedicationConsumption: recordMedicationConsumption,
    deleteTimelineItem: deleteTimelineItem,
    restoreTimelineItem: restoreTimelineItem,
    reminderScheduler: reminderScheduler,
    restoreTimelineSnapshot: restoreTimelineSnapshot,
    searchTimeline: searchTimeline,
    filterTimelineByDateRange: dateFilter,
    dateRangePicker: (context, initialRange) => pickPersianTimelineDateRange(
      context,
      initialRange,
      firstWeekday: calendarWeekStartPreference.firstWeekday,
    ),
    occurredAtPicker: (context, initialDateTime) =>
        pickPersianTimelineDateTimeSelection(
      context,
      initialDateTime,
      firstWeekday: calendarWeekStartPreference.firstWeekday,
    ),
    reminderAtPicker: (context, initialDateTime) =>
        pickPersianFutureReminderDateTimeSelection(
      context,
      initialDateTime,
      firstWeekday: calendarWeekStartPreference.firstWeekday,
    ),
  );
  final toolsHub = TimelineToolsHub(
    manageTaxonomy: manageTaxonomy,
    manageProjects: manageProjects,
    legacyTimeline: legacyTimelineHome,
    themePreference: themePreference,
    dateOnlyReminderTimePreference: dateOnlyReminderTimePreference,
    calendarWeekStartPreference: calendarWeekStartPreference,
    calendarSystemPreference: calendarSystemPreference,
  );

  final trackedSubjectHome = TrackedSubjectHome(
    quickCapture: quickCapture,
    temporalContextRevision: temporalContextRevision,
    loadSubjects: loadSubjects,
    loadFollowUps: loadFollowUps,
    addFollowUp: addFollowUp,
    editTimelineItem: editTimelineItem,
    deleteTimelineItem: deleteTimelineItem,
    restoreTimelineItem: restoreTimelineItem,
    manageTaxonomy: manageTaxonomy,
    reminderScheduler: reminderScheduler,
    recordMedicationConsumption: recordMedicationConsumption,
    timeline: legacyTimelineHome,
    legacyTimeline: toolsHub,
  );

  runApp(
    ProjectScope(
      manageProjects: manageProjects,
      child: TrackedSubjectPdfScope(
        sharePdf: shareTrackedSubjectPdf,
        printPdf: printTrackedSubjectPdf,
        loadSubjects: loadSubjects.load,
        child: AnimatedBuilder(
          animation: calendarWeekStartPreference,
          builder: (context, child) => CalendarWeekStartScope(
            firstWeekday: calendarWeekStartPreference.firstWeekday,
            child: child!,
          ),
          child: YadNegarApp(
            temporalContextRevision: temporalContextRevision,
            refreshLocalTimezone: ensureLocalTimezone,
            systemTimeChanges:
                _systemTimeChangesChannel.receiveBroadcastStream(),
            refreshCalendarSystem:
                calendarSystemPreference.refreshSystemCalendar,
            calendarSystemPreference: calendarSystemPreference,
            themePreference: themePreference,
            reconcileReminders: () => reconcileTimelineReminders(
              scheduler: reminderScheduler,
              loadItems: repository.listNewestFirst,
            ),
            refreshWidgetProjection: widgetProjection.refresh,
            home: TimelineBackupScope(
              backupAction: () async {
                final temporaryDirectory = await getTemporaryDirectory();
                final snapshot = await backupService.createSnapshot(
                  temporaryDirectory,
                );
                await Share.shareXFiles(
                  <XFile>[XFile(snapshot.path)],
                  subject: 'پشتیبان یادنگار',
                  text: 'فایل پشتیبان یادنگار',
                );
              },
              encryptedBackupAction: (context) async {
                final password = await requestBackupPassword(
                  context,
                  confirmation: true,
                );
                if (password == null) return false;
                try {
                  final temporaryDirectory = await getTemporaryDirectory();
                  final snapshot =
                      await encryptedBackupService.createEncryptedSnapshot(
                    temporaryDirectory,
                    password: password,
                  );
                  await Share.shareXFiles(
                    <XFile>[XFile(snapshot.path)],
                    subject: 'پشتیبان رمزگذاری‌شده یادنگار',
                    text: 'فایل پشتیبان رمزگذاری‌شده یادنگار',
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('پشتیبان رمزگذاری‌شده آماده شد.'),
                      ),
                    );
                  }
                  return true;
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('ساخت پشتیبان رمزگذاری‌شده انجام نشد.'),
                      ),
                    );
                  }
                  return false;
                }
              },
              encryptedRestoreAction: (context) async {
                final password = await requestBackupPassword(
                  context,
                  confirmation: false,
                );
                if (password == null) return false;
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: <String>['ydb'],
                  withData: true,
                );
                if (result == null || result.files.isEmpty) return false;
                final selected = result.files.single;
                final bytes = selected.bytes ??
                    (selected.path == null
                        ? null
                        : await File(selected.path!).readAsBytes());
                if (bytes == null) return false;
                try {
                  await encryptedBackupService.restoreEncryptedSnapshot(
                    bytes,
                    password: password,
                  );
                  var reminderSyncFailed = false;
                  try {
                    await reminderScheduler.reconcile(
                      await repository.listNewestFirst(),
                    );
                  } catch (_) {
                    reminderSyncFailed = true;
                  }
                  try {
                    await widgetProjection.refresh();
                  } catch (_) {}
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          reminderSyncFailed
                              ? 'اطلاعات بازیابی شد؛ اما همگام‌سازی یادآورها انجام نشد.'
                              : 'بازیابی پشتیبان رمزگذاری‌شده با موفقیت انجام شد.',
                        ),
                      ),
                    );
                  }
                  return true;
                } on FormatException {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'رمز نادرست است یا فایل پشتیبان معتبر نیست.',
                        ),
                      ),
                    );
                  }
                  return false;
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'بازیابی پشتیبان رمزگذاری‌شده انجام نشد.',
                        ),
                      ),
                    );
                  }
                  return false;
                }
              },
              child: WidgetTaskRouter(
                taskRequest: widgetTaskRequest,
                temporalContextRevision: temporalContextRevision,
                loadSubjects: loadSubjects,
                loadFollowUps: loadFollowUps,
                addFollowUp: addFollowUp,
                editTimelineItem: editTimelineItem,
                reminderScheduler: reminderScheduler,
                recordMedicationConsumption: recordMedicationConsumption,
                child: trackedSubjectHome,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (!startupReminderSyncSucceeded) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _appScaffoldMessengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text('همگام‌سازی یادآورها با اطلاعات ذخیره‌شده انجام نشد.'),
        ),
      );
    });
  }
}

String _generateTimelineId() {
  final timestamp = DateTime.now().toUtc().microsecondsSinceEpoch;
  final randomPart =
      _secureRandom.nextInt(1 << 32).toRadixString(16).padLeft(8, '0');
  return '$timestamp-$randomPart';
}

class YadNegarApp extends StatefulWidget {
  const YadNegarApp({
    super.key,
    this.home = const TimelineScreen(),
    this.temporalContextRevision,
    this.refreshLocalTimezone,
    this.systemTimeChanges,
    this.refreshCalendarSystem,
    this.calendarSystemPreference,
    this.reconcileReminders,
    this.refreshWidgetProjection,
    this.themePreference,
  });

  final Widget home;
  final ValueNotifier<int>? temporalContextRevision;
  final Future<bool> Function()? refreshLocalTimezone;
  final Stream<dynamic>? systemTimeChanges;
  final Future<void> Function()? refreshCalendarSystem;
  final CalendarSystemPreference? calendarSystemPreference;
  final Future<bool> Function()? reconcileReminders;
  final Future<void> Function()? refreshWidgetProjection;
  final ThemeModePreference? themePreference;

  @override
  State<YadNegarApp> createState() => _YadNegarAppState();
}

class _YadNegarAppState extends State<YadNegarApp> with WidgetsBindingObserver {
  bool _isReconcilingReminders = false;
  StreamSubscription<dynamic>? _systemTimeChangesSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _listenToSystemTimeChanges(widget.systemTimeChanges);
    widget.themePreference?.addListener(_handleThemePreferenceChanged);
    widget.calendarSystemPreference?.addListener(_handleThemePreferenceChanged);
  }

  void _handleThemePreferenceChanged() {
    if (mounted) setState(() {});
  }

  void _listenToSystemTimeChanges(Stream<dynamic>? changes) {
    unawaited(_systemTimeChangesSubscription?.cancel());
    _systemTimeChangesSubscription = changes?.listen(
      (_) => _reconcileRemindersOnResume(),
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('YadNegar: system time change listener failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      },
    );
  }

  @override
  void didUpdateWidget(covariant YadNegarApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.themePreference != widget.themePreference) {
      oldWidget.themePreference?.removeListener(_handleThemePreferenceChanged);
      widget.themePreference?.addListener(_handleThemePreferenceChanged);
    }
    if (oldWidget.calendarSystemPreference != widget.calendarSystemPreference) {
      oldWidget.calendarSystemPreference
          ?.removeListener(_handleThemePreferenceChanged);
      widget.calendarSystemPreference
          ?.addListener(_handleThemePreferenceChanged);
    }
    if (oldWidget.systemTimeChanges != widget.systemTimeChanges) {
      _listenToSystemTimeChanges(widget.systemTimeChanges);
    }
  }

  @override
  void dispose() {
    widget.themePreference?.removeListener(_handleThemePreferenceChanged);
    widget.calendarSystemPreference
        ?.removeListener(_handleThemePreferenceChanged);
    unawaited(_systemTimeChangesSubscription?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reconcileRemindersOnResume();
    }
  }

  void _showReminderSyncFailure() {
    if (!mounted) return;
    _appScaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text(
          'همگام‌سازی یادآورها با اطلاعات ذخیره‌شده انجام نشد.',
        ),
      ),
    );
  }

  void _showCalendarSystemRefreshFailure() {
    if (!mounted) return;
    _appScaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text('به‌روزرسانی تقویم دستگاه انجام نشد.'),
      ),
    );
  }

  Future<void> _reconcileRemindersOnResume() async {
    final reconcile = widget.reconcileReminders;
    final refreshProjection = widget.refreshWidgetProjection;
    if ((widget.refreshLocalTimezone == null &&
            reconcile == null &&
            refreshProjection == null) ||
        _isReconcilingReminders) {
      return;
    }

    _isReconcilingReminders = true;
    try {
      var calendarReady = true;
      try {
        await widget.refreshCalendarSystem?.call();
      } catch (_) {
        // Calendar preference refresh is independent from timezone refresh.
        // A calendar adapter failure must not block safe reminder rescheduling.
        calendarReady = false;
      }

      var timezoneReady = true;
      try {
        // Refresh the device IANA zone before reconciling local wall-clock
        // reminders. If the platform cannot provide a valid zone, keep the
        // previously scheduled notifications rather than rescheduling them
        // against stale timezone data.
        timezoneReady = await widget.refreshLocalTimezone?.call() ?? true;
      } catch (_) {
        timezoneReady = false;
      }

      // Notify every mounted temporal consumer after the device context has
      // been refreshed (or its refresh attempt has failed). Consumers reload
      // persisted Timeline records from SQLite; this notifier is not a data
      // store and does not replace the canonical repository.
      final revision = widget.temporalContextRevision;
      if (revision != null) revision.value = revision.value + 1;

      if (!calendarReady) {
        _showCalendarSystemRefreshFailure();
      }

      if (!timezoneReady) {
        _showReminderSyncFailure();
      } else if (reconcile != null) {
        try {
          final succeeded = await reconcile();
          if (!succeeded) _showReminderSyncFailure();
        } catch (_) {
          _showReminderSyncFailure();
        }
      }

      try {
        await refreshProjection?.call();
      } catch (_) {
        // Projection refresh is best-effort; persisted Timeline data remains
        // authoritative and the next mutation/resume retries it.
      }
    } finally {
      _isReconcilingReminders = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: _appScaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      title: 'یادنگار',
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: YadNegarTheme.light(),
      darkTheme: YadNegarTheme.dark(),
      themeMode: widget.themePreference?.themeMode ?? ThemeMode.system,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: widget.home,
    );
  }
}
