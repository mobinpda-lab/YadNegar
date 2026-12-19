import 'package:flutter/material.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/theme/app_theme.dart';

class TrackedSubjectPriorityBadge extends StatelessWidget {
  const TrackedSubjectPriorityBadge({
    super.key,
    required this.priority,
  });

  final TrackedSubjectPriority priority;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context)
            .extension<YadNegarPriorityColors>()
            ?.colorFor(priority.name) ??
        Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      key: Key('tracked-subject-priority-${priority.name}'),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.42)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          '${priority.label} • ${priority.persianLabel}',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}
