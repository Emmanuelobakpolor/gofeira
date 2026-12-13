import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/gofeira_logo.dart';
import '../data/mock_catalog.dart';
import '../models/product.dart';
import '../shop_actions.dart';
import '../state/shop_controller.dart';
import 'widgets/category_chips.dart';
import 'widgets/hero_banner.dart';
import 'widgets/mode_toggle.dart';
import 'widgets/product_card.dart';
import 'widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  ProductCategory? _category;
  HomeSection? _expandedSection;

  String get _query => _searchController.text.trim().toLowerCase();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _comingSoon(String feature) =>
      AppToast.show(context, '$feature is coming soon', type: ToastType.info);

  ShopMode? _mode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A mode switch (from here, Account or Undo) resets filters that don't
    // apply to the new catalogue.
    final mode = ShopScope.of(context).effectiveMode;
    if (_mode != null && _mode != mode) {
      _expandedSection = null;
      if (_category != null && !_categoriesFor(mode).contains(_category)) {
        _category = null;
      }
    }
    _mode = mode;
  }

  void _onAdd(Product product) => addProductToCart(context, product);

  List<ProductCategory> _categoriesFor(ShopMode mode) => [
    for (final category in ProductCategory.values)
      if (MockCatalog.products.any(
        (p) => p.category == category && p.availableIn(mode),
      ))
        category,
  ];

  List<Product> _productsFor(ShopMode mode) =>
      MockCatalog.products.where((p) => p.availableIn(mode)).toList();

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final mode = shop.effectiveMode;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(
                  onNotifications: () => _comingSoon('Notifications'),
                  location: shop.location.label,
                  onLocation: () => changeShoppingLocation(context),
                ),
                const SizedBox(height: 16),
                _SearchField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  onFilter: () => _comingSoon('Filters'),
                ),
                const SizedBox(height: 14),
                ModeToggle(
                  selected: shop.mode,
                  onChanged: (mode) => switchShopMode(context, mode),
                ),
                const SizedBox(height: 16),
                HeroBanner(
                  mode: mode,
                  onExplore: () => _comingSoon(
                    mode == ShopMode.retail
                        ? 'Local markets'
                        : 'Wholesale deals',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CategoryChips(
            categories: _categoriesFor(mode),
            selected: _category,
            onSelected: (category) => setState(() {
              _category = category;
              _expandedSection = null;
            }),
          ),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOut,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.03),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            child: KeyedSubtree(
              key: ValueKey('$mode-$_category-${_query.isEmpty}'),
              child: _buildCatalog(mode),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalog(ShopMode mode) {
    final products = _productsFor(mode);

    if (_query.isNotEmpty) {
      final results = products
          .where(
            (p) =>
                p.name.toLowerCase().contains(_query) ||
                p.category.label.toLowerCase().contains(_query),
          )
          .toList();
      return _ProductGrid(
        title: 'Results for “${_searchController.text.trim()}”',
        products: results,
        mode: mode,
        onAdd: _onAdd,
      );
    }

    if (_category != null) {
      return _ProductGrid(
        title: _category!.label,
        products: products.where((p) => p.category == _category).toList(),
        mode: mode,
        onAdd: _onAdd,
      );
    }

    final sections = mode == ShopMode.retail
        ? const [
            (HomeSection.hotDeals, 'Hot🔥 Deals For You'),
            (HomeSection.foodPlatters, 'Food Platters'),
          ]
        : const [
            (HomeSection.hotDeals, 'Hot🔥 Deals For You'),
            (HomeSection.bulkStaples, 'Bulk Staples'),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (section, title) in sections) ...[
          _ProductSection(
            title: title,
            products: products
                .where((p) => p.sectionsFor(mode).contains(section))
                .toList(),
            mode: mode,
            expanded: _expandedSection == section,
            onToggleExpanded: () => setState(
              () => _expandedSection = _expandedSection == section
                  ? null
                  : section,
            ),
            onAdd: _onAdd,
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.location,
    required this.onNotifications,
    required this.onLocation,
  });

  final String location;
  final VoidCallback onNotifications;
  final VoidCallback onLocation;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const GofeiraLogo(height: 26),
            const Spacer(),
            Semantics(
              button: true,
              label: 'Notifications',
              child: Material(
                color: const Color(0xFFF4F4F4),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onNotifications,
                  child: const SizedBox(
                    height: 38,
                    width: 38,
                    child: Icon(
                      Icons.notifications_none_rounded,
                      size: 21,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'Location:',
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        GestureDetector(
          onTap: onLocation,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                location,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onFilter,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search tomatoes, rice, yam...',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.textHint),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.zero,
          prefixIcon: const Icon(
            Icons.search,
            size: 20,
            color: AppColors.textSecondary,
          ),
          suffixIcon: IconButton(
            tooltip: 'Filters',
            onPressed: onFilter,
            icon: const Icon(
              Icons.tune_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
          ),
        ),
      ),
    );
  }
}

/// Section title with a horizontal row of cards that can expand into a grid.
class _ProductSection extends StatelessWidget {
  const _ProductSection({
    required this.title,
    required this.products,
    required this.mode,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onAdd,
  });

  final String title;
  final List<Product> products;
  final ShopMode mode;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final ValueChanged<Product> onAdd;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: title,
          actionLabel: expanded ? 'Show less' : 'View all',
          onAction: onToggleExpanded,
        ),
        const SizedBox(height: 12),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: expanded
              ? _CardGrid(products: products, mode: mode, onAdd: onAdd)
              : SizedBox(
                  // Square image plus the text block, which grows with the
                  // system text size.
                  height: 132 + MediaQuery.textScalerOf(context).scale(112),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: products.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) => ProductCard(
                      product: products[index],
                      mode: mode,
                      onAdd: () => onAdd(products[index]),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Titled grid used for search results and a single category.
class _ProductGrid extends StatelessWidget {
  const _ProductGrid({
    required this.title,
    required this.products,
    required this.mode,
    required this.onAdd,
  });

  final String title;
  final List<Product> products;
  final ShopMode mode;
  final ValueChanged<Product> onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title),
        const SizedBox(height: 12),
        if (products.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            child: Column(
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 40,
                  color: AppColors.textHint,
                ),
                SizedBox(height: 10),
                Text(
                  'No items match yet. Try another name.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          _CardGrid(products: products, mode: mode, onAdd: onAdd),
      ],
    );
  }
}

class _CardGrid extends StatelessWidget {
  const _CardGrid({
    required this.products,
    required this.mode,
    required this.onAdd,
  });

  final List<Product> products;
  final ShopMode mode;
  final ValueChanged<Product> onAdd;

  static const _gap = 12.0;

  /// 3 columns on a phone, more as the content gets wider.
  static int _columnsFor(double width) => (width / 200).floor().clamp(3, 6);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = _columnsFor(constraints.maxWidth);
          final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
          return Wrap(
            spacing: _gap,
            runSpacing: 18,
            children: [
              for (final product in products)
                ProductCard(
                  product: product,
                  mode: mode,
                  width: width,
                  onAdd: () => onAdd(product),
                ),
            ],
          );
        },
      ),
    );
  }
}
