import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_toast.dart';
import 'dashboard/customer_dashboard_screen.dart';
import 'dashboard/widgets/dashboard_nav_bar.dart';
import 'home/sheets/shop_mode_sheet.dart';
import 'home/sheets/wholesale_order_sheet.dart';
import 'models/product.dart';
import 'state/shop_controller.dart';

/// Shopping actions shared by Home, Saved and Account.

String shopModeName(ShopMode mode) =>
    mode == ShopMode.retail ? 'Retail' : 'Wholesale';

/// Switches between Retail and Wholesale. A basket from the other mode is
/// cleared, so the shopper confirms first; every switch can be undone from
/// the toast.
Future<void> switchShopMode(BuildContext context, ShopMode mode) async {
  final shop = ShopScope.read(context);
  if (shop.mode == mode) return;

  final cartMode = shop.cartMode;
  if (cartMode != null && cartMode != mode) {
    final count = shop.cartCount;
    final from = shopModeName(cartMode).toLowerCase();
    final confirmed = await showAppDialog(
      context,
      title: 'Switch to ${shopModeName(mode)}?',
      message:
          'Your $from order ($count ${count == 1 ? 'item' : 'items'}) will '
          'be cleared because bulk quantities and prices do not carry over.',
      primaryLabel: 'Switch to ${shopModeName(mode)}',
      secondaryLabel: 'Keep $from',
    );
    if (confirmed != true || !context.mounted) return;
  }

  final change = shop.switchMode(mode);
  if (change.previousMode != null) _showModeToast(context, mode, change);
}

void _showModeToast(BuildContext context, ShopMode mode, ModeSwitch change) {
  final shop = ShopScope.read(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0B3D12),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
        // Auto-dismiss even though it has an Undo action.
        persist: false,
        content: Text.rich(
          TextSpan(
            text: 'Now shopping ',
            style: const TextStyle(fontSize: 13, color: Colors.white),
            children: [
              TextSpan(
                text: shopModeName(mode),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF8BD66A),
                ),
              ),
            ],
          ),
        ),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () => shop.undoSwitch(change),
        ),
      ),
    );
}

/// The "+" on a product card: adds one retail item, or opens the bulk
/// sheet in Wholesale. Asks for a mode first if none is chosen.
Future<void> addProductToCart(BuildContext context, Product product) async {
  final shop = ShopScope.read(context);

  // Asked once more if the shopper skipped the first-launch prompt.
  if (shop.mode == null) {
    final picked = await showShopModeSheet(context);
    if (picked != null && context.mounted) switchShopMode(context, picked);
    return;
  }

  if (shop.mode == ShopMode.retail) {
    shop.addToCart(product, ShopMode.retail, 1);
    AppToast.show(
      context,
      '${product.name} added to cart',
      type: ToastType.success,
    );
    return;
  }

  final qty = await showWholesaleOrderSheet(context, product);
  if (qty == null || !context.mounted) return;
  shop.addToCart(product, ShopMode.wholesale, qty);
  AppToast.show(
    context,
    '$qty ${product.wholesale!.unitFor(qty)} of ${product.name} added to '
    'your bulk order',
    type: ToastType.success,
  );
}

/// Opens "Choose location". A new location changes the markets shopped
/// from, so Home opens and the shopper confirms Retail or Wholesale again.
Future<void> changeShoppingLocation(BuildContext context) async {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  final confirmed = await Navigator.of(
    context,
  ).pushNamed(AppRoutes.customerLocation);
  if (confirmed != true || !context.mounted) return;

  final shop = ShopScope.read(context);
  CustomerDashboardScreen.selectTab(context, DashboardTab.shop);
  final picked = await showShopModeSheet(context, initial: shop.mode);
  if (picked != null && context.mounted) await switchShopMode(context, picked);
}
