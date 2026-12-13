import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../dashboard/customer_dashboard_screen.dart';
import '../../dashboard/widgets/dashboard_nav_bar.dart';
import '../../models/product.dart';
import '../../product/product_details_screen.dart';
import '../../state/shop_controller.dart';
import 'product_image.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.mode,
    required this.onAdd,
    this.width = 132,
    this.onSaveTap,
  });

  final Product product;
  final ShopMode mode;
  final VoidCallback onAdd;
  final double width;

  /// Overrides the heart's default save/unsave, e.g. to animate removal.
  final VoidCallback? onSaveTap;

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final saved = shop.isSaved(product);
    final wholesale = mode == ShopMode.wholesale ? product.wholesale : null;
    final price = wholesale?.startingPrice ?? product.retail!.price;
    final unit = wholesale?.packSize ?? product.retail!.unit;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openProductDetails(context, product, mode),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: ProductImage(product: product)),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: _SaveButton(
                      saved: saved,
                      onTap: onSaveTap ?? () => shop.toggleSaved(product),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: _AddButton(onTap: onAdd),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.category.singular,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const Icon(
                  Icons.star_rounded,
                  size: 13,
                  color: AppColors.brandOrange,
                ),
                const SizedBox(width: 2),
                Text(
                  product.rating.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  formatNaira(price),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (wholesale != null) ...[
                  const SizedBox(width: 6),
                  // Shrinks rather than wrapping so every card keeps one height.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: _MinOrderTag(wholesale: wholesale),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 2),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              unit,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens [product]'s details. If the shopper leaves through the basket
/// button, the dashboard switches to the Cart tab.
Future<void> openProductDetails(
  BuildContext context,
  Product product,
  ShopMode mode,
) async {
  // The "Now shopping…" toast belongs to Home only.
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  final result = await Navigator.of(context).pushNamed(
    AppRoutes.customerProduct,
    arguments: ProductDetailsArgs(productId: product.id, mode: mode),
  );
  if (result == ProductDetailsResult.openCart && context.mounted) {
    CustomerDashboardScreen.selectTab(context, DashboardTab.cart);
  }
}

class _MinOrderTag extends StatelessWidget {
  const _MinOrderTag({required this.wholesale});

  final WholesaleOffer wholesale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D6),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        'Min. ${wholesale.minQty} ${wholesale.unitFor(wholesale.minQty)}',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Color(0xFFB57700),
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.saved, required this.onTap});

  final bool saved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: saved ? 'Remove from saved' : 'Save',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 26,
          width: 26,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              saved ? Icons.favorite : Icons.favorite_border,
              key: ValueKey(saved),
              size: 15,
              color: saved ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Green "+" that gives a small bounce when tapped.
class _AddButton extends StatefulWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.0), weight: 60),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add',
      child: GestureDetector(
        onTap: _handleTap,
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            height: 30,
            width: 30,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.add, size: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
