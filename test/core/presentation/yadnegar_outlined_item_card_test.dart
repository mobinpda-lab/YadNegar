import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_item_card.dart';
import 'package:yadnegar/theme/app_theme.dart';

void main() {
  testWidgets('uses a shared floating surface in light and dark themes',
      (tester) async {
    for (final theme in [YadNegarTheme.light(), YadNegarTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Theme(
            data: theme,
            child: const Scaffold(
              body: YadNegarFloatingItemCard(
                key: ValueKey('shared-item-card'),
                child: Text('مورد نمونه'),
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('shared-item-card')), findsOneWidget);
      final card = tester.widget<Card>(find.byType(Card));
      final shape = card.shape! as RoundedRectangleBorder;
      expect(card.margin, EdgeInsets.zero);
      expect(card.elevation, greaterThan(0));
      expect(card.shadowColor?.a, greaterThan(0));
      expect(card.color, theme.colorScheme.surfaceContainerLow);
      expect(shape.borderRadius, BorderRadius.circular(16));
      expect(shape.side.width, greaterThan(0));
      expect(shape.side.width, lessThanOrEqualTo(1));
      expect(YadNegarFloatingItemCard.gap, 8);
    }
  });

  test('shared floating surfaces are elevated in both themes', () {
    for (final theme in [YadNegarTheme.light(), YadNegarTheme.dark()]) {
      expect(theme.cardTheme.elevation, greaterThan(0));
      expect(theme.cardTheme.shadowColor?.a, greaterThan(0));
      expect(theme.bottomSheetTheme.elevation, greaterThan(0));
      expect(theme.bottomSheetTheme.modalElevation, greaterThan(0));
      expect(theme.dialogTheme.elevation, greaterThan(0));
      expect(theme.popupMenuTheme.elevation, greaterThan(0));
      // Flutter 3.35 FloatingActionButtonThemeData has no shadowColor field.
      // Elevation remains the supported theme-level shadow control.
    }
  });
}
