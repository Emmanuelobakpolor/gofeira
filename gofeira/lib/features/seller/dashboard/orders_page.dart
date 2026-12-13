import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_toast.dart';
import '../models/seller_models.dart';
import '../state/seller_controller.dart';
import '../widgets/seller_widgets.dart';
import 'dash_widgets.dart';

/// "Your orders": every order with a status filter.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  static const _filters = ['All', 'New', 'Preparing', 'Ready', 'Delivered'];
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final seller = SellerScope.of(context);
    final nav = SellerNav.of(context);
    final orders = [
      for (final o in seller.orders)
        if (_filter == 'All' || o.status.label == _filter) o,
    ];
    final needAction = seller.ordersNeedingAction;

    return DashPage(
      children: [
        const PageHeader(
          'Your orders',
          'Accept, prepare and hand over orders from your stall.',
        ),
        if (needAction > 0) ...[
          SellerNote(
            amber: true,
            title:
                '$needAction new ${needAction == 1 ? 'order needs' : 'orders need'} action',
            'Accept within 10 minutes so buyers aren’t kept waiting.',
          ),
          const SizedBox(height: 16),
        ],
        FilterBar(
          options: _filters,
          selected: _filter,
          onSelected: (f) => setState(() => _filter = f),
        ),
        const SizedBox(height: 14),
        DashPanel(
          child: orders.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No orders here yet',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              : DataGrid(
                  headers: const [
                    'Order',
                    'Buyer',
                    'Items',
                    'Total',
                    'Delivery',
                    'Status',
                  ],
                  flex: const [2, 2, 3, 2, 3, 2],
                  onRowTap: (i) => nav.open(OrderDetailPage(id: orders[i].id)),
                  rows: [
                    for (final o in orders)
                      [
                        Cell(o.id, bold: true),
                        Cell(o.buyer),
                        Cell(
                          o.lines
                              .map((l) => '${l.quantity} ${l.name}')
                              .join(', '),
                          muted: true,
                        ),
                        Cell(formatNaira(o.subtotal), bold: true),
                        Cell(o.window, muted: true),
                        StatusPill(
                          o.status.label,
                          tone: StatusPill.forOrder(o.status),
                        ),
                      ],
                  ],
                ),
        ),
      ],
    );
  }
}

/// "Check before you accept": the order, a checklist, and the actions.
class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({super.key, required this.id});

  final String id;

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  bool _inStock = false;
  bool _quality = false;

  Future<void> _decline(SellerOrder order) async {
    final seller = SellerScope.read(context);
    final nav = SellerNav.of(context);
    final confirmed = await showAppDialog(
      context,
      icon: Icons.close,
      title: 'Decline this order?',
      message:
          '${order.buyer} will be told it can’t be fulfilled. Declining '
          'often affects your rating.',
      primaryLabel: 'Decline order',
      secondaryLabel: 'Keep order',
      primaryFirst: true,
    );
    if (confirmed != true || !mounted) return;
    seller.setOrderStatus(order.id, OrderStatus.declined);
    nav.back();
  }

  @override
  Widget build(BuildContext context) {
    final seller = SellerScope.of(context);
    final nav = SellerNav.of(context);
    final order = seller.orderById(widget.id);
    if (order == null) return const SizedBox.shrink();
    final isNew = order.status == OrderStatus.newOrder;

    return DashPage(
      children: [
        PageHeader(
          order.id,
          'Placed ${order.placed} · ${order.buyer}',
          onBack: nav.back,
          actions: [
            StatusPill(
              order.status.label,
              tone: StatusPill.forOrder(order.status),
            ),
          ],
        ),
        TwoColumn(
          main: Column(
            children: [
              DashPanel(
                title: isNew ? 'Check before you accept' : 'Items',
                child: Column(
                  children: [
                    for (final l in order.lines)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              l.quantity,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 20),
                            Text(
                              formatNaira(l.unitPrice),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (isNew) ...[
                      const Divider(height: 24, color: AppColors.divider),
                      CheckboxListTile(
                        value: _inStock,
                        onChanged: (v) => setState(() => _inStock = v ?? false),
                        activeColor: AppColors.primary,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Everything is in stock',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      CheckboxListTile(
                        value: _quality,
                        onChanged: (v) => setState(() => _quality = v ?? false),
                        activeColor: AppColors.primary,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Produce is fresh and ready to pack',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DashPanel(
                title: 'Delivery',
                child: Column(
                  children: [
                    KeyValue('Buyer', order.buyer),
                    KeyValue('Phone', order.phone),
                    KeyValue('Area', order.area),
                    KeyValue('Window', order.window),
                  ],
                ),
              ),
            ],
          ),
          side: Column(
            children: [
              DashPanel(
                title: 'Your payout',
                child: Column(
                  children: [
                    KeyValue('Goods value', formatNaira(order.subtotal)),
                    KeyValue('Gofeira fee (5%)', '-${formatNaira(order.fee)}'),
                    const Divider(height: 18, color: AppColors.divider),
                    KeyValue(
                      'You receive',
                      formatNaira(order.payout),
                      bold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DashPanel(
                child: switch (order.status) {
                  OrderStatus.newOrder => Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: DashButton(
                          'Accept order',
                          onPressed: _inStock && _quality
                              ? () {
                                  seller.setOrderStatus(
                                    order.id,
                                    OrderStatus.preparing,
                                  );
                                  AppToast.show(
                                    context,
                                    'Order accepted. Start packing.',
                                    type: ToastType.success,
                                  );
                                }
                              : null,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: DashButton(
                          'Decline order',
                          outlined: true,
                          destructive: true,
                          onPressed: () => _decline(order),
                        ),
                      ),
                    ],
                  ),
                  OrderStatus.preparing => SizedBox(
                    width: double.infinity,
                    child: DashButton(
                      'Mark ready for pickup',
                      onPressed: () {
                        seller.setOrderStatus(order.id, OrderStatus.ready);
                        AppToast.show(
                          context,
                          'A rider has been notified.',
                          type: ToastType.success,
                        );
                      },
                    ),
                  ),
                  OrderStatus.ready => const SellerNote(
                    'A rider is on the way to collect this order.',
                    title: 'Waiting for pickup',
                  ),
                  OrderStatus.delivered => const SellerNote(
                    'This order was delivered and paid out.',
                    title: 'Complete',
                  ),
                  OrderStatus.declined => const SellerNote(
                    'You declined this order.',
                    title: 'Declined',
                  ),
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
