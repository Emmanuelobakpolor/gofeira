import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/api/auth_api.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/gofeira_logo.dart';
import '../../../core/widgets/primary_button.dart';
import 'otp_verification_screen.dart';

class CustomerSignupScreen extends StatefulWidget {
  const CustomerSignupScreen({super.key});

  @override
  State<CustomerSignupScreen> createState() => _CustomerSignupScreenState();
}

class _CustomerSignupScreenState extends State<CustomerSignupScreen> {
  static final _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  late final TapGestureRecognizer _signInRecognizer = TapGestureRecognizer()
    ..onTap = _onSignIn;

  bool get _canSubmit =>
      _nameController.text.trim().isNotEmpty &&
      _emailPattern.hasMatch(_emailController.text.trim());

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _signInRecognizer.dispose();
    super.dispose();
  }

  bool _busy = false;

  Future<void> _verifyEmail() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final email = _emailController.text.trim();
    try {
      await AuthApi.signup(fullName: _nameController.text.trim(), email: email);
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        AppRoutes.customerOtp,
        arguments: OtpArgs(sentTo: email, purpose: OtpPurpose.signup),
      );
    } on ApiException catch (e) {
      if (mounted) AppToast.show(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onSignIn() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.customerLogin);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                const Center(child: GofeiraLogo()),
                const SizedBox(height: 32),
                const Text(
                  'Let’s get you onboard.',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Kindly Provide the necessary information request.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),
                AppTextField(
                  controller: _nameController,
                  hintText: 'Full name',
                  prefixIcon: Icons.person_outline,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emailController,
                  hintText: 'Email',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.go,
                  autofillHints: const [AutofillHints.email],
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    if (_canSubmit) _verifyEmail();
                  },
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Verify email',
                  isLoading: _busy,
                  onPressed: _canSubmit ? _verifyEmail : null,
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text.rich(
                    TextSpan(
                      text: 'Already have an account? ',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      children: [
                        TextSpan(
                          text: 'Sign in',
                          recognizer: _signInRecognizer,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
