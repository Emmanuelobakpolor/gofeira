import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/widgets/account_created_sheet.dart';
import '../../auth/widgets/auth_app_bar.dart';
import '../../auth/widgets/password_setup_form.dart';
import '../models/rider_application.dart';
import '../state/rider_controller.dart';

/// Last rider signup step: set a password, then the success sheet.
class RiderCreatePasswordScreen extends StatelessWidget {
  const RiderCreatePasswordScreen({super.key, this.rider});

  final RiderApplication? rider;

  void _onSubmit(BuildContext context) {
    // TODO: Send the application to the rider signup endpoint.
    if (rider != null) RiderScope.read(context).register(rider!);
    showAccountCreatedSheet(
      context,
      message:
          'Now you can proceed to your dashboard to verify your identity and '
          'get ready for your first shift.',
      onProceed: () => Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.riderHome, (_) => false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AuthAppBar(title: 'Secure account'),
      body: SafeArea(
        child: PasswordSetupForm(
          title: 'You will need a password',
          subtitle:
              'Create an 8-character long password to secure your account.',
          onSubmit: (_) => _onSubmit(context),
          footer: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F8F3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next: verify your identity',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'You can save your progress and return later. Only approved '
                  'riders can go online.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.textSecondary,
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
