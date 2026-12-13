import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// "−  5  +" control with round outlined buttons. A null callback disables
/// that side.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
    this.buttonSize = 34,
    this.valueWidth = 40,
  });

  final int value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final double buttonSize;
  final double valueWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StepperButton(
          icon: Icons.remove,
          label: 'Decrease quantity',
          size: buttonSize,
          onTap: onDecrement,
        ),
        SizedBox(
          width: valueWidth,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Text(
              '$value',
              key: ValueKey(value),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: buttonSize > 30 ? 16 : 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        StepperButton(
          icon: Icons.add,
          label: 'Increase quantity',
          size: buttonSize,
          onTap: onIncrement,
        ),
      ],
    );
  }
}

class StepperButton extends StatelessWidget {
  const StepperButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 34,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      label: label,
      enabled: enabled,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        shape: CircleBorder(
          side: BorderSide(
            color: enabled ? AppColors.primary : AppColors.border,
            width: 1.3,
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            height: size,
            width: size,
            child: Icon(
              icon,
              size: size * 0.52,
              color: enabled ? AppColors.primary : AppColors.textHint,
            ),
          ),
        ),
      ),
    );
  }
}
