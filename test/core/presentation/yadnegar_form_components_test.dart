import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/yadnegar_form_components.dart';
import 'package:yadnegar/theme/app_theme.dart';

void main() {
  testWidgets('form header uses the shared brand surface and exposes title',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: YadNegarTheme.light(),
        home: Scaffold(
          body: YadNegarFormHeader(
            title: 'افزودن پیگیری',
            subtitle: 'پیگیری سفارش',
            onClose: () {},
          ),
        ),
      ),
    );

    expect(find.text('افزودن پیگیری'), findsOneWidget);
    expect(find.text('پیگیری سفارش'), findsOneWidget);
    expect(find.byTooltip('بستن'), findsOneWidget);
    final material = tester.widget<Material>(
      find.byKey(const Key('yadnegar-form-header-surface')),
    );
    expect(material.color, YadNegarBrandColors.primary);
  });
}
