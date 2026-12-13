import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../data/mock_account.dart';
import '../../home/widgets/product_image.dart';
import '../../models/checkout_options.dart';
import '../../state/shop_controller.dart';
import '../../widgets/payment_protection_banner.dart';
import '../../widgets/schedule_delivery_sheet.dart';
import '../checkout_draft.dart';
import '../payment_method_sheet.dart';
import '../widgets/checkout_widgets.dart';

/// Step 3: order, services, delivery slot and payment in one place, with
/// the full cost breakdown.
class PayStep extends StatelessWidget {
  const PayStep({super.key, required this.draft});

  final CheckoutDraft draft;

  Future<void> _changeSchedule(BuildContext context) async {
    final shop = ShopScope.read(context);
    final picked = await showScheduleDeliverySheet(
      context,
      initial: shop.schedule,
    );
    if (picked != null) shop.setSchedule(picked);
  }

  Future<void> _changePayment(BuildContext context) async {
    final picked = await showPaymentMethodSheet(
      context,
      current: draft.payment,
    );
    if (picked != null) draft.update(() => draft.payment = picked);
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final cleaningFee = draft.preparationFee(shop);
    final schedule = shop.schedule;
    final area = shop.location.area.name;

    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          const Text(
            'Your order',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          for (final line in shop.cartLines) _OrderLine(line: line),
          const Divider(height: 1, color: AppColors.divider),
          _ServiceLine(
            icon: Icons.water_drop_outlined,
            label: 'Clean & package',
            value: cleaningFee > 0 ? formatNaira(cleaningFee) : 'Not added',
          ),
          if (draft.cooking != Cooking.none) ...[
            const Divider(height: 1, color: AppColors.divider),
            _ServiceLine(
              icon: draft.cooking == Cooking.cookForMe
                  ? Icons.soup_kitchen_outlined
                  : Icons.restaurant_outlined,
              label:
                  '${draft.cooking == Cooking.cookForMe ? 'Cook for me' : 'Book a chef'}'
                  ' · ${draft.cookingSummary}',
              value: formatNaira(draft.cooking.fee),
            ),
          ],
          const SizedBox(height: 14),
          _ChangeCard(
            icon: Icons.calendar_month_outlined,
            title: schedule == null ? 'Delivery' : 'Scheduled delivery',
            subtitle:
                '${schedule?.label ?? 'As soon as possible · about 2 hrs'}'
                ' · $area',
            tinted: true,
            onChange: () => _changeSchedule(context),
          ),
          const SizedBox(height: 10),
          _ChangeCard(
            icon: Icons.credit_card,
            title: draft.payment == PaymentMethod.newCard
                ? 'New card'
                : MockAccount.card.label,
            subtitle: draft.payment == PaymentMethod.newCard
                ? 'Enter your card details on the next screen'
                : MockAccount.card.brand,
            onChange: () => _changePayment(context),
          ),
          const SizedBox(height: 18),
          AmountLine('Items', shop.subtotal),
          if (cleaningFee > 0) AmountLine('Cleaning', cleaningFee),
          if (draft.cooking == Cooking.cookForMe)
            AmountLine('Cooking', draft.cooking.fee),
          if (draft.cooking == Cooking.bookChef)
            AmountLine('Chef visit', draft.cooking.fee),
          AmountLine('Delivery fee', shop.deliveryCharge),
          const Divider(height: 18, color: AppColors.divider),
          AmountLine('Total', draft.total(shop), emphasis: true),
          const SizedBox(height: 16),
          const PaymentProtectionBanner(),
        ],
      ),
    );
  }
}

class _OrderLine extends StatelessWidget {
  const _OrderLine({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final product = line.product;
    final detail = line.isWholesale
        ? '${line.qty} × ${product.wholesale!.packSize.toLowerCase()}'
        : '${line.qty} × ${line.size!.unit.toLowerCase()}';
    final source = line.isWholesale
        ? product.wholesale!.supplier
        : product.market;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ProductImage(product: product, size: 46, borderRadius: 8),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  source,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatNaira(line.total),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceLine extends StatelessWidget {
  const _ServiceLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Summary card with a "Change" action, for the delivery slot and payment.
class _ChangeCard extends StatelessWidget {
  const _ChangeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onChange,
    this.tinted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onChange;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      decoration: BoxDecoration(
        color: tinted ? AppColors.primaryLight : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: tinted
              ? AppColors.primary.withValues(alpha: 0.25)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onChange,
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            child: const Text(
              'Change',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
