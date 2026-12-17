import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/yadnegar_outlined_item_card.dart';

void main() {
  testWidgets('uses the shared quiet outline and compact card spacing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        home: const Scaffold(
          body: YadNegarOutlinedItemCard(
            key: ValueKey('shared-item-card'),
            child: Text('مورد نمونه'),
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('shared-item-card')), findsOneWidget);
    final card = tester.widget<Card>(find.byType(Card));
    final shape = card.shape! as RoundedRectangleBorder;
    expect(card.margin, EdgeInsets.zero);
    expect(card.elevation, 0);
    expect(
      card.color,
      Theme.of(tester.element(find.text('مورد نمونه'))).colorScheme.surfaceContainerLow,
    );
    expect(shape.borderRadius, BorderRadius.circular(16));
    expect(shape.side.width, 1);
    expect(YadNegarOutlinedItemCard.gap, greaterThan(1));
    expect(YadNegarOutlinedItemCard.gap, lessThanOrEqualTo(12));
  });
}
