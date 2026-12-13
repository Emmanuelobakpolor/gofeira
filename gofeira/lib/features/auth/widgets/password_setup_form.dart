import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';

/// Password + repeat password fields with the live requirement checklist.
/// Shared by "Secure account" during signup and when resetting a password.
class PasswordSetupForm extends StatefulWidget {
  const PasswordSetupForm({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onSubmit,
    this.footer,
  });

  final String title;
  final String subtitle;
  final ValueChanged<String> onSubmit;

  /// Shown under the Next button, e.g. what happens after signup.
  final Widget? footer;

  @override
  State<PasswordSetupForm> createState() => _PasswordSetupFormState();
}

class _PasswordSetupFormState extends State<PasswordSetupForm> {
  static final _letter = RegExp(r'[A-Za-z]');
  static final _numberOrSymbol = RegExp(r'[^A-Za-z]');
  static const _minLength = 8;

  final _passwordController = TextEditingController();
  final _repeatController = TextEditingController();

  String get _password => _passwordController.text;

  bool get _hasLetter => _letter.hasMatch(_password);
  bool get _hasNumberOrSymbol => _numberOrSymbol.hasMatch(_password);
  bool get _hasMinLength => _password.length >= _minLength;

  bool get _canSubmit =>
      _hasLetter &&
      _hasNumberOrSymbol &&
      _hasMinLength &&
      _repeatController.text == _password;

  @override
  void dispose() {
    _passwordController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    widget.onSubmit(_password);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.subtitle,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          AppTextField(
            controller: _passwordController,
            hintText: 'Password',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _repeatController,
            hintText: 'Repeat password',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (_canSubmit) _submit();
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Password requirement:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          _Requirement(
            label: 'At least one uppercase or lowercase letter',
            met: _hasLetter,
          ),
          _Requirement(
            label: 'Contain a number or a symbol',
            met: _hasNumberOrSymbol,
          ),
          _Requirement(label: 'At least 8 characters', met: _hasMinLength),
          const SizedBox(height: 20),
          PrimaryButton(label: 'Next', onPressed: _canSubmit ? _submit : null),
          if (widget.footer != null) ...[
            const SizedBox(height: 16),
            widget.footer!,
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Requirement extends StatelessWidget {
  const _Requirement({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              met ? Icons.gpp_good : Icons.gpp_good_outlined,
              key: ValueKey(met),
              size: 14,
              color: met ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
