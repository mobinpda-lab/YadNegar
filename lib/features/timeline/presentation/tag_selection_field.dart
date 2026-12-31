import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

class TagSelectionField extends StatefulWidget {
  const TagSelectionField({
    super.key,
    required this.manageTaxonomy,
    required this.selectedIds,
    required this.onChanged,
  });

  final ManageTaxonomy manageTaxonomy;
  final List<String> selectedIds;
  final ValueChanged<List<String>> onChanged;

  @override
  State<TagSelectionField> createState() => _TagSelectionFieldState();
}

class _TagSelectionFieldState extends State<TagSelectionField> {
  late Future<List<YadNegarTag>> _tagsFuture;

  @override
  void initState() {
    super.initState();
    _tagsFuture = widget.manageTaxonomy.listTags();
  }

  @override
  void didUpdateWidget(covariant TagSelectionField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.manageTaxonomy != widget.manageTaxonomy) {
      _tagsFuture = widget.manageTaxonomy.listTags();
    }
  }

  Future<void> _createTag() async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => const _CreateTagDialog(),
    );
    if (title == null || title.trim().isEmpty || !mounted) return;
    try {
      final created = await widget.manageTaxonomy.createTag(
        title: title,
        colorValue: YadNegarProductColors.defaultIdentity,
      );
      if (!mounted) return;
      setState(() => _tagsFuture = widget.manageTaxonomy.listTags());
      widget.onChanged([...widget.selectedIds, created.id]);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ساخت برچسب انجام نشد.')),
      );
    }
  }

  void _toggle(String id, bool selected) {
    final next = List<String>.of(widget.selectedIds);
    if (selected) {
      if (!next.contains(id)) next.add(id);
    } else {
      next.remove(id);
    }
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<YadNegarTag>>(
      future: _tagsFuture,
      builder: (context, snapshot) {
        final tags = snapshot.data ?? const <YadNegarTag>[];
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border:
                Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(YadNegarRadii.input),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('برچسب‌ها',
                        style: TextStyle(fontWeight: AppFontWeights.bold)),
                  ),
                  IconButton.filledTonal(
                    key: const Key('tag-selection-create'),
                    tooltip: 'برچسب جدید',
                    onPressed: _createTag,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const LinearProgressIndicator()
              else if (snapshot.hasError)
                Row(
                  children: [
                    const Expanded(
                      child: Text('بارگذاری برچسب‌ها ناموفق بود.'),
                    ),
                    TextButton.icon(
                      key: const Key('tag-selection-retry'),
                      onPressed: () => setState(() {
                        _tagsFuture = widget.manageTaxonomy.listTags();
                      }),
                      icon: const Icon(Icons.refresh),
                      label: const Text('تلاش مجدد'),
                    ),
                  ],
                )
              else if (tags.isEmpty)
                const Text('هنوز برچسبی ثبت نشده است.')
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final tag in tags)
                      FilterChip(
                        key: Key('tag-selection-${tag.id}'),
                        label: Text(tag.title),
                        selected: widget.selectedIds.contains(tag.id),
                        onSelected: (selected) => _toggle(tag.id, selected),
                        avatar: CircleAvatar(
                          radius: 5,
                          backgroundColor: Color(tag.colorValue),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CreateTagDialog extends StatefulWidget {
  const _CreateTagDialog();

  @override
  State<_CreateTagDialog> createState() => _CreateTagDialogState();
}

class _CreateTagDialogState extends State<_CreateTagDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _editTitle() async {
    var editedTitle = _controller.text;
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('عنوان برچسب'),
        content: TextFormField(
          key: const Key('tag-inline-title'),
          initialValue: editedTitle,
          autofocus: true,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(
            labelText: 'عنوان برچسب',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => editedTitle = value,
          onFieldSubmitted: (_) {
            final normalized = editedTitle.trim();
            if (normalized.isNotEmpty) {
              Navigator.of(dialogContext).pop(normalized);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('لغو'),
          ),
          FilledButton(
            key: const Key('tag-inline-title-confirm'),
            onPressed: () {
              final normalized = editedTitle.trim();
              if (normalized.isNotEmpty) {
                Navigator.of(dialogContext).pop(normalized);
              }
            },
            child: const Text('تأیید'),
          ),
        ],
      ),
    );
    if (value != null && mounted) {
      setState(() => _controller.text = value);
    }
  }

  void _submit() {
    final title = _controller.text.trim();
    if (title.isNotEmpty) Navigator.of(context).pop(title);
  }

  @override
  Widget build(BuildContext context) {
    final title = _controller.text.trim();
    return AlertDialog(
      title: const Text('برچسب جدید'),
      content: YadNegarGroupedActionList(
        groups: [
          YadNegarActionGroup(
            title: 'مشخصات برچسب',
            icon: Icons.label_outline,
            rows: [
              YadNegarActionRow<String>(
                id: 'tag-inline-title',
                menuKey: const Key('tag-inline-title-menu'),
                valueKey: const Key('tag-inline-title-value'),
                title: 'عنوان برچسب',
                icon: Icons.title_outlined,
                emptyLabel: 'افزودن عنوان برچسب',
                value: title.isEmpty ? null : title,
                presets: const <YadNegarActionPreset<String>>[],
                onPresetSelected: (_) {},
                onCustomSelected: _editTitle,
                customLabel: 'ویرایش عنوان',
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('لغو'),
        ),
        FilledButton(
          key: const Key('tag-inline-save'),
          onPressed: _submit,
          child: const Text('ذخیره'),
        ),
      ],
    );
  }
}
