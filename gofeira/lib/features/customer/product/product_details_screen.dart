import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/illustration.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../data/mock_catalog.dart';
import '../home/sheets/wholesale_order_sheet.dart';
import '../models/product.dart';
import '../state/shop_controller.dart';
import '../widgets/payment_protection_banner.dart';
import '../widgets/price_tier_table.dart';
import '../widgets/select_chip.dart';

class ProductDetailsArgs {
  const ProductDetailsArgs({required this.productId, required this.mode});

  final String productId;
  final ShopMode mode;
}

/// Returned when the screen closes because the shopper tapped the basket.
enum ProductDetailsResult { openCart }

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.args});

  final ProductDetailsArgs args;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  static const _heroHeight = 300.0;
  static const _maxRetailQty = 99;

  late final Product _product = MockCatalog.byId(widget.args.productId);
  ShopMode get _mode => widget.args.mode;
  bool get _wholesale => _mode == ShopMode.wholesale;

  late int _sizeIndex = _product.retail?.defaultIndex ?? 0;
  late int _qty = _wholesale ? _product.wholesale!.minQty : 1;
  bool _descriptionOpen = true;

  RetailSize get _size => _product.retail!.options[_sizeIndex];

  int get _unitPrice => _wholesale
      ? _product.wholesale!.priceFor(_qty) ?? _product.wholesale!.startingPrice
      : _size.price;

  void _addToCart() {
    final shop = ShopScope.read(context);
    if (shop.mode == null) shop.setMode(_mode);
    shop.addToCart(_product, _mode, _qty, size: _wholesale ? null : _size);
    final what = _wholesale
        ? '$_qty ${_product.wholesale!.unitFor(_qty)} of ${_product.name} '
              'added to your bulk order'
        : '${_product.name} added to cart';
    AppToast.show(context, what, type: ToastType.success);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final heroColor = _wholesale ? const Color(0xFFFFF3D6) : _product.tint;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: _heroHeight + topInset,
              child: ColoredBox(color: heroColor),
            ),
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: _heroHeight + topInset,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(60, topInset + 30, 60, 46),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.85, end: 1),
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: Illustration(
                          _product.art,
                          semanticLabel: _product.name,
                        ),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -26),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
                      child: _wholesale ? _buildWholesale() : _buildRetail(),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: topInset + 8,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  _CircleButton(
                    icon: Icons.arrow_back,
                    tooltip: 'Back',
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  _CartButton(
                    onTap: () => Navigator.of(
                      context,
                    ).pop(ProductDetailsResult.openCart),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: _BottomBar(
          child: _wholesale ? _wholesaleBar() : _retailBar(),
        ),
      ),
    );
  }

  Widget _buildRetail() {
    final retail = _product.retail!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _product.category.label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        _Title(_product.name),
        const SizedBox(height: 6),
        Text(
          _size.unit,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        _Price(formatNaira(_size.price)),
        if (retail.options.length > 1) ...[
          const SizedBox(height: 18),
          const _SectionLabel('Size'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < retail.options.length; i++)
                SelectChip(
                  label: retail.options[i].label,
                  style: SelectChipStyle.outlined,
                  selected: i == _sizeIndex,
                  onTap: () => setState(() => _sizeIndex = i),
                ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        const Divider(height: 1, color: AppColors.divider),
        _Description(
          text: _product.description,
          open: _descriptionOpen,
          onToggle: () => setState(() => _descriptionOpen = !_descriptionOpen),
        ),
        const Divider(height: 1, color: AppColors.divider),
        const SizedBox(height: 16),
        _MarketRow(name: _product.market, area: _product.marketArea),
        const SizedBox(height: 16),
        const Divider(height: 1, color: AppColors.divider),
        const SizedBox(height: 16),
        const PaymentProtectionBanner(),
        const SizedBox(height: 18),
        const _InfoRow(
          title: 'Delivery Location',
          subtitle: 'To Ikeja, Lagos',
          value: 'Within 2 hrs',
        ),
      ],
    );
  }

  Widget _buildWholesale() {
    final offer = _product.wholesale!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            'Min. order ${offer.minQty} ${offer.unitFor(offer.minQty)}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        _Title(_product.name),
        const SizedBox(height: 6),
        Text(
          '${offer.packSize} · from ${offer.supplier}',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _Price(formatNaira(_unitPrice)),
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 4),
              child: Text(
                '/ ${offer.unitSingular} at your quantity',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        if (_product.description.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            _product.description,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: 18),
        PriceTierTable(offer: offer, qty: _qty),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                'Quantity (${offer.unitPlural})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            QtyStepper(
              value: _qty,
              onDecrement: _qty > offer.minQty
                  ? () => setState(() => _qty--)
                  : null,
              onIncrement: _qty < maxWholesaleQty
                  ? () => setState(() => _qty++)
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Divider(height: 1, color: AppColors.divider),
        const SizedBox(height: 14),
        const _InfoRow(
          title: 'Delivery Location',
          subtitle: 'To Ikeja, Lagos',
          value: 'Within 2 hrs',
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.divider),
        const SizedBox(height: 12),
        const _InfoRow(title: 'Freight', value: 'Quoted at checkout'),
      ],
    );
  }

  Widget _retailBar() {
    return Row(
      children: [
        QtyStepper(
          value: _qty,
          onDecrement: _qty > 1 ? () => setState(() => _qty--) : null,
          onIncrement: _qty < _maxRetailQty
              ? () => setState(() => _qty++)
              : null,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: PrimaryButton(
            label: 'Add to cart · ${formatNaira(_unitPrice * _qty)}',
            onPressed: _addToCart,
          ),
        ),
      ],
    );
  }

  Widget _wholesaleBar() {
    return Row(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Total',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            Text(
              formatNaira(_unitPrice * _qty),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: PrimaryButton(
            label: 'Add to bulk order',
            onPressed: _addToCart,
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          child: child,
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
      ),
    );
  }
}

class _Price extends StatelessWidget {
  const _Price(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Text(
        text,
        key: ValueKey(text),
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _Description extends StatelessWidget {
  const _Description({
    required this.text,
    required this.open,
    required this.onToggle,
  });

  final String text;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                const Expanded(child: _SectionLabel('Description')),
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: open
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _MarketRow extends StatelessWidget {
  const _MarketRow({required this.name, required this.area});

  final String name;
  final String area;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.storefront_outlined,
          size: 28,
          color: AppColors.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                area,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const Tooltip(
          message: 'Verified market',
          child: Icon(
            Icons.verified_user_outlined,
            size: 22,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.title, required this.value, this.subtitle});

  final String title;
  final String? subtitle;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 1,
        shadowColor: Colors.black26,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 42,
            width: 42,
            child: Icon(icon, size: 20, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = ShopScope.of(context).cartCount;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _CircleButton(
          icon: Icons.shopping_basket_outlined,
          tooltip: 'Basket',
          onTap: onTap,
        ),
        if (count > 0)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.brandOrange,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
