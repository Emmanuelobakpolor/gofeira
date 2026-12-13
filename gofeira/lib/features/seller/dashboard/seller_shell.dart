import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../state/seller_controller.dart';
import '../widgets/seller_widgets.dart';
import 'analytics_page.dart';
import 'dash_widgets.dart';
import 'earnings_page.dart';
import 'inventory_page.dart';
import 'markets_page.dart';
import 'notifications_page.dart';
import 'orders_page.dart';
import 'overview_page.dart';
import 'storefront_page.dart';

class _NavItem {
  const _NavItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

const _nav = [
  _NavItem('Overview', Icons.dashboard_outlined),
  _NavItem('Orders', Icons.receipt_long_outlined),
  _NavItem('Inventory', Icons.inventory_2_outlined),
  _NavItem('Storefront', Icons.storefront_outlined),
  _NavItem('Earnings & payouts', Icons.account_balance_wallet_outlined),
  _NavItem('Analytics', Icons.bar_chart_outlined),
  _NavItem('Markets', Icons.map_outlined),
  _NavItem('Notifications & settings', Icons.settings_outlined),
];

/// Seller dashboard frame: sidebar on wide screens (a drawer on narrow
/// ones), a top bar and the active page.
class SellerShell extends StatefulWidget {
  const SellerShell({super.key});

  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  int _index = 0;

  /// Detail pages opened on top of the current tab, newest last.
  final List<Widget> _stack = [];

  void _open(Widget page) => setState(() => _stack.add(page));

  void _back() {
    if (_stack.isNotEmpty) setState(_stack.removeLast);
  }

  static const _pages = <Widget>[
    OverviewPage(),
    OrdersPage(),
    InventoryPage(),
    StorefrontPage(),
    EarningsPage(),
    AnalyticsPage(),
    MarketsPage(),
    NotificationsPage(),
  ];

  void _select(int i) {
    setState(() {
      _index = i;
      _stack.clear();
    });
    if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  void _logOut() {
    SellerScope.read(context).signOut();
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.webRole, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 960;
    final seller = SellerScope.of(context);
    final sidebar = _Sidebar(
      index: _index,
      onSelect: _select,
      onLogOut: _logOut,
    );

    return Scaffold(
      backgroundColor: sellerBg,
      drawer: wide ? null : Drawer(child: sidebar),
      body: Row(
        children: [
          if (wide) SizedBox(width: 248, child: sidebar),
          Expanded(
            child: Column(
              children: [
                _TopBar(
                  wide: wide,
                  title: _nav[_index].label,
                  name: seller.ownerName,
                  business: seller.businessName,
                ),
                Expanded(
                  child: SellerNav(
                    go: _select,
                    open: _open,
                    back: _back,
                    child: KeyedSubtree(
                      key: ValueKey('$_index/${_stack.length}'),
                      child: _stack.isNotEmpty ? _stack.last : _pages[_index],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.index,
    required this.onSelect,
    required this.onLogOut,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Row(
                children: [
                  Icon(Icons.eco, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text(
                    'Gofeira',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            for (var i = 0; i < _nav.length; i++)
              _SidebarTile(
                item: _nav[i],
                selected: i == index,
                onTap: () => onSelect(i),
              ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SellerNote(
                'Payouts go out every Friday.',
                title: 'Next payout',
              ),
            ),
            const SizedBox(height: 8),
            _SidebarTile(
              item: const _NavItem('Log out', Icons.logout),
              selected: false,
              onTap: onLogOut,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: selected ? AppColors.primaryLight : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 19,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.wide,
    required this.title,
    required this.name,
    required this.business,
  });

  final bool wide;
  final String title;
  final String name;
  final String business;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          if (!wide)
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Menu',
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu),
              ),
            ),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          if (wide)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                business,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          CircleAvatar(
            radius: 17,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              name.isEmpty ? '?' : name[0],
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
