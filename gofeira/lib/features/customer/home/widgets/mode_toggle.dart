import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../models/product.dart';

/// Retail / Wholesale switch with a sliding green highlight. Nothing is
/// highlighted while [selected] is null.
class ModeToggle extends StatelessWidget {
  const ModeToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ShopMode? selected;
  final ValueChanged<ShopMode> onChanged;

  static const _duration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: _duration,
            curve: Curves.easeOutCubic,
            alignment: selected == ShopMode.wholesale
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: AnimatedOpacity(
                duration: _duration,
                opacity: selected == null ? 0 : 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _Option(
                icon: Icons.shopping_bag_outlined,
                title: 'Retail',
                subtitle: 'Everyday amounts',
                active: selected == ShopMode.retail,
                onTap: () => onChanged(ShopMode.retail),
              ),
              _Option(
                icon: Icons.inventory_2_outlined,
                title: 'Wholesale',
                subtitle: 'Bulk, bags & crates',
                active: selected == ShopMode.wholesale,
                onTap: () => onChanged(ShopMode.wholesale),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = active ? Colors.white : AppColors.textPrimary;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: ModeToggle._duration,
                  height: 28,
                  width: 28,
                  decoration: BoxDecoration(
                    color: active
                        ? Colors.white.withValues(alpha: 0.16)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, size: 16, color: foreground),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: ModeToggle._duration,
                    style: DefaultTextStyle.of(
                      context,
                    ).style.copyWith(color: foreground),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: foreground.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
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
