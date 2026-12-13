import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.isPassword = false,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  /// Obscures the text and shows an eye toggle on the right.
  final bool isPassword;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      keyboardType: widget.isPassword
          ? TextInputType.visiblePassword
          : widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      obscureText: widget.isPassword && _obscured,
      obscuringCharacter: '*',
      enableSuggestions: !widget.isPassword,
      autocorrect: !widget.isPassword,
      style: TextStyle(
        fontSize: 15,
        color: AppColors.textPrimary,
        letterSpacing: widget.isPassword && _obscured ? 2 : null,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: const TextStyle(
          fontSize: 15,
          color: AppColors.textHint,
          letterSpacing: 0,
        ),
        filled: true,
        fillColor: Colors.white,
        hoverColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        prefixIcon: widget.prefixIcon == null
            ? const SizedBox(width: 16)
            : Padding(
                padding: const EdgeInsets.only(left: 16, right: 10),
                child: Icon(
                  widget.prefixIcon,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
              ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0),
        suffixIcon: widget.isPassword
            ? IconButton(
                onPressed: () => setState(() => _obscured = !_obscured),
                icon: Icon(
                  _obscured
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              )
            : null,
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.primary, 1.2),
        border: border(AppColors.border),
      ),
    );
  }
}
