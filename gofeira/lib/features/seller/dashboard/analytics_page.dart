import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../state/seller_controller.dart';
import '../widgets/seller_widgets.dart';
import 'dash_widgets.dart';

const _months = [
  ('Jun', 410000),
  ('Jul', 520000),
  ('Aug', 480000),
  ('Sep', 610000),
  ('Oct', 720000),
  ('Nov', 887000),
];

const _top = [
  ('Fresh tomatoes', 42, 0.9),
  ('Onions', 31, 0.66),
  ('Red peppers', 24, 0.51),
  ('Yam tubers', 12, 0.26),
];

const _reviews = [
  ('Tade B.', 5, 'Tomatoes were firm and perfectly ripe. Will order again.'),
  ('Ngozi E.', 5, 'Packed well and arrived on time.'),
  ('Samuel O.', 4, 'Good peppers, a few were small.'),
];

/// "What's working in your retail": revenue trend, best sellers,
/// reviews and a nudge or two.
class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final seller = SellerScope.of(context);
    final max = _months.map((m) => m.$2).reduce((a, b) => a > b ? a : b);

    return DashPage(
      children: [
        PageHeader(
          '${seller.firstName}, here’s what’s working in your retail',
          'Last 6 months at ${seller.businessName}.',
        ),
        const StatRow([
          DashStat('Revenue (Nov)', '₦887,000', '+23% vs Oct'),
          DashStat('Orders', '36', '+6 vs Oct'),
          DashStat('Repeat buyers', '47%', 'came back this month'),
          DashStat('Rating', '4.9', 'from 675 reviews'),
        ]),
        const SizedBox(height: 16),
        TwoColumn(
          main: Column(
            children: [
              DashPanel(
                title: 'Revenue by month',
                child: SizedBox(
                  height: 190,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (label, value) in _months)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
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
                                  height: 130 * value / max,
                                  decoration: BoxDecoration(
                                    color: value == max
                                        ? AppColors.primary
                                        : const Color(0xFFB9DCBC),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  label,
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
              ),
              const SizedBox(height: 16),
              DashPanel(
                title: 'Best sellers',
                child: Column(
                  children: [
                    for (final (name, sold, share) in _top)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 120,
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: share,
                                  minHeight: 8,
                                  backgroundColor: AppColors.primaryLight,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 64,
                              child: Text(
                                '$sold sold',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          side: Column(
            children: [
              const SellerNote(
                'Tomatoes sell out by noon on Saturdays. Restock Friday '
                'evening to catch the rush.',
                title: 'Insight',
              ),
              const SizedBox(height: 16),
              DashPanel(
                title: 'Recent reviews',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _reviews.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 22, color: AppColors.divider),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _reviews[i].$1,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '★' * _reviews[i].$2,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.brandOrange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _reviews[i].$3,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DashPanel(
                title: 'Average order',
                child: KeyValue('This month', formatNaira(24640), bold: true),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
