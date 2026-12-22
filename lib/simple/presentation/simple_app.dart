import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';

import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/yadnegar_outlined_item_card.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yadnegar/core/presentation/persian_date_picker.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';
import 'package:yadnegar/simple/data/simple_event_repository.dart';
import 'package:yadnegar/theme/app_theme.dart';

typedef SimpleBackupExportHandler = Future<void> Function(String backupJson);
typedef SimpleBackupImportHandler = Future<String?> Function();

class SimpleYadNegarApp extends StatelessWidget {
  const SimpleYadNegarApp({
    super.key,
    required this.repository,
    DateTime Function()? now,
    this.backupExporter,
    this.backupImporter,
  }) : now = now ?? DateTime.now;

  final SimpleEventStore repository;
  final DateTime Function() now;
  final SimpleBackupExportHandler? backupExporter;
  final SimpleBackupImportHandler? backupImporter;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'یادنگار نسخه ساده',
        locale: const Locale('fa'),
        theme: YadNegarTheme.light(),
        darkTheme: YadNegarTheme.dark(),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: SimpleEventsScreen(
          repository: repository,
          now: now,
          backupExporter: backupExporter,
          backupImporter: backupImporter,
        ),
      );
}

class SimpleEventsScreen extends StatefulWidget {
  const SimpleEventsScreen({
    super.key,
    required this.repository,
    this.now = DateTime.now,
    this.backupExporter,
    this.backupImporter,
  });

  final SimpleEventStore repository;
  final DateTime Function() now;
  final SimpleBackupExportHandler? backupExporter;
  final SimpleBackupImportHandler? backupImporter;

  @override
  State<SimpleEventsScreen> createState() => _SimpleEventsScreenState();
}

class _SimpleEventsScreenState extends State<SimpleEventsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PersianDateTimeFormatter _formatter = const PersianDateTimeFormatter();
  List<SimpleEvent> _events = const <SimpleEvent>[];
  bool _loading = true;
  String? _error;
  _SimpleEventSort _sort = _SimpleEventSort.workDate;
  bool _ascending = false;
  bool _historyAscending = false;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applySearch);
    _load();
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_applySearch)
      ..dispose();
    super.dispose();
  }

  void _applySearch() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    try {
      final events = await widget.repository.listEvents();
      if (!mounted) return;
      setState(() {
        _events = events;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'خواندن اطلاعات انجام نشد.';
      });
    }
  }

  List<SimpleEvent> get _visibleEvents {
    final query = _searchController.text.trim().toLowerCase();
    final visible = _events.where(
      (event) =>
          query.isEmpty ||
          event.title.toLowerCase().contains(query) ||
          event.entries.any((entry) => entry.text.toLowerCase().contains(query)),
    ).toList();
    visible.sort(_compareEvents);
    return visible;
  }

  int _compareEvents(SimpleEvent a, SimpleEvent b) {
    int result;
    switch (_sort) {
      case _SimpleEventSort.workDate:
        final aDate = _latestWorkDate(a);
        final bDate = _latestWorkDate(b);
        if (aDate == null && bDate == null) {
          result = 0;
        } else if (aDate == null) {
          return 1;
        } else if (bDate == null) {
          return -1;
        } else {
          result = aDate.compareTo(bDate);
        }
      case _SimpleEventSort.title:
        result = a.title.toLowerCase().compareTo(b.title.toLowerCase());
      case _SimpleEventSort.createdAt:
        result = a.createdAt.compareTo(b.createdAt);
    }
    return _ascending ? result : -result;
  }

  DateTime? _latestWorkDate(SimpleEvent event) {
    if (event.entries.isEmpty) return null;
    return event.entries
        .map((entry) => entry.occurredAt)
        .reduce((a, b) => a.isAfter(b) ? a : b);
  }

  String get _sortLabel {
    final key = switch (_sort) {
      _SimpleEventSort.workDate => 'تاریخ کار',
      _SimpleEventSort.title => 'عنوان',
      _SimpleEventSort.createdAt => 'تاریخ ایجاد',
    };
    final direction = _ascending ? 'از اول به آخر' : 'از آخر به اول';
    return '$key · $direction';
  }

  void _selectSort(String value) {
    setState(() {
      _sort = switch (value.split(':').first) {
        'title' => _SimpleEventSort.title,
        'createdAt' => _SimpleEventSort.createdAt,
        _ => _SimpleEventSort.workDate,
      };
      _ascending = value.endsWith(':asc');
    });
  }

  Future<void> _exportBackup() async {
    try {
      final backup = await widget.repository.createBackup();
      final exporter = widget.backupExporter;
      if (exporter != null) {
        await exporter(backup);
      } else {
        final directory = await getTemporaryDirectory();
        final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
        final backupFile = File(
          '${directory.path}/yadnegar-simple-backup-$timestamp.json',
        );
        await backupFile.writeAsString(backup, flush: true);
        await Share.shareXFiles(
          <XFile>[XFile(backupFile.path)],
          text: 'نسخه پشتیبان یادنگار ساده',
        );
      }
    } catch (_) {
      if (mounted) _showMessage('تهیه نسخه پشتیبان انجام نشد.');
    }
  }


  Future<String?> _pickBackupContents() async {
    final selection = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['json'],
    );
    if (selection == null || selection.files.isEmpty) return null;
    final path = selection.files.single.path;
    if (path == null) {
      throw StateError('Selected backup file has no readable path.');
    }
    return File(path).readAsString();
  }

  Future<void> _restoreBackup() async {
    try {
      final importer = widget.backupImporter;
      final backup = importer != null
          ? await importer()
          : await _pickBackupContents();
      if (!mounted || backup == null) return;
      final confirmed = await _confirm(
        context,
        title: 'بازیابی نسخه پشتیبان',
        message: 'اطلاعات فعلی با اطلاعات نسخه پشتیبان جایگزین می‌شود. ادامه می‌دهید؟',
        confirmLabel: 'بازیابی',
      );
      if (!mounted || !confirmed) return;
      await widget.repository.restoreBackup(backup);
      await _load();
      if (mounted) _showMessage('اطلاعات با موفقیت بازیابی شد.');
    } catch (_) {
      if (mounted) _showMessage('فایل پشتیبان معتبر نیست یا بازیابی انجام نشد؛ اطلاعات قبلی حفظ شد.');
    }
  }

  Future<void> _addEvent() async {
    final title = await _showEventTitleDialog(context);
    if (!mounted || title == null || title.trim().isEmpty) return;
    try {
      await widget.repository.addEvent(title);
      await _load();
    } catch (_) {
      if (mounted) _showMessage('ثبت کار انجام نشد.');
    }
  }

  Future<void> _quickAddEntry(SimpleEvent event) async {
    final draft = await _showEntryEditor(context);
    if (!mounted || draft == null) return;
    try {
      await widget.repository.addEntry(event.id, draft);
      await _load();
    } catch (_) {
      if (mounted) _showMessage('ثبت پیگیری انجام نشد.');
    }
  }

  Future<void> _editEvent(SimpleEvent event) async {
    final title = await _showEventTitleDialog(context, initial: event.title);
    if (!mounted || title == null || title.trim().isEmpty) return;
    try {
      await widget.repository.renameEvent(event.id, title);
      await _load();
    } catch (_) {
      if (mounted) _showMessage('ویرایش کار انجام نشد.');
    }
  }

  Future<void> _deleteEvent(SimpleEvent event) async {
    final confirmed = await _confirm(
      context,
      title: 'حذف کار',
      message: 'این کار و تمام پیگیری‌های آن حذف شود؟',
    );
    if (!mounted || !confirmed) return;
    try {
      await widget.repository.deleteEvent(event.id);
      await _load();
    } catch (_) {
      if (mounted) _showMessage('حذف کار انجام نشد.');
    }
  }

  Future<void> _editEntryForEvent(SimpleEvent event, SimpleEntry entry) async {
    final draft = await _showEntryEditor(context, initial: entry);
    if (!mounted || draft == null) return;
    try {
      await widget.repository.updateEntry(event.id, entry.id, draft);
      await _load();
    } catch (_) {
      if (mounted) _showMessage('ویرایش پیگیری انجام نشد.');
    }
  }

  Future<void> _deleteEntryForEvent(SimpleEvent event, SimpleEntry entry) async {
    final confirmed = await _confirm(
      context,
      title: 'حذف پیگیری',
      message: 'این پیگیری حذف شود؟',
    );
    if (!mounted || !confirmed) return;
    try {
      await widget.repository.deleteEntry(event.id, entry.id);
      await _load();
    } catch (_) {
      if (mounted) _showMessage('حذف پیگیری انجام نشد.');
    }
  }

  Future<void> _openEvent(SimpleEvent event) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SimpleEventDetailScreen(
          repository: widget.repository,
          eventId: event.id,
          now: widget.now,
        ),
      ),
    );
    await _load();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final events = _visibleEvents;
    final historyEntries = _events
        .expand((event) => event.entries.map((entry) => (event: event, entry: entry)))
        .where((item) {
          final query = _searchController.text.trim().toLowerCase();
          return query.isEmpty ||
              item.entry.text.toLowerCase().contains(query) ||
              item.event.title.toLowerCase().contains(query);
        })
        .toList()
      ..sort((a, b) => _historyAscending
          ? a.entry.occurredAt.compareTo(b.entry.occurredAt)
          : _compareEntriesNewestFirst(a.entry, b.entry));
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Row(
              children: [
                const SizedBox(width: 48),
                Expanded(
                  child: Text(
                    'بسم الله الرحمن الرحیم',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'پشتیبان‌گیری',
                  onSelected: (value) {
                    if (value == 'export') {
                      _exportBackup();
                    } else if (value == 'restore') {
                      _restoreBackup();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'export',
                      child: Text('تهیه نسخه پشتیبان'),
                    ),
                    PopupMenuItem(
                      value: 'restore',
                      child: Text('بازیابی نسخه پشتیبان'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: _selectedTab == 0 ? 'جست‌وجو در موضوعات' : 'جست‌وجو در تاریخچه',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'پاک کردن',
                              onPressed: _searchController.clear,
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
                if (_selectedTab == 0)
                  PopupMenuButton<String>(
                    tooltip: _sortLabel,
                    onSelected: _selectSort,
                    icon: const Icon(Icons.sort),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'workDate:asc', child: Text('تاریخ کار · از اول به آخر')),
                      PopupMenuItem(value: 'workDate:desc', child: Text('تاریخ کار · از آخر به اول')),
                      PopupMenuItem(value: 'title:asc', child: Text('عنوان · از اول به آخر')),
                      PopupMenuItem(value: 'title:desc', child: Text('عنوان · از آخر به اول')),
                      PopupMenuItem(value: 'createdAt:asc', child: Text('تاریخ ایجاد · از اول به آخر')),
                      PopupMenuItem(value: 'createdAt:desc', child: Text('تاریخ ایجاد · از آخر به اول')),
                    ],
                  )
                else
                  PopupMenuButton<String>(
                    tooltip: _historyAscending
                        ? 'تاریخچه · قدیمی‌تر به جدیدتر'
                        : 'تاریخچه · جدیدتر به قدیمی‌تر',
                    onSelected: (value) => setState(
                      () => _historyAscending = value == 'oldest',
                    ),
                    icon: const Icon(Icons.sort),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'newest',
                        child: Text('تاریخ پیگیری · جدیدتر به قدیمی‌تر'),
                      ),
                      PopupMenuItem(
                        value: 'oldest',
                        child: Text('تاریخ پیگیری · قدیمی‌تر به جدیدتر'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? _SimpleMessageState(
                        message: _error!,
                        actionLabel: 'تلاش دوباره',
                        onAction: _load,
                      )
                    : _selectedTab == 0
                        ? events.isEmpty
                            ? _SimpleMessageState(
                                message: _searchController.text.isEmpty
                                    ? 'هنوز کاری ثبت نشده است.'
                                    : 'موردی پیدا نشد.',
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                itemCount: events.length,
                                separatorBuilder: (_, __) => const SizedBox(height: YadNegarOutlinedItemCard.gap),
                                itemBuilder: (context, index) {
                                  final event = events[index];
                                  final latest = event.entries.isEmpty
                                      ? null
                                      : (event.entries.toList()
                                            ..sort(_compareEntriesNewestFirst))
                                          .first;
                                  return Dismissible(
                                    key: ValueKey<String>('simple-event-${event.id}'),
                                    direction: DismissDirection.horizontal,
                                    confirmDismiss: (_) async {
                                      await _quickAddEntry(event);
                                      return false;
                                    },
                                    background: const _QuickAddEntrySwipeBackground(
                                      alignment: Alignment.centerLeft,
                                    ),
                                    secondaryBackground:
                                        const _QuickAddEntrySwipeBackground(
                                      alignment: Alignment.centerRight,
                                    ),
                                    child: YadNegarOutlinedItemCard(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          ListTile(
                                            contentPadding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 2,
                                            ),
                                            title: Text(
                                              event.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                            subtitle: Padding(
                                              padding: const EdgeInsets.only(top: 5),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  if (latest == null)
                                                    TextButton.icon(
                                                      key: ValueKey<String>('add-entry-${event.id}'),
                                                      onPressed: () => _quickAddEntry(event),
                                                      icon: const Icon(Icons.add_comment_outlined, size: 16),
                                                      label: const Text(
                                                        'افزودن پیگیری',
                                                        maxLines: 1,
                                                        softWrap: false,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                      style: TextButton.styleFrom(
                                                        padding: EdgeInsets.zero,
                                                        minimumSize: const Size(0, 32),
                                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                      ),
                                                    )
                                                  else ...[
                                                    _ExpandableHistoryText(
                                                      text: latest.text,
                                                      style: Theme.of(context).textTheme.bodySmall,
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Row(
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: [
                                                            Text(
                                                              _formatter.formatDate(latest.occurredAt),
                                                              style: Theme.of(context).textTheme.bodySmall,
                                                            ),
                                                            const SizedBox(width: 4),
                                                            _TimeCapsule(
                                                              time: _formatter.formatTime(latest.occurredAt),
                                                              onTap: () => _quickAddEntry(event),
                                                            ),
                                                          ],
                                                        ),
                                                        _ElapsedSinceLabel(
                                                          occurredAt: latest.occurredAt,
                                                          formatter: _formatter,
                                                          now: widget.now,
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            trailing: PopupMenuButton<String>(
                                              tooltip: 'گزینه‌ها',
                                              onSelected: (value) {
                                                if (value == 'edit') _editEvent(event);
                                                if (value == 'delete') _deleteEvent(event);
                                              },
                                              itemBuilder: (_) => const [
                                                PopupMenuItem(value: 'edit', child: Text('ویرایش')),
                                                PopupMenuItem(value: 'delete', child: Text('حذف')),
                                              ],
                                            ),
                                            onTap: () => _openEvent(event),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                        : historyEntries.isEmpty
                            ? _SimpleMessageState(
                                message: _searchController.text.isEmpty
                                    ? 'هنوز پیگیری‌ای ثبت نشده است.'
                                    : 'موردی پیدا نشد.',
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                itemCount: historyEntries.length,
                                separatorBuilder: (_, __) => const SizedBox(height: YadNegarOutlinedItemCard.gap),
                                itemBuilder: (context, index) {
                                  final item = historyEntries[index];
                                  return YadNegarOutlinedItemCard(
                                    child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 5,
                                    ),
                                    title: _ExpandableHistoryText(text: item.entry.text),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 5),
                                      child: Wrap(
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        spacing: 8,
                                        runSpacing: 4,
                                        children: [
                                          Text(
                                            item.event.title,
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                          _ElapsedSinceLabel(
                                            occurredAt: item.entry.occurredAt,
                                            formatter: _formatter,
                                            now: widget.now,
                                          ),
                                          Text(
                                            _formatter.formatDate(item.entry.occurredAt),
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                          _TimeCapsule(
                                            time: _formatter.formatTime(item.entry.occurredAt),
                                            onTap: () => _quickAddEntry(item.event),
                                          ),
                                        ],
                                      ),
                                    ),
                                    trailing: PopupMenuButton<String>(
                                      tooltip: 'گزینه‌های پیگیری',
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _editEntryForEvent(item.event, item.entry);
                                        }
                                        if (value == 'delete') {
                                          _deleteEntryForEvent(item.event, item.entry);
                                        }
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(value: 'edit', child: Text('ویرایش')),
                                        PopupMenuItem(value: 'delete', child: Text('حذف')),
                                      ],
                                    ),
                                    onTap: () => _openEvent(item.event),
                                  ),
                                  );
                                },
                              ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.topic_outlined),
            selectedIcon: Icon(Icons.topic),
            label: 'موضوعات',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history_toggle_off),
            label: 'تاریخچه',
          ),
        ],
      ),
      floatingActionButton: _selectedTab == 0
          ? FloatingActionButton.extended(
              onPressed: _addEvent,
              icon: const Icon(Icons.add),
              label: const Text('کار جدید'),
            )
          : null,
    );
  }
}

class SimpleEventDetailScreen extends StatefulWidget {
  const SimpleEventDetailScreen({
    super.key,
    required this.repository,
    required this.eventId,
    this.now = DateTime.now,
  });

  final SimpleEventStore repository;
  final String eventId;
  final DateTime Function() now;

  @override
  State<SimpleEventDetailScreen> createState() => _SimpleEventDetailScreenState();
}

class _SimpleEventDetailScreenState extends State<SimpleEventDetailScreen> {
  final PersianDateTimeFormatter _formatter = const PersianDateTimeFormatter();
  SimpleEvent? _event;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final event = await widget.repository.getEvent(widget.eventId);
      if (!mounted) return;
      setState(() {
        _event = event;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'خواندن پیگیری‌ها انجام نشد.';
      });
    }
  }

  Future<void> _addEntry() async {
    final draft = await _showEntryEditor(context);
    if (!mounted || draft == null) return;
    try {
      await widget.repository.addEntry(widget.eventId, draft);
      await _load();
    } catch (_) {
      if (mounted) _message('ثبت پیگیری انجام نشد.');
    }
  }

  Future<void> _editEntry(SimpleEntry entry) async {
    final draft = await _showEntryEditor(context, initial: entry);
    if (!mounted || draft == null) return;
    try {
      await widget.repository.updateEntry(widget.eventId, entry.id, draft);
      await _load();
    } catch (_) {
      if (mounted) _message('ویرایش پیگیری انجام نشد.');
    }
  }

  Future<void> _deleteEntry(SimpleEntry entry) async {
    final confirmed = await _confirm(
      context,
      title: 'حذف پیگیری',
      message: 'این پیگیری حذف شود؟',
    );
    if (!mounted || !confirmed) return;
    try {
      await widget.repository.deleteEntry(widget.eventId, entry.id);
      await _load();
    } catch (_) {
      if (mounted) _message('حذف پیگیری انجام نشد.');
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    final event = _event;
    final entries = event?.entries.toList()
      ?..sort(_compareEntriesNewestFirst);
    return Scaffold(
      appBar: AppBar(
        title: Text(event?.title ?? 'کار'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _SimpleMessageState(
                  message: _error!,
                  actionLabel: 'تلاش دوباره',
                  onAction: _load,
                )
              : event == null
                  ? const _SimpleMessageState(message: 'این کار پیدا نشد.')
                  : entries!.isEmpty
                      ? const _SimpleMessageState(message: 'هنوز پیگیری‌ای ثبت نشده است.')
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                          itemCount: entries.length,
                          separatorBuilder: (_, __) => const SizedBox(height: YadNegarOutlinedItemCard.gap),
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            return YadNegarOutlinedItemCard(
                              child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 8,
                              ),
                              title: _ExpandableHistoryText(text: entry.text),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _formatter.formatFullDateTime(entry.occurredAt),
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 2),
                                    _ElapsedSinceLabel(
                                      occurredAt: entry.occurredAt,
                                      formatter: _formatter,
                                      now: widget.now,
                                    ),
                                  ],
                                ),
                              ),
                                                             trailing: PopupMenuButton<String>(
                                 tooltip: 'گزینه‌ها',
                                 onSelected: (value) {
                                   if (value == 'edit') _editEntry(entry);
                                   if (value == 'delete') _deleteEntry(entry);
                                 },
                                 itemBuilder: (_) => const [
                                   PopupMenuItem(value: 'edit', child: Text('ویرایش')),
                                   PopupMenuItem(value: 'delete', child: Text('حذف')),
                                 ],
                               ),
                               ),
                             );
                           },
                         ),
      floatingActionButton: event == null || _loading
          ? null
          : FloatingActionButton.extended(
              onPressed: _addEntry,
              icon: const Icon(Icons.add),
              label: const Text('ثبت پیگیری'),
            ),
    );
  }
}


class _TimeCapsule extends StatelessWidget {
  const _TimeCapsule({required this.time, required this.onTap});

  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        key: const ValueKey('simple-time-capsule'),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
            child: Text(
              time,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ),
      );
}

class _ExpandableHistoryText extends StatefulWidget {
  const _ExpandableHistoryText({required this.text, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<_ExpandableHistoryText> createState() => _ExpandableHistoryTextState();
}

class _ExpandableHistoryTextState extends State<_ExpandableHistoryText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = widget.style ?? Theme.of(context).textTheme.bodyLarge;
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final fullTextPainter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: direction,
          maxLines: 2,
        )..layout(maxWidth: constraints.maxWidth);
        final hasMore = fullTextPainter.didExceedMaxLines;

        if (_expanded || !hasMore) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_expanded)
                GestureDetector(
                  key: const ValueKey('simple-history-collapse'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _expanded = false),
                  child: Text(
                    widget.text,
                    style: style,
                    maxLines: null,
                    overflow: TextOverflow.clip,
                  ),
                )
              else
                Text(
                  widget.text,
                  style: style,
                  maxLines: 2,
                  overflow: TextOverflow.clip,
                ),
            ],
          );
        }

        // Reserve room for the tappable suffix so "..." stays at the end
        // of the second visible line instead of dropping to a separate row.
        var low = 0;
        var high = widget.text.length;
        while (low < high) {
          final middle = (low + high + 1) ~/ 2;
          final candidatePainter = TextPainter(
            text: TextSpan(text: '${widget.text.substring(0, middle)}...', style: style),
            textDirection: direction,
            maxLines: 2,
          )..layout(maxWidth: constraints.maxWidth);
          if (candidatePainter.didExceedMaxLines) {
            high = middle - 1;
          } else {
            low = middle;
          }
        }

        final visibleText = widget.text.substring(0, low).trimRight();
        final ellipsisStyle = style?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontSize: (style.fontSize ?? 14) + 5,
          fontWeight: FontWeight.w900,
        );
        return RichText(
          textDirection: direction,
          maxLines: 2,
          overflow: TextOverflow.clip,
          text: TextSpan(
            style: style,
            children: [
              TextSpan(text: visibleText),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: GestureDetector(
                  key: const ValueKey('simple-history-expand'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _expanded = true),
                  child: Text('...', style: ellipsisStyle),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ElapsedSinceLabel extends StatefulWidget {
  const _ElapsedSinceLabel({
    required this.occurredAt,
    required this.formatter,
    required this.now,
  });

  final DateTime occurredAt;
  final PersianDateTimeFormatter formatter;
  final DateTime Function() now;

  @override
  State<_ElapsedSinceLabel> createState() => _ElapsedSinceLabelState();
}

class _ElapsedSinceLabelState extends State<_ElapsedSinceLabel> {
  Timer? _minuteTicker;

  @override
  void initState() {
    super.initState();
    _minuteTicker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _minuteTicker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now();
    final occurredAt = widget.occurredAt;
    if (now.isBefore(occurredAt)) return const SizedBox.shrink();

    final startJalali = widget.formatter.toJalali(occurredAt);
    final nowJalali = widget.formatter.toJalali(now);
    var totalMonths =
        (nowJalali.year - startJalali.year) * 12 +
        nowJalali.month -
        startJalali.month;

    DateTime jalaliMonthAnchor(int monthOffset) {
      final absoluteMonth = startJalali.month - 1 + monthOffset;
      final year = startJalali.year + absoluteMonth ~/ 12;
      final month = absoluteMonth % 12 + 1;
      final lastDay = widget.formatter.daysInJalaliMonth(year, month);
      final day = startJalali.day > lastDay ? lastDay : startJalali.day;
      return widget.formatter.toGregorian(
        JalaliDate(year, month, day),
        hour: occurredAt.hour,
        minute: occurredAt.minute,
        second: occurredAt.second,
        millisecond: occurredAt.millisecond,
      );
    }

    while (totalMonths > 0 && jalaliMonthAnchor(totalMonths).isAfter(now)) {
      totalMonths--;
    }
    while (jalaliMonthAnchor(totalMonths + 1).isBefore(now) ||
        jalaliMonthAnchor(totalMonths + 1).isAtSameMomentAs(now)) {
      totalMonths++;
    }
    final cursor = jalaliMonthAnchor(totalMonths);
    final years = totalMonths ~/ 12;
    final months = totalMonths % 12;
    var remainder = now.difference(cursor);
    final days = remainder.inDays;
    remainder -= Duration(days: days);
    final hours = remainder.inHours;
    remainder -= Duration(hours: hours);
    final minutes = remainder.inMinutes;

    final parts = <String>[];
    void addPart(int value, String unit) {
      if (value > 0) parts.add('${widget.formatter.persianDigits('$value')} $unit');
    }

    addPart(years, 'سال');
    addPart(months, 'ماه');
    addPart(days, 'روز');
    addPart(hours, 'ساعت');
    addPart(minutes, 'دقیقه');

    final label = parts.isEmpty
        ? 'کمتر از ۱ دقیقه'
        : parts.join('، ');

    return Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Colors.green.shade700,
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

enum _SimpleEventSort { workDate, title, createdAt }

int _compareEntriesNewestFirst(SimpleEntry a, SimpleEntry b) {
  final byOccurredAt = b.occurredAt.compareTo(a.occurredAt);
  return byOccurredAt != 0
      ? byOccurredAt
      : b.createdAt.compareTo(a.createdAt);
}

class _QuickAddEntrySwipeBackground extends StatelessWidget {
  const _QuickAddEntrySwipeBackground({required this.alignment});

  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Container(
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: Theme.of(context).colorScheme.secondaryContainer,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_comment_outlined),
            SizedBox(width: 8),
            Text('ثبت پیگیری'),
          ],
        ),
      );
}

class _SimpleMessageState extends StatelessWidget {
  const _SimpleMessageState({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 12),
                TextButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      );
}

Future<String?> _showEventTitleDialog(
  BuildContext context, {
  String initial = '',
}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _SimpleEventTitleDialog(initial: initial),
    );

class _SimpleEventTitleDialog extends StatefulWidget {
  const _SimpleEventTitleDialog({required this.initial});

  final String initial;

  @override
  State<_SimpleEventTitleDialog> createState() =>
      _SimpleEventTitleDialogState();
}

class _SimpleEventTitleDialogState extends State<_SimpleEventTitleDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.initial.isEmpty ? 'کار جدید' : 'ویرایش کار'),
        content: TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'عنوان کار'),
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('لغو'),
          ),
          FilledButton(
            onPressed: _submit,
            child: const Text('ذخیره'),
          ),
        ],
      );
}

Future<SimpleEntryDraft?> _showEntryEditor(
  BuildContext context, {
  SimpleEntry? initial,
}) =>
    showModalBottomSheet<SimpleEntryDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _SimpleEntryEditorSheet(initial: initial),
    );

class _SimpleEntryEditorSheet extends StatefulWidget {
  const _SimpleEntryEditorSheet({this.initial});

  final SimpleEntry? initial;

  @override
  State<_SimpleEntryEditorSheet> createState() =>
      _SimpleEntryEditorSheetState();
}

class _SimpleEntryEditorSheetState extends State<_SimpleEntryEditorSheet> {
  late final TextEditingController _controller;
  late DateTime _occurredAt;
  final PersianDateTimeFormatter _formatter = const PersianDateTimeFormatter();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial?.text ?? '');
    _occurredAt = widget.initial?.occurredAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showYadNegarPersianDatePicker(
      context: context,
      initialDate: _occurredAt,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _occurredAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _occurredAt.hour,
        _occurredAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showYadNegarPersianTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _occurredAt = DateTime(
        _occurredAt.year,
        _occurredAt.month,
        _occurredAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _save() {
    final text = _controller.text.trim();
    Navigator.of(context).pop(
      SimpleEntryDraft(
        text: text.isEmpty ? 'پیگیری' : text,
        occurredAt: _occurredAt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom +
              20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.initial == null ? 'پیگیری جدید' : 'ویرایش پیگیری',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              autofocus: true,
              minLines: 3,
              maxLines: 5,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'متن پیگیری را بنویسید',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(_formatter.formatDate(_occurredAt)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time),
                    label: Text(_formatter.formatTime(_occurredAt)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('لغو'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _save,
                    child: const Text('ذخیره'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'حذف',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('لغو'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    ) ??
    false;
