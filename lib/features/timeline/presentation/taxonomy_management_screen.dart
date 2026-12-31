import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_menu_button.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';

class TaxonomyManagementScreen extends StatefulWidget {
  const TaxonomyManagementScreen({super.key, required this.manageTaxonomy});
  final ManageTaxonomy manageTaxonomy;

  @override
  State<TaxonomyManagementScreen> createState() =>
      _TaxonomyManagementScreenState();
}

class _TaxonomyManagementScreenState extends State<TaxonomyManagementScreen> {
  static const _palette = YadNegarProductColors.taxonomyPalette;
  List<YadNegarCategory> _categories = const [];
  List<YadNegarTag> _tags = const [];
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _errorMessage = null;
      });
    }
    try {
      final values = await Future.wait<Object>([
        widget.manageTaxonomy.listCategories(),
        widget.manageTaxonomy.listTags(),
      ]);
      if (!mounted) return;
      setState(() {
        _categories = values[0] as List<YadNegarCategory>;
        _tags = values[1] as List<YadNegarTag>;
        _loading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'بارگذاری دسته‌بندی‌ها و تگ‌ها انجام نشد.';
      });
    }
  }

  Future<String?> _titleDialog(String initial) async {
    final controller = TextEditingController(text: initial);
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('عنوان'),
          content: TextField(
            key: const Key('taxonomy-title-input'),
            controller: controller,
            autofocus: true,
            textDirection: TextDirection.rtl,
            decoration: const InputDecoration(
              labelText: 'عنوان',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) {
              final value = controller.text.trim();
              if (value.isNotEmpty) {
                Navigator.of(dialogContext).pop(value);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('لغو'),
            ),
            FilledButton(
              key: const Key('taxonomy-title-confirm'),
              onPressed: () {
                final value = controller.text.trim();
                if (value.isNotEmpty) {
                  Navigator.of(dialogContext).pop(value);
                }
              },
              child: const Text('تأیید'),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<_Draft?> _draftDialog(String title,
      {String initial = '', int? color}) async {
    var draftTitle = initial;
    var selected = color ?? _palette.first;
    return showDialog<_Draft>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              YadNegarGroupedActionList(
                groups: [
                  YadNegarActionGroup(
                    title: 'مشخصات',
                    icon: Icons.label_outline,
                    rows: [
                      YadNegarActionRow<String>(
                        id: 'taxonomy-title',
                        menuKey: const Key('taxonomy-title-row'),
                        valueKey: const Key('taxonomy-title-value'),
                        title: 'عنوان',
                        icon: Icons.title_outlined,
                        emptyLabel: 'افزودن عنوان',
                        value: draftTitle.trim().isEmpty
                            ? null
                            : draftTitle.trim(),
                        presets: const <YadNegarActionPreset<String>>[],
                        onPresetSelected: (_) {},
                        onCustomSelected: () async {
                          final value = await _titleDialog(draftTitle);
                          if (value != null) {
                            setDialogState(() => draftTitle = value);
                          }
                        },
                        customLabel: 'ویرایش عنوان',
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final value in _palette)
                    InkWell(
                      onTap: () => setDialogState(() => selected = value),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Color(value),
                          shape: BoxShape.circle,
                          border: selected == value
                              ? Border.all(width: 3)
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('لغو'),
            ),
            FilledButton(
              key: const Key('taxonomy-save'),
              onPressed: () {
                final value = draftTitle.trim();
                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, _Draft(value, selected));
                }
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _category([YadNegarCategory? existing]) async {
    final draft = await _draftDialog(
        existing == null ? 'دسته‌بندی جدید' : 'ویرایش دسته‌بندی',
        initial: existing?.title ?? '',
        color: existing?.colorValue);
    if (draft == null) return;
    if (existing == null) {
      await widget.manageTaxonomy
          .createCategory(title: draft.title, colorValue: draft.color);
    } else {
      await widget.manageTaxonomy.updateCategory(existing,
          title: draft.title, colorValue: draft.color);
    }
    await _reload();
  }

  Future<void> _tag([YadNegarTag? existing]) async {
    final draft = await _draftDialog(existing == null ? 'تگ جدید' : 'ویرایش تگ',
        initial: existing?.title ?? '', color: existing?.colorValue);
    if (draft == null) return;
    if (existing == null) {
      await widget.manageTaxonomy
          .createTag(title: draft.title, colorValue: draft.color);
    } else {
      await widget.manageTaxonomy
          .updateTag(existing, title: draft.title, colorValue: draft.color);
    }
    await _reload();
  }

  Future<bool> _confirmDelete(String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأیید حذف'),
        content: Text('«$title» حذف شود؟ این کار قابل بازگشت نیست.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            key: const Key('taxonomy-delete-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _deleteCategory(YadNegarCategory value) async {
    if (!await _confirmDelete(value.title)) return;
    try {
      await widget.manageTaxonomy.deleteCategory(value.id);
      await _reload();
    } on TaxonomyInUseException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'این دسته‌بندی در یک یا چند کار استفاده شده و فعلاً قابل حذف نیست.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _deleteTag(YadNegarTag value) async {
    if (!await _confirmDelete(value.title)) return;
    try {
      await widget.manageTaxonomy.deleteTag(value.id);
      await _reload();
    } on TaxonomyInUseException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'این تگ در یک یا چند کار استفاده شده و فعلاً قابل حذف نیست.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('دسته‌بندی‌ها و تگ‌ها')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          key: const Key('taxonomy-retry'),
                          onPressed: _reload,
                          icon: const Icon(Icons.refresh),
                          label: const Text('تلاش دوباره'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _header('دسته‌بندی‌ها', 'هر کار حداکثر یک دسته‌بندی دارد',
                        () => _category()),
                    if (_categories.isEmpty)
                      const _Empty('هنوز دسته‌بندی ساخته نشده است.'),
                    for (var index = 0;
                        index < _categories.length;
                        index++) ...[
                      _row(
                        key: Key('category-row-${_categories[index].id}'),
                        title: _categories[index].title,
                        color: _categories[index].colorValue,
                        edit: () => _category(_categories[index]),
                        delete: () => _deleteCategory(_categories[index]),
                      ),
                      if (index < _categories.length - 1)
                        const Divider(height: 1, indent: 20, endIndent: 20),
                    ],
                    const SizedBox(height: 28),
                    _header('تگ‌ها', 'هر کار می‌تواند چند تگ داشته باشد',
                        () => _tag()),
                    if (_tags.isEmpty) const _Empty('هنوز تگی ساخته نشده است.'),
                    for (var index = 0; index < _tags.length; index++) ...[
                      _row(
                        key: Key('tag-row-${_tags[index].id}'),
                        title: _tags[index].title,
                        color: _tags[index].colorValue,
                        edit: () => _tag(_tags[index]),
                        delete: () => _deleteTag(_tags[index]),
                      ),
                      if (index < _tags.length - 1)
                        const Divider(height: 1, indent: 20, endIndent: 20),
                    ],
                  ],
                ),
    );
  }

  Widget _header(String title, String subtitle, VoidCallback add) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: AppFontWeights.bold)),
                Text(subtitle,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant))
              ])),
          FilledButton.icon(
              onPressed: add,
              icon: const Icon(Icons.add),
              label: const Text('افزودن')),
        ]),
      );

  Widget _row({
    required Key key,
    required String title,
    required int color,
    required VoidCallback edit,
    required VoidCallback delete,
  }) =>
      ListTile(
        key: key,
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        leading: Container(
          width: 10,
          height: 10,
          decoration:
              BoxDecoration(color: Color(color), shape: BoxShape.circle),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: AppFontWeights.semiBold,
              ),
        ),
        trailing: YadNegarFloatingMenuButton<String>(
          tooltip: 'عملیات $title',
          onSelected: (value) => value == 'edit' ? edit() : delete(),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('ویرایش')),
            PopupMenuItem(value: 'delete', child: Text('حذف')),
          ],
        ),
      );
}

class _Draft {
  const _Draft(this.title, this.color);
  final String title;
  final int color;
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      );
}
