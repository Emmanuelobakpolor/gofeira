import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// Row of code boxes driven by a single hidden [TextField], so the native
/// number pad, paste and SMS/email autofill all work.
///
/// Earlier digits are masked with a dot; the most recently typed digit stays
/// visible.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.controller,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool autofocus;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput>
    with SingleTickerProviderStateMixin {
  final _focusNode = FocusNode();
  late final AnimationController _cursor = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
    _focusNode.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    _focusNode.dispose();
    _cursor.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    final hasFocus = _focusNode.hasFocus;

    return Stack(
      children: [
        Row(
          children: [
            for (var i = 0; i < widget.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _buildBox(
                  index: i,
                  code: code,
                  isActive: hasFocus && i == code.length,
                ),
              ),
            ],
          ],
        ),
        // Invisible field on top captures taps and keyboard input.
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              autofocus: widget.autofocus,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              maxLength: widget.length,
              showCursor: false,
              enableInteractiveSelection: false,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
              ),
              onChanged: (value) {
                widget.onChanged?.call(value);
                if (value.length == widget.length) {
                  widget.onCompleted?.call(value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBox({
    required int index,
    required String code,
    required bool isActive,
  }) {
    final isFilled = index < code.length;
    final isLatest = index == code.length - 1;
    final isComplete = code.length == widget.length;
    final highlight = isActive || (isComplete && isLatest);

    Widget child;
    if (isActive) {
      child = FadeTransition(
        opacity: _cursor.drive(
          TweenSequence([
            TweenSequenceItem(tween: ConstantTween(1.0), weight: 1),
            TweenSequenceItem(tween: ConstantTween(0.0), weight: 1),
          ]),
        ),
        child: Container(width: 1.5, height: 22, color: AppColors.textPrimary),
      );
    } else if (isFilled && isLatest) {
      child = Text(
        code[index],
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      );
    } else if (isFilled) {
      child = Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: AppColors.textPrimary,
          shape: BoxShape.circle,
        ),
      );
    } else {
      child = const SizedBox.shrink();
    }

    return AspectRatio(
      aspectRatio: 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: highlight ? AppColors.primary : AppColors.border,
            width: highlight ? 1.2 : 1,
          ),
        ),
        child: child,
      ),
    );
  }
}
