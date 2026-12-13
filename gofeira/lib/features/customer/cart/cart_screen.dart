import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/illustration.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../checkout/order_placed_screen.dart';
import '../home/sheets/wholesale_order_sheet.dart';
import '../home/widgets/product_image.dart';
import '../models/product.dart';
import '../state/shop_controller.dart';
import '../widgets/delivery_time_card.dart';
import '../widgets/payment_protection_banner.dart';

/// Upper bound for retail steppers.
const maxRetailQty = 99;

/// Asks before taking [line] out of the basket. Shared with checkout.
Future<void> confirmRemoveLine(BuildContext context, CartLine line) async {
  final remove = await showAppDialog(
    context,
    icon: Icons.remove_shopping_cart_outlined,
    title: 'Remove ${line.product.name}?',
    message:
        'It will be taken out of your cart, and all other items will be '
        'intact.',
    primaryLabel: 'Remove',
    secondaryLabel: 'Cancel',
    primaryFirst: true,
  );
  if (remove == true && context.mounted) {
    ShopScope.read(context).removeLine(line);
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    required this.onBack,
    required this.onOrderPlaced,
  });

  /// Leaves the Cart tab (back to Shop).
  final VoidCallback onBack;

  /// Called as the shopper leaves the order-placed screen.
  final ValueChanged<OrderPlacedAction> onOrderPlaced;

  Future<void> _checkout(BuildContext context) async {
    final shop = ShopScope.read(context);

    // Wholesale orders must meet each item's minimum first.
    final short = shop.lineBelowMinimum;
    if (short != null) {
      final offer = short.product.wholesale!;
      final missing = short.shortBy;
      final addMore = await showAppDialog(
        context,
        icon: Icons.add_shopping_cart_outlined,
        title: 'Minimum order not met',
        message:
            '${short.product.name} needs at least ${offer.minQty} '
            '${offer.unitFor(offer.minQty)}. Add $missing more '
            '${offer.unitFor(missing)} to your cart.',
        primaryLabel: 'Add $missing ${offer.unitFor(missing)}',
        secondaryLabel: 'Remove item',
      );
      if (addMore == true) shop.setQty(short, offer.minQty);
      if (addMore == false) shop.removeLine(short);
      return;
    }

    final next = await Navigator.of(
      context,
    ).pushNamed(AppRoutes.customerCheckout);
    // Resolves as the shopper leaves the order-placed screen, so the tab
    // changes while that screen closes.
    if (next is OrderPlacedAction) onOrderPlaced(next);
  }

  Future<void> _clearBasket(BuildContext context) async {
    final clear = await showAppDialog(
      context,
      icon: Icons.delete_outline,
      title: 'Clear your basket?',
      message: 'Every item will be removed. This can’t be undone.',
      primaryLabel: 'Clear basket',
      secondaryLabel: 'Cancel',
      primaryFirst: true,
    );
    if (clear == true && context.mounted) {
      final shop = ShopScope.read(context);
      for (final line in shop.cartLines) {
        shop.removeLine(line);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final lines = shop.cartLines;
    final wholesale = shop.cartMode == ShopMode.wholesale;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                _HeaderButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Back to shop',
                  onTap: onBack,
                ),
                const Expanded(
                  child: Text(
                    'Your basket',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'More',
                  enabled: lines.isNotEmpty,
                  color: Colors.white,
                  onSelected: (_) => _clearBasket(context),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'clear', child: Text('Clear basket')),
                  ],
                  child: const _HeaderButton(icon: Icons.more_vert),
                ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: lines.isEmpty
                  ? _EmptyBasket(onStartShopping: onBack)
                  : ListView(
                      key: const ValueKey('cart'),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      children: [
                        Text(
                          wholesale ? 'Your bulk order' : 'My Cart',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          wholesale
                              ? '${_items(lines.length)} · wholesale prices'
                              : '${_items(lines.length)} added to your cart.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final line in lines) ...[
                          _CartLineTile(line: line),
                          const Divider(height: 1, color: AppColors.divider),
                        ],
                        const SizedBox(height: 16),
                        const DeliveryTimeCard(),
                        const SizedBox(height: 18),
                        _AmountRow('Subtotal', shop.subtotal),
                        const SizedBox(height: 10),
                        _AmountRow('Delivery fee', shop.deliveryCharge),
                        const SizedBox(height: 12),
                        _AmountRow('Total', shop.total, emphasis: true),
                        const SizedBox(height: 18),
                        const PaymentProtectionBanner(),
                      ],
                    ),
            ),
          ),
          if (lines.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: PrimaryButton(
                label: 'Checkout',
                trailingIcon: Icons.arrow_forward,
                onPressed: () => _checkout(context),
              ),
            ),
        ],
      ),
    );
  }

  static String _items(int count) => count == 1 ? '1 item' : '$count items';
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.read(context);
    final product = line.product;
    final offer = product.wholesale;
    final detail = line.isWholesale
        ? '${_lower(offer!.packSize)} · ${line.qty} × '
              '${formatNaira(line.unitPrice)}'
        : _lower(line.size!.unit);
    final source = line.isWholesale ? offer!.supplier : product.market;
    final maxQty = line.isWholesale ? maxWholesaleQty : maxRetailQty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductImage(product: product, size: 68, borderRadius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatNaira(line.total),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  source,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
                if (!line.meetsMinimum) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Minimum ${offer!.minQty} ${offer.unitFor(offer.minQty)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    QtyStepper(
                      value: line.qty,
                      buttonSize: 28,
                      valueWidth: 36,
                      onDecrement: line.qty > 1
                          ? () => shop.setQty(line, line.qty - 1)
                          : () => confirmRemoveLine(context, line),
                      onIncrement: line.qty < maxQty
                          ? () => shop.setQty(line, line.qty + 1)
                          : null,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Remove',
                      onPressed: () => confirmRemoveLine(context, line),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _lower(String text) =>
      text.isEmpty ? text : text[0].toLowerCase() + text.substring(1);
}

class _AmountRow extends StatelessWidget {
  const _AmountRow(this.label, this.amount, {this.emphasis = false});

  final String label;
  final int amount;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: emphasis ? 15 : 13,
              fontWeight: emphasis ? FontWeight.w600 : FontWeight.w400,
              color: emphasis ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          formatNaira(amount),
          style: TextStyle(
            fontSize: emphasis ? 24 : 13,
            fontWeight: emphasis ? FontWeight.w800 : FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({required this.icon, this.tooltip, this.onTap});

  final IconData icon;
  final String? tooltip;

  /// Null when a parent (e.g. a popup menu) handles the tap.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      height: 40,
      width: 40,
      decoration: const BoxDecoration(
        color: Color(0xFFF4F4F4),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: AppColors.textPrimary),
    );
    if (onTap == null) return circle;
    return Tooltip(
      message: tooltip ?? '',
      child: InkResponse(onTap: onTap, radius: 24, child: circle),
    );
  }
}

class _EmptyBasket extends StatelessWidget {
  const _EmptyBasket({required this.onStartShopping});

  final VoidCallback onStartShopping;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('empty'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Illustration('shopping_bag', width: 140, height: 140),
            const SizedBox(height: 18),
            const Text(
              'Your basket is empty',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Fresh produce and staples you add from Shop will show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 22),
            PrimaryButton(label: 'Start shopping', onPressed: onStartShopping),
          ],
        ),
      ),
    );
  }
}
