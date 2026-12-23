import 'package:flutter/widgets.dart';

/// Makes the persisted calendar week-start preference available to every
/// date-picker entry point, including nested follow-up and medication flows.
class CalendarWeekStartScope extends InheritedWidget {
  const CalendarWeekStartScope({
    super.key,
    required this.firstWeekday,
    required super.child,
  }) : assert(
          firstWeekday == DateTime.saturday ||
              firstWeekday == DateTime.sunday ||
              firstWeekday == DateTime.monday,
        );

  final int firstWeekday;

  static int of(BuildContext context) =>
      maybeOf(context) ?? DateTime.saturday;

  static int? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<CalendarWeekStartScope>()
        ?.firstWeekday;
  }

  @override
  bool updateShouldNotify(CalendarWeekStartScope oldWidget) =>
      firstWeekday != oldWidget.firstWeekday;
}
