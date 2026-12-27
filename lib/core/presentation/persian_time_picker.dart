import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';

/// Arvin-inspired Persian 24-hour clock picker for YadNegar.
///
/// The result is a [TimeOfDay]; YadNegar keeps its own date and reminder models.
Future<TimeOfDay?> showYadNegarPersianTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  PersianDateTimeFormatter formatter = const PersianDateTimeFormatter(),
  String helpText = 'انتخاب ساعت ۲۴ ساعته',
  VoidCallback? onWithoutTime,
}) {
  return showDialog<TimeOfDay>(
    context: context,
    builder: (dialogContext) => Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQuery.of(dialogContext).copyWith(
          alwaysUse24HourFormat: true,
        ),
        child: _UniversalArvinTimePickerDialog(
          initialTime: initialTime,
          title: helpText,
          formatter: formatter,
          onWithoutTime: onWithoutTime,
        ),
      ),
    ),
  );
}

class _UniversalArvinTimePickerDialog extends StatefulWidget {
  const _UniversalArvinTimePickerDialog({
    required this.initialTime,
    required this.title,
    required this.formatter,
    this.onWithoutTime,
  });

  final TimeOfDay initialTime;
  final String title;
  final PersianDateTimeFormatter formatter;
  final VoidCallback? onWithoutTime;

  @override
  State<_UniversalArvinTimePickerDialog> createState() =>
      _UniversalArvinTimePickerDialogState();
}

class _UniversalArvinTimePickerDialogState
    extends State<_UniversalArvinTimePickerDialog> {
  late int _hour;
  late int _minute;
  bool _choosingMinute = false;
  bool _manualEntry = false;
  bool _manualValid = true;
  late final TextEditingController _manualController;

  @override
  void initState() {
    super.initState();
    _hour = widget.initialTime.hour;
    _minute = widget.initialTime.minute;
    _manualController = TextEditingController(text: _clockText);
  }

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  String get _clockText =>
      '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}';

  String get _persianClockText => widget.formatter.persianDigits(_clockText);

  int? _readDigits(String value) {
    final normalized = value
        .replaceAll('۰', '0')
        .replaceAll('۱', '1')
        .replaceAll('۲', '2')
        .replaceAll('۳', '3')
        .replaceAll('۴', '4')
        .replaceAll('۵', '5')
        .replaceAll('۶', '6')
        .replaceAll('۷', '7')
        .replaceAll('۸', '8')
        .replaceAll('۹', '9')
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9');
    return int.tryParse(normalized);
  }

  void _selectHour(int value) {
    setState(() {
      _hour = value;
      _choosingMinute = true;
      _manualController.text = _clockText;
    });
  }

  void _selectMinute(int value) {
    setState(() {
      _minute = value;
      _manualController.text = _clockText;
    });
  }

  void _applyManualEntry() {
    final pieces = _manualController.text.trim().split(':');
    final hour = pieces.length == 2 ? _readDigits(pieces[0].trim()) : null;
    final minute = pieces.length == 2 ? _readDigits(pieces[1].trim()) : null;
    final valid = hour != null &&
        minute != null &&
        hour >= 0 &&
        hour <= 23 &&
        minute >= 0 &&
        minute <= 59;
    setState(() {
      _manualValid = valid;
      if (valid) {
        _hour = hour;
        _minute = minute;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const ValueKey('universal-time-picker-dialog'),
      backgroundColor: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YadNegarRadii.sheet)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 360,
          // Keep the dialog inside the usable viewport on short screens and
          // landscape layouts; the scroll view handles content beyond this.
          maxHeight: (MediaQuery.sizeOf(context).height - 48)
              .clamp(240.0, 690.0)
              .toDouble(),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  widget.title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 17,
                    fontWeight: AppFontWeights.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius:
                      BorderRadius.circular(YadNegarRadii.featuredControl),
                ),
                child: Semantics(
                  key: const ValueKey('universal-time-selected-value'),
                  label: _persianClockText,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    textDirection: TextDirection.ltr,
                    children: [
                      _digitalSegment(
                          context,
                          widget.formatter
                              .persianDigits(_hour.toString().padLeft(2, '0')),
                          segmentKey: 'universal-time-hour-value',
                          selected: !_choosingMinute && !_manualEntry,
                          onTap: () => setState(() {
                                _choosingMinute = false;
                                _manualEntry = false;
                              })),
                      const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3),
                          child: Text(':',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: AppFontWeights.bold))),
                      _digitalSegment(
                          context,
                          widget.formatter.persianDigits(
                              _minute.toString().padLeft(2, '0')),
                          segmentKey: 'universal-time-minute-value',
                          selected: _choosingMinute && !_manualEntry,
                          onTap: () => setState(() {
                                _choosingMinute = true;
                                _manualEntry = false;
                              })),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _stageButton(context, 'ساعت', !_choosingMinute, () {
                    setState(() {
                      _choosingMinute = false;
                      _manualEntry = false;
                    });
                  }),
                  const SizedBox(width: 8),
                  _stageButton(context, 'دقیقه', _choosingMinute, () {
                    setState(() {
                      _choosingMinute = true;
                      _manualEntry = false;
                    });
                  }),
                ],
              ),
              const SizedBox(height: 8),
              if (_manualEntry)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  child: TextField(
                    key: const ValueKey('universal-time-manual-input'),
                    controller: _manualController,
                    autofocus: true,
                    keyboardType: TextInputType.datetime,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: 'ساعت دقیق (۲۴ ساعته)',
                      hintText: '۱۴:۳۷',
                      helperText: 'ساعت و دقیقه را با : جدا کنید',
                      errorText: _manualValid
                          ? null
                          : 'ساعت معتبر وارد کنید؛ نمونه: ۱۴:۳۷',
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(YadNegarRadii.input),
                      ),
                    ),
                    onChanged: (_) => _applyManualEntry(),
                  ),
                )
              else
                _ClockFace(
                  formatter: widget.formatter,
                  size: (MediaQuery.sizeOf(context).height * 0.32)
                      .clamp(160.0, 240.0)
                      .toDouble(),
                  choosingMinute: _choosingMinute,
                  hour: _hour,
                  minute: _minute,
                  onHourSelected: _selectHour,
                  onMinuteSelected: _selectMinute,
                ),
              Align(
                alignment: Alignment.center,
                child: TextButton.icon(
                  key: const ValueKey('universal-time-manual-toggle'),
                  onPressed: () {
                    setState(() {
                      _manualEntry = !_manualEntry;
                      _manualController.text = _clockText;
                    });
                  },
                  icon: Icon(_manualEntry ? Icons.schedule : Icons.keyboard),
                  label: Text(_manualEntry ? 'صفحه ساعت' : 'ورود ساعت دقیق'),
                ),
              ),
              if (widget.onWithoutTime != null) ...[
                const SizedBox(height: 4),
                TextButton(
                  key: const ValueKey('universal-time-without-time'),
                  onPressed: () {
                    widget.onWithoutTime!.call();
                    Navigator.of(context).pop();
                  },
                  child: const Text('بدون ساعت'),
                ),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('universal-time-save'),
                      onPressed: _manualEntry && !_manualValid
                          ? null
                          : () => Navigator.of(context).pop(
                                TimeOfDay(hour: _hour, minute: _minute),
                              ),
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('تأیید'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('universal-time-cancel'),
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor:
                            Theme.of(context).colorScheme.onSurface,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('لغو'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _digitalSegment(BuildContext context, String value,
      {required String segmentKey,
      required bool selected,
      required VoidCallback onTap}) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: ValueKey(segmentKey),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
          child: Container(
            decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(
                        color: selected ? Colors.white : Colors.transparent,
                        width: 3))),
            child: Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: AppFontWeights.bold,
                    fontFeatures: [FontFeature.tabularFigures()])),
          ),
        ),
      ),
    );
  }

  Widget _stageButton(BuildContext context, String label, bool selected,
      VoidCallback onPressed) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onPressed(),
      selectedColor: Theme.of(context).colorScheme.secondaryContainer,
      labelStyle: TextStyle(
        color: selected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurfaceVariant,
        fontWeight: AppFontWeights.semiBold,
      ),
      side: BorderSide(
        color: selected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }
}

class _ClockFace extends StatelessWidget {
  const _ClockFace({
    required this.formatter,
    required this.size,
    required this.choosingMinute,
    required this.hour,
    required this.minute,
    required this.onHourSelected,
    required this.onMinuteSelected,
  });

  final PersianDateTimeFormatter formatter;
  final double size;
  final bool choosingMinute;
  final int hour;
  final int minute;
  final ValueChanged<int> onHourSelected;
  final ValueChanged<int> onMinuteSelected;

  @override
  Widget build(BuildContext context) {
    final center = size / 2;
    final values = choosingMinute
        ? List<int>.generate(12, (index) => index * 5)
        : List<int>.generate(12, (index) => index == 0 ? 12 : index);
    final outerRadius = math.min(94.0, center - 22.0);
    final innerRadius = math.min(64.0, outerRadius * 0.68);
    final selectedAngle = choosingMinute
        ? (minute * 2 * math.pi / 60) - math.pi / 2
        : ((hour % 12) * 2 * math.pi / 12) - math.pi / 2;
    final selectedRadius = choosingMinute
        ? outerRadius
        : (hour == 0 || hour > 12 ? innerRadius : outerRadius);
    final children = <Widget>[
      Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(
            key: const ValueKey('universal-time-clock-hand'),
            painter: _ClockHandPainter(
              angle: selectedAngle,
              length: selectedRadius,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ),
      Positioned(
        left: center - 2,
        top: center - 2,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            shape: BoxShape.circle,
          ),
          child: SizedBox(width: 4, height: 4),
        ),
      ),
    ];

    for (var index = 0; index < values.length; index++) {
      final value = values[index];
      final angle = (index * 2 * math.pi / 12) - math.pi / 2;
      final isSelected = choosingMinute ? minute == value : hour == value;
      final x = center + outerRadius * math.cos(angle);
      final y = center + outerRadius * math.sin(angle);
      final labelValue = formatter.persianDigits(
        choosingMinute ? value.toString().padLeft(2, '0') : value.toString(),
      );
      children.add(
        Positioned(
          left: x - 19,
          top: y - 19,
          child: Semantics(
            button: true,
            selected: isSelected,
            label: choosingMinute
                ? 'دقیقه ${value.toString().padLeft(2, '0')}'
                : 'ساعت $labelValue',
            child: InkWell(
              key: ValueKey(choosingMinute
                  ? 'universal-time-minute-$value'
                  : 'universal-time-hour-outer-$value'),
              customBorder: const CircleBorder(),
              onTap: () {
                if (choosingMinute) {
                  onMinuteSelected(value);
                } else {
                  onHourSelected(value);
                }
              },
              child: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  labelValue,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: isSelected
                        ? AppFontWeights.bold
                        : AppFontWeights.medium,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (!choosingMinute) {
      final innerValues =
          List<int>.generate(12, (index) => index == 0 ? 0 : index + 12);
      for (var index = 0; index < innerValues.length; index++) {
        final value = innerValues[index];
        final angle = (index * 2 * math.pi / 12) - math.pi / 2;
        final x = center + innerRadius * math.cos(angle);
        final y = center + innerRadius * math.sin(angle);
        final isSelected = hour == value;
        final display = formatter.persianDigits(
          value.toString().padLeft(2, '0'),
        );
        children.add(
          Positioned(
            left: x - 15,
            top: y - 15,
            child: Semantics(
              button: true,
              selected: isSelected,
              label: 'ساعت $display',
              child: InkWell(
                key: ValueKey('universal-time-hour-inner-$display'),
                customBorder: const CircleBorder(),
                onTap: () => onHourSelected(value),
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    display,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Theme.of(context).colorScheme.primary,
                      fontWeight: AppFontWeights.semiBold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          shape: BoxShape.circle,
        ),
        child: Stack(children: children),
      ),
    );
  }
}

class _ClockHandPainter extends CustomPainter {
  const _ClockHandPainter({
    required this.angle,
    required this.length,
    required this.color,
  });

  final double angle;
  final double length;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final end = center + Offset(math.cos(angle), math.sin(angle)) * length;
    final handPaint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, end, handPaint);
    canvas.drawCircle(end, 3.5, Paint()..color = color);
    canvas.drawCircle(
      center,
      4.0,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _ClockHandPainter oldDelegate) =>
      oldDelegate.angle != angle ||
      oldDelegate.length != length ||
      oldDelegate.color != color;
}
