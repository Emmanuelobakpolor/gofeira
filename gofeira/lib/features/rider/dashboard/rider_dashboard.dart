import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/primary_button.dart';
import '../jobs/delivery_job.dart';
import '../jobs/widgets/job_widgets.dart';
import '../state/rider_controller.dart';

/// Confirms, then signs the rider out and returns to login.
Future<void> confirmRiderLogOut(BuildContext context) async {
  final confirmed = await showAppDialog(
    context,
    icon: Icons.logout,
    title: 'Log out?',
    message: 'You’ll need to sign in again to see your deliveries.',
    primaryLabel: 'Log out',
    secondaryLabel: 'Cancel',
    primaryFirst: true,
  );
  if (confirmed != true || !context.mounted) return;
  RiderScope.read(context).signOut();
  Navigator.of(
    context,
  ).pushNamedAndRemoveUntil(AppRoutes.riderLogin, (_) => false);
}

/// The approved rider's app: Home, Jobs, Alerts and Account tabs.
class RiderDashboard extends StatefulWidget {
  const RiderDashboard({super.key});

  @override
  State<RiderDashboard> createState() => _RiderDashboardState();
}

class _RiderDashboardState extends State<RiderDashboard> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final rider = RiderScope.of(context);
    final tabs = <Widget>[
      const _HomeTab(),
      const _JobsTab(),
      const _EmptyTab(
        icon: Icons.notifications_none,
        title: 'No alerts yet',
        message: 'Payouts, approvals and hub notices will show up here.',
      ),
      const _AccountTab(),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: IndexedStack(index: _tab, children: tabs),
        ),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            indicatorColor: AppColors.primaryLight,
            height: 64,
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: states.contains(WidgetState.selected)
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: AppColors.primary),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: rider.offer != null,
                  smallSize: 8,
                  child: const Icon(Icons.local_shipping_outlined),
                ),
                selectedIcon: const Icon(
                  Icons.local_shipping,
                  color: AppColors.primary,
                ),
                label: 'Jobs',
              ),
              const NavigationDestination(
                icon: Icon(Icons.notifications_none),
                selectedIcon: Icon(
                  Icons.notifications,
                  color: AppColors.primary,
                ),
                label: 'Alerts',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: AppColors.primary),
                label: 'Account',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

// ---------------------------------------------------------------------------
// Home
// ---------------------------------------------------------------------------

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final rider = RiderScope.of(context);
    final offer = rider.offer;
    final active = rider.activeJob;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: JobHeading(
                '${_greeting()}, ${rider.profile.firstName}',
                rider.hub,
              ),
            ),
            ActionChip(
              avatar: const Icon(Icons.headset_mic_outlined, size: 15),
              label: const Text('Support'),
              onPressed: () => fakeCall(context, 'support'),
              backgroundColor: AppColors.primaryLight,
              side: BorderSide.none,
              labelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _StatusCard(online: rider.online, onChanged: rider.setOnline),
        const SizedBox(height: 14),
        if (active != null) ...[
          _ActiveJobCard(job: active),
          const SizedBox(height: 14),
        ],
        if (rider.online && offer != null) ...[
          _OfferCard(job: offer),
          const SizedBox(height: 14),
        ] else if (rider.online && active == null) ...[
          const _SearchingCard(),
          const SizedBox(height: 14),
        ],
        const SectionLabel('Nearby demand'),
        const RouteMap(pickups: 2, caption: 'Busy around Ikeja & Ketu'),
        const SizedBox(height: 18),
        const SectionLabel('Today’s brief'),
        JobCard(
          child: Column(
            children: [
              IconInfoRow(
                icon: Icons.check_circle_outline,
                title: '${rider.completedToday} deliveries',
                subtitle: 'Completed today',
              ),
              const Divider(height: 22, color: AppColors.divider),
              IconInfoRow(
                icon: Icons.account_balance_wallet_outlined,
                title: formatNaira(rider.earnedToday),
                subtitle: 'Earned today',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const RiderBriefNote(),
      ],
    );
  }
}

class RiderBriefNote extends StatelessWidget {
  const RiderBriefNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const WarningNote(
      title: 'Before you leave',
      message:
          'Check your bike, carry your ID and keep your phone charged. '
          'Customers rely on you for fresh produce.',
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.online, required this.onChanged});

  final bool online;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: online ? AppColors.primary : const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      online ? 'You’re online' : 'You’re offline',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: online ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      online
                          ? 'New delivery requests will appear here.'
                          : 'Switch on when you’re ready to ride.',
                      style: TextStyle(
                        fontSize: 12,
                        color: online
                            ? Colors.white.withValues(alpha: 0.85)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: online,
                onChanged: onChanged,
                activeThumbColor: AppColors.primary,
                activeTrackColor: Colors.white,
              ),
            ],
          ),
          if (!online) ...[
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Go online',
              trailingIcon: Icons.power_settings_new,
              onPressed: () => onChanged(true),
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchingCard extends StatelessWidget {
  const _SearchingCard();

  @override
  Widget build(BuildContext context) {
    return const JobCard(
      child: Row(
        children: [
          SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Looking for deliveries near you…',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.job});

  final DeliveryJob job;

  @override
  Widget build(BuildContext context) {
    return JobCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Your jobs',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
              const StatusChip('Live offer'),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${job.pickups.first.name} → ${job.dropOffArea}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            '${job.pickups.length} pickups · ${job.distanceKm} km · '
            '${formatNaira(job.payout)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Review assignment',
            trailingIcon: Icons.arrow_forward,
            onPressed: () => Navigator.of(
              context,
            ).pushNamed(AppRoutes.riderNewAssignment, arguments: job),
          ),
        ],
      ),
    );
  }
}

class _ActiveJobCard extends StatelessWidget {
  const _ActiveJobCard({required this.job});

  final DeliveryJob job;

  @override
  Widget build(BuildContext context) {
    return JobCard(
      color: const Color(0xFFF3F8F3),
      bordered: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Active delivery',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
              StatusChip('#${job.id}'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Bring it to ${job.recipientName} in ${job.dropOffArea}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Resume delivery',
            onPressed: () => Navigator.of(
              context,
            ).pushNamed(AppRoutes.riderJobDetails, arguments: job),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Jobs
// ---------------------------------------------------------------------------

class _JobsTab extends StatelessWidget {
  const _JobsTab();

  @override
  Widget build(BuildContext context) {
    final rider = RiderScope.of(context);
    final offer = rider.offer;
    final active = rider.activeJob;

    if (offer == null && active == null) {
      return _EmptyTab(
        icon: Icons.local_shipping_outlined,
        title: 'No jobs right now',
        message: rider.online
            ? 'We’ll show new deliveries here as they come in.'
            : 'Go online from Home to start receiving deliveries.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        const JobHeading('Your jobs', 'Offers and deliveries in progress.'),
        const SizedBox(height: 16),
        if (active != null) _ActiveJobCard(job: active),
        if (offer != null) _OfferCard(job: offer),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Account / empty
// ---------------------------------------------------------------------------

class _AccountTab extends StatelessWidget {
  const _AccountTab();

  @override
  Widget build(BuildContext context) {
    final rider = RiderScope.of(context);
    final profile = rider.profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        JobHeading(profile.fullName, 'Rider ${rider.riderId} · ${rider.hub}'),
        const SizedBox(height: 18),
        JobCard(
          child: Column(
            children: [
              IconInfoRow(
                icon: Icons.call_outlined,
                title: profile.internationalPhone,
                subtitle: 'Phone',
              ),
              const Divider(height: 22, color: AppColors.divider),
              IconInfoRow(
                icon: Icons.mail_outline,
                title: profile.email,
                subtitle: 'Email',
              ),
              const Divider(height: 22, color: AppColors.divider),
              IconInfoRow(
                icon: Icons.badge_outlined,
                title: rider.licenceExpiry,
                subtitle: 'Licence expiry',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () => confirmRiderLogOut(context),
          icon: const Icon(Icons.logout, size: 18),
          label: const Text('Log out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: AppColors.primary),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
