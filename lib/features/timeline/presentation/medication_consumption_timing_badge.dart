import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_duration_formatter.dart';
import 'package:yadnegar/features/timeline/domain/medication_consumption_timing.dart';
import 'package:yadnegar/theme/app_theme.dart';

class MedicationConsumptionTimingBadge extends StatelessWidget {
  const MedicationConsumptionTimingBadge({
    super.key,
    required this.recordId,
    required this.scheduledAt,
    required this.actualTakenAt,
    required this.durationFormatter,
  });

  final String recordId;
  final DateTime? scheduledAt;
  final DateTime actualTakenAt;
  final PersianDurationFormatter durationFormatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Keep the shared semantic extension when supplied by YadNegarTheme,
    // but remain safe in host/test MaterialApp themes that omit extensions.
    final semanticColors =
        theme.extension<YadNegarSemanticColors>() ??
        (theme.brightness == Brightness.dark
            ? YadNegarSemanticColors.dark
            : YadNegarSemanticColors.light);
    final timing = classifyMedicationConsumptionTiming(
      scheduledAt: scheduledAt,
      actualTakenAt: actualTakenAt,
    );
    final difference = scheduledAt == null
        ? null
        : medicationConsumptionTimingDifference(
            scheduledAt: scheduledAt!,
            actualTakenAt: actualTakenAt,
          );

    late final String label;
    late final Color iconColor;
    late final Color labelColor;
    late final Color? backgroundColor;
    late final Color? borderColor;
    late final IconData icon;
    switch (timing) {
      case MedicationConsumptionTiming.unknown:
        label = 'وضعیت زمان‌بندی نامشخص';
        iconColor = theme.colorScheme.onSurfaceVariant;
        labelColor = theme.colorScheme.onSurfaceVariant;
        backgroundColor = null;
        borderColor = null;
        icon = Icons.help_outline_rounded;
        break;
      case MedicationConsumptionTiming.early:
        label = 'زودتر از موعد • ${durationFormatter.format(difference!)}';
        // Early medication consumption has its own canary-yellow identity.
        // Keep it independent from generic warning semantics so unrelated
        // warning surfaces retain their existing palette.
        final isLight = theme.brightness == Brightness.light;
        iconColor = isLight
            ? const Color(0xFF8C7600)
            : const Color(0xFFFFE34D);
        labelColor = isLight
            ? const Color(0xFF514700)
            : const Color(0xFFFFF2A6);
        backgroundColor = isLight
            ? const Color(0xFFFFF7A8)
            : const Color(0xFF403A12);
        borderColor = isLight
            ? const Color(0xFF9B8300)
            : const Color(0xFFA58F28);
        icon = Icons.schedule_rounded;
        break;
      case MedicationConsumptionTiming.onTime:
        label = 'به‌موقع';
        iconColor = semanticColors.successIcon;
        labelColor = semanticColors.successForeground;
        backgroundColor = semanticColors.successBackground;
        borderColor = semanticColors.successBorder;
        icon = Icons.check_circle_outline_rounded;
        break;
      case MedicationConsumptionTiming.late:
        label = 'دیرتر از موعد • ${durationFormatter.format(difference!)}';
        iconColor = semanticColors.dangerIcon;
        labelColor = semanticColors.dangerForeground;
        backgroundColor = semanticColors.dangerBackground;
        borderColor = semanticColors.dangerBorder;
        icon = Icons.error_outline_rounded;
        break;
    }

    return Semantics(
      label: label,
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: DecoratedBox(
          key: Key('tracked-subject-medication-timing-pill-$recordId'),
          decoration: BoxDecoration(
            color: backgroundColor,
            border: borderColor == null ? null : Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: iconColor, semanticLabel: ''),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    key: Key('tracked-subject-medication-timing-$recordId'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: labelColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
