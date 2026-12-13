import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/widgets/auth_app_bar.dart';
import '../data/mock_account.dart';
import '../state/shop_controller.dart';
import 'checkout_draft.dart';
import 'order_placed_screen.dart';
import 'payment_gateway_screen.dart';
import 'steps/delivery_step.dart';
import 'steps/pay_step.dart';
import 'steps/prepare_step.dart';
import 'widgets/checkout_widgets.dart';

/// Three-step checkout: Prepare, Delivery, Pay. Once the order is placed it
/// resolves to the [OrderPlacedAction] the shopper leaves the order-placed
/// screen with.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const _steps = ['Prepare', 'Delivery', 'Pay'];

  final _draft = CheckoutDraft();
  int _step = 0;
  bool _forward = true;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _forward = step > _step;
      _step = step;
    });
  }

  void _back() {
    if (_step > 0) {
      _goTo(_step - 1);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  /// Hands over to the payment gateway; a successful payment places the
  /// order.
  Future<void> _pay() async {
    final shop = ShopScope.read(context);
    final paid = await Navigator.of(context).pushNamed(
      AppRoutes.customerPaymentGateway,
      arguments: PaymentGatewayArgs(
        email: MockAccount.email,
        amount: _draft.total(shop),
      ),
    );
    if (!mounted) return;
    if (paid == true) {
      _placeOrder();
    } else {
      AppToast.show(context, 'Payment cancelled', type: ToastType.info);
    }
  }

  void _placeOrder() {
    final order = _draft.buildOrder(ShopScope.read(context));
    // Checkout's result is the next screen's future, so the cart hears how
    // the shopper leaves it ("Track order" opens the Orders tab). The order
    // is recorded (and the basket emptied) by the next screen once its
    // transition ends.
    final next = Completer<OrderPlacedAction?>();
    next.complete(
      Navigator.of(context)
          .pushReplacementNamed(
            AppRoutes.customerOrderPlaced,
            result: next.future,
            arguments: order,
          )
          .then((action) => action as OrderPlacedAction?),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final isLast = _step == _steps.length - 1;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AuthAppBar(
          title: isLast ? 'Review & pay' : 'Checkout',
          onBack: _back,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: CheckoutStepBar(steps: _steps, current: _step),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final incoming = child.key == ValueKey(_step);
                  final from = (incoming == _forward) ? 0.15 : -0.15;
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(from, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: switch (_step) {
                    0 => PrepareStep(draft: _draft),
                    1 => DeliveryStep(draft: _draft),
                    _ => PayStep(draft: _draft),
                  },
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  ListenableBuilder(
                    listenable: _draft,
                    builder: (context, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          formatNaira(_draft.total(shop)),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Continue',
                      trailingIcon: Icons.arrow_forward,
                      onPressed: isLast ? _pay : () => _goTo(_step + 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
