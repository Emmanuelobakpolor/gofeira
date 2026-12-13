import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../state/rider_controller.dart';
import '../delivery_job.dart';
import '../widgets/job_widgets.dart';

/// "Can't complete handover?": the rider has waited at the door and
/// needs to retry, ask for help or take the order back to the hub.
class HandoverFailedScreen extends StatefulWidget {
  const HandoverFailedScreen({super.key, required this.job});

  final DeliveryJob job;

  @override
  State<HandoverFailedScreen> createState() => _HandoverFailedScreenState();
}

class _HandoverFailedScreenState extends State<HandoverFailedScreen> {
  static const _reasons = [
    'Customer not answering',
    'Wrong or unreachable address',
    'Customer refused the order',
    'Unsafe to hand over',
  ];

  late final Timer _timer;

  /// Already ten minutes at the door when this screen opens.
  Duration _waited = const Duration(minutes: 10);
  String? _reason;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _waited += const Duration(seconds: 1));
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _elapsed {
    final m = _waited.inMinutes.toString().padLeft(2, '0');
    final s = (_waited.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _returnToHub() async {
    final confirmed = await showAppDialog(
      context,
      icon: Icons.assignment_return_outlined,
      title: 'Return order to hub?',
      message:
          'The order goes back to the ${RiderScope.read(context).hub.split(' · ').last}. '
          'You won’t earn for this delivery.',
      primaryLabel: 'Return order',
      secondaryLabel: 'Keep waiting',
      primaryFirst: true,
    );
    if (confirmed != true || !mounted) return;
    final navigator = Navigator.of(context);
    RiderScope.read(context).abandonJob();
    navigator.popUntil(
      (route) => route.settings.name == AppRoutes.riderHome || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    return JobScaffold(
      title: 'Handover problem',
      trailing: const StatusChip('Needs attention', amber: true),
      actions: [
        PrimaryButton(
          label: 'Call the customer again',
          onPressed: () => fakeCall(context, job.recipientName),
        ),
        SecondaryButton(
          label: 'Request assistance',
          height: 46,
          onPressed: () => AppToast.show(
            context,
            'Support has been notified and will call you.',
            type: ToastType.success,
          ),
        ),
        QuietLink(label: 'Return order to hub', onPressed: _returnToHub),
      ],
      children: [
        const JobHeading(
          'Can’t complete handover?',
          'Try the customer again, or get help before returning the order.',
        ),
        const SizedBox(height: 16),
        JobCard(
          color: const Color(0xFFF3F8F3),
          bordered: false,
          child: Column(
            children: [
              Text(
                'Waiting · $_elapsed elapsed',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Keep trying for at least 15 minutes before returning.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionLabel('Contact options'),
        JobCard(
          child: Column(
            children: [
              IconInfoRow(
                icon: Icons.person_outline,
                title: job.recipientName,
                subtitle: job.recipientPhone,
                trailing: PillButton(
                  label: 'Call',
                  icon: Icons.call_outlined,
                  onPressed: () => fakeCall(context, job.recipientName),
                ),
              ),
              const Divider(height: 22, color: AppColors.divider),
              IconInfoRow(
                icon: Icons.support_agent_outlined,
                title: 'Gofeira support',
                subtitle: 'Open 24 hours',
                trailing: PillButton(
                  label: 'Call',
                  icon: Icons.call_outlined,
                  onPressed: () => fakeCall(context, 'support'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionLabel('What happened?'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in _reasons)
              ChoiceChip(
                label: Text(r),
                selected: _reason == r,
                onSelected: (_) => setState(() => _reason = r),
                selectedColor: AppColors.primaryLight,
                checkmarkColor: AppColors.primary,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _reason == r
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                side: BorderSide(
                  color: _reason == r ? AppColors.primary : AppColors.border,
                ),
                backgroundColor: Colors.white,
              ),
          ],
        ),
        const SizedBox(height: 18),
        const WarningNote(
          title: 'Keep the package safe',
          message:
              'Do not leave the order with a neighbour or at the gate. Hold '
              'it until support confirms the next step.',
        ),
      ],
    );
  }
}
