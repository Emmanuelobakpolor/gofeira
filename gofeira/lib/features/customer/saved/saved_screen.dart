import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/mock_catalog.dart';
import '../home/widgets/product_card.dart';
import '../models/product.dart';
import '../shop_actions.dart';
import '../state/shop_controller.dart';
import '../widgets/location_pill.dart';

/// Saved tab. Unliking an item takes it off the list straight away, with
/// an Undo in case it was a mistap.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key, required this.onBrowse});

  /// "Browse markets" on the empty state.
  final VoidCallback onBrowse;

  void _unsave(BuildContext context, Product product) {
    final shop = ShopScope.read(context)..toggleSaved(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0B3D12),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 3),
          persist: false,
          content: Text(
            '${product.name} removed from saved',
            style: const TextStyle(fontSize: 13, color: Colors.white),
          ),
          action: SnackBarAction(
            label: 'Undo',
            textColor: Colors.white,
            onPressed: () {
              if (!shop.isSaved(product)) shop.toggleSaved(product);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final mode = shop.effectiveMode;
    final byId = {for (final p in MockCatalog.products) p.id: p};
    // Newest saves first; items not sold in this mode are left out.
    final products = [
      for (final id in shop.savedIds.reversed) ?byId[id],
    ].where((p) => p.availableIn(mode)).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Align(
              alignment: Alignment.centerRight,
              child: LocationPill(),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: products.isEmpty
                  ? _NothingSaved(onBrowse: onBrowse)
                  : ListView(
                      key: const ValueKey('saved'),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      children: [
                        const Text(
                          'Saved Items',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${products.length} '
                          '${products.length == 1 ? 'item' : 'items'} from '
                          '${shop.location.area.name} markets',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _SavedGrid(
                          products: products,
                          mode: mode,
                          onUnsave: (product) => _unsave(context, product),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedGrid extends StatelessWidget {
  const _SavedGrid({
    required this.products,
    required this.mode,
    required this.onUnsave,
  });

  final List<Product> products;
  final ShopMode mode;
  final ValueChanged<Product> onUnsave;

  static const _gap = 14.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - _gap) / 2;
        return Wrap(
          spacing: _gap,
          runSpacing: 20,
          children: [
            for (final product in products)
              _LeavingCard(
                key: ValueKey(product.id),
                width: width,
                onGone: () => onUnsave(product),
                builder: (leave) => ProductCard(
                  product: product,
                  mode: mode,
                  width: width,
                  onSaveTap: leave,
                  onAdd: () => addProductToCart(context, product),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Shrinks and fades a card out before it is removed from the list.
class _LeavingCard extends StatefulWidget {
  const _LeavingCard({
    super.key,
    required this.width,
    required this.onGone,
    required this.builder,
  });

  final double width;
  final VoidCallback onGone;

  /// Builds the card; the callback starts the exit.
  final Widget Function(VoidCallback leave) builder;

  @override
  State<_LeavingCard> createState() => _LeavingCardState();
}

class _LeavingCardState extends State<_LeavingCard> {
  bool _leaving = false;

  void _leave() {
    if (!_leaving) setState(() => _leaving = true);
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: _leaving,
      child: AnimatedScale(
        scale: _leaving ? 0.85 : 1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeIn,
        child: AnimatedOpacity(
          opacity: _leaving ? 0 : 1,
          duration: const Duration(milliseconds: 220),
          onEnd: () {
            if (_leaving) widget.onGone();
          },
          child: widget.builder(_leave),
        ),
      ),
    );
  }
}

class _NothingSaved extends StatelessWidget {
  const _NothingSaved({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey('empty'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.6, end: 1),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutBack,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: Container(
                        height: 76,
                        width: 76,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite_border,
                          size: 32,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Nothing saved yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tap the heart on any item to keep it here for later.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          PrimaryButton(label: 'Browse markets', onPressed: onBrowse),
        ],
      ),
    );
  }
}
