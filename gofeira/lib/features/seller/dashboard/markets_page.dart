import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/app_toast.dart';
import '../widgets/seller_widgets.dart';
import 'dash_widgets.dart';

class _Market {
  const _Market(this.name, this.area, this.stalls, this.image, this.open);

  final String name;
  final String area;
  final int stalls;
  final String image;
  final bool open;
}

const _markets = [
  _Market('Mile 12 Market', 'Ketu', 340, 'assets/onboarding/market.jpg', true),
  _Market(
    'Balogun Market',
    'Lagos Island',
    520,
    'assets/onboarding/bulk.jpg',
    true,
  ),
  _Market(
    'Oyingbo Market',
    'Ebute Metta',
    280,
    'assets/onboarding/delivered.jpg',
    true,
  ),
  _Market('Ikeja Market', 'Ikeja', 190, 'assets/onboarding/market.jpg', true),
  _Market('Ketu Market', 'Ketu', 160, 'assets/onboarding/bulk.jpg', false),
  _Market('Ajah Market', 'Ajah', 120, 'assets/onboarding/delivered.jpg', true),
];

class _Rival {
  const _Rival(this.name, this.price, this.rating, this.delivery, this.stock);

  final String name;
  final int price;
  final double rating;
  final String delivery;
  final String stock;
}

const _rivals = [
  _Rival('Mama T’s Fresh Produce (you)', 14000, 4.9, '45 min', '4 crates'),
  _Rival('Adaeze Farms', 13200, 4.7, '55 min', '18 crates'),
  _Rival('Baba Sule Stores', 14800, 4.5, '40 min', '9 crates'),
  _Rival('Green Basket Ltd', 13600, 4.8, '60 min', '25 crates'),
];

/// "Good food starts in your local markets": the markets Gofeira serves.
class MarketsPage extends StatefulWidget {
  const MarketsPage({super.key});

  @override
  State<MarketsPage> createState() => _MarketsPageState();
}

class _MarketsPageState extends State<MarketsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final nav = SellerNav.of(context);
    final shown = [
      for (final m in _markets)
        if (m.name.toLowerCase().contains(_query.toLowerCase()) ||
            m.area.toLowerCase().contains(_query.toLowerCase()))
          m,
    ];

    return DashPage(
      children: [
        const PageHeader(
          'Good food starts in your local markets',
          'See where Gofeira buyers are shopping and how you compare.',
        ),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'Search markets or areas',
            prefixIcon: const Icon(Icons.search),
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (shown.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text('No markets match')),
          ),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 900
                ? 3
                : c.maxWidth >= 560
                ? 2
                : 1;
            const gap = 14.0;
            final w = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final m in shown)
                  SizedBox(
                    width: w,
                    child: InkWell(
                      onTap: () => nav.open(MarketDetailPage(market: m.name)),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.divider),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              m.image,
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          m.name,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      StatusPill(
                                        m.open ? 'Open' : 'Closed',
                                        tone: m.open ? Tone.green : Tone.grey,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${m.area} · ${m.stalls} stalls on Gofeira',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// One market: its stalls and the categories sold there.
class MarketDetailPage extends StatelessWidget {
  const MarketDetailPage({super.key, required this.market});

  final String market;

  @override
  Widget build(BuildContext context) {
    final nav = SellerNav.of(context);
    final info = _markets.firstWhere((m) => m.name == market);
    const categories = [
      'Tomatoes',
      'Peppers',
      'Onions',
      'Yams',
      'Grains',
      'Palm oil',
    ];

    return DashPage(
      children: [
        PageHeader(
          info.name,
          '${info.area} · ${info.stalls} stalls on Gofeira',
          onBack: nav.back,
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset(
            info.image,
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 16),
        TwoColumn(
          main: DashPanel(
            title: 'Fresh tomatoes at this market',
            action: 'Compare prices',
            onAction: () => nav.open(const ComparePage()),
            child: DataGrid(
              headers: const ['Stall', 'Price / crate', 'Rating', 'Stock'],
              flex: const [4, 2, 1, 2],
              rows: [
                for (final r in _rivals)
                  [
                    Cell(r.name, bold: true),
                    Cell(formatNaira(r.price)),
                    Cell('${r.rating} ★'),
                    Cell(r.stock, muted: true),
                  ],
              ],
            ),
          ),
          side: Column(
            children: [
              DashPanel(
                title: 'Sold here',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in categories) StatusPill(c, tone: Tone.grey),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SellerNote(
                'Saturday mornings are busiest. Buyers order most between '
                '7 and 10 am.',
                title: 'Peak time',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Compare Roma tomatoes, fairly": your price against nearby stalls.
class ComparePage extends StatelessWidget {
  const ComparePage({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = SellerNav.of(context);
    final avg = _rivals.fold(0, (s, r) => s + r.price) ~/ _rivals.length;
    final mine = _rivals.first.price;
    final diff = mine - avg;
    final cheapest = _rivals.reduce((a, b) => a.price <= b.price ? a : b);

    return DashPage(
      children: [
        PageHeader(
          'Compare Roma tomatoes, fairly',
          'Your price against other stalls at Mile 12 Market.',
          onBack: nav.back,
        ),
        StatRow([
          DashStat('Your price', formatNaira(mine), 'per crate'),
          DashStat('Market average', formatNaira(avg), 'per crate'),
          DashStat(
            diff > 0 ? 'Above average' : 'Below average',
            formatNaira(diff.abs()),
            'per crate',
          ),
          DashStat('Lowest', formatNaira(cheapest.price), cheapest.name),
        ]),
        const SizedBox(height: 16),
        DashPanel(
          title: 'Side by side',
          child: DataGrid(
            headers: const ['Stall', 'Price', 'Rating', 'Delivery', 'Stock'],
            flex: const [4, 2, 1, 2, 2],
            rows: [
              for (final r in _rivals)
                [
                  Cell(r.name, bold: true),
                  Text(
                    formatNaira(r.price),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: r.price == cheapest.price
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  Cell('${r.rating} ★'),
                  Cell(r.delivery, muted: true),
                  Cell(r.stock, muted: true),
                ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        SellerNote(
          title: 'What this means',
          diff > 0
              ? 'You’re ${formatNaira(diff)} above average but have the '
                    'highest rating, which buyers pay for. Matching the '
                    'average could win more orders.'
              : 'You’re priced at or below the market average.',
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: DashButton(
            'Update my price',
            onPressed: () {
              AppToast.show(
                context,
                'Opening your tomatoes listing',
                type: ToastType.info,
              );
              nav.go(Tabs.inventory);
            },
          ),
        ),
      ],
    );
  }
}
