import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../state/rider_controller.dart';
import '../widgets/rider_widgets.dart';

/// Shown while the verification team reviews the application. Pull down
/// to check for an update.
class ReviewQueueScreen extends StatelessWidget {
  const ReviewQueueScreen({
    super.key,
    required this.onProceed,
    required this.header,
  });

  /// "Proceed to dashboard": look around while the review runs.
  final VoidCallback onProceed;
  final Widget header;

  static String lastCheckedLabel(DateTime? time) {
    if (time == null) return 'Not checked yet';
    final minutes = DateTime.now().difference(time).inMinutes;
    if (minutes < 1) return 'Last checked just now';
    return 'Last checked $minutes min ago';
  }

  /// Frontend only: the check comes back approved, and the rider home
  /// moves on to the approval screen by itself.
  static Future<void> checkStatus(RiderController rider) async {
    await Future.delayed(const Duration(milliseconds: 900));
    rider.checkStatus();
  }

  @override
  Widget build(BuildContext context) {
    final rider = RiderScope.of(context);
    final steps = [
      ('Done', 'Phone number verified'),
      ('Done', 'ID submitted'),
      ('Done', 'Licence documents received'),
      ('Now', 'Verification team reviewing'),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => checkStatus(RiderScope.read(context)),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 16, bottom: 12),
                    children: [
                      RiderTitle(
                        'You’re in the review queue',
                        'Thanks, ${rider.profile.firstName}. Your application '
                            'is safely with our verification team.',
                      ),
                      const SizedBox(height: 10),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: _StatusChip('Application under review'),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Application · ${rider.riderId}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final (state, label) in steps)
                              _StepLine(state: state, label: label),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const RiderNote(
                        icon: Icons.hourglass_empty_rounded,
                        title: 'No action needed right now',
                        message:
                            'We’ll send an in-app update when the review '
                            'changes. You can close the app and come back '
                            'later.',
                      ),
                      const SizedBox(height: 12),
                      const _InfoCard(),
                      const SizedBox(height: 12),
                      Text(
                        '${lastCheckedLabel(rider.lastChecked)} · All uploads '
                        'received. Pull down to refresh.',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PrimaryButton(
                label: 'Proceed to dashboard',
                onPressed: onProceed,
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                label: 'Contact verification support',
                onPressed: () => AppToast.show(
                  context,
                  'Verification support is coming soon',
                  type: ToastType.info,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1D6),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFFB57700),
        ),
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.state, required this.label});

  /// "Done" or "Now".
  final String state;
  final String label;

  @override
  Widget build(BuildContext context) {
    final now = state == 'Now';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 38,
            child: Text(
              state,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: now ? const Color(0xFFB57700) : AppColors.primary,
              ),
            ),
          ),
          Container(
            height: 8,
            width: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: now ? AppColors.brandOrange : AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard();

  @override
  Widget build(BuildContext context) {
    Widget line(IconData icon, String title, String message) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          line(
            Icons.notifications_active_outlined,
            'Keep notifications enabled',
            'Get approval and correction updates.',
          ),
          const Divider(height: 8, color: AppColors.divider),
          line(
            Icons.lock_outline,
            'Going online is locked',
            'Only fully approved riders can receive orders.',
          ),
        ],
      ),
    );
  }
}
