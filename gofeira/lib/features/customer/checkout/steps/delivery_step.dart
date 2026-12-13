import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../models/checkout_options.dart';
import '../../widgets/delivery_time_card.dart';
import '../checkout_draft.dart';
import '../widgets/checkout_widgets.dart';

/// Step 2: where and when to deliver.
class DeliveryStep extends StatelessWidget {
  const DeliveryStep({super.key, required this.draft});

  final CheckoutDraft draft;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        const StepHeading(
          title: 'Delivery',
          subtitle: 'Where and when should we bring your order?',
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Home',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '12 Allen Avenue, Ikeja, Lagos',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => AppToast.show(
                  context,
                  'Changing address is coming soon',
                  type: ToastType.info,
                ),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                child: const Text(
                  'Change',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const DeliveryTimeCard(),
        if (draft.cooking == Cooking.bookChef) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7E6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.restaurant_outlined,
                  size: 18,
                  color: AppColors.brandOrange,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your chef arrives ${shortDate(draft.chefDay)}, '
                    '${hourLabel(draft.chefHour)}. We’ll deliver your '
                    'items before then.',
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        const FieldLabel('Note for the rider'),
        NoteField(
          controller: draft.riderNote,
          hint: 'Gate code, landmark or call on arrival (optional)',
        ),
      ],
    );
  }
}
