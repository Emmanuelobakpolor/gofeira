import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/primary_button.dart';
import '../home/sheets/sheet_frame.dart';
import '../home/widgets/product_image.dart';
import '../models/checkout_options.dart';
import '../state/shop_controller.dart';

/// "Clean & package per item" sheet. Saves each item's choice to the cart
/// and resolves to true when at least one item is still being cleaned.
Future<bool?> showCleanPerItemSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => const _CleanPerItemSheet(),
  );
}

class _CleanPerItemSheet extends StatefulWidget {
  const _CleanPerItemSheet();

  @override
  State<_CleanPerItemSheet> createState() => _CleanPerItemSheetState();
}

class _CleanPerItemSheetState extends State<_CleanPerItemSheet> {
  late final ShopController _shop = ShopScope.read(context);
  late final Map<String, bool> _choices = {
    for (final line in _shop.cartLines) line.key: line.cleanAndPackage,
  };

  void _save() {
    for (final line in _shop.cartLines) {
      _shop.setCleanAndPackage(line, _choices[line.key] ?? true);
    }
    Navigator.of(context).pop(_choices.values.any((on) => on));
  }

  @override
  Widget build(BuildContext context) {
    final lines = _shop.cartLines;
    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Clean & package per item',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF4F4F4),
                ),
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
          const Text(
            'Turn off any item you want exactly as it comes from the market.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.45,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        ProductImage(
                          product: line.product,
                          size: 48,
                          borderRadius: 10,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.product.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Washed, sorted and packed',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '+${formatNaira(CheckoutFees.cleaningPerItem)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Switch(
                          value: _choices[line.key] ?? true,
                          activeThumbColor: Colors.white,
                          activeTrackColor: AppColors.primary,
                          onChanged: (on) =>
                              setState(() => _choices[line.key] = on),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Save', onPressed: _save),
        ],
      ),
    );
  }
}
