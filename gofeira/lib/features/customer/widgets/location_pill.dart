import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../shop_actions.dart';
import '../state/shop_controller.dart';

/// "📍 Ikeja, Lagos | Switch" pill that opens Choose location.
class LocationPill extends StatelessWidget {
  const LocationPill({super.key});

  @override
  Widget build(BuildContext context) {
    final location = ShopScope.of(context).location;
    return Semantics(
      button: true,
      label: 'Shopping in ${location.label}. Switch location',
      excludeSemantics: true,
      child: Material(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(100),
        child: InkWell(
          onTap: () => changeShoppingLocation(context),
          borderRadius: BorderRadius.circular(100),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  location.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(
                  height: 12,
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
                const Text(
                  'Switch',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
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
