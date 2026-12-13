import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../auth/customer/otp_verification_screen.dart';
import '../widgets/rider_widgets.dart';

class RiderForgotPasswordScreen extends StatefulWidget {
  const RiderForgotPasswordScreen({super.key});

  @override
  State<RiderForgotPasswordScreen> createState() =>
      _RiderForgotPasswordScreenState();
}

class _RiderForgotPasswordScreenState extends State<RiderForgotPasswordScreen> {
  static final _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  final _email = TextEditingController();

  bool get _canSubmit => _emailPattern.hasMatch(_email.text.trim());

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _sendCode() {
    FocusScope.of(context).unfocus();
    // TODO: Call the rider forgot-password endpoint.
    Navigator.of(context).pushNamed(
      AppRoutes.riderOtp,
      arguments: OtpArgs(
        sentTo: _email.text.trim(),
        purpose: OtpPurpose.riderPasswordReset,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const RiderHeader(),
                      const SizedBox(height: 20),
                      const RiderTitle(
                        'Forgot password',
                        'We’ll send an OTP to your email so you can reset '
                            'your password.',
                      ),
                      const SizedBox(height: 24),
                      RiderTextField(
                        controller: _email,
                        label: 'Email address',
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.go,
                        onChanged: () => setState(() {}),
                        onSubmitted: () {
                          if (_canSubmit) _sendCode();
                        },
                      ),
                      const SizedBox(height: 16),
                      const RiderNote(
                        icon: Icons.lock_outline,
                        title: 'Your details stay private',
                        message:
                            'Use the email on your rider account. We only use '
                            'it to verify it’s you.',
                      ),
                    ],
                  ),
                ),
              ),
              PrimaryButton(
                label: 'Send code',
                onPressed: _canSubmit ? _sendCode : null,
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                label: 'Back to login',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
