import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../dashboard/rider_dashboard.dart';
import '../state/rider_controller.dart';
import '../verification/approved_screen.dart';
import '../verification/review_queue_screen.dart';
import '../verification/upload_documents_screen.dart';
import '../widgets/rider_widgets.dart';

/// Where riders land after signup or sign in. Shows the step their
/// application is at, and moves on by itself when the status changes:
/// documents → review queue → approved → dashboard.
class RiderHomeScreen extends StatefulWidget {
  const RiderHomeScreen({super.key});

  @override
  State<RiderHomeScreen> createState() => _RiderHomeScreenState();
}

class _RiderHomeScreenState extends State<RiderHomeScreen> {
  /// "Proceed to dashboard" from the review queue.
  bool _browsingDashboard = false;

  @override
  Widget build(BuildContext context) {
    final rider = RiderScope.of(context);
    final header = RiderHeader(
      trailing: IconButton(
        tooltip: 'Log out',
        onPressed: () => confirmRiderLogOut(context),
        style: IconButton.styleFrom(backgroundColor: const Color(0xFFF4F4F4)),
        icon: const Icon(Icons.logout, size: 19),
      ),
    );

    final (key, child) = switch (rider.status) {
      RiderStatus.documents => (
        'documents',
        UploadDocumentsScreen(header: header),
      ),
      RiderStatus.underReview when !_browsingDashboard => (
        'review',
        ReviewQueueScreen(
          header: header,
          onProceed: () => setState(() => _browsingDashboard = true),
        ),
      ),
      RiderStatus.approved when !rider.welcomed => (
        'approved',
        ApprovedScreen(header: header),
      ),
      RiderStatus.approved => ('dashboard', const RiderDashboard()),
      _ => (
        'pending',
        _PendingDashboard(
          header: header,
          onViewApplication: () => setState(() => _browsingDashboard = false),
        ),
      ),
    };

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(key), child: child),
      ),
    );
  }
}

/// Shown to riders still waiting on approval who skipped ahead from the
/// review queue.
class _PendingDashboard extends StatefulWidget {
  const _PendingDashboard({
    required this.header,
    required this.onViewApplication,
  });

  final Widget header;
  final VoidCallback onViewApplication;

  @override
  State<_PendingDashboard> createState() => _PendingDashboardState();
}

class _PendingDashboardState extends State<_PendingDashboard> {
  bool _checking = false;

  Future<void> _checkStatus() async {
    setState(() => _checking = true);
    await ReviewQueueScreen.checkStatus(RiderScope.read(context));
    if (mounted) setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    final rider = RiderScope.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              widget.header,
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 16, bottom: 12),
                  children: [
                    RiderTitle(
                      'Welcome, ${rider.profile.firstName}',
                      'Rider ${rider.riderId} · ${rider.hub}',
                    ),
                    const SizedBox(height: 18),
                    _ReviewCard(
                      checking: _checking,
                      onCheck: _checkStatus,
                      onView: widget.onViewApplication,
                    ),
                    const SizedBox(height: 22),
                    const Center(
                      child: Text(
                        'Going online unlocks once your application is '
                        'approved.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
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
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.checking,
    required this.onCheck,
    required this.onView,
  });

  final bool checking;
  final VoidCallback onCheck;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Application under review',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'We’ll let you know as soon as you’re approved.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          // Wraps rather than overflowing at large text sizes.
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                onPressed: checking ? null : onCheck,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: checking
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Check status'),
              ),
              TextButton(
                onPressed: onView,
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                child: const Text(
                  'View application',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
