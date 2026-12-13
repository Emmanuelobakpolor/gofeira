import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/illustration.dart';
import '../state/seller_controller.dart';
import '../widgets/seller_widgets.dart';
import 'dash_widgets.dart';

/// "My storefront & market presence": how buyers see the stall.
class StorefrontPage extends StatefulWidget {
  const StorefrontPage({super.key});

  @override
  State<StorefrontPage> createState() => _StorefrontPageState();
}

class _StorefrontPageState extends State<StorefrontPage> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final seller = SellerScope.of(context);
    final nav = SellerNav.of(context);
    final listed = seller.products.where((p) => p.listed).toList();

    return DashPage(
      children: [
        PageHeader(
          'My storefront & market presence',
          'This is how buyers see ${seller.businessName}.',
          actions: [
            DashButton(
              'Preview as buyer',
              outlined: true,
              icon: Icons.visibility_outlined,
              onPressed: () => AppToast.show(
                context,
                'Buyer preview opens in the buyer app',
                type: ToastType.info,
              ),
            ),
          ],
        ),
        TwoColumn(
          main: Column(
            children: [
              const _Awning(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(14),
                  ),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            seller.businessName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const StatusPill('Verified stall'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${seller.market} · 4.9 ★ (675 reviews)',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Fresh tomatoes, peppers and onions, picked every '
                      'morning and packed the same day.',
                      style: TextStyle(fontSize: 13, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DashPanel(
                title: 'What buyers see (${listed.length} products)',
                action: 'Manage inventory',
                onAction: () => nav.go(Tabs.inventory),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final cols = c.maxWidth >= 520 ? 3 : 2;
                    const gap = 12.0;
                    final w = (c.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final p in listed)
                          SizedBox(
                            width: w,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.divider),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 80,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F8F3),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Illustration(
                                      p.illustration,
                                      height: 54,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${formatNaira(p.price)} / ${p.unit}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          side: Column(
            children: [
              DashPanel(
                title: 'Store status',
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _open,
                      onChanged: (v) => setState(() => _open = v),
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _open ? 'Open for orders' : 'Closed',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        _open
                            ? 'Buyers can order right now.'
                            : 'Your stall is hidden from buyers.',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DashPanel(
                title: 'Stall details',
                child: Column(
                  children: [
                    KeyValue('Market', seller.market),
                    const KeyValue('Stall', 'Row C, No. 14'),
                    const KeyValue('Hours', '6:00 am – 6:00 pm'),
                    KeyValue('Phone', '+234 ${seller.phone}'),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: DashButton(
                        'Edit storefront',
                        outlined: true,
                        onPressed: () => AppToast.show(
                          context,
                          'Storefront editing is coming soon',
                          type: ToastType.info,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SellerNote(
                'Stalls with photos and full descriptions get more orders.',
                title: 'Tip',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Striped market awning over the store card.
class _Awning extends StatelessWidget {
  const _Awning();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            for (var i = 0; i < 12; i++)
              Expanded(
                child: ColoredBox(
                  color: i.isEven ? AppColors.primary : Colors.white,
                  child: const SizedBox.expand(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
