import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import 'dash_widgets.dart';

class _Note {
  _Note(this.kind, this.title, this.body, this.time, {this.unread = true});

  final String kind;
  final String title;
  final String body;
  final String time;
  bool unread;
}

/// "Notifications & settings": a feed on one side, preferences on the
/// other.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static const _filters = ['All', 'Orders', 'Payouts', 'System'];
  String _filter = 'All';

  final _notes = [
    _Note(
      'Orders',
      'New order #GF-20481',
      'Tade Bakare ordered 2 crates of tomatoes.',
      '9 min ago',
    ),
    _Note(
      'Orders',
      'New order #GF-20480',
      'Chinedu Okoro ordered 20 kg onions.',
      '22 min ago',
    ),
    _Note(
      'Payouts',
      'Payout sent',
      '₦318,000 is on its way to your bank.',
      'Fri',
    ),
    _Note(
      'System',
      'Low stock',
      'Fresh tomatoes: 4 crates left.',
      'Thu',
      unread: false,
    ),
    _Note(
      'System',
      'Stall verified',
      'Your stall is now a verified Gofeira stall.',
      'Mon',
      unread: false,
    ),
  ];

  final Map<String, bool> _prefs = {
    'New order alerts': true,
    'Payout updates': true,
    'Low stock warnings': true,
    'Reviews': false,
    'Product tips': false,
  };
  bool _sms = true;
  bool _email = true;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final n in _notes)
        if (_filter == 'All' || n.kind == _filter) n,
    ];
    final unread = _notes.where((n) => n.unread).length;

    return DashPage(
      children: [
        PageHeader(
          'Notifications & settings',
          unread == 0 ? 'You’re all caught up.' : '$unread unread',
          actions: [
            DashButton(
              'Mark all as read',
              outlined: true,
              onPressed: unread == 0
                  ? null
                  : () => setState(() {
                      for (final n in _notes) {
                        n.unread = false;
                      }
                    }),
            ),
          ],
        ),
        TwoColumn(
          main: DashPanel(
            title: 'Your updates',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FilterBar(
                  options: _filters,
                  selected: _filter,
                  onSelected: (f) => setState(() => _filter = f),
                ),
                const SizedBox(height: 8),
                if (shown.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Nothing here',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                for (final n in shown) ...[
                  const Divider(height: 1, color: AppColors.divider),
                  InkWell(
                    onTap: () => setState(() => n.unread = false),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 5, right: 10),
                            child: Icon(
                              Icons.circle,
                              size: 8,
                              color: n.unread
                                  ? AppColors.primary
                                  : Colors.transparent,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  n.title,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: n.unread
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  n.body,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            n.time,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textHint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          side: Column(
            children: [
              DashPanel(
                title: 'Alert preferences',
                child: Column(
                  children: [
                    for (final e in _prefs.entries)
                      SwitchListTile(
                        value: e.value,
                        onChanged: (v) => setState(() => _prefs[e.key] = v),
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(
                          e.key,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DashPanel(
                title: 'How we reach you',
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _sms,
                      onChanged: (v) => setState(() => _sms = v),
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text('SMS', style: TextStyle(fontSize: 13)),
                    ),
                    SwitchListTile(
                      value: _email,
                      onChanged: (v) => setState(() => _email = v),
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text(
                        'Email',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: DashButton(
                        'Save settings',
                        onPressed: () => AppToast.show(
                          context,
                          'Settings saved',
                          type: ToastType.success,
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
    );
  }
}
