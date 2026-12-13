import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../widgets/auth_app_bar.dart';

class PasswordResetSuccessScreen extends StatelessWidget {
  const PasswordResetSuccessScreen({
    super.key,
    this.loginRoute = AppRoutes.customerLogin,
  });

  /// Sign-in screen to return to: customer or rider.
  final String loginRoute;

  void _backToLogin(BuildContext context) {
    final navigator = Navigator.of(context);
    var foundLogin = false;
    navigator.popUntil((route) {
      if (route.settings.name == loginRoute) foundLogin = true;
      return foundLogin || route.isFirst;
    });
    if (!foundLogin) navigator.pushReplacementNamed(loginRoute);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToLogin(context);
      },
      child: Scaffold(
        appBar: AuthAppBar(onBack: () => _backToLogin(context)),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 48),
                const _PasswordChangedIllustration(),
                const SizedBox(height: 28),
                const Text(
                  'Great! Your password has been changed',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Don’t worry, we’ll let you know if there’s a problem with your account.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 56),
                PrimaryButton(
                  label: 'Back to Login',
                  onPressed: () => _backToLogin(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Phone with a lock and masked password, on a soft green circle.
class _PasswordChangedIllustration extends StatelessWidget {
  const _PasswordChangedIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
          ),
          // Phone behind.
          Positioned(
            left: 62,
            top: 28,
            child: Container(
              width: 56,
              height: 92,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFCFE8D4), width: 1.5),
              ),
            ),
          ),
          // Password card in front.
          Positioned(
            left: 82,
            top: 58,
            child: Container(
              width: 82,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(
                    Icons.lock_open_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < 4; i++)
                        Container(
                          margin: const EdgeInsets.only(left: 3),
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Lines on the phone screen.
          Positioned(
            left: 70,
            top: 108,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 30, height: 3, color: AppColors.primary),
                const SizedBox(height: 4),
                Container(width: 20, height: 3, color: AppColors.border),
              ],
            ),
          ),
          const Positioned(
            left: 32,
            top: 12,
            child: Icon(Icons.auto_awesome, size: 14, color: AppColors.error),
          ),
          const Positioned(
            left: 40,
            bottom: 22,
            child: Icon(Icons.auto_awesome, size: 14, color: Color(0xFF2EC4A6)),
          ),
          const Positioned(
            right: 22,
            top: 38,
            child: Icon(Icons.auto_awesome, size: 10, color: AppColors.border),
          ),
        ],
      ),
    );
  }
}
