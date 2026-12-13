import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../state/seller_controller.dart';
import '../widgets/seller_widgets.dart';

class _OrderRow {
  const _OrderRow(this.id, this.buyer, this.items, this.total, this.status);

  final String id;
  final String buyer;
  final String items;
  final int total;
  final String status;
}

const _orders = [
  _OrderRow('#GF-20481', 'Tade Bakare', '2 crates tomatoes', 38000, 'New'),
  _OrderRow('#GF-20479', 'Ngozi Eze', '10 kg onions', 14500, 'Preparing'),
  _OrderRow('#GF-20475', 'Samuel Obi', '1 basket peppers', 9800, 'Ready'),
  _OrderRow('#GF-20470', 'Amaka Dike', '5 kg tomatoes', 7500, 'Delivered'),
];

const _week = [
  ('Mon', 42000),
  ('Tue', 58000),
  ('Wed', 36000),
  ('Thu', 71000),
  ('Fri', 64000),
  ('Sat', 88000),
  ('Sun', 52000),
];

const _lowStock = [
  ('Fresh tomatoes', '4 crates left'),
  ('Red peppers', '2 baskets left'),
  ('Onions', '12 kg left'),
];

/// Seller dashboard home: what needs action, today's numbers, the week,
/// recent orders and stock running low.
class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final seller = SellerScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 960;

    final stats = [
      const _Stat('Today’s sales', '₦96,500', '+12% vs yesterday'),
      const _Stat('Orders today', '14', '3 need action'),
      const _Stat('Pending payout', '₦412,000', 'Pays out Friday'),
      const _Stat('Rating', '4.9', 'from 675 reviews'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning, ${seller.firstName}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${seller.businessName} · ${seller.market}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              const SellerNote(
                amber: true,
                title: '3 orders need action',
                'Accept new orders within 10 minutes so buyers aren’t kept '
                'waiting.',
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, c) {
                  final cols = c.maxWidth >= 800 ? 4 : 2;
                  const gap = 12.0;
                  final w = (c.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final s in stats) SizedBox(width: w, child: s),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              if (wide)
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _WeekChart()),
                    SizedBox(width: 16),
                    Expanded(flex: 2, child: _LowStock()),
                  ],
                )
              else ...const [_WeekChart(), SizedBox(height: 16), _LowStock()],
              const SizedBox(height: 16),
              const _RecentOrders(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.action});

  final String title;
  final Widget child;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (action != null)
                Text(
                  action!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.note);

  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            note,
            style: const TextStyle(fontSize: 11, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart();

  @override
  Widget build(BuildContext context) {
    final max = _week.map((e) => e.$2).reduce((a, b) => a > b ? a : b);
    return _Panel(
      title: 'Sales this week',
      action: formatNaira(_week.fold(0, (s, e) => s + e.$2)),
      child: SizedBox(
        height: 180,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (day, value) in _week)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${value ~/ 1000}k',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 120 * value / max,
                        decoration: BoxDecoration(
                          color: value == max
                              ? AppColors.primary
                              : const Color(0xFFB9DCBC),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        day,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LowStock extends StatelessWidget {
  const _LowStock();

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Running low',
      action: 'View inventory',
      child: Column(
        children: [
          for (var i = 0; i < _lowStock.length; i++) ...[
            if (i > 0) const Divider(height: 20, color: AppColors.divider),
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: AppColors.brandOrange,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _lowStock[i].$1,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  _lowStock[i].$2,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RecentOrders extends StatelessWidget {
  const _RecentOrders();

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Recent orders',
      action: 'View all',
      child: Column(
        children: [
          for (var i = 0; i < _orders.length; i++) ...[
            if (i > 0) const Divider(height: 20, color: AppColors.divider),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _orders[i].buyer,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${_orders[i].id} · ${_orders[i].items}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  formatNaira(_orders[i].total),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 14),
                _StatusPill(_orders[i].status),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);

  final String status;

  @override
  Widget build(BuildContext context) {
    final isNew = status == 'New';
    return Container(
      width: 84,
      padding: const EdgeInsets.symmetric(vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isNew ? const Color(0xFFFFF7E6) : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isNew ? const Color(0xFF8A5A00) : AppColors.primary,
        ),
      ),
    );
  }
}
