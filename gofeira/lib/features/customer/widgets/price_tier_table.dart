import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../models/product.dart';

/// Wholesale price bands with the band for [qty] highlighted.
class PriceTierTable extends StatelessWidget {
  const PriceTierTable({super.key, required this.offer, required this.qty});

  final WholesaleOffer offer;
  final int qty;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < offer.tiers.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.divider),
            _TierRow(
              tier: offer.tiers[i],
              offer: offer,
              active: offer.tiers[i].contains(qty),
            ),
          ],
        ],
      ),
    );
  }
}

class _TierRow extends StatelessWidget {
  const _TierRow({
    required this.tier,
    required this.offer,
    required this.active,
  });

  final PriceTier tier;
  final WholesaleOffer offer;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final range = tier.maxQty == null
        ? '${tier.minQty}+ ${offer.unitPlural}'
        : tier.minQty == tier.maxQty
        ? '${tier.minQty} ${offer.unitFor(tier.minQty)}'
        : '${tier.minQty}–${tier.maxQty} ${offer.unitPlural}';
    final price = tier.pricePerUnit == null
        ? 'Not available'
        : '${formatNaira(tier.pricePerUnit!)} / ${offer.unitSingular}';
    final color = active ? AppColors.primary : AppColors.textPrimary;
    final weight = active ? FontWeight.w700 : FontWeight.w400;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      color: active ? AppColors.primaryLight : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              range,
              style: TextStyle(fontSize: 13, color: color, fontWeight: weight),
            ),
          ),
          Text(
            price,
            style: TextStyle(
              fontSize: 13,
              fontWeight: weight,
              color: tier.pricePerUnit == null
                  ? AppColors.textSecondary
                  : color,
            ),
          ),
        ],
      ),
    );
  }
}
