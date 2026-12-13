import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/api/auth_api.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/otp_input.dart';
import '../../rider/models/rider_application.dart';
import '../widgets/auth_app_bar.dart';

enum OtpPurpose { signup, passwordReset, riderSignup, riderPasswordReset }

class OtpArgs {
  const OtpArgs({required this.sentTo, required this.purpose, this.rider});

  /// Email address, or phone number for riders.
  final String sentTo;
  final OtpPurpose purpose;

  /// Set when [purpose] is [OtpPurpose.riderSignup].
  final RiderApplication? rider;
}

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key, required this.args});

  final OtpArgs args;

  String get sentTo => args.sentTo;

  bool get isPhone => args.purpose == OtpPurpose.riderSignup;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  static const _codeLength = 6;
  static const _resendSeconds = 30;

  /// Riders sign up with a phone number and have no API yet, so their flow
  /// still accepts this code. Customers verify against the server.
  static const _mockValidCode = '123456';

  final _codeController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _resendSeconds;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
      }
      setState(() => _secondsLeft--);
    });
  }

  /// Which server-side code this screen checks, or null for the rider flow.
  OtpKind? get _kind => switch (widget.args.purpose) {
    OtpPurpose.signup => OtpKind.signup,
    OtpPurpose.passwordReset => OtpKind.reset,
    _ => null,
  };

  Future<void> _resendCode() async {
    final kind = _kind;
    try {
      if (kind != null) await AuthApi.resendCode(widget.sentTo, kind);
    } on ApiException catch (e) {
      if (mounted) AppToast.show(context, e.message);
      return;
    }
    if (!mounted) return;
    _codeController.clear();
    _startCountdown();
    AppToast.show(
      context,
      'A new code has been sent to ${widget.sentTo}',
      type: ToastType.success,
    );
  }

  Future<void> _onCompleted(String code) async {
    final kind = _kind;
    if (kind != null) {
      try {
        await AuthApi.verifyCode(widget.sentTo, kind, code);
      } on ApiException catch (e) {
        if (!mounted) return;
        _codeController.clear();
        AppToast.show(context, e.message);
        return;
      }
    } else if (code != _mockValidCode) {
      AppToast.show(context, 'Incorrect otp. Use correct otp');
      return;
    }
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    final navigator = Navigator.of(context);
    switch (widget.args.purpose) {
      case OtpPurpose.signup:
        navigator.pushReplacementNamed(AppRoutes.customerCreatePassword);
      case OtpPurpose.passwordReset:
        navigator.pushReplacementNamed(
          AppRoutes.customerResetPassword,
          arguments: widget.sentTo,
        );
      case OtpPurpose.riderSignup:
        navigator.pushReplacementNamed(
          AppRoutes.riderCreatePassword,
          arguments: widget.args.rider,
        );
      case OtpPurpose.riderPasswordReset:
        navigator.pushReplacementNamed(
          AppRoutes.riderResetPassword,
          arguments: widget.sentTo,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AuthAppBar(title: 'OTP verification'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 28),
              Text(
                widget.isPhone ? 'Verify your phone' : 'Enter the code',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  text: widget.isPhone
                      ? 'Enter the $_codeLength-digit code sent to '
                      : 'Type in the $_codeLength-digit code sent to ',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                  children: [
                    TextSpan(
                      text: widget.sentTo,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.isPhone) const TextSpan(text: '.'),
                  ],
                ),
              ),
              if (widget.isPhone) ...[
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.sms_outlined,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Check your SMS',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Enter the latest six-digit code.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),
              OtpInput(
                controller: _codeController,
                length: _codeLength,
                onCompleted: _onCompleted,
              ),
              const SizedBox(height: 24),
              _secondsLeft > 0
                  ? Text.rich(
                      TextSpan(
                        text: 'Resend code in ',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: '${_secondsLeft}s',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Material(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: _resendCode,
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Text(
                            'Resend code',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
