import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gofeira_logo.dart';

/// Back chevron (when there is somewhere to go back to) with the logo
/// centred, as on every rider screen.
class RiderHeader extends StatelessWidget {
  const RiderHeader({super.key, this.trailing});

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return SizedBox(
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (canPop)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              ),
            ),
          const GofeiraLogo(height: 30),
          if (trailing != null)
            Align(alignment: Alignment.centerRight, child: trailing),
        ],
      ),
    );
  }
}

/// Screen title with a short line underneath.
class RiderTitle extends StatelessWidget {
  const RiderTitle(this.title, this.subtitle, {super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            height: 1.4,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Soft green card with a bold green heading, used for reassurance and
/// "what happens next" notes.
class RiderNote extends StatelessWidget {
  const RiderNote({
    super.key,
    required this.title,
    required this.message,
    this.icon,
  });

  final String title;
  final String message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8F3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Outlined field with its label inside the border, as in the rider
/// designs. [isPassword] hides the text behind an eye toggle.
class RiderTextField extends StatefulWidget {
  const RiderTextField({
    super.key,
    required this.controller,
    required this.label,
    this.onChanged,
    this.onSubmitted,
    this.helper,
    this.prefix,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.inputFormatters,
    this.isPassword = false,
  });

  /// Phone number field with the +234 prefix and grouping.
  const RiderTextField.phone({
    super.key,
    required this.controller,
    this.label = 'Phone number',
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.next,
  }) : helper = null,
       prefix = const _CountryCode(),
       keyboardType = TextInputType.phone,
       textCapitalization = TextCapitalization.none,
       autofillHints = const [AutofillHints.telephoneNumberNational],
       inputFormatters = const [NigerianPhoneFormatter()],
       isPassword = false;

  final TextEditingController controller;
  final String label;
  final VoidCallback? onChanged;
  final VoidCallback? onSubmitted;
  final String? helper;
  final Widget? prefix;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final bool isPassword;

  @override
  State<RiderTextField> createState() => _RiderTextFieldState();
}

class _RiderTextFieldState extends State<RiderTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    final hidden = widget.isPassword && _obscured;
    return TextField(
      controller: widget.controller,
      onChanged: (_) => widget.onChanged?.call(),
      onSubmitted: (_) => widget.onSubmitted?.call(),
      keyboardType: widget.isPassword
          ? TextInputType.visiblePassword
          : widget.keyboardType,
      textCapitalization: widget.textCapitalization,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      obscureText: hidden,
      enableSuggestions: !widget.isPassword,
      autocorrect: !widget.isPassword,
      style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: widget.label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondary,
        ),
        floatingLabelStyle: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondary,
        ),
        helperText: widget.helper,
        helperStyle: const TextStyle(fontSize: 11, color: AppColors.textHint),
        prefixIcon: widget.prefix,
        prefixIconConstraints: const BoxConstraints(minWidth: 0),
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: hidden ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _obscured = !_obscured),
                icon: Icon(
                  hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.primary, 1.2),
        border: border(AppColors.border),
      ),
    );
  }
}

/// Keeps digits only, drops the trunk 0 people type out of habit
/// ("0803…"), caps at ten digits and groups them as "803 456 7801".
class NigerianPhoneFormatter extends TextInputFormatter {
  const NigerianPhoneFormatter();

  /// The digits of a formatted number, e.g. "8034567801".
  static String digits(String text) => text.replaceAll(' ', '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) digits = digits.substring(1);
    if (digits.length > 10) digits = digits.substring(0, 10);

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 3 || i == 6) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Nigerian flag and +234 in front of the phone number.
class _CountryCode extends StatelessWidget {
  const _CountryCode();

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF008751);
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: 'Nigeria',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 12,
                width: 18,
                child: Row(
                  children: [
                    Expanded(child: Container(color: green)),
                    Expanded(
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          border: Border.symmetric(
                            horizontal: BorderSide(
                              color: AppColors.border,
                              width: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: Container(color: green)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            '+234',
            style: TextStyle(fontSize: 15, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
