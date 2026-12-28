import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/yadnegar_grouped_action_list.dart';

void main() {
  testWidgets('empty action label morphs into its value and clear restores it',
      (tester) async {
    String? value;
    var customPickerOpens = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: YadNegarGroupedActionList(
                  groups: [
                    YadNegarActionGroup(
                      key: const ValueKey('schedule-group'),
                      title: 'زمان‌بندی',
                      icon: Icons.schedule_outlined,
                      rows: [
                        YadNegarActionRow<String>(
                          id: 'next-action',
                          title: 'اقدام بعدی',
                          icon: Icons.flag_outlined,
                          emptyLabel: 'افزودن اقدام بعدی',
                          value: value,
                          valueKey: const ValueKey('next-action-value'),
                          presets: const [
                            YadNegarActionPreset(
                              id: 'tomorrow',
                              label: 'فردا',
                              value: '۱۴۰۵/۱۰/۰۸',
                            ),
                          ],
                          onPresetSelected: (selected) =>
                              setState(() => value = selected),
                          onCustomSelected: () => customPickerOpens++,
                          onClear: value == null
                              ? null
                              : () => setState(() => value = null),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('زمان‌بندی'), findsOneWidget);
    expect(find.text('افزودن اقدام بعدی'), findsOneWidget);
    expect(find.text('اقدام بعدی'), findsNothing);
    expect(find.byKey(const ValueKey('next-action-clear')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('next-action-menu')));
    await tester.pumpAndSettle();
    expect(find.text('پیشنهادهای سریع'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('next-action-preset-tomorrow')));
    await tester.pumpAndSettle();

    expect(value, '۱۴۰۵/۱۰/۰۸');
    expect(find.text('افزودن اقدام بعدی'), findsNothing);
    expect(find.text('۱۴۰۵/۱۰/۰۸'), findsOneWidget);
    expect(find.byKey(const ValueKey('next-action-clear')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('next-action-clear')));
    await tester.pumpAndSettle();
    expect(value, isNull);
    expect(find.text('افزودن اقدام بعدی'), findsOneWidget);
    expect(find.byKey(const ValueKey('next-action-clear')), findsNothing);
    expect(customPickerOpens, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('custom picker is available even when no quick presets apply',
      (tester) async {
    var customPickerOpens = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: YadNegarGroupedActionList(
              groups: [
                YadNegarActionGroup(
                  title: 'یادآورها',
                  icon: Icons.notifications_outlined,
                  rows: [
                    YadNegarActionRow<DateTime>(
                      id: 'reminder',
                      title: 'یادآور',
                      icon: Icons.notifications_outlined,
                      emptyLabel: 'افزودن یادآور',
                      value: null,
                      presets: const [],
                      onPresetSelected: (_) {},
                      onCustomSelected: () => customPickerOpens++,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('reminder-menu')));
    await tester.pumpAndSettle();
    expect(find.text('پیشنهادهای سریع'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('reminder-custom-picker')));
    await tester.pumpAndSettle();

    expect(customPickerOpens, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'long Persian values remain safe on a 320dp dark surface',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(8),
                child: YadNegarGroupedActionList(
                  groups: [
                    YadNegarActionGroup(
                      title: 'اطلاعات و زمان‌بندی موضوع',
                      icon: Icons.schedule_outlined,
                      rows: [
                        YadNegarActionRow<String>(
                          id: 'long-value',
                          title: 'اقدام بعدی',
                          icon: Icons.event_outlined,
                          emptyLabel: 'افزودن تاریخ و ساعت اقدام بعدی',
                          value:
                              'چهارشنبه ۳۰ دی ۱۴۰۵، ساعت ۱۹:۴۵؛ محل جلسه و توضیحات تکمیلی',
                          subtitle: 'جزئیات تکمیلی طولانی برای آزمون چینش',
                          presets: const [],
                          onPresetSelected: (_) {},
                          onCustomSelected: () {},
                          onClear: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('long-value-row')), findsOneWidget);
      expect(find.byKey(const ValueKey('long-value-clear')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('loading saving read-only and error states are explicit',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: YadNegarGroupedActionList(
              groups: [
                YadNegarActionGroup(
                  title: 'وضعیت‌ها',
                  icon: Icons.tune_outlined,
                  rows: [
                    YadNegarActionRow<String>(
                      id: 'loading',
                      title: 'دسته‌بندی',
                      icon: Icons.category_outlined,
                      emptyLabel: 'در حال بارگذاری دسته‌بندی',
                      value: 'کاری',
                      presets: const [],
                      onPresetSelected: (_) {},
                      onCustomSelected: () {},
                      onClear: () {},
                      loading: true,
                    ),
                    YadNegarActionRow<String>(
                      id: 'readonly',
                      title: 'شناسه',
                      icon: Icons.lock_outline,
                      emptyLabel: 'شناسه',
                      value: 'ثبت‌شده',
                      presets: const [],
                      onPresetSelected: (_) {},
                      onCustomSelected: () {},
                      onClear: () {},
                      readOnly: true,
                    ),
                    YadNegarActionRow<String>(
                      id: 'error',
                      title: 'پروژه',
                      icon: Icons.folder_outlined,
                      emptyLabel: 'افزودن پروژه',
                      value: null,
                      presets: const [],
                      onPresetSelected: (_) {},
                      onCustomSelected: () {},
                      errorText: 'انتخاب پروژه انجام نشد',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byKey(const ValueKey('loading-clear')), findsNothing);
    expect(find.byKey(const ValueKey('readonly-clear')), findsNothing);
    expect(find.text('انتخاب پروژه انجام نشد'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preset-only rows do not expose an empty custom action',
      (tester) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: YadNegarGroupedActionList(
              groups: [
                YadNegarActionGroup(
                  title: 'دسته‌بندی',
                  icon: Icons.category_outlined,
                  rows: [
                    YadNegarActionRow<String>(
                      id: 'category',
                      title: 'دسته‌بندی',
                      icon: Icons.category_outlined,
                      emptyLabel: 'انتخاب دسته‌بندی',
                      value: null,
                      presets: const [
                        YadNegarActionPreset(
                          id: 'work',
                          label: 'کاری',
                          value: 'work',
                        ),
                        YadNegarActionPreset(
                          id: 'personal',
                          label: 'شخصی',
                          value: 'personal',
                        ),
                      ],
                      onPresetSelected: (value) => selected = value,
                      includeCustomAction: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('category-menu')));
    await tester.pumpAndSettle();
    expect(find.text('کاری'), findsOneWidget);
    expect(find.text('شخصی'), findsOneWidget);
    expect(find.byKey(const ValueKey('category-custom-picker')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('category-preset-work')));
    await tester.pumpAndSettle();
    expect(selected, 'work');
    expect(tester.takeException(), isNull);
  });

  testWidgets('RTL action icon stays on the right and clear action on the left',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: YadNegarGroupedActionList(
              groups: [
                YadNegarActionGroup(
                  title: 'زمان‌بندی',
                  icon: Icons.schedule_outlined,
                  rows: [
                    YadNegarActionRow<String>(
                      id: 'filled',
                      title: 'موعد',
                      icon: Icons.event_outlined,
                      emptyLabel: 'افزودن موعد',
                      value: 'فردا',
                      presets: const [],
                      onPresetSelected: (_) {},
                      onCustomSelected: () {},
                      onClear: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final iconRect = tester.getRect(find.byIcon(Icons.event_outlined));
    final clearRect =
        tester.getRect(find.byKey(const ValueKey('filled-clear')));
    expect(iconRect.center.dx, greaterThan(clearRect.center.dx));
    expect(tester.getSize(find.byKey(const ValueKey('filled-clear'))).height,
        greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });
}
