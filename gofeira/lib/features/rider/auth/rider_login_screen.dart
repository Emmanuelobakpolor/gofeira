import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/gofeira_logo.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../state/rider_controller.dart';
import '../widgets/rider_widgets.dart';

/// Rider sign in with phone number and password.
class RiderLoginScreen extends StatefulWidget {
  const RiderLoginScreen({super.key});

  @override
  State<RiderLoginScreen> createState() => _RiderLoginScreenState();
}

class _RiderLoginScreenState extends State<RiderLoginScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  late final TapGestureRecognizer _supportRecognizer = TapGestureRecognizer()
    ..onTap = _contactSupport;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    _supportRecognizer.dispose();
    super.dispose();
  }

  void _contactSupport() => AppToast.show(
    context,
    'Rider support is coming soon',
    type: ToastType.info,
  );

  void _signIn() {
    FocusScope.of(context).unfocus();
    if (NigerianPhoneFormatter.digits(_phone.text).length != 10) {
      AppToast.show(context, 'Enter your 10-digit phone number');
      return;
    }
    if (_password.text.isEmpty) {
      AppToast.show(context, 'Enter your password');
      return;
    }
    // TODO: Call the rider sign-in endpoint.
    RiderScope.read(context).signIn();
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.riderHome, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (Navigator.of(context).canPop())
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    ),
                  )
                else
                  const SizedBox(height: 24),
                const SizedBox(height: 12),
                const RiderTitle(
                  'Welcome back',
                  'Sign in to collect and deliver customer orders across '
                      'Lagos.',
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F8F3),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GofeiraLogo(height: 30),
                      SizedBox(height: 8),
                      Text(
                        'Fresh from market. Delivered with care.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                RiderTextField.phone(controller: _phone),
                const SizedBox(height: 14),
                RiderTextField(
                  controller: _password,
                  label: 'Password',
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: _signIn,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.riderForgotPassword),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                    ),
                    child: const Text(
                      'Forgot password?',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const RiderNote(
                  icon: Icons.verified_user_outlined,
                  title: 'A safer way to deliver',
                  message:
                      'Your ID and licence must be approved before you can '
                      'receive deliveries.',
                ),
                const SizedBox(height: 14),
                Text.rich(
                  TextSpan(
                    text: 'Having trouble signing in? ',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      TextSpan(
                        text: 'Contact rider support.',
                        recognizer: _supportRecognizer,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                PrimaryButton(label: 'Sign in', onPressed: _signIn),
                const SizedBox(height: 10),
                SecondaryButton(
                  label: 'Create a rider account',
                  onPressed: () => Navigator.of(
                    context,
                  ).pushReplacementNamed(AppRoutes.riderSignup),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
