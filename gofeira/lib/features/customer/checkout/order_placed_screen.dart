import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../models/placed_order.dart';
import '../orders/widgets/order_tracker.dart';
import '../state/shop_controller.dart';

/// How the shopper left the order-placed screen.
enum OrderPlacedAction { trackOrder, continueShopping }

class OrderPlacedScreen extends StatefulWidget {
  const OrderPlacedScreen({super.key, required this.order});

  final PlacedOrder order;

  @override
  State<OrderPlacedScreen> createState() => _OrderPlacedScreenState();
}

class _OrderPlacedScreenState extends State<OrderPlacedScreen> {
  bool _recorded = false;
  Animation<double>? _routeAnimation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Record the order (which empties the basket) once this screen fully
    // covers checkout, so checkout doesn't visibly change underneath.
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      // Not during build: listeners would rebuild mid-frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => _record());
    } else {
      _routeAnimation ??= animation..addStatusListener(_onRouteStatus);
    }
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status.isCompleted) _record();
  }

  void _record() {
    if (_recorded || !mounted) return;
    _recorded = true;
    ShopScope.read(context).completeOrder(widget.order);
  }

  void _leave(OrderPlacedAction action) {
    _record();
    Navigator.of(context).pop(action);
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return PopScope(
      // System back counts as "Continue shopping".
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(OrderPlacedAction.continueShopping);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                  children: [
                    Center(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack,
                        builder: (context, t, child) =>
                            Transform.scale(scale: t, child: child),
                        child: Container(
                          height: 76,
                          width: 76,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 40,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Order placed!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Order #${order.number} · arriving ${order.arrival}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    OrderTracker(order: order),
                    const SizedBox(height: 12),
                    DeliveryCodeCard(code: order.deliveryCode),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  children: [
                    PrimaryButton(
                      label: 'Track order',
                      onPressed: () => _leave(OrderPlacedAction.trackOrder),
                    ),
                    const SizedBox(height: 10),
                    SecondaryButton(
                      label: 'Continue shopping',
                      onPressed: () =>
                          _leave(OrderPlacedAction.continueShopping),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
