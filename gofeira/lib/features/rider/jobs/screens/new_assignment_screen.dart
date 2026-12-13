import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/illustration.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../state/rider_controller.dart';
import '../delivery_job.dart';
import '../widgets/job_widgets.dart';

/// The offer sheet: what is on, where it goes and what it pays, with a
/// countdown to answer in.
class NewAssignmentScreen extends StatefulWidget {
  const NewAssignmentScreen({super.key, required this.job});

  final DeliveryJob job;

  @override
  State<NewAssignmentScreen> createState() => _NewAssignmentScreenState();
}

class _NewAssignmentScreenState extends State<NewAssignmentScreen> {
  static const _window = 120;

  late final Timer _timer;
  int _left = _window;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left <= 1) {
        _expire();
      } else {
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _expire() {
    _timer.cancel();
    final navigator = Navigator.of(context);
    final rider = RiderScope.read(context);
    rider.declineOffer();
    AppToast.show(context, 'Offer expired', type: ToastType.info);
    navigator.pop();
  }

  void _accept() {
    _timer.cancel();
    RiderScope.read(context).acceptOffer();
    Navigator.of(
      context,
    ).pushReplacementNamed(AppRoutes.riderJobDetails, arguments: widget.job);
  }

  Future<void> _decline() async {
    _timer.cancel();
    final navigator = Navigator.of(context);
    RiderScope.read(context).declineOffer();
    navigator.pop();
  }

  String get _clock {
    final m = (_left ~/ 60).toString().padLeft(2, '0');
    final s = (_left % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final stops = [
      for (final p in job.pickups) (p.name, p.area, p.detail),
      (job.dropOff.name, job.dropOff.area, job.dropOff.detail),
    ];

    return JobScaffold(
      title: 'New assignment',
      actions: [
        PrimaryButton(label: 'Accept assignment', onPressed: _accept),
        QuietLink(label: 'Decline offer', onPressed: _decline),
      ],
      children: [
        const JobHeading(
          'A fresh delivery for you',
          'Collect from the markets below and bring it to the customer.',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            StatusChip('Earn ${formatNaira(job.payout)}'),
            StatusChip('${job.distanceKm} km · ${job.etaMinutes} min'),
            StatusChip('Answer in $_clock', amber: true),
          ],
        ),
        const SizedBox(height: 18),
        const SectionLabel('Pickup & delivery plan'),
        JobCard(child: StopTimeline(stops: stops)),
        const SizedBox(height: 18),
        const SectionLabel('What you’re carrying'),
        JobCard(
          child: Column(
            children: [
              for (var i = 0; i < job.items.length; i++) ...[
                if (i > 0) const Divider(height: 18, color: AppColors.divider),
                Row(
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F8F3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Illustration(job.items[i].asset ?? 'crate'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        job.items[i].name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      job.items[i].quantity,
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
        ),
      ],
    );
  }
}
