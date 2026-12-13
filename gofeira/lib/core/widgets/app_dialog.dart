import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

/// Centred confirm dialog with two side-by-side buttons.
///
/// Resolves to true for the primary (filled) action, false for the
/// secondary (outlined) one, and null if dismissed. Set [primaryFirst] to
/// put the filled button on the left.
Future<bool?> showAppDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String primaryLabel,
  required String secondaryLabel,
  IconData? icon,
  bool primaryFirst = false,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) {
      final primary = PrimaryButton(
        label: primaryLabel,
        onPressed: () => Navigator.of(context).pop(true),
      );
      final secondary = SecondaryButton(
        label: secondaryLabel,
        onPressed: () => Navigator.of(context).pop(false),
      );
      return Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: icon == null
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Container(
                  height: 44,
                  width: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 22, color: AppColors.primary),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                title,
                textAlign: icon == null ? TextAlign.start : TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: icon == null ? TextAlign.start : TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: primaryFirst ? primary : secondary),
                  const SizedBox(width: 10),
                  Expanded(child: primaryFirst ? secondary : primary),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
