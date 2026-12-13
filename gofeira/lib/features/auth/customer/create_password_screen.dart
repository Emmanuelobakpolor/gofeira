import 'package:flutter/material.dart';

import '../../../core/api/auth_api.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_toast.dart';
import '../widgets/account_created_sheet.dart';
import '../widgets/auth_app_bar.dart';
import '../widgets/password_setup_form.dart';

/// Final signup step: set a password, then show the success sheet.
class CreatePasswordScreen extends StatelessWidget {
  const CreatePasswordScreen({super.key});

  Future<void> _onSubmit(BuildContext context, String password) async {
    try {
      await AuthApi.setPassword(password);
    } on ApiException catch (e) {
      if (context.mounted) AppToast.show(context, e.message);
      return;
    }
    if (!context.mounted) return;
    showAccountCreatedSheet(
      context,
      message:
          'Now you can proceed to your dashboard to order your items on '
          'Gofeira.',
      onProceed: () => Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.customerDashboard, (_) => false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AuthAppBar(title: 'Secure account'),
      body: SafeArea(
        child: PasswordSetupForm(
          title: 'You will need a password',
          subtitle:
              'Create an 8-character long password to secure your account.',
          onSubmit: (password) => _onSubmit(context, password),
        ),
      ),
    );
  }
}
