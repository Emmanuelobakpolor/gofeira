import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../models/product.dart';
import 'sheet_frame.dart';

/// "How do you want to shop?" picker. Resolves to the chosen mode, or null
/// if the sheet is dismissed.
Future<ShopMode?> showShopModeSheet(BuildContext context, {ShopMode? initial}) {
  return showModalBottomSheet<ShopMode>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _ShopModeSheet(initial: initial),
  );
}

class _ShopModeSheet extends StatefulWidget {
  const _ShopModeSheet({this.initial});

  final ShopMode? initial;

  @override
  State<_ShopModeSheet> createState() => _ShopModeSheetState();
}

class _ShopModeSheetState extends State<_ShopModeSheet> {
  late ShopMode? _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'How do you want to shop?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pick a mode to see the right prices and quantities. You can '
            'switch anytime from Home.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          _ModeCard(
            icon: Icons.shopping_bag_outlined,
            title: 'Retail',
            subtitle: 'Buy by the kg, basket or piece for your household.',
            selected: _selected == ShopMode.retail,
            onTap: () => setState(() => _selected = ShopMode.retail),
          ),
          const SizedBox(height: 12),
          _ModeCard(
            icon: Icons.inventory_2_outlined,
            title: 'Wholesale',
            subtitle:
                'Buy by the bag, crate or tonne for resale, restaurants or '
                'events.',
            selected: _selected == ShopMode.wholesale,
            onTap: () => setState(() => _selected = ShopMode.wholesale),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Continue',
            onPressed: _selected == null
                ? null
                : () => Navigator.of(context).pop(_selected),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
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
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryLight : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.3 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 20,
                width: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 6 : 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
