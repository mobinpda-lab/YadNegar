import 'package:flutter/material.dart';
import 'package:yadnegar/features/timeline/application/manage_subject_checklist.dart';
import 'package:yadnegar/features/timeline/domain/timeline_checklist_item.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

/// UI for the non-recurring checklist owned by a single tracked subject.
///
/// These rows are not Timeline activities, next actions, reminders or
/// recurrence occurrences. Their state is stored by [ManageSubjectChecklist].
class SubjectChecklistSection extends StatefulWidget {
  const SubjectChecklistSection({
    super.key,
    required this.subject,
    required this.manageChecklist,
  });

  final TimelineItem subject;
  final ManageSubjectChecklist manageChecklist;

  @override
  State<SubjectChecklistSection> createState() =>
      _SubjectChecklistSectionState();
}

class _SubjectChecklistSectionState extends State<SubjectChecklistSection> {
  List<TimelineChecklistItem> _items = const <TimelineChecklistItem>[];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.manageChecklist.list(widget.subject);
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'بارگذاری چک‌لیست انجام نشد.';
      });
    }
  }

  Future<String?> _showEditor({TimelineChecklistItem? item}) {
    return showDialog<String>(
      context: context,
      builder: (_) => _ChecklistItemEditorDialog(item: item),
    );
  }

  Future<void> _add() async {
    if (_busy) return;
    final text = await _showEditor();
    if (!mounted || text == null) return;
    setState(() => _busy = true);
    try {
      await widget.manageChecklist.add(subject: widget.subject, text: text);
      await _reload();
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'ذخیره مورد چک‌لیست انجام نشد.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(TimelineChecklistItem item) async {
    if (_busy) return;
    final text = await _showEditor(item: item);
    if (!mounted || text == null) return;
    setState(() => _busy = true);
    try {
      await widget.manageChecklist.update(
        subject: widget.subject,
        item: item,
        text: text,
      );
      await _reload();
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'ویرایش مورد چک‌لیست انجام نشد.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggle(
    TimelineChecklistItem item,
    bool? completed,
  ) async {
    if (_busy || completed == null) return;
    setState(() => _busy = true);
    try {
      await widget.manageChecklist.setCompleted(
        subject: widget.subject,
        item: item,
        completed: completed,
      );
      await _reload();
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'تغییر وضعیت مورد انجام نشد.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(TimelineChecklistItem item) async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف مورد چک‌لیست'),
        content: Text('«${item.text}» حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('لغو'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.manageChecklist.delete(
        subject: widget.subject,
        item: item,
      );
      await _reload();
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'حذف مورد چک‌لیست انجام نشد.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reorder(int oldIndex, int newIndex) async {
    if (_busy || oldIndex == newIndex) return;
    if (newIndex > oldIndex) newIndex--;
    final reordered = List<TimelineChecklistItem>.of(_items);
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, moved);
    setState(() {
      _busy = true;
      _items = reordered;
      _error = null;
    });
    try {
      await widget.manageChecklist.reorder(
        subject: widget.subject,
        orderedIds: reordered.map((item) => item.id).toList(growable: false),
      );
    } catch (_) {
      await _reload();
      if (mounted) {
        setState(() => _error = 'مرتب‌سازی چک‌لیست ذخیره نشد.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _items.where((item) => item.isCompleted).length;
    return ExpansionTile(
      key: PageStorageKey<String>('subject-checklist-${widget.subject.id}'),
      initiallyExpanded: false,
      maintainState: true,
      title: const Text('چک‌لیست کار'),
      subtitle: Text('$completedCount از ${_items.length} مورد انجام شده'),
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('subject-checklist-add'),
              onPressed: _busy ? null : _add,
              icon: const Icon(Icons.add),
              label: const Text('افزودن مورد'),
            ),
          ),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: LinearProgressIndicator(),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
            child: Text(
              _error!,
              key: const Key('subject-checklist-error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (!_loading && _items.isEmpty)
          const Padding(
            padding: EdgeInsetsDirectional.fromSTEB(16, 4, 16, 16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('هنوز موردی به چک‌لیست اضافه نشده است.'),
            ),
          ),
        if (!_loading && _items.isNotEmpty)
          ReorderableListView.builder(
            key: const PageStorageKey<String>('subject-checklist-items'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: _items.length,
            onReorder: _reorder,
            itemBuilder: (context, index) {
              final item = _items[index];
              return ListTile(
                key: ValueKey<String>('subject-checklist-${item.id}'),
                enabled: !_busy,
                leading: Checkbox(
                  key: Key('subject-checklist-check-${item.id}'),
                  value: item.isCompleted,
                  onChanged: (value) => _toggle(item, value),
                ),
                title: Text(
                  item.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: item.isCompleted
                      ? const TextStyle(decoration: TextDecoration.lineThrough)
                      : null,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: Key('subject-checklist-edit-${item.id}'),
                      tooltip: 'ویرایش مورد',
                      visualDensity: VisualDensity.compact,
                      onPressed: _busy ? null : () => _edit(item),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      key: Key('subject-checklist-delete-${item.id}'),
                      tooltip: 'حذف مورد',
                      visualDensity: VisualDensity.compact,
                      onPressed: _busy ? null : () => _delete(item),
                      icon: const Icon(Icons.delete_outline),
                    ),
                    ReorderableDragStartListener(
                      index: index,
                      child: const Padding(
                        padding: EdgeInsetsDirectional.only(start: 8),
                        child: Icon(Icons.drag_handle),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}


class _ChecklistItemEditorDialog extends StatefulWidget {
  const _ChecklistItemEditorDialog({this.item});

  final TimelineChecklistItem? item;

  @override
  State<_ChecklistItemEditorDialog> createState() =>
      _ChecklistItemEditorDialogState();
}

class _ChecklistItemEditorDialogState
    extends State<_ChecklistItemEditorDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.item?.text ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.item == null ? 'افزودن مورد چک‌لیست' : 'ویرایش مورد',
      ),
      content: TextField(
        key: const Key('subject-checklist-item-editor'),
        controller: _controller,
        autofocus: true,
        maxLength: 500,
        minLines: 1,
        maxLines: 3,
        textInputAction: TextInputAction.done,
        onSubmitted: (value) => Navigator.of(context).pop(value),
        decoration: const InputDecoration(
          labelText: 'عنوان مورد',
          hintText: 'کاری که باید انجام شود',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('لغو'),
        ),
        FilledButton(
          key: const Key('subject-checklist-item-save'),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('ذخیره'),
        ),
      ],
    );
  }
}
