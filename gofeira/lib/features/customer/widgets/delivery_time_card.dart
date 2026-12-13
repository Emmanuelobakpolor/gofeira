import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../state/shop_controller.dart';
import 'schedule_delivery_sheet.dart';

/// "Delivery time · As soon as possible" card with a Schedule shortcut.
class DeliveryTimeCard extends StatelessWidget {
  const DeliveryTimeCard({super.key});

  Future<void> _schedule(BuildContext context) async {
    final shop = ShopScope.read(context);
    final picked = await showScheduleDeliverySheet(
      context,
      initial: shop.schedule,
    );
    if (picked != null) shop.setSchedule(picked);
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final schedule = shop.schedule;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_month_outlined,
            size: 20,
            color: AppColors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Delivery time',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  schedule?.label ?? 'As soon as possible · about 2 hrs',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (schedule != null)
            IconButton(
              tooltip: 'Deliver as soon as possible',
              visualDensity: VisualDensity.compact,
              onPressed: () => shop.setSchedule(null),
              icon: const Icon(
                Icons.close,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ),
          TextButton(
            onPressed: () => _schedule(context),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            child: Text(
              schedule == null ? 'Schedule' : 'Change',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
