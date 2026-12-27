import 'package:flutter/material.dart';

import 'package:yadnegar/core/presentation/calendar_system_preference.dart';
import 'package:yadnegar/core/presentation/gregorian_calendar_grid.dart';
import 'package:yadnegar/core/presentation/calendar_week_start_scope.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/time/yadnegar_temporal_engine.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

Future<DateTime?> showYadNegarPersianDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  PersianDateTimeFormatter formatter = const PersianDateTimeFormatter(),
  String helpText = 'انتخاب تاریخ',
  String cancelText = 'لغو',
  String confirmText = 'تأیید',
  VoidCallback? onClear,
  int? firstWeekday,
  DateTime Function() clock = DateTime.now,
}) {
  final effectiveFirstWeekday =
      firstWeekday ?? CalendarWeekStartScope.of(context);
  assert(effectiveFirstWeekday >= DateTime.monday &&
      effectiveFirstWeekday <= DateTime.sunday);
  // The shared product contract has no arbitrary +/-100-year default window.
  // Consumers may still provide explicit bounds for workflows that require them.
  final first = DateUtils.dateOnly(
    firstDate ??
        (YadNegarCalendarRuntime.active == YadNegarEffectiveCalendar.gregorian
            ? DateTime(1, 1, 1)
            : formatter.toGregorian(const JalaliDate(1, 1, 1))),
  );
  final last = DateUtils.dateOnly(lastDate ?? DateTime(9999, 12, 31));
  assert(!last.isBefore(first));

  var initial = DateUtils.dateOnly(initialDate);
  if (initial.isBefore(first)) initial = first;
  if (initial.isAfter(last)) initial = last;

  if (YadNegarCalendarRuntime.active == YadNegarEffectiveCalendar.gregorian) {
    return showDialog<DateTime>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: _GregorianDatePickerDialog(
          formatter: formatter,
          initialDate: initial,
          firstDate: first,
          lastDate: last,
          helpText: helpText,
          cancelText: cancelText,
          confirmText: confirmText,
          onClear: onClear,
          firstWeekday: effectiveFirstWeekday,
          clock: clock,
        ),
      ),
    );
  }

  return showDialog<DateTime>(
    context: context,
    builder: (dialogContext) => Directionality(
      textDirection: TextDirection.rtl,
      child: _PersianDatePickerDialog(
        formatter: formatter,
        initialDate: initial,
        firstDate: first,
        lastDate: last,
        helpText: helpText,
        cancelText: cancelText,
        confirmText: confirmText,
        onClear: onClear,
        firstWeekday: effectiveFirstWeekday,
        clock: clock,
      ),
    ),
  );
}

class _PersianDatePickerDialog extends StatefulWidget {
  const _PersianDatePickerDialog({
    required this.formatter,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.helpText,
    required this.cancelText,
    required this.confirmText,
    this.onClear,
    required this.firstWeekday,
    required this.clock,
  });

  final PersianDateTimeFormatter formatter;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String helpText;
  final String cancelText;
  final String confirmText;
  final VoidCallback? onClear;
  final int firstWeekday;
  final DateTime Function() clock;

  @override
  State<_PersianDatePickerDialog> createState() =>
      _PersianDatePickerDialogState();
}

class _PersianDatePickerDialogState extends State<_PersianDatePickerDialog> {
  late final PersianDateTimeFormatter _calendar = widget.formatter;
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
  List<String> get _weekdays {
    final start = _weekdayNumbers.indexOf(widget.firstWeekday);
    return List<String>.generate(
      7,
      (index) => _weekdayLabels[(start + index) % 7],
      growable: false,
    );
  }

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
    'اسفند'
  ];

  late JalaliDate _selected;
  late int _visibleYear;
  late int _visibleMonth;
  late JalaliDate _firstJalali;
  late JalaliDate _lastJalali;
  bool _showMonthYearSelector = false;
  late int _draftYear;
  late int _draftMonth;
  late final TextEditingController _draftYearController;
  late final FixedExtentScrollController _draftMonthWheelController;
  late final FixedExtentScrollController _draftYearWheelController;
  bool _draftYearInputValid = true;

  @override
  void initState() {
    super.initState();
    _selected = _calendar.toJalali(widget.initialDate);
    _visibleYear = _selected.year;
    _visibleMonth = _selected.month;
    _firstJalali = _calendar.toJalali(widget.firstDate);
    _lastJalali = _calendar.toJalali(widget.lastDate);
    _draftYear = _visibleYear;
    _draftMonth = _visibleMonth;
    _draftYearController = TextEditingController(
      text: _calendar.persianDigits('$_draftYear'),
    );
    _draftMonthWheelController = FixedExtentScrollController(
      initialItem: _draftMonth - 1,
    );
    _draftYearWheelController = FixedExtentScrollController(
      initialItem: _draftYear - _firstJalali.year,
    );
  }

  @override
  void dispose() {
    _draftYearController.dispose();
    _draftMonthWheelController.dispose();
    _draftYearWheelController.dispose();
    super.dispose();
  }

  bool _isSameJalali(JalaliDate a, JalaliDate b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isAllowed(JalaliDate date) {
    final gregorian = _calendar.toGregorian(date);
    return !gregorian.isBefore(widget.firstDate) &&
        !gregorian.isAfter(widget.lastDate);
  }

  JalaliDate _monthShift(int delta) {
    final zeroBased = (_visibleYear * 12) + (_visibleMonth - 1) + delta;
    final year = zeroBased ~/ 12;
    final month = zeroBased % 12 + 1;
    return JalaliDate(year, month, 1);
  }

  bool _canShift(int delta) {
    final candidate = _monthShift(delta);
    final firstDay = _calendar.toGregorian(candidate);
    final lastDay = _calendar.toGregorian(
      JalaliDate(
        candidate.year,
        candidate.month,
        _calendar.daysInJalaliMonth(candidate.year, candidate.month),
      ),
    );
    return !lastDay.isBefore(widget.firstDate) &&
        !firstDay.isAfter(widget.lastDate);
  }

  void _shift(int delta) {
    if (!_canShift(delta)) return;
    final candidate = _monthShift(delta);
    setState(() {
      _visibleYear = candidate.year;
      _visibleMonth = candidate.month;
    });
  }

  bool _isMonthAllowed(int year, int month) {
    final firstDay = _calendar.toGregorian(JalaliDate(year, month, 1));
    final lastDay = _calendar.toGregorian(
      JalaliDate(year, month, _calendar.daysInJalaliMonth(year, month)),
    );
    return !lastDay.isBefore(widget.firstDate) &&
        !firstDay.isAfter(widget.lastDate);
  }

  int? _parseDraftYear(String value) {
    var normalized = value.trim();
    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    for (var index = 0; index < 10; index++) {
      normalized = normalized
          .replaceAll(persianDigits[index], '$index')
          .replaceAll(arabicDigits[index], '$index');
    }
    final year = int.tryParse(normalized);
    if (year == null || year < _firstJalali.year || year > _lastJalali.year) {
      return null;
    }
    return year;
  }

  void _updateDraftYearFromInput(String value) {
    final year = _parseDraftYear(value);
    setState(() {
      _draftYearInputValid = year != null;
      if (year != null) {
        var month = _draftMonth;
        if (!_isMonthAllowed(year, month)) {
          month = year == _firstJalali.year
              ? _firstJalali.month
              : _lastJalali.month;
        }
        _draftYear = year;
        _draftMonth = month;
      }
    });
    if (year != null) {
      if (_draftYearWheelController.hasClients) {
        _draftYearWheelController.jumpToItem(year - _firstJalali.year);
      }
      _syncDraftMonthWheel();
    }
  }

  void _syncDraftMonthWheel() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_draftMonthWheelController.hasClients) {
        return;
      }
      _draftMonthWheelController.animateToItem(
        _draftMonth - 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _selectDraftYear(int year) {
    if (year < _firstJalali.year || year > _lastJalali.year) return;
    var month = _draftMonth;
    if (!_isMonthAllowed(year, month)) {
      month =
          year == _firstJalali.year ? _firstJalali.month : _lastJalali.month;
    }
    final text = _calendar.persianDigits('$year');
    setState(() {
      _draftYear = year;
      _draftMonth = month;
      _draftYearInputValid = true;
      _draftYearController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(
          offset: text.length,
        ),
      );
    });
    if (_draftYearWheelController.hasClients) {
      _draftYearWheelController.jumpToItem(year - _firstJalali.year);
    }
    _syncDraftMonthWheel();
  }

  void _openMonthYearSelector() {
    setState(() {
      _draftYear = _visibleYear;
      _draftMonth = _visibleMonth;
      _draftYearInputValid = true;
      final text = _calendar.persianDigits('$_draftYear');
      _draftYearController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      _showMonthYearSelector = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_draftYearWheelController.hasClients) {
        _draftYearWheelController.jumpToItem(_draftYear - _firstJalali.year);
      }
      if (_draftMonthWheelController.hasClients) {
        _draftMonthWheelController.jumpToItem(_draftMonth - 1);
      }
    });
  }

  void _confirmMonthYear() {
    if (!_isMonthAllowed(_draftYear, _draftMonth)) return;
    final maxDay = _calendar.daysInJalaliMonth(_draftYear, _draftMonth);
    var candidate = JalaliDate(
      _draftYear,
      _draftMonth,
      _selected.day > maxDay ? maxDay : _selected.day,
    );
    final gregorian = _calendar.toGregorian(candidate);
    if (gregorian.isBefore(widget.firstDate)) candidate = _firstJalali;
    if (gregorian.isAfter(widget.lastDate)) candidate = _lastJalali;
    setState(() {
      _visibleYear = _draftYear;
      _visibleMonth = _draftMonth;
      _selected = candidate;
      _showMonthYearSelector = false;
    });
  }

  Widget _buildDayCell({
    required int index,
    required int firstOffset,
    required int daysInMonth,
    required JalaliDate today,
    required ThemeData theme,
    required ColorScheme colorScheme,
  }) {
    final day = index - firstOffset + 1;
    if (day < 1 || day > daysInMonth) {
      return const SizedBox(height: 38);
    }

    final value = JalaliDate(_visibleYear, _visibleMonth, day);
    final selected = _isSameJalali(value, _selected);
    final isToday = _isSameJalali(value, today);
    final enabled = _isAllowed(value);

    return SizedBox(
      height: 38,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: InkWell(
          key: ValueKey('jalali-day-$day'),
          borderRadius: BorderRadius.circular(YadNegarRadii.pill),
          onTap: enabled
              ? () => setState(() {
                    _selected = value;
                  })
              : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? colorScheme.primary : null,
              border: isToday && !selected
                  ? Border.all(color: colorScheme.primary)
                  : null,
            ),
            child: Center(
              child: Text(
                _calendar.persianDigits('$day'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: !enabled
                      ? colorScheme.onSurface.withValues(alpha: 0.35)
                      : selected
                          ? colorScheme.onPrimary
                          : colorScheme.onSurface,
                  fontWeight:
                      selected ? AppFontWeights.bold : AppFontWeights.medium,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _selectDateShortcut(DateTime date) {
    final normalized = DateUtils.dateOnly(date);
    final jalali = _calendar.toJalali(normalized);
    if (!_isAllowed(jalali)) return;
    setState(() {
      _selected = jalali;
      _visibleYear = jalali.year;
      _visibleMonth = jalali.month;
      _showMonthYearSelector = false;
    });
  }

  Widget _buildDateShortcuts() {
    final now = widget.clock();
    final shortcuts = <({String id, String label, DateTime value})>[
      (
        id: 'yesterday',
        label: 'دیروز',
        value: YadNegarTemporalEngine.calendarDateOffset(now, -1),
      ),
      (
        id: 'today',
        label: 'امروز',
        value: DateUtils.dateOnly(now),
      ),
      (
        id: 'tomorrow',
        label: 'فردا',
        value: YadNegarTemporalEngine.calendarDateOffset(now, 1),
      ),
      (
        id: 'day-after-tomorrow',
        label: 'پس‌فردا',
        value: YadNegarTemporalEngine.calendarDateOffset(now, 2),
      ),
      (
        id: 'weekend',
        label: 'آخر هفته',
        value: YadNegarTemporalEngine.weekEndDate(now, widget.firstWeekday),
      ),
      (
        id: 'next-week',
        label: 'هفته آینده',
        value: YadNegarTemporalEngine.nextWeekStartDate(
          now,
          widget.firstWeekday,
        ),
      ),
    ];

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Wrap(
        key: const ValueKey('jalali-date-shortcuts'),
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final shortcut in shortcuts)
            OutlinedButton(
              key: ValueKey('jalali-date-shortcut-${shortcut.id}'),
              onPressed: _isAllowed(_calendar.toJalali(shortcut.value))
                  ? () => _selectDateShortcut(shortcut.value)
                  : null,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(shortcut.label),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final monthStart =
        _calendar.toGregorian(JalaliDate(_visibleYear, _visibleMonth, 1));
    final firstOffset =
        (monthStart.weekday - widget.firstWeekday + DateTime.daysPerWeek) %
            DateTime.daysPerWeek;
    final daysInMonth =
        _calendar.daysInJalaliMonth(_visibleYear, _visibleMonth);
    final today = _calendar.toJalali(widget.clock());

    final dayCells = <Widget>[
      for (var index = 0; index < 42; index++)
        _buildDayCell(
          index: index,
          firstOffset: firstOffset,
          daysInMonth: daysInMonth,
          today: today,
          theme: theme,
          colorScheme: colorScheme,
        ),
    ];

    return AlertDialog(
      key: const ValueKey('jalali-calendar-dialog'),
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.helpText,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: AppFontWeights.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${_calendar.persianDigits('${_selected.day}')} '
            '${_monthNames[_selected.month - 1]} '
            '${_calendar.persianDigits('${_selected.year}')}',
            key: const ValueKey('persian-date-selected-label'),
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: AppFontWeights.bold,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'ماه قبل',
                  onPressed: _canShift(-1) ? () => _shift(-1) : null,
                  icon: const Icon(Icons.chevron_right),
                ),
                Expanded(
                  child: Center(
                    child: TextButton(
                      key: const ValueKey('jalali-month-year-open'),
                      onPressed: _openMonthYearSelector,
                      child: Text(
                        '${_monthNames[_visibleMonth - 1]} ${_calendar.persianDigits('$_visibleYear')}',
                        key: const ValueKey('persian-date-month-name'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: AppFontWeights.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'ماه بعد',
                  onPressed: _canShift(1) ? () => _shift(1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_showMonthYearSelector) ...[
              const SizedBox(height: 8),
              const Text('انتخاب ماه و سال'),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text('ماه', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 4),
                        Container(
                          key: const ValueKey(
                            'jalali-month-year-month-wheel-box',
                          ),
                          height: 142,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                            borderRadius:
                                BorderRadius.circular(YadNegarRadii.control),
                          ),
                          child: ListWheelScrollView.useDelegate(
                            key: const ValueKey('jalali-month-year-grid'),
                            controller: _draftMonthWheelController,
                            itemExtent: 38,
                            diameterRatio: 1.8,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (index) {
                              setState(() => _draftMonth = index + 1);
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              childCount: 12,
                              builder: (context, index) {
                                if (index < 0 || index >= 12) return null;
                                final month = index + 1;
                                return GestureDetector(
                                  key: ValueKey('jalali-month-option-$month'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () =>
                                      _draftMonthWheelController.animateToItem(
                                    index,
                                    duration: const Duration(milliseconds: 180),
                                    curve: Curves.easeOutCubic,
                                  ),
                                  child: Center(
                                    child: Text(
                                      _monthNames[index],
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: _draftMonth == month
                                            ? AppFontWeights.bold
                                            : AppFontWeights.medium,
                                        color: _isMonthAllowed(
                                          _draftYear,
                                          month,
                                        )
                                            ? colorScheme.onSurface
                                            : colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: [
                        Text('سال', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 4),
                        Container(
                          key: const ValueKey(
                            'jalali-month-year-year-wheel-box',
                          ),
                          height: 142,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                            borderRadius:
                                BorderRadius.circular(YadNegarRadii.control),
                          ),
                          child: ListWheelScrollView.useDelegate(
                            key: const ValueKey('jalali-month-year-year-wheel'),
                            controller: _draftYearWheelController,
                            itemExtent: 38,
                            diameterRatio: 1.8,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (index) {
                              final year = _firstJalali.year + index;
                              var month = _draftMonth;
                              if (!_isMonthAllowed(year, month)) {
                                month = year == _firstJalali.year
                                    ? _firstJalali.month
                                    : _lastJalali.month;
                              }
                              final text = _calendar.persianDigits('$year');
                              setState(() {
                                _draftYear = year;
                                _draftMonth = month;
                                _draftYearInputValid = true;
                                _draftYearController.value = TextEditingValue(
                                  text: text,
                                  selection: TextSelection.collapsed(
                                    offset: text.length,
                                  ),
                                );
                              });
                              _syncDraftMonthWheel();
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              childCount:
                                  _lastJalali.year - _firstJalali.year + 1,
                              builder: (context, index) {
                                final year = _firstJalali.year + index;
                                return GestureDetector(
                                  key: ValueKey('jalali-year-option-$year'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () =>
                                      _draftYearWheelController.animateToItem(
                                    index,
                                    duration: const Duration(milliseconds: 180),
                                    curve: Curves.easeOutCubic,
                                  ),
                                  child: Center(
                                    child: Text(
                                      _calendar.persianDigits('$year'),
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: _draftYear == year
                                            ? AppFontWeights.bold
                                            : AppFontWeights.medium,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: 112,
                          child: TextField(
                            key: const ValueKey('jalali-month-year-year'),
                            controller: _draftYearController,
                            keyboardType: const TextInputType.numberWithOptions(
                              signed: true,
                            ),
                            textAlign: TextAlign.center,
                            maxLength: 5,
                            decoration: const InputDecoration(
                              labelText: 'ورود مستقیم سال',
                              counterText: '',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            onChanged: _updateDraftYearFromInput,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('jalali-year-previous'),
                    tooltip: 'سال قبل',
                    onPressed: _draftYear > _firstJalali.year
                        ? () => _selectDraftYear(_draftYear - 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                  const Spacer(),
                  IconButton(
                    key: const ValueKey('jalali-year-next'),
                    tooltip: 'سال بعد',
                    onPressed: _draftYear < _lastJalali.year
                        ? () => _selectDraftYear(_draftYear + 1)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      key: const ValueKey('jalali-month-year-cancel'),
                      onPressed: () => setState(() {
                        _showMonthYearSelector = false;
                      }),
                      child: const Text('لغو'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('jalali-month-year-confirm'),
                      onPressed: _draftYearInputValid &&
                              _isMonthAllowed(_draftYear, _draftMonth)
                          ? _confirmMonthYear
                          : null,
                      child: const Text('تأیید'),
                    ),
                  ),
                ],
              ),
            ],
            if (!_showMonthYearSelector) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var index = 0; index < _weekdays.length; index++)
                    Expanded(
                      child: Center(
                        child: Text(
                          _weekdays[index],
                          key: ValueKey('jalali-weekday-header-$index'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: AppFontWeights.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Table(
                key: const ValueKey('jalali-calendar-grid'),
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  for (var row = 0; row < 6; row++)
                    TableRow(
                      children: [
                        for (var column = 0; column < 7; column++)
                          dayCells[(row * 7) + column],
                      ],
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            _buildDateShortcuts(),
            if (widget.onClear != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const ValueKey('jalali-date-clear'),
                  onPressed: () {
                    widget.onClear?.call();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('حذف تاریخ و ساعت'),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelText),
        ),
        FilledButton(
          key: const ValueKey('jalali-date-confirm'),
          onPressed: () => Navigator.of(context).pop(
            _calendar.toGregorian(_selected),
          ),
          child: Text(widget.confirmText),
        ),
      ],
    );
  }
}


class _GregorianDatePickerDialog extends StatefulWidget {
  const _GregorianDatePickerDialog({
    required this.formatter,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.helpText,
    required this.cancelText,
    required this.confirmText,
    required this.firstWeekday,
    required this.clock,
    this.onClear,
  });

  final PersianDateTimeFormatter formatter;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String helpText;
  final String cancelText;
  final String confirmText;
  final int firstWeekday;
  final DateTime Function() clock;
  final VoidCallback? onClear;

  @override
  State<_GregorianDatePickerDialog> createState() =>
      _GregorianDatePickerDialogState();
}

class _GregorianDatePickerDialogState
    extends State<_GregorianDatePickerDialog> {
  late DateTime _selectedDate = widget.initialDate;
  late DateTime _visibleMonth =
      DateTime(widget.initialDate.year, widget.initialDate.month);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(widget.helpText, textAlign: TextAlign.center),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GregorianCalendarGrid(
                visibleMonth: _visibleMonth,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                firstWeekday: widget.firstWeekday,
                formatter: widget.formatter,
                selectedDate: _selectedDate,
                onDateSelected: (date) {
                  setState(() => _selectedDate = date);
                },
                onVisibleMonthChanged: (month) {
                  setState(() => _visibleMonth = month);
                },
              ),
              const SizedBox(height: 12),
              Text(
                widget.formatter.formatDate(_selectedDate),
                key: const Key('gregorian-date-selection-summary'),
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: AppFontWeights.bold,
                ),
              ),
              TextButton(
                key: const Key('gregorian-date-today'),
                onPressed: () {
                  final today = DateUtils.dateOnly(widget.clock());
                  if (!today.isBefore(widget.firstDate) &&
                      !today.isAfter(widget.lastDate)) {
                    setState(() {
                      _selectedDate = today;
                      _visibleMonth = DateTime(today.year, today.month);
                    });
                  }
                },
                child: const Text('امروز'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.onClear != null)
          TextButton(
            onPressed: () {
              widget.onClear!.call();
              Navigator.of(context).pop();
            },
            child: const Text('پاک‌کردن'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelText),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selectedDate),
          child: Text(widget.confirmText),
        ),
      ],
    );
  }
}
