import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Visual style of a [SelectChip] when selected.
enum SelectChipStyle {
  /// Solid green with white text (dish choice, chef time).
  filled,

  /// Thick green outline (product size).
  outlined,

  /// Light green tint (delivery time window).
  tinted,
}

/// Single-select pill used for sizes, dishes and times.
class SelectChip extends StatelessWidget {
  const SelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.style = SelectChipStyle.filled,
    this.expand = false,
    this.height = 40,
  });

  final String label;
  final bool selected;

  /// Null shows the chip as unavailable (struck through).
  final VoidCallback? onTap;
  final SelectChipStyle style;

  /// Stretch to the available width (time window grid).
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final (background, border, foreground, borderWidth) = switch ((
      selected,
      style,
    )) {
      (true, SelectChipStyle.filled) => (
        AppColors.primary,
        AppColors.primary,
        Colors.white,
        1.0,
      ),
      (true, SelectChipStyle.outlined) => (
        AppColors.primaryLight,
        AppColors.primary,
        AppColors.primary,
        1.8,
      ),
      (true, SelectChipStyle.tinted) => (
        AppColors.primaryLight,
        AppColors.primary,
        AppColors.primary,
        1.2,
      ),
      _ => (
        enabled ? Colors.white : const Color(0xFFF6F6F6),
        AppColors.border,
        enabled ? AppColors.textPrimary : AppColors.textHint,
        1.0,
      ),
    };

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: height,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: borderWidth),
          ),
          // Hug the label unless [expand] asks for full width.
          child: Center(
            widthFactor: expand ? null : 1,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: foreground,
                decoration: enabled ? null : TextDecoration.lineThrough,
                decorationColor: AppColors.textHint,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
