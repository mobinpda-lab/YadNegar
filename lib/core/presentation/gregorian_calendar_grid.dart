import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

/// Shared Gregorian month grid used by single-date and date-range entry.
class GregorianCalendarGrid extends StatelessWidget {
  const GregorianCalendarGrid({
    super.key,
    required this.visibleMonth,
    required this.firstDate,
    required this.lastDate,
    required this.firstWeekday,
    required this.formatter,
    required this.onDateSelected,
    required this.onVisibleMonthChanged,
    this.selectedDate,
    this.rangeStart,
    this.rangeEnd,
  }) : assert(firstWeekday >= DateTime.monday &&
            firstWeekday <= DateTime.sunday);

  final DateTime visibleMonth;
  final DateTime firstDate;
  final DateTime lastDate;
  final int firstWeekday;
  final PersianDateTimeFormatter formatter;
  final DateTime? selectedDate;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DateTime> onVisibleMonthChanged;

  static const _months = <String>[
    'ژانویه',
    'فوریه',
    'مارس',
    'آوریل',
    'مه',
    'ژوئن',
    'ژوئیه',
    'اوت',
    'سپتامبر',
    'اکتبر',
    'نوامبر',
    'دسامبر',
  ];

  static const _weekdayNumbers = <int>[
    DateTime.saturday,
    DateTime.sunday,
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
  ];

  static const _weekdayLabels = <String>['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];

  DateTime get _firstOfVisibleMonth =>
      DateTime(visibleMonth.year, visibleMonth.month);

  DateTime get _firstOfAllowedMonth =>
      DateTime(firstDate.year, firstDate.month);

  DateTime get _firstOfLastAllowedMonth =>
      DateTime(lastDate.year, lastDate.month);

  bool _sameDate(DateTime left, DateTime? right) {
    return right != null &&
        left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }

  bool _isBetween(DateTime value) {
    if (rangeStart == null || rangeEnd == null) return false;
    final start = DateUtils.dateOnly(rangeStart!);
    final end = DateUtils.dateOnly(rangeEnd!);
    return value.isAfter(start) && value.isBefore(end);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final previousMonth =
        DateTime(visibleMonth.year, visibleMonth.month - 1);
    final nextMonth = DateTime(visibleMonth.year, visibleMonth.month + 1);
    final dayCount =
        DateTime(visibleMonth.year, visibleMonth.month + 1, 0).day;
    final leadingBlanks =
        (DateTime(visibleMonth.year, visibleMonth.month, 1).weekday -
                firstWeekday +
                DateTime.daysPerWeek) %
            DateTime.daysPerWeek;
    final rows = ((leadingBlanks + dayCount) / DateTime.daysPerWeek).ceil();
    final weekdayStart = _weekdayNumbers.indexOf(firstWeekday);
    final weekdayLabels = List<String>.generate(
      DateTime.daysPerWeek,
      (index) => _weekdayLabels[
          (weekdayStart + index) % DateTime.daysPerWeek],
      growable: false,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              key: const Key('gregorian-calendar-next-month'),
              tooltip: 'ماه بعد',
              onPressed: _firstOfVisibleMonth.isBefore(_firstOfLastAllowedMonth)
                  ? () => onVisibleMonthChanged(nextMonth)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
            Expanded(
              child: Text(
                '${_months[visibleMonth.month - 1]} '
                '${formatter.persianDigits(visibleMonth.year.toString())}',
                key: const Key('gregorian-calendar-month-title'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 17,
                  fontWeight: AppFontWeights.bold,
                ),
              ),
            ),
            IconButton(
              key: const Key('gregorian-calendar-previous-month'),
              tooltip: 'ماه قبل',
              onPressed: _firstOfVisibleMonth.isAfter(_firstOfAllowedMonth)
                  ? () => onVisibleMonthChanged(previousMonth)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          textDirection: TextDirection.rtl,
          children: [
            for (var index = 0; index < weekdayLabels.length; index++)
              Expanded(
                child: Center(
                  child: Text(
                    weekdayLabels[index],
                    key: ValueKey('gregorian-weekday-header-$index'),
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: AppFontWeights.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        GridView.builder(
          key: const Key('gregorian-calendar-grid'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: DateTime.daysPerWeek,
            childAspectRatio: rows > 5 ? 1.05 : 1,
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
          ),
          itemCount: rows * DateTime.daysPerWeek,
          itemBuilder: (context, index) {
            final day = index - leadingBlanks + 1;
            if (day < 1 || day > dayCount) {
              return const SizedBox.shrink();
            }
            final date = DateTime(
              visibleMonth.year,
              visibleMonth.month,
              day,
            );
            final isEnabled = !date.isBefore(DateUtils.dateOnly(firstDate)) &&
                !date.isAfter(DateUtils.dateOnly(lastDate));
            final isBoundary = _sameDate(date, selectedDate) ||
                _sameDate(date, rangeStart) ||
                _sameDate(date, rangeEnd);
            final isInRange = _isBetween(date);
            return InkWell(
              key: Key(
                'gregorian-calendar-day-${date.year}-${date.month}-${date.day}',
              ),
              borderRadius: BorderRadius.circular(YadNegarRadii.control),
              onTap: isEnabled ? () => onDateSelected(date) : null,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isBoundary
                      ? colors.primary
                      : isInRange
                          ? colors.primaryContainer
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(YadNegarRadii.control),
                ),
                child: Text(
                  formatter.persianDigits(day.toString()),
                  style: TextStyle(
                    color: !isEnabled
                        ? colors.onSurface.withAlpha(96)
                        : isBoundary
                            ? colors.onPrimary
                            : colors.onSurface,
                    fontWeight: isBoundary
                        ? AppFontWeights.bold
                        : AppFontWeights.medium,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
