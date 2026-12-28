import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/calendar_system_preference.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';
import 'package:yadnegar/features/timeline/application/manage_projects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/presentation/project_management_sheet.dart';
import 'package:yadnegar/features/timeline/presentation/taxonomy_management_screen.dart';
import 'package:yadnegar/theme/theme_mode_preference.dart';

class TimelineToolsHub extends StatelessWidget {
  const TimelineToolsHub({
    super.key,
    required this.manageTaxonomy,
    required this.manageProjects,
    required this.legacyTimeline,
    required this.themePreference,
    required this.dateOnlyReminderTimePreference,
    required this.calendarWeekStartPreference,
    this.calendarSystemPreference,
  });

  final ManageTaxonomy manageTaxonomy;
  final ManageProjects manageProjects;
  final Widget legacyTimeline;
  final ThemeModePreference themePreference;
  final DateOnlyReminderTimePreference dateOnlyReminderTimePreference;
  final CalendarWeekStartPreference calendarWeekStartPreference;
  final CalendarSystemPreference? calendarSystemPreference;

  @override
  Widget build(BuildContext context) {
    final formatter = const PersianDateTimeFormatter();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('ابزارها و تنظیمات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            leading: Icon(Icons.palette_outlined),
            title: Text('نمایش برنامه'),
            subtitle: Text('انتخاب حالت روشن، تاریک یا هماهنگ با دستگاه'),
          ),
          AnimatedBuilder(
            animation: themePreference,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: SegmentedButton<ThemeMode>(
                key: const Key('theme-mode-preference'),
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.settings_suggest_outlined),
                    label: Text('دستگاه'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined),
                    label: Text('روشن'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined),
                    label: Text('تاریک'),
                  ),
                ],
                selected: {themePreference.themeMode},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    themePreference.setThemeMode(selection.first);
                  }
                },
              ),
            ),
          ),
          const Divider(height: 1),
          const ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            leading: Icon(Icons.notifications_active_outlined),
            title: Text('زمان یادآورهای بدون ساعت'),
            subtitle: Text(
              'برای یادآوری‌هایی که فقط تاریخ دارند، ساعت اجرای اعلان را جداگانه تعیین کنید.',
            ),
          ),
          AnimatedBuilder(
            animation: dateOnlyReminderTimePreference,
            builder: (context, _) {
              final time = dateOnlyReminderTimePreference.time;
              final label = time == null
                  ? 'تنظیم نشده'
                  : const PersianDateTimeFormatter().formatMinuteOfDay(
                      time.hour * 60 + time.minute,
                    );
              return Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        time == null
                            ? 'تا زمان تعیین ساعت، یادآورهای بدون ساعت زمان‌بندی نمی‌شوند.'
                            : 'اعلان تاریخ‌محور در ساعت $label اجرا می‌شود.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    TextButton(
                      key: const Key('date-only-reminder-time-setting'),
                      onPressed: () async {
                        final selected = await showYadNegarPersianTimePicker(
                          context: context,
                          initialTime:
                              time ?? const TimeOfDay(hour: 9, minute: 0),
                          helpText: 'ساعت اجرای یادآورهای بدون ساعت',
                        );
                        if (selected != null) {
                          await dateOnlyReminderTimePreference
                              .setTime(selected);
                        }
                      },
                      child: Text(time == null ? 'تعیین ساعت' : 'تغییر ساعت'),
                    ),
                    if (time != null)
                      IconButton(
                        tooltip: 'پاک‌کردن ساعت',
                        onPressed: dateOnlyReminderTimePreference.clear,
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
              );
            },
          ),
          const Divider(height: 1),
          const ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            leading: Icon(Icons.calendar_view_week_outlined),
            title: Text('روز آغاز هفته'),
            subtitle:
                Text('چیدمان تقویم و میانبرهای «آخر هفته» و «هفته آینده»'),
          ),
          AnimatedBuilder(
            animation: calendarWeekStartPreference,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: SegmentedButton<int>(
                key: const Key('calendar-week-start-preference'),
                segments: [
                  ButtonSegment(
                    value: DateTime.saturday,
                    label: Text(formatter.weekdayName(DateTime.saturday)),
                  ),
                  ButtonSegment(
                    value: DateTime.sunday,
                    label: Text(formatter.weekdayName(DateTime.sunday)),
                  ),
                  ButtonSegment(
                    value: DateTime.monday,
                    label: Text(formatter.weekdayName(DateTime.monday)),
                  ),
                ],
                selected: {calendarWeekStartPreference.firstWeekday},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    calendarWeekStartPreference
                        .setFirstWeekday(selection.first);
                  }
                },
              ),
            ),
          ),
          if (calendarSystemPreference != null) ...[
            const Divider(height: 1),
            const ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              leading: Icon(Icons.calendar_month_outlined),
              title: Text('نوع تقویم'),
              subtitle: Text(
                'پیش‌فرض دستگاه در صورت پشتیبانی؛ در غیر این صورت جلالی.',
              ),
            ),
            AnimatedBuilder(
              animation: calendarSystemPreference!,
              builder: (context, _) => Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SegmentedButton<YadNegarCalendarSystem>(
                      key: const Key('calendar-system-preference'),
                      segments: const [
                        ButtonSegment(
                          value: YadNegarCalendarSystem.system,
                          label: Text('دستگاه'),
                        ),
                        ButtonSegment(
                          value: YadNegarCalendarSystem.jalali,
                          label: Text('شمسی'),
                        ),
                        ButtonSegment(
                          value: YadNegarCalendarSystem.gregorian,
                          label: Text('میلادی'),
                        ),
                      ],
                      selected: {calendarSystemPreference!.selection},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          calendarSystemPreference!
                              .setSelection(selection.first);
                        }
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      calendarSystemPreference!.effectiveCalendar ==
                              YadNegarEffectiveCalendar.gregorian
                          ? 'تقویم فعال: میلادی'
                          : 'تقویم فعال: هجری شمسی',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const Divider(height: 1),
          ListTile(
            key: const Key('taxonomy-management-entry'),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            leading: const Icon(Icons.sell_outlined),
            title: const Text('دسته‌بندی‌ها و تگ‌ها'),
            subtitle: const Text('افزودن، ویرایش و حذف دسته‌بندی‌ها و تگ‌ها'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) =>
                    TaxonomyManagementScreen(manageTaxonomy: manageTaxonomy),
              ),
            ),
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            key: const Key('tools-hub-project-management'),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            leading: const Icon(Icons.folder_copy_outlined),
            title: const Text('مدیریت پروژه‌ها'),
            subtitle: const Text('ساخت، ویرایش و مدیریت پروژه‌ها'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => ProjectManagementSheet.open(
              context,
              manageProjects: manageProjects,
            ),
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            leading: const Icon(Icons.tune),
            title: const Text('ابزارهای خط زمانی'),
            subtitle: const Text('فیلترها و ابزارهای قدیمی یادنگار'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => legacyTimeline),
            ),
          ),
        ],
      ),
    );
  }
}
