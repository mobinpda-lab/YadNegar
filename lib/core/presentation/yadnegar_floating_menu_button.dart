import 'package:flutter/material.dart';

/// One shared popup-menu entry point for the app's floating interactions.
///
/// Flutter's popup route supplies the adaptive placement, viewport clamping,
/// barrier dismissal, back handling, route stacking and entrance/exit motion.
/// The app theme supplies the shared surface, elevation, shape and colors.
class YadNegarFloatingMenuButton<T> extends StatefulWidget {
  const YadNegarFloatingMenuButton({
    super.key,
    required this.itemBuilder,
    this.onSelected,
    this.child,
    this.icon,
    this.tooltip,
    this.enabled = true,
    this.initialValue,
    this.buttonKey,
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
  final Key? buttonKey;
  final Offset offset;
  final EdgeInsetsGeometry padding;

  @override
  State<YadNegarFloatingMenuButton<T>> createState() =>
      YadNegarFloatingMenuButtonState<T>();
}

/// State/controller surface used by timeline cards to open the same shared
/// menu from a long-press gesture without creating a second popup menu.
class YadNegarFloatingMenuButtonState<T>
    extends State<YadNegarFloatingMenuButton<T>> {
  final GlobalKey<PopupMenuButtonState<T>> _buttonKey =
      GlobalKey<PopupMenuButtonState<T>>();

  void showMenu() {
    if (!widget.enabled) return;
    _buttonKey.currentState?.showButtonMenu();
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: widget.buttonKey,
      child: PopupMenuButton<T>(
        key: _buttonKey,
        initialValue: widget.initialValue,
        onSelected: widget.onSelected,
        itemBuilder: widget.itemBuilder,
        tooltip: widget.tooltip,
        enabled: widget.enabled,
        offset: widget.offset,
        padding: widget.padding,
        constraints: const BoxConstraints(minWidth: 180, maxWidth: 320),
        icon: widget.icon,
        child: widget.child,
      ),
    );
  }
}
