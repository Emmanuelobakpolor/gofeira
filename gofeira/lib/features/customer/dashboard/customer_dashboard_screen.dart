import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/responsive.dart';
import '../account/account_screen.dart';
import '../cart/cart_screen.dart';
import '../checkout/order_placed_screen.dart';
import '../home/home_screen.dart';
import '../home/sheets/shop_mode_sheet.dart';
import '../orders/orders_screen.dart';
import '../saved/saved_screen.dart';
import '../state/shop_controller.dart';
import 'widgets/dashboard_nav_bar.dart';

class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  /// Switches the dashboard containing [context] to [tab].
  static void selectTab(BuildContext context, DashboardTab tab) => context
      .findAncestorStateOfType<_CustomerDashboardScreenState>()
      ?._select(tab);

  @override
  State<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  DashboardTab _tab = DashboardTab.shop;

  void _select(DashboardTab tab) {
    if (_tab == tab) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _tab = tab);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _promptForMode());
  }

  /// First launch: ask Retail or Wholesale over the dimmed home screen.
  Future<void> _promptForMode() async {
    if (!mounted) return;
    final shop = ShopScope.read(context);
    if (shop.modePromptShown || shop.mode != null) return;
    shop.markModePromptShown();
    final picked = await showShopModeSheet(context);
    if (picked != null) shop.setMode(picked);
  }

  /// Wide screens get a sidebar and centred content; phones use [child] as is.
  Widget _wrap({
    required bool wide,
    required int cartCount,
    required Widget child,
  }) {
    if (!wide) return child;
    return Row(
      children: [
        DashboardSideNav(
          current: _tab,
          cartCount: cartCount,
          onChanged: _select,
        ),
        Expanded(
          child: ContentWidth(
            // Browsing gets room for a product grid; lists stay readable.
            maxWidth: _tab == DashboardTab.shop ? 1100 : 760,
            background: Colors.white,
            child: child,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ShopScope.of(context).cartCount;
    final wide = Breakpoints.isWide(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: _wrap(
          wide: wide,
          cartCount: cartCount,
          child: IndexedStack(
            index: _tab.index,
            children: [
              const HomeScreen(),
              const OrdersScreen(),
              CartScreen(
                onBack: () => _select(DashboardTab.shop),
                onOrderPlaced: (action) => _select(
                  action == OrderPlacedAction.trackOrder
                      ? DashboardTab.orders
                      : DashboardTab.shop,
                ),
              ),
              SavedScreen(onBrowse: () => _select(DashboardTab.shop)),
              AccountScreen(
                onBack: () => _select(DashboardTab.shop),
                onOpen: _select,
              ),
            ],
          ),
        ),
        floatingActionButton: _tab == DashboardTab.shop
            ? _AskGofeiraButton(
                onTap: () => AppToast.show(
                  context,
                  'Ask Gofeira is coming soon',
                  type: ToastType.info,
                ),
              )
            : null,
        bottomNavigationBar: wide
            ? null
            : DashboardNavBar(
                current: _tab,
                cartCount: cartCount,
                onChanged: _select,
              ),
      ),
    );
  }
}

class _AskGofeiraButton extends StatelessWidget {
  const _AskGofeiraButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      elevation: 6,
      shadowColor: AppColors.primary.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome, size: 16, color: Colors.white),
              SizedBox(width: 6),
              Text(
                'Ask Gofeira',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
