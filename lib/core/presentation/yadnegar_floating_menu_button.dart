import 'package:flutter/material.dart';

/// One shared popup-menu entry point for the app's floating interactions.
///
/// Flutter's popup route supplies the adaptive placement, viewport clamping,
/// barrier dismissal, back handling, route stacking and entrance/exit motion.
/// The app theme supplies the shared surface, elevation, shape and colors.
class YadNegarFloatingMenuButton<T> extends StatelessWidget {
  const YadNegarFloatingMenuButton({
    super.key,
    required this.itemBuilder,
    this.onSelected,
    this.child,
    this.icon,
    this.tooltip,
    this.enabled = true,
    this.initialValue,
    this.offset = Offset.zero,
    this.padding = const EdgeInsets.all(8),
  });

  final PopupMenuItemBuilder<T> itemBuilder;
  final PopupMenuItemSelected<T>? onSelected;
  final Widget? child;
  final Widget? icon;
  final String? tooltip;
  final bool enabled;
  final T? initialValue;
  final Offset offset;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      initialValue: initialValue,
      onSelected: onSelected,
      itemBuilder: itemBuilder,
      tooltip: tooltip,
      enabled: enabled,
      offset: offset,
      padding: padding,
      constraints: const BoxConstraints(minWidth: 180, maxWidth: 320),
      icon: icon,
      child: child,
    );
  }
}
