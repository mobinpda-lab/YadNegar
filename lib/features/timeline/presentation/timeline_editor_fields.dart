import 'package:flutter/material.dart';

import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

/// Shared visual section used by Full timeline editors.
class TimelineEditorSection extends StatelessWidget {
  const TimelineEditorSection({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedWidth = constraints.hasBoundedWidth;
        final titleWidget = Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: AppFontWeights.bold,
          ),
        );
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(YadNegarRadii.card),
          ),
          child: Column(
            crossAxisAlignment: hasBoundedWidth
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize:
                    hasBoundedWidth ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  Icon(icon, color: colors.primary, size: 20),
                  const SizedBox(width: 8),
                  if (hasBoundedWidth)
                    Expanded(child: titleWidget)
                  else
                    titleWidget,
                ],
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        );
      },
    );
  }
}

/// Consistent, RTL-friendly date/time controls for Full timeline forms.
class TimelineDateTimeFieldGroup extends StatelessWidget {
  const TimelineDateTimeFieldGroup({
    super.key,
    required this.title,
    required this.icon,
    required this.dateKey,
    required this.timeKey,
    required this.dateLabel,
    required this.dateValue,
    required this.timeLabel,
    required this.timeValue,
    required this.onPickDate,
    required this.onPickTime,
    this.summary,
    this.summaryKey,
    this.dateTimeValue,
    this.dateTimeKey,
    this.onPickDateTime,
    this.clearKey,
    this.onClear,
    this.clearLabel = 'پاک کردن',
  });

  final String title;
  final IconData icon;
  final Key dateKey;
  final Key timeKey;
  final String dateLabel;
  final String dateValue;
  final String timeLabel;
  final String timeValue;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final String? summary;
  final Key? summaryKey;
  final String? dateTimeValue;
  final Key? dateTimeKey;
  final VoidCallback? onPickDateTime;
  final Key? clearKey;
  final VoidCallback? onClear;
  final String clearLabel;

  Widget _field(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);
    return OutlinedButton.icon(
      key: key,
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        minimumSize: const Size(0, 56),
      ),
      icon: Icon(icon),
      label: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (onPickDateTime != null) {
      return TimelineEditorSection(
        title: title,
        icon: icon,
        child: SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: dateTimeKey ?? dateKey,
            onPressed: onPickDateTime,
            style: OutlinedButton.styleFrom(
              alignment: AlignmentDirectional.centerStart,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              minimumSize: const Size(0, 52),
            ),
            icon: const Icon(Icons.event_outlined),
            label: Semantics(
              key: summaryKey,
              label: dateTimeValue ?? '$dateValue - $timeValue',
              child: Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: dateLabel,
                      child: GestureDetector(
                        key: dateKey,
                        behavior: HitTestBehavior.opaque,
                        onTap: onPickDate,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            dateValue,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Text(' - '),
                  Flexible(
                    fit: FlexFit.loose,
                    child: Tooltip(
                      message: timeLabel,
                      child: GestureDetector(
                        key: timeKey,
                        behavior: HitTestBehavior.opaque,
                        onTap: onPickTime,
                        child: Text(
                          timeValue,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                        ),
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
    return TimelineEditorSection(
      title: title,
      icon: icon,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dateField = _field(
            context,
            key: dateKey,
            icon: Icons.calendar_month_outlined,
            label: dateLabel,
            value: dateValue,
            onPressed: onPickDate,
          );
          final timeField = _field(
            context,
            key: timeKey,
            icon: Icons.schedule_outlined,
            label: timeLabel,
            value: timeValue,
            onPressed: onPickTime,
          );
          final canUseRow =
              constraints.hasBoundedWidth && constraints.maxWidth >= 340;
          final fields = canUseRow
              ? Row(
                  children: [
                    Expanded(child: dateField),
                    const SizedBox(width: 8),
                    Expanded(child: timeField),
                  ],
                )
              : Column(
                  crossAxisAlignment: constraints.hasBoundedWidth
                      ? CrossAxisAlignment.stretch
                      : CrossAxisAlignment.start,
                  children: [
                    dateField,
                    const SizedBox(height: 8),
                    timeField,
                  ],
                );

          return Column(
            crossAxisAlignment: constraints.hasBoundedWidth
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            children: [
              if (summary != null) ...[
                Text(summary!, key: summaryKey),
                const SizedBox(height: 10),
              ],
              fields,
              if (clearKey != null && onClear != null) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: clearKey,
                    onPressed: onClear,
                    icon: const Icon(Icons.close),
                    label: Text(clearLabel),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Shared reminder controls used by both Full subject and follow-up editors.
/// Keeps reminder presentation consistent without merging reminder semantics
/// into next-action or medication planned-time values.
class TimelineReminderFieldGroup extends StatelessWidget {
  const TimelineReminderFieldGroup({
    super.key,
    required this.sectionKey,
    required this.valueKey,
    required this.pickKey,
    required this.clearKey,
    required this.value,
    required this.emptyLabel,
    required this.pickLabel,
    required this.changeLabel,
    required this.onPick,
    this.onClear,
    this.recurrenceControl,
  });

  final Key sectionKey;
  final Key valueKey;
  final Key pickKey;
  final Key clearKey;
  final String? value;
  final String emptyLabel;
  final String pickLabel;
  final String changeLabel;
  final VoidCallback onPick;
  final VoidCallback? onClear;
  final Widget? recurrenceControl;

  @override
  Widget build(BuildContext context) {
    return TimelineEditorSection(
      key: sectionKey,
      title: 'یادآور',
      icon: Icons.notifications_active_outlined,
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: constraints.hasBoundedWidth
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.start,
          children: [
            Text(
              value ?? emptyLabel,
              key: valueKey,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: pickKey,
                  onPressed: onPick,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(value == null ? pickLabel : changeLabel),
                ),
                if (value != null && onClear != null)
                  TextButton.icon(
                    key: clearKey,
                    onPressed: onClear,
                    icon: const Icon(Icons.notifications_off_outlined),
                    label: const Text('پاک کردن'),
                  ),
              ],
            ),
            if (recurrenceControl != null) ...[
              const SizedBox(height: 10),
              recurrenceControl!,
            ],
          ],
        ),
      ),
    );
  }
}
