import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_item_card.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_duration_formatter.dart';
import 'package:flutter/services.dart';
import 'package:yadnegar/features/timeline/application/export_timeline_text.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_backup_scope.dart';

typedef TimelineClipboardWriter = Future<void> Function(String text);

enum TimelineReminderPresenceFilter {
  all,
  withReminder,
  withoutReminder,
}

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({
    super.key,
    this.items = const <TimelineItem>[],
    this.subjectTitlesById = const <String, String>{},
    this.isLoading = false,
    this.errorMessage,
    this.onQuickCapture,
    this.onItemTap,
    this.clipboardWriter,
    this.searchController,
    this.selectedFilterType,
    this.hasActiveSearch = false,
    this.onSearchChanged,
    this.onTypeFilterChanged,
    this.onClearSearch,
    this.dateRangeLabel,
    this.onDateRangeTap,
    this.onDateRangeClear,
    this.onRestoreSnapshot,
    this.dateTimeFormatter = const PersianDateTimeFormatter(),
    this.durationFormatter = const PersianDurationFormatter(),
    this.clock = DateTime.now,
  });

  final List<TimelineItem> items;
  final Map<String, String> subjectTitlesById;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onQuickCapture;
  final ValueChanged<TimelineItem>? onItemTap;
  final TimelineClipboardWriter? clipboardWriter;
  final TextEditingController? searchController;
  final TimelineItemType? selectedFilterType;
  final bool hasActiveSearch;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<TimelineItemType?>? onTypeFilterChanged;
  final VoidCallback? onClearSearch;
  final String? dateRangeLabel;
  final VoidCallback? onDateRangeTap;
  final VoidCallback? onDateRangeClear;
  final VoidCallback? onRestoreSnapshot;
  final PersianDateTimeFormatter dateTimeFormatter;
  final PersianDurationFormatter durationFormatter;
  final DateTime Function() clock;

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  bool get _hasActiveSearch => widget.hasActiveSearch;

  List<TimelineItem> get _visibleItems => widget.items;

  @override
  Widget build(BuildContext context) {
    final backupScope = TimelineBackupScope.maybeOf(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 56,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'بسم الله الرحمن الرحیم',
              key: const Key('home-bismillah'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    fontWeight: AppFontWeights.regular,
                    color: Colors.white,
                  ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          if (widget.onRestoreSnapshot != null)
            IconButton(
              key: const Key('timeline-restore-action'),
              tooltip: 'بازیابی پشتیبان',
              onPressed: widget.isLoading ? null : widget.onRestoreSnapshot,
              icon: const Icon(Icons.restore_page_outlined),
            ),
          if (backupScope != null)
            IconButton(
              key: const Key('timeline-backup-action'),
              tooltip: 'پشتیبان‌گیری',
              onPressed: widget.isLoading
                  ? null
                  : () => _shareBackup(context, backupScope.backupAction),
              icon: const Icon(Icons.backup_outlined),
            ),
          IconButton(
            key: const Key('timeline-export-action'),
            tooltip: 'کپی موضوعات نمایش‌داده‌شده',
            onPressed: widget.isLoading ? null : () => _copyExport(context),
            icon: const Icon(Icons.copy_all_outlined),
          ),
        ],
      ),
      body: _buildPageBody(),
      floatingActionButton: Theme(
        // Match the circular FABs without removing focus or splash feedback.
        data: Theme.of(context).copyWith(
          shadowColor: Theme.of(context).colorScheme.shadow.withValues(
                alpha: Theme.of(context).brightness == Brightness.light
                    ? YadNegarShadowOpacity.floatingActionLight
                    : YadNegarShadowOpacity.floatingActionDark,
              ),
        ),
        child: FloatingActionButton.extended(
          key: const Key('quick-capture-action'),
          onPressed: widget.onQuickCapture,
          tooltip: 'ثبت سریع',
          icon: const Icon(Icons.add),
          label: const Text('ثبت سریع'),
        ),
      ),
    );
  }

  Future<void> _shareBackup(
    BuildContext context,
    TimelineBackupAction backupAction,
  ) async {
    try {
      await backupAction();
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('فایل پشتیبان برای اشتراک‌گذاری آماده شد.')),
      );
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('پشتیبان‌گیری انجام نشد.')),
      );
    }
  }

  Future<void> _copyExport(BuildContext context) async {
    final text = const ExportTimelineText().export(_visibleItems);
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('موضوعی برای کپی وجود ندارد.')),
      );
      return;
    }

    try {
      final writer = widget.clipboardWriter ?? _writeClipboard;
      await writer(text);
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('خروجی Timeline کپی شد.')),
      );
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('کپی خروجی انجام نشد.')),
      );
    }
  }

  Future<void> _writeClipboard(String text) {
    return Clipboard.setData(ClipboardData(text: text));
  }

  Widget _buildPageBody() {
    final hasSearchControls =
        widget.searchController != null && widget.onSearchChanged != null;
    final hasDateControls = widget.onDateRangeTap != null;
    if (!hasSearchControls && !hasDateControls) {
      return _buildContent();
    }

    return Column(
      children: [
        if (hasSearchControls) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('timeline-search-input'),
                    controller: widget.searchController,
                    onChanged: widget.onSearchChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: 'جستجو در یادنگار',
                      hintText: 'متن موضوع را جستجو کنید',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: widget.searchController!.text.isEmpty
                          ? null
                          : IconButton(
                              key: const Key('timeline-query-clear'),
                              tooltip: 'پاک کردن متن جستجو',
                              onPressed: () {
                                widget.searchController!.clear();
                                widget.onSearchChanged?.call('');
                              },
                              icon: const Icon(Icons.close),
                            ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                if (hasDateControls) ...[
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    key: const Key('timeline-date-filter'),
                    tooltip: widget.dateRangeLabel ?? 'فیلتر بر اساس تاریخ',
                    onPressed: widget.onDateRangeTap,
                    icon: const Icon(Icons.filter_list),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (widget.dateRangeLabel != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                InputChip(
                  key: const Key('timeline-date-filter-active'),
                  avatar: const Icon(Icons.date_range, size: 18),
                  label: Text(widget.dateRangeLabel!),
                ),
                if (widget.onDateRangeClear != null)
                  IconButton(
                    key: const Key('timeline-date-filter-clear'),
                    tooltip: 'پاک کردن بازه زمانی',
                    onPressed: widget.onDateRangeClear,
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
          ),
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildContent() {
    if (widget.isLoading) {
      return const Center(
        child: CircularProgressIndicator(key: Key('timeline-loading')),
      );
    }

    if (widget.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            widget.errorMessage!,
            key: const Key('timeline-error'),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final visibleItems = _visibleItems;

    if (visibleItems.isEmpty && _hasActiveSearch) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off, size: 48),
              SizedBox(height: 16),
              Text(
                'نتیجه‌ای پیدا نشد',
                key: Key('timeline-search-empty-state'),
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: AppFontWeights.semiBold),
              ),
              SizedBox(height: 8),
              Text(
                'عبارت جستجو یا فیلترها را تغییر دهید.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (visibleItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timeline, size: 48),
              SizedBox(height: 16),
              Text(
                'هنوز چیزی ثبت نشده',
                key: Key('timeline-empty-state'),
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: AppFontWeights.semiBold),
              ),
              SizedBox(height: 8),
              Text(
                'خط زمانی یادنگار پس از ثبت اولین موضوع از همین‌جا شروع می‌شود.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      key: const Key('timeline-list'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: visibleItems.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: YadNegarFloatingItemCard.gap),
      itemBuilder: (context, index) {
        final item = visibleItems[index];
        final subjectTitle = item.parentId == null
            ? null
            : widget.subjectTitlesById[item.parentId];
        final actualAt = item.actualAt;
        final isLastMedicationConsumption =
            item.isMedicationConsumptionReminder && item.actualTakenAt != null;
        final isScheduledMedication = item.isMedicationConsumptionReminder &&
            item.actualTakenAt == null &&
            item.scheduledAt != null;
        final displayAt = actualAt ?? item.timelineAt;
        final displayAtHasTime =
            actualAt != null ? item.actualAtHasTime : item.timelineAtHasTime;
        final timestampLabel =
            item.isMedicationConsumptionEvent && actualAt != null
                ? 'مصرف واقعی: '
                : isLastMedicationConsumption
                    ? 'آخرین مصرف: '
                    : isScheduledMedication
                        ? 'برنامه: '
                        : item.isFollowUp
                            ? actualAt == null
                                ? 'ثبت: '
                                : 'زمان واقعی: '
                            : item.occurredAt == null
                                ? 'ایجاد: '
                                : 'زمان رخداد: ';
        final elapsedLabelPrefix = isScheduledMedication
            ? 'تا برنامه: '
            : isLastMedicationConsumption
                ? 'از آخرین مصرف: '
                : actualAt == null
                    ? item.isFollowUp
                        ? 'از ثبت: '
                        : 'از ایجاد: '
                    : '';
        final plannedAt = item.isMedicationConsumptionReminder
            ? item.scheduledAt
            : item.plannedAt;
        final plannedAtHasTime = item.isMedicationConsumptionReminder
            ? item.scheduledAtHasTime
            : item.plannedAtHasTime;
        final colors = Theme.of(context).colorScheme;
        return YadNegarFloatingItemCard(
          child: ListTile(
            key: Key('timeline-item-${item.id}'),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            title: _ExpandableTimelineEntryText(text: item.text),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (subjectTitle != null)
                    Text(
                      subjectTitle,
                      key: Key('timeline-subject-${item.id}'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  Text(
                    elapsedLabelPrefix +
                        widget.durationFormatter.relativeAgo(
                          now: widget.clock(),
                          value: displayAt,
                        ),
                    key: Key('timeline-elapsed-${item.id}'),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: AppFontWeights.semiBold,
                        ),
                  ),
                  KeyedSubtree(
                    key: Key('timeline-date-${item.id}'),
                    child: KeyedSubtree(
                      key: Key('timeline-time-${item.id}'),
                      child: KeyedSubtree(
                        key: Key('timeline-date-time-${item.id}'),
                        child: Text(
                          timestampLabel +
                              widget.dateTimeFormatter.formatEventDateTime(
                                displayAt,
                                timeZoneId: item.isTrackedSubject
                                    ? item.occurredAt == null
                                        ? null
                                        : item.timeZoneId
                                    : actualAt == null
                                        ? null
                                        : item.timeZoneId,
                                hasTime: displayAtHasTime,
                                isInstant: item.isTrackedSubject
                                    ? item.occurredAt == null ||
                                        (item.occurredAtHasTime &&
                                            item.occurredAt!.isUtc)
                                    : actualAt == null ||
                                        item.actualAtHasTime,
                              ),
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                  ),
                  if (plannedAt != null &&
                      !(item.isMedicationConsumptionReminder &&
                          item.actualTakenAt == null))
                    Text(
                      'برنامه: ${widget.dateTimeFormatter.formatEventDateTime(
                        plannedAt,
                        timeZoneId: item.timeZoneId,
                        hasTime: plannedAtHasTime,
                        isInstant: plannedAtHasTime && plannedAt.isUtc,
                      )}',
                      key: Key('timeline-planned-at-${item.id}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            trailing: widget.onItemTap == null
                ? null
                : Icon(Icons.chevron_left_rounded,
                    color: colors.onSurfaceVariant),
            onTap:
                widget.onItemTap == null ? null : () => widget.onItemTap!(item),
          ),
        );
      },
    );
  }
}

class _ExpandableTimelineEntryText extends StatefulWidget {
  const _ExpandableTimelineEntryText({required this.text});

  final String text;

  @override
  State<_ExpandableTimelineEntryText> createState() =>
      _ExpandableTimelineEntryTextState();
}

class _ExpandableTimelineEntryTextState
    extends State<_ExpandableTimelineEntryText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        key: const Key('full-timeline-entry-text'),
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _expanded = !_expanded),
        child: Text(
          widget.text,
          maxLines: _expanded ? null : 2,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
      );
}
