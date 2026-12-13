import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_toast.dart';
import '../checkout/payment_method_sheet.dart';
import '../dashboard/widgets/dashboard_nav_bar.dart';
import '../data/mock_account.dart';
import '../models/checkout_options.dart';
import '../models/product.dart';
import '../shop_actions.dart';
import '../state/shop_controller.dart';

/// Account tab: profile, the persistent Retail/Wholesale setting and the
/// account menu.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.onBack, required this.onOpen});

  final VoidCallback onBack;

  /// Opens another dashboard tab (My Orders, Saved items).
  final ValueChanged<DashboardTab> onOpen;

  void _comingSoon(BuildContext context, String feature) =>
      AppToast.show(context, '$feature is coming soon', type: ToastType.info);

  Future<void> _logOut(BuildContext context) async {
    final confirmed = await showAppDialog(
      context,
      icon: Icons.logout,
      title: 'Log out?',
      message: 'You’ll need to sign in again to shop on Gofeira.',
      primaryLabel: 'Log out',
      secondaryLabel: 'Cancel',
      primaryFirst: true,
    );
    if (confirmed == true && context.mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.customerLogin, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: 'Back to shop',
              onPressed: onBack,
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFF4F4F4),
                fixedSize: const Size(40, 40),
              ),
              icon: const Icon(
                Icons.arrow_back,
                size: 20,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          _ProfileHeader(onEdit: () => _comingSoon(context, 'Editing profile')),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Shopping Mode',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _ModeTile(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Retail',
                  subtitle: 'Everyday amounts',
                  selected: shop.mode == ShopMode.retail,
                  onTap: () => switchShopMode(context, ShopMode.retail),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ModeTile(
                  icon: Icons.inventory_2_outlined,
                  title: 'Wholesale',
                  subtitle: 'Bulk, bags & crates',
                  selected: shop.mode == ShopMode.wholesale,
                  onTap: () => switchShopMode(context, ShopMode.wholesale),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _MenuGroup(
            items: [
              _MenuItem(
                icon: Icons.inventory_2_outlined,
                color: AppColors.primary,
                label: 'My Orders',
                onTap: () => onOpen(DashboardTab.orders),
              ),
              _MenuItem(
                icon: Icons.location_on_outlined,
                color: const Color(0xFF7A7A7A),
                label: 'Delivery addresses',
                onTap: () => _comingSoon(context, 'Delivery addresses'),
              ),
              _MenuItem(
                icon: Icons.favorite_border,
                color: AppColors.primary,
                label: 'Saved items',
                onTap: () => onOpen(DashboardTab.saved),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _MenuGroup(
            items: [
              _MenuItem(
                icon: Icons.notifications_none_rounded,
                color: const Color(0xFF2F80ED),
                label: 'Notifications',
                onTap: () => _comingSoon(context, 'Notifications'),
              ),
              _MenuItem(
                icon: Icons.credit_card,
                color: const Color(0xFF0E9AA7),
                label: 'Payment Method',
                onTap: () => showPaymentMethodSheet(
                  context,
                  current: PaymentMethod.savedCard,
                  actionLabel: 'Done',
                ),
              ),
              _MenuItem(
                icon: Icons.help_outline_rounded,
                color: const Color(0xFF7B61FF),
                label: 'Help & Support',
                onTap: () => _comingSoon(context, 'Help & Support'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _MenuGroup(
            items: [
              _MenuItem(
                icon: Icons.logout,
                color: AppColors.error,
                label: 'Log Out',
                destructive: true,
                onTap: () => _logOut(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 108,
          width: 108,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                height: 96,
                width: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.brandOrange,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandOrange.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Text(
                  MockAccount.initials,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                bottom: -2,
                child: Material(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(100),
                  child: InkWell(
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(100),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        'Edit Profile',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          MockAccount.name.toUpperCase(),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          MockAccount.handle,
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : const Color(0xFFF6F6F6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.18)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 17,
                  color: selected ? Colors.white : AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: foreground,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: selected
                            ? Colors.white.withValues(alpha: 0.85)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 60, color: AppColors.divider),
            _MenuRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item});

  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(item.icon, size: 18, color: item.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: item.destructive
                      ? AppColors.error
                      : AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: item.destructive ? AppColors.error : AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}
