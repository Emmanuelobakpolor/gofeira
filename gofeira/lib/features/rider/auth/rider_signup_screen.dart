import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../auth/customer/otp_verification_screen.dart';
import '../models/rider_application.dart';
import '../widgets/rider_widgets.dart';

class RiderSignupScreen extends StatefulWidget {
  const RiderSignupScreen({super.key});

  @override
  State<RiderSignupScreen> createState() => _RiderSignupScreenState();
}

class _RiderSignupScreenState extends State<RiderSignupScreen> {
  static final _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();

  bool get _canSubmit =>
      _name.text.trim().split(RegExp(r'\s+')).length >= 2 &&
      NigerianPhoneFormatter.digits(_phone.text).length == 10 &&
      _emailPattern.hasMatch(_email.text.trim());

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _createAccount() {
    FocusScope.of(context).unfocus();
    final rider = RiderApplication(
      fullName: _name.text.trim(),
      phone: _phone.text,
      email: _email.text.trim(),
    );
    // Frontend only: no SMS is sent; go straight to code entry.
    Navigator.of(context).pushNamed(
      AppRoutes.riderOtp,
      arguments: OtpArgs(
        sentTo: rider.internationalPhone,
        purpose: OtpPurpose.riderSignup,
        rider: rider,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    void refresh() => setState(() {});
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
                const RiderHeader(),
                const SizedBox(height: 20),
                const RiderTitle(
                  'Let’s get you started',
                  'Create your rider account. You’ll verify your identity '
                      'before your first shift.',
                ),
                const SizedBox(height: 24),
                RiderTextField(
                  controller: _name,
                  label: 'Full legal name',
                  helper: 'Use the name on your identity document.',
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  onChanged: refresh,
                ),
                const SizedBox(height: 14),
                RiderTextField.phone(controller: _phone, onChanged: refresh),
                const SizedBox(height: 14),
                RiderTextField(
                  controller: _email,
                  label: 'Email address',
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.done,
                  onChanged: refresh,
                ),
                const SizedBox(height: 20),
                const RiderNote(
                  icon: Icons.lock_outline,
                  title: 'Your details stay private',
                  message:
                      'We use your information to verify your application '
                      'and support your deliveries.',
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Create account',
                  onPressed: _canSubmit ? _createAccount : null,
                ),
                const SizedBox(height: 10),
                SecondaryButton(
                  label: 'Sign in instead',
                  onPressed: () => Navigator.of(
                    context,
                  ).pushReplacementNamed(AppRoutes.riderLogin),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
