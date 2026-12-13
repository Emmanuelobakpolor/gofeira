import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../delivery_job.dart';
import '../widgets/job_widgets.dart';

/// "Your collection route": tick off each pickup, then start the
/// delivery once everything is on the bike.
class JobDetailsScreen extends StatefulWidget {
  const JobDetailsScreen({super.key, required this.job});

  final DeliveryJob job;

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  final Set<int> _picked = {};
  bool _navigating = false;

  DeliveryJob get job => widget.job;
  bool get _allPicked => _picked.length == job.pickups.length;

  void _togglePickup(int i) {
    setState(() => _picked.contains(i) ? _picked.remove(i) : _picked.add(i));
  }

  void _primary() {
    if (_allPicked) {
      Navigator.of(
        context,
      ).pushReplacementNamed(AppRoutes.riderOnTheWay, arguments: job);
      return;
    }
    if (!_navigating) {
      setState(() => _navigating = true);
      AppToast.show(
        context,
        'Navigation started to ${job.pickups.first.name}',
        type: ToastType.info,
      );
    } else {
      AppToast.show(
        context,
        'Mark each pickup as collected first',
        type: ToastType.info,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final nextIndex = [
      for (var i = 0; i < job.pickups.length; i++)
        if (!_picked.contains(i)) i,
    ].firstOrNull;

    return JobScaffold(
      title: 'Job details',
      trailing: StatusChip('#${job.id}'),
      actions: [
        if (_allPicked)
          PrimaryButton(
            label: 'Start delivery',
            trailingIcon: Icons.arrow_forward,
            onPressed: _primary,
          )
        else
          PrimaryButton(
            label: _navigating
                ? 'Navigate to ${job.pickups[nextIndex!].name}'
                : 'Navigate to pickup',
            trailingIcon: Icons.near_me_outlined,
            onPressed: _primary,
          ),
        SecondaryButton(
          label: 'Call support',
          onPressed: () => fakeCall(context, 'support'),
          height: 46,
        ),
      ],
      children: [
        JobHeading(
          'Your collection route',
          'Earn ${formatNaira(job.payout)} · ${job.distanceKm} km · '
              '${job.etaMinutes} min',
        ),
        const SizedBox(height: 14),
        RouteMap(
          pickups: job.pickups.length,
          progress: _navigating ? 0.1 : 0,
          caption: '${job.pickups.length} pickups · 1 drop-off',
        ),
        const SizedBox(height: 18),
        const SectionLabel('Pickup & delivery plan'),
        JobCard(
          child: StopTimeline(
            done: _picked,
            stops: [
              for (final p in job.pickups) (p.name, p.area, p.detail),
              (job.dropOff.name, job.dropOff.area, job.dropOff.detail),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionLabel('Collection checklist'),
        JobCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < job.pickups.length; i++)
                CheckboxListTile(
                  value: _picked.contains(i),
                  onChanged: (_) => _togglePickup(i),
                  activeColor: AppColors.primary,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  title: Text(
                    'Collected at ${job.pickups[i].name}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    job.pickups[i].detail,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const RiderHandlingNote(),
      ],
    );
  }
}

/// Reassurance shown while collecting produce.
class RiderHandlingNote extends StatelessWidget {
  const RiderHandlingNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8F3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.eco_outlined, size: 18, color: AppColors.primary),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Keep produce upright and out of the sun. Fresh goods are what '
              'customers pay for.',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
