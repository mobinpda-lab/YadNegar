import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_menu_button.dart';
import 'package:yadnegar/features/timeline/application/manage_projects.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';

class ProjectManagementSheet {
  const ProjectManagementSheet._();

  static const palette = YadNegarProductColors.projectPalette;

  static Future<void> open(
    BuildContext context, {
    required ManageProjects manageProjects,
  }) async {
    var projects = await manageProjects.list();
    if (!context.mounted) {
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          Future<void> reload() async {
            final loaded = await manageProjects.list();
            if (context.mounted) {
              setSheetState(() => projects = loaded);
            }
          }

          Future<void> editProject([YadNegarProject? existing]) async {
            final result = await _projectDialog(context, existing: existing);
            if (result == null || !context.mounted) {
              return;
            }
            if (existing == null) {
              await manageProjects.create(
                title: result.title,
                colorValue: result.colorValue,
              );
            } else {
              await manageProjects.update(
                project: existing,
                title: result.title,
                colorValue: result.colorValue,
              );
            }
            await reload();
          }

          Future<void> deleteProject(YadNegarProject project) async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('تأیید حذف پروژه'),
                content: Text('پروژه «${project.title}» حذف شود؟'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('انصراف'),
                  ),
                  FilledButton(
                    key: const Key('project-delete-confirm'),
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          Theme.of(dialogContext).colorScheme.error,
                      foregroundColor:
                          Theme.of(dialogContext).colorScheme.onError,
                    ),
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('حذف'),
                  ),
                ],
              ),
            );
            if (confirmed != true || !context.mounted) return;
            try {
              await manageProjects.delete(project.id);
              await reload();
            } on ProjectNotEmptyException {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'این پروژه دارای کار است و تا زمانی که کارهای آن منتقل یا خارج نشوند قابل حذف نیست.',
                    ),
                  ),
                );
              }
            }
          }

          return SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.78,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'پروژه‌ها',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: AppFontWeights.bold,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'پروژه با تگ متفاوت است و گروهی از کارها را نگه می‌دارد.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.icon(
                          key: const Key('project-add'),
                          onPressed: () => editProject(),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('پروژه جدید'),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: projects.isEmpty
                        ? const Center(
                            child: Text(
                              'هنوز پروژه‌ای ساخته نشده است.',
                              key: Key('project-empty'),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: projects.length,
                            separatorBuilder: (_, __) => const Divider(
                              height: 1,
                              indent: 20,
                              endIndent: 20,
                            ),
                            itemBuilder: (context, index) {
                              final project = projects[index];
                              final color = Color(project.colorValue);
                              return ListTile(
                                key: Key('project-card-${project.id}'),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 2,
                                ),
                                leading: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                title: Text(
                                  project.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                          fontWeight: AppFontWeights.semiBold),
                                ),
                                trailing: YadNegarFloatingMenuButton<String>(
                                  key: Key('project-menu-${project.id}'),
                                  tooltip: 'عملیات پروژه',
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      editProject(project);
                                    } else if (value == 'delete') {
                                      deleteProject(project);
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('ویرایش پروژه'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('حذف پروژه'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static Future<String?> _projectTitleDialog(
    BuildContext context, {
    required String initial,
  }) async {
    final controller = TextEditingController(text: initial);
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('عنوان پروژه'),
          content: TextField(
            key: const Key('project-title-input'),
            controller: controller,
            autofocus: true,
            textDirection: TextDirection.rtl,
            decoration: const InputDecoration(
              labelText: 'عنوان پروژه',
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
              key: const Key('project-title-confirm'),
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

  static Future<_ProjectDraft?> _projectDialog(
    BuildContext context, {
    YadNegarProject? existing,
  }) async {
    var draftTitle = existing?.title ?? '';
    var selectedColor = existing?.colorValue ?? palette.first;
    final result = await showDialog<_ProjectDraft>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'پروژه جدید' : 'ویرایش پروژه'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              YadNegarGroupedActionList(
                groups: [
                  YadNegarActionGroup(
                    title: 'مشخصات پروژه',
                    icon: Icons.folder_outlined,
                    rows: [
                      YadNegarActionRow<String>(
                        id: 'project-title',
                        menuKey: const Key('project-title-row'),
                        valueKey: const Key('project-title-value'),
                        title: 'عنوان پروژه',
                        icon: Icons.title_outlined,
                        emptyLabel: 'افزودن عنوان پروژه',
                        value: draftTitle.trim().isEmpty
                            ? null
                            : draftTitle.trim(),
                        presets: const <YadNegarActionPreset<String>>[],
                        onPresetSelected: (_) {},
                        onCustomSelected: () async {
                          final value = await _projectTitleDialog(
                            context,
                            initial: draftTitle,
                          );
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
              const SizedBox(height: 16),
              const Text(
                'رنگ باکس پروژه',
                style: TextStyle(fontWeight: AppFontWeights.bold),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final value in palette)
                    InkWell(
                      key: Key('project-color-$value'),
                      onTap: () => setDialogState(() => selectedColor = value),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Color(value),
                          shape: BoxShape.circle,
                          border: selectedColor == value
                              ? Border.all(
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                  width: 3)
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
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('لغو'),
            ),
            FilledButton(
              key: const Key('project-save'),
              onPressed: () {
                final title = draftTitle.trim();
                if (title.isEmpty) {
                  return;
                }
                Navigator.of(dialogContext).pop(
                  _ProjectDraft(title: title, colorValue: selectedColor),
                );
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
    return result;
  }
}

class _ProjectDraft {
  const _ProjectDraft({required this.title, required this.colorValue});
  final String title;
  final int colorValue;
}
