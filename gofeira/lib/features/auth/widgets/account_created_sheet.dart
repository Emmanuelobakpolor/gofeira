import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';

/// "Account Created Successful" sheet that ends signup. It can't be
/// dismissed; [onProceed] moves on to the dashboard.
Future<void> showAccountCreatedSheet(
  BuildContext context, {
  required String message,
  required VoidCallback onProceed,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.white,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) =>
        _AccountCreatedSheet(message: message, onProceed: onProceed),
  );
}

class _AccountCreatedSheet extends StatelessWidget {
  const _AccountCreatedSheet({required this.message, required this.onProceed});

  final String message;
  final VoidCallback onProceed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.verified_outlined,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Account Created Successful',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 28),
            PrimaryButton(label: 'Proceed to Dashboard', onPressed: onProceed),
          ],
        ),
      ),
    );
  }
}
