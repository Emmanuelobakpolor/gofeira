import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/primary_button.dart';

class PaymentGatewayArgs {
  const PaymentGatewayArgs({required this.email, required this.amount});

  final String email;
  final int amount;
}

enum _TestCard {
  success('Success', '4081'),
  bankAuth('Bank Auth', '0409'),
  declined('Declined', '4448');

  const _TestCard(this.label, this.last4);

  final String label;
  final String last4;
}

enum _Stage { choosing, processing, authorizing, paid }

/// Stand-in for the payment provider's hosted checkout, in test mode. The
/// real provider page replaces this once payments are wired up. Pops with
/// `true` once paid.
class PaymentGatewayScreen extends StatefulWidget {
  const PaymentGatewayScreen({super.key, required this.args});

  final PaymentGatewayArgs args;

  @override
  State<PaymentGatewayScreen> createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen> {
  _TestCard? _card;
  _Stage _stage = _Stage.choosing;
  bool _declined = false;

  bool get _busy => _stage != _Stage.choosing;

  /// "NGN 24,000.00"
  String get _amount {
    final digits = widget.args.amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return 'NGN $buffer.00';
  }

  Future<void> _wait(int ms) => Future.delayed(Duration(milliseconds: ms));

  Future<void> _pay() async {
    final card = _card;
    if (card == null) return;
    setState(() {
      _stage = _Stage.processing;
      _declined = false;
    });
    await _wait(1200);
    if (!mounted) return;

    if (card == _TestCard.declined) {
      setState(() {
        _stage = _Stage.choosing;
        _declined = true;
      });
      return;
    }
    if (card == _TestCard.bankAuth) {
      setState(() => _stage = _Stage.authorizing);
      await _wait(1800);
      if (!mounted) return;
    }
    setState(() => _stage = _Stage.paid);
    await _wait(900);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _stage == _Stage.paid
                ? _Paid(amount: _amount)
                : _buildForm(context),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Padding(
      key: const ValueKey('form'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFF0BA4DB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.payments_outlined,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    widget.args.email,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      text: 'Pay ',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                      children: [
                        TextSpan(
                          text: _amount,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 16),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1D6),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'TEST',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  color: Color(0xFFB57700),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Use any of the test cards below to complete this payment',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          for (final card in _TestCard.values) ...[
            _TestCardTile(
              card: card,
              selected: _card == card,
              onTap: _busy
                  ? null
                  : () => setState(() {
                      _card = card;
                      _declined = false;
                    }),
            ),
            const SizedBox(height: 10),
          ],
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _declined
                ? Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.errorLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 18,
                          color: AppColors.error,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'This card was declined. Try another card.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          const SizedBox(height: 6),
          PrimaryButton(
            label: 'Pay $_amount',
            isLoading: _busy,
            onPressed: _card == null ? null : _pay,
          ),
          if (_stage == _Stage.authorizing) ...[
            const SizedBox(height: 10),
            const Text(
              'Waiting for your bank to approve…',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              onPressed: _busy
                  ? null
                  : () => AppToast.show(
                      context,
                      'Only the test cards work in test mode',
                      type: ToastType.info,
                    ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
              ),
              child: const Text('Use another card'),
            ),
          ),
          const Spacer(),
          Center(
            child: OutlinedButton.icon(
              onPressed: _busy ? null : () => Navigator.of(context).pop(false),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              icon: const Icon(Icons.close, size: 14),
              label: const Text('Cancel Payment'),
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 13, color: AppColors.textHint),
              SizedBox(width: 4),
              Text(
                'Secured payment · test mode',
                style: TextStyle(fontSize: 11, color: AppColors.textHint),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TestCardTile extends StatelessWidget {
  const _TestCardTile({
    required this.card,
    required this.selected,
    required this.onTap,
  });

  final _TestCard card;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF2FAF4) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? AppColors.brandGreen : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 16,
                width: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.brandGreen : AppColors.border,
                    width: selected ? 5 : 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                card.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Ends in ${card.last4}',
                style: const TextStyle(fontSize: 11, color: AppColors.textHint),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Paid extends StatelessWidget {
  const _Paid({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('paid'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.5, end: 1),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Container(
              height: 64,
              width: 64,
              decoration: const BoxDecoration(
                color: AppColors.brandGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, size: 34, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Payment successful',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
