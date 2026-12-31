import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';

class CategorySelectionField extends StatefulWidget {
  const CategorySelectionField({
    super.key,
    required this.manageTaxonomy,
    required this.value,
    required this.onChanged,
    this.label = 'دسته‌بندی',
  });

  final ManageTaxonomy manageTaxonomy;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String label;

  @override
  State<CategorySelectionField> createState() => _CategorySelectionFieldState();
}

class _CategorySelectionFieldState extends State<CategorySelectionField> {
  late Future<List<YadNegarCategory>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = widget.manageTaxonomy.listCategories();
  }

  @override
  void didUpdateWidget(covariant CategorySelectionField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.manageTaxonomy != widget.manageTaxonomy) {
      _categoriesFuture = widget.manageTaxonomy.listCategories();
    }
  }

  Future<void> _createCategory() async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => const _CreateCategoryDialog(),
    );
    if (title == null || title.trim().isEmpty || !mounted) return;

    try {
      final created = await widget.manageTaxonomy.createCategory(
        title: title,
        colorValue: YadNegarProductColors.defaultIdentity,
      );
      if (!mounted) return;
      setState(() {
        _categoriesFuture = widget.manageTaxonomy.listCategories();
      });
      widget.onChanged(created.id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ساخت دسته‌بندی انجام نشد.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<YadNegarCategory>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        final categories = snapshot.data ?? const <YadNegarCategory>[];
        final selectedId = categories.any((item) => item.id == widget.value)
            ? widget.value
            : null;
        final selectedCategory = selectedId == null
            ? null
            : categories.firstWhere((item) => item.id == selectedId);
        final presets = <YadNegarActionPreset<String?>>[
          const YadNegarActionPreset<String?>(
            id: 'none',
            label: 'بدون دسته‌بندی',
            value: null,
          ),
          ...categories.map(
            (category) => YadNegarActionPreset<String?>(
              id: category.id,
              label: category.title,
              value: category.id,
            ),
          ),
        ];
        final loading = snapshot.connectionState == ConnectionState.waiting;
        final failed = snapshot.hasError;
        return YadNegarGroupedActionList(
          groups: [
            YadNegarActionGroup(
              title: widget.label,
              icon: Icons.category_outlined,
              rows: [
                Row(
                  children: [
                    Expanded(
                      child: YadNegarActionRow<String?>(
                        id: 'category-selection',
                        menuKey: const Key('category-selection-field'),
                        valueKey: const Key('category-selection-value'),
                        title: widget.label,
                        icon: Icons.category_outlined,
                        emptyLabel: 'انتخاب دسته‌بندی',
                        value: selectedCategory?.title,
                        presets: presets,
                        enabled: snapshot.hasData && !failed,
                        loading: loading,
                        errorText:
                            failed ? 'بارگذاری دسته‌بندی‌ها ناموفق بود.' : null,
                        includeCustomAction: false,
                        onPresetSelected: widget.onChanged,
                        onClear: selectedId == null
                            ? null
                            : () => widget.onChanged(null),
                      ),
                    ),
                    if (failed)
                      IconButton(
                        key: const Key('category-selection-retry'),
                        tooltip: 'تلاش مجدد برای بارگذاری دسته‌بندی‌ها',
                        onPressed: () => setState(() {
                          _categoriesFuture =
                              widget.manageTaxonomy.listCategories();
                        }),
                        icon: const Icon(Icons.refresh),
                      ),
                    IconButton.filledTonal(
                      key: const Key('category-selection-create'),
                      tooltip: 'دسته‌بندی جدید',
                      onPressed: _createCategory,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _CreateCategoryDialog extends StatefulWidget {
  const _CreateCategoryDialog();

  @override
  State<_CreateCategoryDialog> createState() => _CreateCategoryDialogState();
}

class _CreateCategoryDialogState extends State<_CreateCategoryDialog> {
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
        title: const Text('عنوان دسته‌بندی'),
        content: TextFormField(
          key: const Key('category-inline-title'),
          initialValue: editedTitle,
          autofocus: true,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(
            labelText: 'عنوان دسته‌بندی',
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
            key: const Key('category-inline-title-confirm'),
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
    final normalized = _controller.text.trim();
    if (normalized.isNotEmpty) {
      Navigator.of(context).pop(normalized);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _controller.text.trim();
    return AlertDialog(
      title: const Text('دسته‌بندی جدید'),
      content: YadNegarGroupedActionList(
        groups: [
          YadNegarActionGroup(
            title: 'مشخصات دسته‌بندی',
            icon: Icons.category_outlined,
            rows: [
              YadNegarActionRow<String>(
                id: 'category-inline-title',
                menuKey: const Key('category-inline-title-menu'),
                valueKey: const Key('category-inline-title-value'),
                title: 'عنوان دسته‌بندی',
                icon: Icons.title_outlined,
                emptyLabel: 'افزودن عنوان دسته‌بندی',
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
          key: const Key('category-inline-save'),
          onPressed: _submit,
          child: const Text('ذخیره'),
        ),
      ],
    );
  }
}
