import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/calendar_system_preference.dart';
import 'package:yadnegar/core/presentation/gregorian_calendar_grid.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

Future<DateTimeRange?> showYadNegarPersianDateRangePicker({
  required BuildContext context,
  DateTimeRange? initialRange,
  PersianDateTimeFormatter formatter = const PersianDateTimeFormatter(),
  int? firstWeekday,
  bool requireEnd = false,
  DateTime Function() clock = DateTime.now,
}) {
  final effectiveFirstWeekday =
      firstWeekday ?? CalendarWeekStartScope.of(context);
  assert(effectiveFirstWeekday >= DateTime.monday &&
      effectiveFirstWeekday <= DateTime.sunday);
  if (YadNegarCalendarRuntime.active == YadNegarEffectiveCalendar.gregorian) {
    return showDialog<DateTimeRange>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: _GregorianDateRangeDialog(
          initialRange: initialRange,
          formatter: formatter,
          firstWeekday: effectiveFirstWeekday,
          requireEnd: requireEnd,
          clock: clock,
        ),
      ),
    );
  }

  return showDialog<DateTimeRange>(
    context: context,
    builder: (context) => _PersianDateRangeDialog(
      initialRange: initialRange,
      formatter: formatter,
      firstWeekday: effectiveFirstWeekday,
      requireEnd: requireEnd,
      clock: clock,
    ),
  );
}

class _PersianDateRangeDialog extends StatefulWidget {
  const _PersianDateRangeDialog({
    required this.initialRange,
    required this.formatter,
    required this.firstWeekday,
    required this.requireEnd,
    required this.clock,
  });

  final DateTimeRange? initialRange;
  final PersianDateTimeFormatter formatter;
  final int firstWeekday;
  final bool requireEnd;
  final DateTime Function() clock;

  @override
  State<_PersianDateRangeDialog> createState() =>
      _PersianDateRangeDialogState();
}

class _PersianDateRangeDialogState extends State<_PersianDateRangeDialog> {
  static const _monthNames = <String>[
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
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
  List<String> get _weekDays {
    final start = _weekdayNumbers.indexOf(widget.firstWeekday);
    return List<String>.generate(
      7,
      (index) => _weekdayLabels[(start + index) % 7],
      growable: false,
    );
  }

  late JalaliDate _visibleMonth;
  JalaliDate? _start;
  JalaliDate? _end;

  @override
  void initState() {
    super.initState();
    final now = widget.clock();
    final initialStart = widget.initialRange?.start ?? now;
    _start = widget.initialRange == null
        ? null
        : widget.formatter.toJalali(widget.initialRange!.start);
    _end = widget.initialRange == null
        ? null
        : widget.formatter.toJalali(widget.initialRange!.end);
    final visible = widget.formatter.toJalali(initialStart);
    _visibleMonth = JalaliDate(visible.year, visible.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      key: const Key('persian-date-range-dialog'),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YadNegarRadii.sheet)),
      titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
      contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      title: Text(
        'انتخاب بازه زمانی',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: colors.onSurface,
          fontWeight: AppFontWeights.bold,
        ),
      ),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          key: const Key('persian-date-range-scroll'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMonthHeader(),
              const SizedBox(height: 12),
              _buildWeekHeader(),
              const SizedBox(height: 6),
              _buildMonthGrid(),
              const SizedBox(height: 12),
              _buildSelectionSummary(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        FilledButton(
          key: const Key('persian-date-range-confirm'),
          style: FilledButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
          ),
          onPressed: _start == null || (widget.requireEnd && _end == null)
              ? null
              : _confirm,
          child: const Text('اعمال'),
        ),
      ],
    );
  }

  Widget _buildMonthHeader() {
    return Row(
      children: [
        IconButton(
          key: const Key('persian-calendar-next-month'),
          tooltip: 'ماه بعد',
          onPressed: () =>
              setState(() => _visibleMonth = _nextMonth(_visibleMonth)),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
        Expanded(
          child: Text(
            '${_monthNames[_visibleMonth.month - 1]} ${widget.formatter.persianDigits(_visibleMonth.year.toString())}',
            key: const Key('persian-calendar-month-title'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 17,
              fontWeight: AppFontWeights.bold,
            ),
          ),
        ),
        IconButton(
          key: const Key('persian-calendar-previous-month'),
          tooltip: 'ماه قبل',
          onPressed: () =>
              setState(() => _visibleMonth = _previousMonth(_visibleMonth)),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
      ],
    );
  }

  Widget _buildWeekHeader() {
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        for (var index = 0; index < _weekDays.length; index++)
          Expanded(
            child: Center(
              child: Text(
                _weekDays[index],
                key: ValueKey('persian-range-weekday-header-$index'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: AppFontWeights.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMonthGrid() {
    final firstGregorian = widget.formatter.toGregorian(_visibleMonth);
    final leadingBlanks =
        (firstGregorian.weekday - widget.firstWeekday + DateTime.daysPerWeek) %
            DateTime.daysPerWeek;
    final dayCount = widget.formatter.daysInJalaliMonth(
      _visibleMonth.year,
      _visibleMonth.month,
    );
    final cells = leadingBlanks + dayCount;
    final rows = (cells / 7).ceil();

    return GridView.builder(
      key: const Key('persian-calendar-grid'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: rows > 5 ? 1.05 : 1.0,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: rows * 7,
      itemBuilder: (context, index) {
        final day = index - leadingBlanks + 1;
        if (day < 1 || day > dayCount) {
          return const SizedBox.shrink();
        }
        final date = JalaliDate(_visibleMonth.year, _visibleMonth.month, day);
        return _buildDay(date);
      },
    );
  }

  Widget _buildDay(JalaliDate date) {
    final colors = Theme.of(context).colorScheme;
    final isStart = _sameDate(date, _start);
    final isEnd = _sameDate(date, _end);
    final isBoundary = isStart || isEnd;
    final inRange = _isBetween(date, _start, _end);

    return InkWell(
      key: Key('persian-calendar-day-${date.year}-${date.month}-${date.day}'),
      borderRadius: BorderRadius.circular(YadNegarRadii.control),
      onTap: () => _select(date),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isBoundary
              ? colors.primary
              : inRange
                  ? colors.primaryContainer
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(YadNegarRadii.control),
        ),
        child: Text(
          widget.formatter.persianDigits(date.day.toString()),
          style: TextStyle(
            color: isBoundary ? colors.onPrimary : colors.onSurface,
            fontWeight:
                isBoundary ? AppFontWeights.bold : AppFontWeights.medium,
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionSummary() {
    final colors = Theme.of(context).colorScheme;
    if (_start == null) {
      return Text(
        'تاریخ شروع را انتخاب کنید',
        key: const Key('persian-date-range-summary'),
        style: TextStyle(color: colors.onSurfaceVariant),
      );
    }
    final effectiveEnd = _end ?? _start!;
    return Container(
      key: const Key('persian-date-range-summary'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(YadNegarRadii.input),
      ),
      child: Text(
        'از ${_formatJalali(_start!)} تا ${_formatJalali(effectiveEnd)}',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: colors.onPrimaryContainer,
          fontWeight: AppFontWeights.bold,
        ),
      ),
    );
  }

  void _select(JalaliDate date) {
    setState(() {
      if (_start == null || _end != null) {
        _start = date;
        _end = null;
        return;
      }
      if (_compare(date, _start!) < 0) {
        _start = date;
        _end = null;
        return;
      }
      _end = date;
    });
  }

  void _confirm() {
    final start = _start!;
    final end = _end ?? start;
    Navigator.of(context).pop(
      DateTimeRange(
        start: widget.formatter.toGregorian(start),
        end: widget.formatter.toGregorian(end),
      ),
    );
  }

  JalaliDate _previousMonth(JalaliDate value) {
    if (value.month == 1) {
      return JalaliDate(value.year - 1, 12, 1);
    }
    return JalaliDate(value.year, value.month - 1, 1);
  }

  JalaliDate _nextMonth(JalaliDate value) {
    if (value.month == 12) {
      return JalaliDate(value.year + 1, 1, 1);
    }
    return JalaliDate(value.year, value.month + 1, 1);
  }

  bool _sameDate(JalaliDate value, JalaliDate? other) {
    return other != null &&
        value.year == other.year &&
        value.month == other.month &&
        value.day == other.day;
  }

  bool _isBetween(JalaliDate value, JalaliDate? start, JalaliDate? end) {
    if (start == null || end == null) {
      return false;
    }
    return _compare(value, start) > 0 && _compare(value, end) < 0;
  }

  int _compare(JalaliDate left, JalaliDate right) {
    final year = left.year.compareTo(right.year);
    if (year != 0) {
      return year;
    }
    final month = left.month.compareTo(right.month);
    if (month != 0) {
      return month;
    }
    return left.day.compareTo(right.day);
  }

  String _formatJalali(JalaliDate value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return widget.formatter.persianDigits('${value.year}/$month/$day');
  }
}


enum _GregorianRangeEndpoint { start, end }

class _GregorianDateRangeDialog extends StatefulWidget {
  const _GregorianDateRangeDialog({
    required this.initialRange,
    required this.formatter,
    required this.firstWeekday,
    required this.requireEnd,
    required this.clock,
  });

  final DateTimeRange? initialRange;
  final PersianDateTimeFormatter formatter;
  final int firstWeekday;
  final bool requireEnd;
  final DateTime Function() clock;

  @override
  State<_GregorianDateRangeDialog> createState() =>
      _GregorianDateRangeDialogState();
}

class _GregorianDateRangeDialogState
    extends State<_GregorianDateRangeDialog> {
  DateTime? _start;
  DateTime? _end;
  late DateTime _visibleMonth;
  _GregorianRangeEndpoint _activeEndpoint = _GregorianRangeEndpoint.start;

  @override
  void initState() {
    super.initState();
    _start = widget.initialRange == null
        ? null
        : DateUtils.dateOnly(widget.initialRange!.start);
    _end = widget.initialRange == null
        ? null
        : DateUtils.dateOnly(widget.initialRange!.end);
    final visibleDate = _start ?? DateUtils.dateOnly(widget.clock());
    _visibleMonth = DateTime(visibleDate.year, visibleDate.month);
    if (_end != null) _activeEndpoint = _GregorianRangeEndpoint.end;
  }

  void _selectDate(DateTime value) {
    final date = DateUtils.dateOnly(value);
    setState(() {
      if (_activeEndpoint == _GregorianRangeEndpoint.start) {
        _start = date;
        if (_end != null && _end!.isBefore(date)) _end = null;
        if (widget.requireEnd && _end == null) {
          _activeEndpoint = _GregorianRangeEndpoint.end;
        }
      } else {
        if (_start == null) {
          _start = date;
        } else if (date.isBefore(_start!)) {
          _end = _start;
          _start = date;
        } else {
          _end = date;
        }
      }
    });
  }

  void _confirm() {
    final start = _start!;
    final end = _end ?? start;
    Navigator.of(context).pop(DateTimeRange(start: start, end: end));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final canConfirm = _start != null && (!widget.requireEnd || _end != null);
    final summary = _start == null
        ? 'تاریخ شروع را انتخاب کنید'
        : _end == null
            ? 'شروع: ${widget.formatter.formatDate(_start!)}'
            : 'از ${widget.formatter.formatDate(_start!)} تا '
                '${widget.formatter.formatDate(_end!)}';

    return AlertDialog(
      key: const Key('gregorian-date-range-dialog'),
      title: const Text(
        'انتخاب بازه زمانی',
        textAlign: TextAlign.center,
      ),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<_GregorianRangeEndpoint>(
                key: const Key('gregorian-range-endpoint-selection'),
                segments: const [
                  ButtonSegment(
                    value: _GregorianRangeEndpoint.start,
                    label: Text('شروع'),
                  ),
                  ButtonSegment(
                    value: _GregorianRangeEndpoint.end,
                    label: Text('پایان'),
                  ),
                ],
                selected: {_activeEndpoint},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    setState(() => _activeEndpoint = selection.first);
                  }
                },
              ),
              const SizedBox(height: 8),
              GregorianCalendarGrid(
                visibleMonth: _visibleMonth,
                firstDate: DateTime(1, 1, 1),
                lastDate: DateTime(9999, 12, 31),
                firstWeekday: widget.firstWeekday,
                formatter: widget.formatter,
                selectedDate: _activeEndpoint == _GregorianRangeEndpoint.start
                    ? _start
                    : _end,
                rangeStart: _start,
                rangeEnd: _end,
                onDateSelected: _selectDate,
                onVisibleMonthChanged: (month) {
                  setState(() => _visibleMonth = month);
                },
              ),
              const SizedBox(height: 12),
              Container(
                key: const Key('gregorian-date-range-summary'),
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(YadNegarRadii.input),
                ),
                child: Text(
                  summary,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontWeight: AppFontWeights.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        FilledButton(
          key: const Key('gregorian-date-range-confirm'),
          onPressed: canConfirm ? _confirm : null,
          child: const Text('اعمال'),
        ),
      ],
    );
  }
}
