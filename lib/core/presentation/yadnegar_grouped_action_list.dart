import 'package:flutter/material.dart';

import 'package:yadnegar/core/presentation/yadnegar_floating_menu_button.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

/// One meaningful, safe quick choice for a grouped action row.
@immutable
class YadNegarActionPreset<T> {
  const YadNegarActionPreset({
    required this.id,
    required this.label,
    required this.value,
  });

  final String id;
  final String label;
  final T value;
}

/// A visual category inside the canonical Grouped Action List.
class YadNegarActionGroup extends StatelessWidget {
  const YadNegarActionGroup({
    super.key,
    required this.title,
    required this.icon,
    required this.rows,
  });

  final String title;
  final IconData icon;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(YadNegarSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(YadNegarRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: colors.primary, size: 19),
              const SizedBox(width: YadNegarSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: AppFontWeights.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: YadNegarSpacing.sm),
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                color: colors.outlineVariant,
              ),
            rows[index],
          ],
        ],
      ),
    );
  }
}

/// Canonical categorized, linear action list for related date/time values.
///
/// Empty rows show an action-first label. Once selected, the same text slot
/// displays the value; the field title remains semantic rather than appearing
/// as a second visible label. The row body always reopens its contextual menu,
/// while the clear action remains independent from menu selection.
class YadNegarGroupedActionList extends StatelessWidget {
  const YadNegarGroupedActionList({
    super.key,
    required this.groups,
    this.groupSpacing = YadNegarSpacing.md,
  });

  final List<YadNegarActionGroup> groups;
  final double groupSpacing;

  @override
  Widget build(BuildContext context) {
    final visibleGroups =
        groups.where((group) => group.rows.isNotEmpty).toList();
    if (visibleGroups.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const ValueKey('yadnegar-grouped-action-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < visibleGroups.length; index++) ...[
          if (index > 0) SizedBox(height: groupSpacing),
          visibleGroups[index],
        ],
      ],
    );
  }
}

/// A state-morphing row with Quick Presets and one Custom Picker entry.
class YadNegarActionRow<T> extends StatelessWidget {
  const YadNegarActionRow({
    super.key,
    required this.id,
    required this.title,
    required this.icon,
    required this.emptyLabel,
    required this.value,
    required this.presets,
    required this.onPresetSelected,
    this.onCustomSelected,
    this.includeCustomAction = true,
    this.subtitle,
    this.onClear,
    this.enabled = true,
    this.readOnly = false,
    this.loading = false,
    this.saving = false,
    this.errorText,
    this.valueKey,
    this.subtitleKey,
    this.menuKey,
    this.clearKey,
    this.customLabel = 'انتخاب سفارشی',
    this.clearLabel = 'پاک کردن',
  });

  final String id;
  final String title;
  final IconData icon;
  final String emptyLabel;
  final String? value;
  final String? subtitle;
  final List<YadNegarActionPreset<T>> presets;
  final ValueChanged<T> onPresetSelected;
  final VoidCallback? onCustomSelected;
  final bool includeCustomAction;
  final VoidCallback? onClear;
  final bool enabled;
  final bool readOnly;
  final bool loading;
  final bool saving;
  final String? errorText;
  final Key? valueKey;
  final Key? subtitleKey;
  final Key? menuKey;
  final Key? clearKey;
  final String customLabel;
  final String clearLabel;

  bool get _hasValue => value?.trim().isNotEmpty == true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasValue = _hasValue;
    final canInteract = enabled && !readOnly && !loading && !saving;
    assert(!includeCustomAction || onCustomSelected != null);
    final menuItems = <PopupMenuEntry<int>>[
      if (presets.isNotEmpty)
        const PopupMenuItem<int>(
          enabled: false,
          height: 34,
          child: Text('پیشنهادهای سریع'),
        ),
      for (var index = 0; index < presets.length; index++)
        PopupMenuItem<int>(
          key: ValueKey('$id-preset-${presets[index].id}'),
          value: index,
          child: Text(presets[index].label),
        ),
      if (presets.isNotEmpty && includeCustomAction) const PopupMenuDivider(),
      if (includeCustomAction)
        PopupMenuItem<int>(
          key: ValueKey('$id-custom-picker'),
          value: presets.length,
          child: Row(
            children: [
              const Icon(Icons.tune_rounded, size: 18),
              const SizedBox(width: YadNegarSpacing.sm),
              Expanded(
                child: Text(
                  customLabel,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          key: ValueKey('$id-row'),
          constraints: const BoxConstraints(minHeight: 56, minWidth: 48),
          child: Row(
            children: [
              Expanded(
                child: YadNegarFloatingMenuButton<int>(
                  buttonKey: menuKey ?? ValueKey('$id-menu'),
                  tooltip: '$title؛ ${hasValue ? 'تغییر' : 'افزودن'}',
                  enabled: canInteract,
                  itemBuilder: (_) => menuItems,
                  onSelected: (selection) {
                    if (includeCustomAction && selection == presets.length) {
                      onCustomSelected?.call();
                    } else if (selection >= 0 && selection < presets.length) {
                      onPresetSelected(presets[selection].value);
                    }
                  },
                  padding: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: YadNegarControlMetrics.minimumTouchTarget,
                          height: YadNegarControlMetrics.minimumTouchTarget,
                          child: Center(
                            child: Icon(
                              icon,
                              size: YadNegarControlMetrics.standardIcon,
                              color: hasValue
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: YadNegarSpacing.sm),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                key: valueKey,
                                label:
                                    '$title: ${hasValue ? value!.trim() : emptyLabel}',
                                child: Text(
                                  hasValue ? value!.trim() : emptyLabel,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: hasValue
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                    fontWeight: hasValue
                                        ? AppFontWeights.bold
                                        : AppFontWeights.medium,
                                  ),
                                ),
                              ),
                              if (hasValue &&
                                  subtitle?.trim().isNotEmpty == true) ...[
                                const SizedBox(height: 2),
                                Text(
                                  key: subtitleKey,
                                  subtitle!.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (loading || saving)
                SizedBox(
                  width: YadNegarControlMetrics.minimumTouchTarget,
                  height: YadNegarControlMetrics.minimumTouchTarget,
                  child: Center(
                    child: SizedBox(
                      width: YadNegarControlMetrics.compactIcon,
                      height: YadNegarControlMetrics.compactIcon,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel:
                            loading ? 'در حال بارگذاری' : 'در حال ذخیره',
                      ),
                    ),
                  ),
                )
              else if (hasValue && onClear != null && !readOnly)
                IconButton(
                  key: clearKey ?? ValueKey('$id-clear'),
                  tooltip: '$clearLabel $title',
                  onPressed: canInteract ? onClear : null,
                  constraints: const BoxConstraints(
                    minWidth: YadNegarControlMetrics.minimumTouchTarget,
                    minHeight: YadNegarControlMetrics.minimumTouchTarget,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.close_rounded,
                    size: YadNegarControlMetrics.compactIcon,
                    color: colors.onSurfaceVariant,
                  ),
                )
              else
                const SizedBox(
                  width: YadNegarControlMetrics.minimumTouchTarget,
                  height: YadNegarControlMetrics.minimumTouchTarget,
                ),
            ],
          ),
        ),
        if (errorText?.trim().isNotEmpty == true)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: YadNegarControlMetrics.minimumTouchTarget +
                  YadNegarSpacing.sm,
              end: YadNegarControlMetrics.minimumTouchTarget,
              bottom: YadNegarSpacing.xs,
            ),
            child: Text(
              errorText!.trim(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.error,
              ),
            ),
          ),
      ],
    );
  }
}
