import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_toast.dart';
import '../state/seller_controller.dart';
import 'dash_widgets.dart';

class _Txn {
  const _Txn(this.date, this.ref, this.kind, this.amount, this.status);

  final String date;
  final String ref;
  final String kind;
  final int amount;
  final String status;
}

const _txns = [
  _Txn('Fri 27 Nov', 'Weekly payout', 'Payout', -318000, 'Paid'),
  _Txn('Thu 26 Nov', '#GF-20470', 'Order', 7125, 'Cleared'),
  _Txn('Thu 26 Nov', '#GF-20466', 'Order', 52250, 'Cleared'),
  _Txn('Wed 25 Nov', '#GF-20459', 'Order', 36100, 'Cleared'),
  _Txn('Tue 24 Nov', '#GF-20441', 'Order', 24700, 'Pending'),
  _Txn('Mon 23 Nov', '#GF-20432', 'Refund', -9500, 'Refunded'),
];

/// "Earnings & payouts": balances, next payout and transactions.
class EarningsPage extends StatefulWidget {
  const EarningsPage({super.key});

  @override
  State<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends State<EarningsPage> {
  static const _filters = ['All', 'Orders', 'Payouts', 'Refunds'];
  String _filter = 'All';
  int _available = 412000;

  Future<void> _withdraw() async {
    final seller = SellerScope.read(context);
    final ok = await showAppDialog(
      context,
      icon: Icons.account_balance_wallet_outlined,
      title: 'Withdraw ${formatNaira(_available)}?',
      message:
          'It goes to ${seller.bank.isEmpty ? 'your bank account' : seller.bank} '
          'within one business day.',
      primaryLabel: 'Withdraw',
      secondaryLabel: 'Cancel',
      primaryFirst: true,
    );
    if (ok != true || !mounted) return;
    setState(() => _available = 0);
    AppToast.show(context, 'Withdrawal requested', type: ToastType.success);
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final t in _txns)
        if (_filter == 'All' ||
            '${t.kind}s' == _filter ||
            (_filter == 'Refunds' && t.kind == 'Refund'))
          t,
    ];

    return DashPage(
      children: [
        PageHeader(
          'Earnings & payouts',
          'Your balance, what’s on its way and every transaction.',
          actions: [
            DashButton(
              'Withdraw',
              icon: Icons.arrow_upward,
              onPressed: _available > 0 ? _withdraw : null,
            ),
          ],
        ),
        StatRow([
          DashStat(
            'Available',
            formatNaira(_available),
            'ready to withdraw',
            tint: const Color(0xFFFFF7E6),
          ),
          const DashStat('Pending', '₦92,000', 'clears after delivery'),
          const DashStat('Paid this month', '₦1,240,000', '4 payouts'),
          const DashStat('Lifetime', '₦9,860,000', 'since you joined'),
        ]),
        const SizedBox(height: 16),
        const _NextPayout(),
        const SizedBox(height: 16),
        DashPanel(
          title: 'Transactions',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilterBar(
                options: _filters,
                selected: _filter,
                onSelected: (f) => setState(() => _filter = f),
              ),
              const SizedBox(height: 8),
              DataGrid(
                headers: const [
                  'Date',
                  'Reference',
                  'Type',
                  'Amount',
                  'Status',
                ],
                flex: const [2, 3, 2, 2, 2],
                rows: [
                  for (final t in rows)
                    [
                      Cell(t.date, muted: true),
                      Cell(t.ref, bold: true),
                      Cell(t.kind),
                      Text(
                        '${t.amount < 0 ? '-' : '+'}${formatNaira(t.amount.abs())}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: t.amount < 0
                              ? AppColors.textPrimary
                              : AppColors.primary,
                        ),
                      ),
                      StatusPill(
                        t.status,
                        tone: switch (t.status) {
                          'Pending' => Tone.amber,
                          'Refunded' => Tone.red,
                          'Paid' => Tone.grey,
                          _ => Tone.green,
                        },
                      ),
                    ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NextPayout extends StatelessWidget {
  const _NextPayout();

  @override
  Widget build(BuildContext context) {
    final seller = SellerScope.of(context);
    return DashPanel(
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.event_available, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Next payout: Friday 4 Dec',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  'Goes to ${seller.bank.isEmpty ? 'your bank account' : '${seller.bank} · ${seller.accountNumber}'}',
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
    );
  }
}
