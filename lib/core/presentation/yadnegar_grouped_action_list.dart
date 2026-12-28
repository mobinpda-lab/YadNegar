import 'package:flutter/material.dart';

import 'package:yadnegar/theme/app_fonts.dart';

/// A lightweight, RTL-aware group of related action rows.
///
/// Groups own only presentation. Selection, validation and persistence stay
/// with the feature that supplies each row.
class YadNegarGroupedActionList extends StatelessWidget {
  const YadNegarGroupedActionList({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final content = DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < children.length; index++) ...[
                if (index > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.outlineVariant,
                    indent: 12,
                    endIndent: 12,
                  ),
                children[index],
              ],
            ],
          ),
        );
        if (!constraints.hasBoundedWidth) return content;
        return SizedBox(width: constraints.maxWidth, child: content);
      },
    );
  }
}

/// One state-morphing row in a [YadNegarGroupedActionList].
///
/// In the empty state [actionLabel] invites the user to add a value. Once a
/// value exists, it replaces that label in the same slot. The row's callback
/// remains the feature-owned editor/picker; clearing is an independent action.
class YadNegarActionRow extends StatelessWidget {
  const YadNegarActionRow({
    super.key,
    required this.icon,
    required this.actionLabel,
    required this.accessibilityEmptyLabel,
    required this.value,
    required this.onTap,
    this.subtitle,
    this.onClear,
    this.rowKey,
    this.valueKey,
    this.clearKey,
    this.actionTooltip,
    this.editTooltip = 'ویرایش',
    this.clearTooltip = 'پاک کردن',
    this.enabled = true,
  });

  final IconData icon;
  final String actionLabel;
  final String accessibilityEmptyLabel;
  final String? value;
  final String? subtitle;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final Key? rowKey;
  final Key? valueKey;
  final Key? clearKey;
  final String? actionTooltip;
  final String editTooltip;
  final String clearTooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasValue = value != null && value!.trim().isNotEmpty;
    final foreground = !enabled
        ? theme.disabledColor
        : hasValue
            ? colors.primary
            : colors.onSurfaceVariant;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bounded = constraints.hasBoundedWidth;
        final tapArea = Tooltip(
          message: hasValue ? editTooltip : actionTooltip ?? actionLabel,
          child: InkWell(
            key: rowKey,
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                12,
                10,
                12,
                10,
              ),
              child: Row(
                mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
                textDirection: TextDirection.rtl,
                children: [
                  Icon(icon, size: 20, color: foreground),
                  const SizedBox(width: 12),
                  if (bounded)
                    Expanded(
                      child: _valueContent(
                        theme,
                        colors,
                        foreground,
                        hasValue,
                      ),
                    )
                  else
                    Flexible(
                      fit: FlexFit.loose,
                      child: _valueContent(
                        theme,
                        colors,
                        foreground,
                        hasValue,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );

        return Semantics(
          container: true,
          label: hasValue ? value : accessibilityEmptyLabel,
          button: true,
          enabled: enabled,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(
              mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
              textDirection: TextDirection.rtl,
              children: [
                if (bounded)
                  Expanded(child: tapArea)
                else
                  Flexible(fit: FlexFit.loose, child: tapArea),
                if (hasValue && onClear != null)
                  IconButton(
                    key: clearKey,
                    tooltip: clearTooltip,
                    onPressed: enabled ? onClear : null,
                    icon: const Icon(Icons.close_rounded),
                    color: colors.onSurfaceVariant,
                    iconSize: 18,
                    visualDensity: VisualDensity.compact,
                  )
                else
                  const SizedBox(width: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _valueContent(
    ThemeData theme,
    ColorScheme colors,
    Color foreground,
    bool hasValue,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          hasValue ? value! : actionLabel,
          key: valueKey,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: foreground,
            fontWeight:
                hasValue ? AppFontWeights.semiBold : AppFontWeights.medium,
          ),
        ),
        if (hasValue && subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
