import 'yadnegar_floating_item_card.dart';

export 'yadnegar_floating_item_card.dart';

/// Compatibility wrapper for older call sites. Prefer YadNegarFloatingItemCard.
@Deprecated(
    'Use YadNegarFloatingItemCard from yadnegar_floating_item_card.dart.')
class YadNegarOutlinedItemCard extends YadNegarFloatingItemCard {
  const YadNegarOutlinedItemCard({
    super.key,
    required super.child,
    super.accentColor,
    super.backgroundColor,
  });
}
Formatted 1 file (1 changed) in 0.12 seconds.
