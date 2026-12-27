import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_item_card.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

class TrackedSubjectArchiveScreen extends StatefulWidget {
  const TrackedSubjectArchiveScreen({
    super.key,
    required this.loadSubjects,
    required this.loadFollowUps,
    this.reminderScheduler,
    this.dateTimeFormatter = const PersianDateTimeFormatter(),
  });

  final LoadTrackedSubjects loadSubjects;
  final LoadTimelineFollowUps loadFollowUps;
  final TimelineReminderScheduler? reminderScheduler;
  final PersianDateTimeFormatter dateTimeFormatter;

  @override
  State<TrackedSubjectArchiveScreen> createState() =>
      _TrackedSubjectArchiveScreenState();
}

class _TrackedSubjectArchiveScreenState
    extends State<TrackedSubjectArchiveScreen> {
  List<TimelineItem> _subjects = const <TimelineItem>[];
  bool _isLoading = true;
  String? _errorMessage;
  final Set<String> _restoringIds = <String>{};

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final subjects = await widget.loadSubjects.loadArchived();
      if (!mounted) return;
      setState(() {
        _subjects = subjects;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'بارگذاری بایگانی انجام نشد.';
      });
    }
  }

  Future<void> _restore(TimelineItem subject) async {
    if (!_restoringIds.add(subject.id)) return;
    setState(() {});
    var restored = false;
    var reminderSyncSucceeded = true;
    try {
      restored = await widget.loadSubjects.restore(subject.id);
      if (!restored) {
        throw StateError('Archived subject was not found.');
      }
      final followUps = await widget.loadFollowUps.load(subject.id);
      final linkedItems = <TimelineItem>[subject, ...followUps];
      final scheduler = widget.reminderScheduler;
      if (scheduler != null) {
        for (final item in linkedItems) {
          if (item.reminderAt == null) continue;
          try {
            await scheduler.schedule(item);
          } catch (_) {
            reminderSyncSucceeded = false;
          }
        }
      } else if (linkedItems.any((item) => item.reminderAt != null)) {
        reminderSyncSucceeded = false;
      }
      if (!mounted) return;
      setState(() {
        _subjects = _subjects
            .where((candidate) => candidate.id != subject.id)
            .toList(growable: false);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            reminderSyncSucceeded
                ? 'موضوع به فهرست فعال بازگردانده شد.'
                : 'موضوع بازگردانده شد؛ همگام‌سازی بعضی اعلان‌ها انجام نشد.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            restored
                ? 'موضوع بازگردانده شد؛ اما بارگذاری سوابق یا اعلان‌ها کامل نشد.'
                : 'بازگردانی انجام نشد؛ اطلاعات بایگانی حفظ شد.',
          ),
        ),
      );
      await _reload();
    } finally {
      _restoringIds.remove(subject.id);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('بایگانی موضوعات'),
        actions: [
          IconButton(
            tooltip: 'بارگذاری مجدد',
            onPressed: _isLoading ? null : _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _reload,
                        child: const Text('تلاش دوباره'),
                      ),
                    ],
                  ),
                )
              : _subjects.isEmpty
                  ? const Center(
                      child: Text('موضوعی در بایگانی وجود ندارد.'),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: _subjects.length,
                      separatorBuilder: (_, __) => const SizedBox(
                        height: YadNegarFloatingItemCard.gap,
                      ),
                      itemBuilder: (context, index) {
                        final subject = _subjects[index];
                        final archivedAt = subject.archivedAt;
                        final restoring = _restoringIds.contains(subject.id);
                        return YadNegarFloatingItemCard(
                          child: ListTile(
                            title: Text(subject.text),
                            subtitle: archivedAt == null
                                ? null
                                : Text(
                                    'بایگانی‌شده در ${widget.dateTimeFormatter.formatFullDateTime(archivedAt)}',
                                  ),
                            trailing: IconButton(
                              key: Key(
                                'tracked-subject-restore-${subject.id}',
                              ),
                              tooltip: 'بازگردانی',
                              onPressed:
                                  restoring ? null : () => _restore(subject),
                              icon: restoring
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colors.primary,
                                      ),
                                    )
                                  : Icon(
                                      Icons.unarchive_outlined,
                                      color: colors.primary,
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
