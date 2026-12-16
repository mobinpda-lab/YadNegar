import 'package:flutter/material.dart';

/// Shared, quiet outlined surface for subject, event and follow-up cards.
class YadNegarOutlinedItemCard extends StatelessWidget {
  const YadNegarOutlinedItemCard({
    super.key,
    required this.child,
  });

  /// A compact visual gap that separates neighboring item cards.
  /// This is a presentation default, not a fixed product requirement.
  static const double gap = 6;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: key,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colors.outlineVariant,
          width: 1,
        ),
      ),
      child: child,
    );
  }
}
