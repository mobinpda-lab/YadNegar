import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_theme.dart';

/// Shared floating surface for subject, event and follow-up cards.
/// Keep this as the single card primitive for dense timeline content.
class YadNegarFloatingItemCard extends StatelessWidget {
  const YadNegarFloatingItemCard({
    super.key,
    required this.child,
    this.accentColor,
    this.backgroundColor,
  });

  /// Consistent spacing between independent floating cards.
  static const double gap = 8;

  final Widget child;
  final Color? accentColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final borderColor = accentColor?.withValues(alpha: isLight ? 0.38 : 0.52) ??
        colors.outlineVariant.withValues(alpha: isLight ? 0.58 : 0.42);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: isLight ? YadNegarElevation.card : YadNegarElevation.darkCard,
      color: backgroundColor ?? colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shadowColor: colors.shadow.withValues(
        alpha: isLight
            ? YadNegarShadowOpacity.cardLight
            : YadNegarShadowOpacity.cardDark,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: 0.8),
      ),
      child: child,
    );
  }
}
Formatted 1 file (1 changed) in 0.13 seconds.
