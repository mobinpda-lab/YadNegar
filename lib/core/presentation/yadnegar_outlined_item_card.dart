import 'package:flutter/material.dart';

/// Shared, quiet outlined surface for subject, event and follow-up cards.
class YadNegarOutlinedItemCard extends StatelessWidget {
  const YadNegarOutlinedItemCard({
    super.key,
    required this.child,
    this.accentColor,
    this.backgroundColor,
  });

  /// A compact visual gap that separates neighboring item cards.
  /// This is a presentation default, not a fixed product requirement.
  static const double gap = 6;

  final Widget child;
  final Color? accentColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: backgroundColor ?? colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: accentColor ?? colors.outlineVariant,
          width: 1,
        ),
      ),
      child: child,
    );
  }
}
