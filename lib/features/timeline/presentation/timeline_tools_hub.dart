import 'package:flutter/material.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_time_picker.dart';
import 'package:yadnegar/core/presentation/timeline_temporal_preferences.dart';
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
  });

  final ManageTaxonomy manageTaxonomy;
  final ManageProjects manageProjects;
  final Widget legacyTimeline;
  final ThemeModePreference themePreference;

  @override
  Widget build(BuildContext context) {
    final temporalPreferences = TimelineTemporalPreferencesScope.maybeOf(context);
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
          if (temporalPreferences != null) ...[
            const ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              leading: Icon(Icons.calendar_month_outlined),
              title: Text('تقویم و یادآورها'),
              subtitle: Text('تنظیم شروع هفته و زمان اجرای یادآورهای بدون ساعت'),
            ),
            AnimatedBuilder(
              animation: temporalPreferences,
              builder: (context, _) {
                final time = temporalPreferences.dateOnlyReminderExecutionTime;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<int>(
                        key: const Key('week-start-preference'),
                        value: temporalPreferences.weekStartWeekday,
                        decoration: const InputDecoration(
                          labelText: 'روز آغاز هفته',
                        ),
                        items: const [
                          DropdownMenuItem(value: DateTime.saturday, child: Text('شنبه')),
                          DropdownMenuItem(value: DateTime.sunday, child: Text('یکشنبه')),
                          DropdownMenuItem(value: DateTime.monday, child: Text('دوشنبه')),
                          DropdownMenuItem(value: DateTime.tuesday, child: Text('سه‌شنبه')),
                          DropdownMenuItem(value: DateTime.wednesday, child: Text('چهارشنبه')),
                          DropdownMenuItem(value: DateTime.thursday, child: Text('پنجشنبه')),
                          DropdownMenuItem(value: DateTime.friday, child: Text('جمعه')),
                        ],
                        onChanged: (value) async {
                          if (value != null) {
                            await temporalPreferences.setWeekStartWeekday(value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              time == null
                                  ? 'زمان اجرای یادآور بدون ساعت: تنظیم نشده'
                                  : 'زمان اجرای یادآور بدون ساعت: ${const PersianDateTimeFormatter().formatTimeParts(time.hour, time.minute)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          TextButton(
                            key: const Key('date-only-reminder-time-setting'),
                            onPressed: () async {
                              final selected = await showYadNegarPersianTimePicker(
                                context: context,
                                initialTime: time ?? const TimeOfDay(hour: 9, minute: 0),
                              );
                              if (selected != null) {
                                await temporalPreferences
                                    .setDateOnlyReminderExecutionTime(selected);
                              }
                            },
                            child: Text(time == null ? 'انتخاب زمان' : 'تغییر'),
                          ),
                        ],
                      ),
                      if (time != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            key: const Key('clear-date-only-reminder-time-setting'),
                            onPressed: () async => temporalPreferences
                                .setDateOnlyReminderExecutionTime(null),
                            child: const Text('حذف زمان پیش‌فرض'),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const Divider(height: 1),
          ],

          ListTile(
            key: const Key('taxonomy-management-entry'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            leading: const Icon(Icons.sell_outlined),
            title: const Text('دسته‌بندی‌ها و تگ‌ها'),
            subtitle: const Text('افزودن، ویرایش و حذف دسته‌بندی‌ها و تگ‌ها'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => TaxonomyManagementScreen(manageTaxonomy: manageTaxonomy),
              ),
            ),
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            key: const Key('tools-hub-project-management'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
