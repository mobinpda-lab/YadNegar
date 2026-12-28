import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

/// Canonical blue title bar shared by YadNegar data-entry sheets.
class YadNegarFormHeader extends StatelessWidget {
  const YadNegarFormHeader({
    super.key,
    required this.title,
    required this.onClose,
    this.subtitle,
    this.titleKey = const Key('yadnegar-form-header-title'),
    this.subtitleKey = const Key('yadnegar-form-header-subtitle'),
  });

  final String title;
  final String? subtitle;
  final Key titleKey;
  final Key subtitleKey;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      key: const Key('yadnegar-form-header-surface'),
      color: YadNegarBrandColors.primary,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          YadNegarSpacing.lg,
          YadNegarSpacing.sm,
          YadNegarSpacing.sm,
          YadNegarSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    key: titleKey,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: AppFontWeights.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                    const SizedBox(height: YadNegarSpacing.xxs),
                    Text(
                      subtitle!,
                      key: subtitleKey,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'بستن',
              onPressed: onClose,
              color: Colors.white,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}
