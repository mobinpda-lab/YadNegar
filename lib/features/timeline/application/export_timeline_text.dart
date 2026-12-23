import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';

class ExportTimelineText {
  const ExportTimelineText();

  String export(Iterable<TimelineItem> items) {
    final visibleItems = items.toList(growable: false);
    if (visibleItems.isEmpty) {
      return '';
    }

    final sections = visibleItems.map(_formatItem).join('\n\n---\n\n');
    return 'یادنگار — خروجی Timeline\n\n$sections';
  }

  String _formatItem(TimelineItem item) {
    final timeLabel = item.occurredAt == null ? 'زمان ثبت' : 'زمان رخداد';
    return <String>[
      'نوع: ${_typeLabel(item.type)}',
      '$timeLabel: ${_formatDateTime(item.timelineAt, hasTime: item.timelineAtHasTime)}',
      'متن: ${item.text}',
    ].join('\n');
  }

  String _formatDateTime(DateTime value, {required bool hasTime}) {
    final formatter = const PersianDateTimeFormatter();
    return hasTime ? formatter.formatFullDateTime(value) : formatter.formatDate(value);
  }

  String _typeLabel(TimelineItemType type) {
    return switch (type) {
      TimelineItemType.note => 'یادداشت',
      TimelineItemType.event => 'رویداد',
      TimelineItemType.call => 'تماس',
      TimelineItemType.idea => 'ایده',
      TimelineItemType.activity => 'فعالیت',
    };
  }
}
