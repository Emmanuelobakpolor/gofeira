import 'package:flutter/material.dart';

import '../../../core/api/auth_api.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_toast.dart';
import '../widgets/auth_app_bar.dart';
import '../widgets/password_setup_form.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({
    super.key,
    required this.email,
    this.forRider = false,
  });

  final String email;
  final bool forRider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AuthAppBar(title: 'Secure account'),
      body: SafeArea(
        child: PasswordSetupForm(
          title: forRider ? 'You will need a password' : 'New password',
          subtitle: forRider
              ? 'Create an 8-character long password to secure your account.'
              : 'Create your new password so you can enjoy your shopping '
                    'experience again.',
          onSubmit: (password) async {
            if (!forRider) {
              try {
                await AuthApi.resetPassword(password);
              } on ApiException catch (e) {
                if (context.mounted) AppToast.show(context, e.message);
                return;
              }
            }
            if (!context.mounted) return;
            Navigator.of(context).pushReplacementNamed(
              forRider
                  ? AppRoutes.riderPasswordResetSuccess
                  : AppRoutes.customerPasswordResetSuccess,
            );
          },
        ),
      ),
    );
  }
}
