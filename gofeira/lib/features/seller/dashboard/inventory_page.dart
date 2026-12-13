import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/illustration.dart';
import '../models/seller_models.dart';
import '../state/seller_controller.dart';
import '../widgets/seller_widgets.dart';
import 'dash_widgets.dart';

/// Stock table with listing switches and an edit page per product.
class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  static const _filters = ['All', 'Low stock', 'Out of stock', 'Unlisted'];
  String _filter = 'All';

  bool _matches(Product p) => switch (_filter) {
    'Low stock' => p.lowStock,
    'Out of stock' => p.outOfStock,
    'Unlisted' => !p.listed,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final seller = SellerScope.of(context);
    final nav = SellerNav.of(context);
    final all = seller.products;
    final products = all.where(_matches).toList();

    return DashPage(
      children: [
        PageHeader(
          'Inventory',
          'Keep stock and prices up to date so buyers see what you have.',
          actions: [
            DashButton(
              'Add product',
              icon: Icons.add,
              onPressed: () => nav.open(const ProductEditPage()),
            ),
          ],
        ),
        StatRow([
          DashStat('Products', '${all.length}', 'in your stall'),
          DashStat(
            'Listed',
            '${all.where((p) => p.listed).length}',
            'visible to buyers',
          ),
          DashStat(
            'Low stock',
            '${all.where((p) => p.lowStock).length}',
            '5 or fewer left',
          ),
          DashStat(
            'Out of stock',
            '${all.where((p) => p.outOfStock).length}',
            'hidden from buyers',
          ),
        ]),
        const SizedBox(height: 16),
        FilterBar(
          options: _filters,
          selected: _filter,
          onSelected: (f) => setState(() => _filter = f),
        ),
        const SizedBox(height: 14),
        DashPanel(
          child: products.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Nothing matches this filter',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              : DataGrid(
                  headers: const [
                    'Product',
                    'Category',
                    'Price',
                    'In stock',
                    'Listed',
                    '',
                  ],
                  flex: const [4, 2, 2, 2, 2, 1],
                  onRowTap: (i) =>
                      nav.open(ProductEditPage(productId: products[i].id)),
                  rows: [
                    for (final p in products)
                      [
                        Row(
                          children: [
                            Container(
                              height: 34,
                              width: 34,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F8F3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Illustration(p.illustration),
                            ),
                            const SizedBox(width: 10),
                            Flexible(child: Cell(p.name, bold: true)),
                          ],
                        ),
                        Cell(p.category, muted: true),
                        Cell('${formatNaira(p.price)} / ${p.unit}'),
                        p.outOfStock
                            ? const StatusPill('Out', tone: Tone.red)
                            : p.lowStock
                            ? StatusPill('${p.stock} left', tone: Tone.amber)
                            : Cell('${p.stock} ${p.unit}s'),
                        Switch(
                          value: p.listed,
                          activeThumbColor: Colors.white,
                          activeTrackColor: AppColors.primary,
                          onChanged: (v) {
                            if (v && p.outOfStock) {
                              AppToast.show(
                                context,
                                'Add stock before listing ${p.name}',
                              );
                              return;
                            }
                            seller.setListed(p.id, v);
                          },
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.textHint,
                        ),
                      ],
                  ],
                ),
        ),
      ],
    );
  }
}

/// Add or edit one product.
class ProductEditPage extends StatefulWidget {
  const ProductEditPage({super.key, this.productId});

  /// Null when adding a new product.
  final String? productId;

  @override
  State<ProductEditPage> createState() => _ProductEditPageState();
}

class _ProductEditPageState extends State<ProductEditPage> {
  static const _categories = [
    'Tomatoes',
    'Peppers',
    'Onions',
    'Yams',
    'Rice & grains',
    'Beans',
    'Palm oil',
    'Leafy greens',
    'Poultry & eggs',
    'Spices',
  ];
  static const _units = ['kg', 'crate', 'basket', 'bag', 'tuber', 'keg'];

  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late final TextEditingController _description;
  late String? _category;
  late String _unit;
  late bool _listed;
  Product? _existing;

  @override
  void initState() {
    super.initState();
    final seller = SellerScope.read(context);
    _existing = widget.productId == null
        ? null
        : seller.products.firstWhere((p) => p.id == widget.productId);
    final p = _existing;
    _name = TextEditingController(text: p?.name ?? '');
    _price = TextEditingController(text: p == null ? '' : '${p.price}');
    _stock = TextEditingController(text: p == null ? '' : '${p.stock}');
    _description = TextEditingController(text: p?.description ?? '');
    _category = p?.category;
    _unit = p?.unit ?? 'kg';
    _listed = p?.listed ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _description.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _category != null &&
      int.tryParse(_price.text) != null &&
      int.tryParse(_stock.text) != null;

  void _save() {
    final seller = SellerScope.read(context);
    final nav = SellerNav.of(context);
    final stock = int.parse(_stock.text);
    final product = Product(
      id: _existing?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      category: _category!,
      unit: _unit,
      price: int.parse(_price.text),
      stock: stock,
      listed: _listed && stock > 0,
      description: _description.text.trim(),
      illustration: _existing?.illustration ?? 'crate',
    );
    seller.saveProduct(product);
    AppToast.show(
      context,
      _existing == null ? 'Product added' : 'Changes saved',
      type: ToastType.success,
    );
    nav.back();
  }

  @override
  Widget build(BuildContext context) {
    final nav = SellerNav.of(context);
    final editing = _existing != null;
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: c),
    );
    Widget dropdown(
      String label,
      String? value,
      List<String> items,
      ValueChanged<String?> onChanged,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: value,
            items: [
              for (final i in items) DropdownMenuItem(value: i, child: Text(i)),
            ],
            onChanged: onChanged,
            decoration: InputDecoration(
              isDense: true,
              border: border(AppColors.border),
            ),
          ),
        ],
      ),
    );

    return DashPage(
      children: [
        PageHeader(
          editing ? 'Edit product' : 'Add product',
          editing
              ? 'Changes show to buyers straight away.'
              : 'Add something new to your stall.',
          onBack: nav.back,
        ),
        TwoColumn(
          main: DashPanel(
            title: 'Details',
            child: Column(
              children: [
                SellerField(
                  label: 'Product name',
                  controller: _name,
                  onChanged: () => setState(() {}),
                ),
                dropdown(
                  'Category',
                  _category,
                  _categories,
                  (v) => setState(() => _category = v),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SellerField(
                        label: 'Price (₦)',
                        controller: _price,
                        keyboardType: TextInputType.number,
                        onChanged: () => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: dropdown(
                        'Sold per',
                        _unit,
                        _units,
                        (v) => setState(() => _unit = v ?? _unit),
                      ),
                    ),
                  ],
                ),
                SellerField(
                  label: 'Quantity in stock',
                  controller: _stock,
                  keyboardType: TextInputType.number,
                  onChanged: () => setState(() {}),
                ),
                SellerField(
                  label: 'Description',
                  controller: _description,
                  hint: 'What makes it good?',
                ),
              ],
            ),
          ),
          side: Column(
            children: [
              DashPanel(
                title: 'Photo',
                child: Container(
                  height: 140,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F8F3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Illustration(
                    _existing?.illustration ?? 'crate',
                    height: 90,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DashPanel(
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _listed,
                      onChanged: (v) => setState(() => _listed = v),
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Listed for buyers',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Hidden automatically when stock hits zero.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: DashButton(
                        editing ? 'Save changes' : 'Add product',
                        onPressed: _valid ? _save : null,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: DashButton(
                        'Cancel',
                        outlined: true,
                        onPressed: nav.back,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
