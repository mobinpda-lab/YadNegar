import 'package:flutter/material.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/presentation/taxonomy_management_screen.dart';

class TimelineToolsHub extends StatelessWidget {
  const TimelineToolsHub({
    super.key,
    required this.manageTaxonomy,
    required this.legacyTimeline,
  });

  final ManageTaxonomy manageTaxonomy;
  final Widget legacyTimeline;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('ابزارها و تنظیمات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
