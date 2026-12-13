import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/qty_stepper.dart';
import '../../models/product.dart';
import '../../widgets/price_tier_table.dart';
import '../widgets/product_image.dart';
import 'sheet_frame.dart';

/// Upper bound for wholesale steppers.
const maxWholesaleQty = 999;

/// Bulk order sheet: price tiers plus a quantity stepper that starts at the
/// minimum order. Resolves to the chosen quantity, or null if dismissed.
Future<int?> showWholesaleOrderSheet(BuildContext context, Product product) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _WholesaleOrderSheet(product: product),
  );
}

class _WholesaleOrderSheet extends StatefulWidget {
  const _WholesaleOrderSheet({required this.product});

  final Product product;

  @override
  State<_WholesaleOrderSheet> createState() => _WholesaleOrderSheetState();
}

class _WholesaleOrderSheetState extends State<_WholesaleOrderSheet> {
  WholesaleOffer get _offer => widget.product.wholesale!;
  late int _qty = _offer.minQty;

  @override
  Widget build(BuildContext context) {
    final offer = _offer;
    final price = offer.priceFor(_qty) ?? 0;

    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ProductImage(product: widget.product, size: 52, borderRadius: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${offer.packSize} · min. ${offer.minQty} '
                      '${offer.unitFor(offer.minQty)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          PriceTierTable(offer: offer, qty: _qty),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Quantity (${offer.unitPlural})',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              QtyStepper(
                value: _qty,
                onDecrement: _qty > offer.minQty
                    ? () => setState(() => _qty--)
                    : null,
                onIncrement: _qty < maxWholesaleQty
                    ? () => setState(() => _qty++)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Text(
                formatNaira(price * _qty),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Add to bulk order',
            onPressed: () => Navigator.of(context).pop(_qty),
          ),
        ],
      ),
    );
  }
}
