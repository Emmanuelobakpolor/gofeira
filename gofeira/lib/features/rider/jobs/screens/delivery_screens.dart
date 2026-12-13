import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../state/rider_controller.dart';
import '../delivery_job.dart';
import '../widgets/job_widgets.dart';

/// "11:10 am"
String _clock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${time.hour < 12 ? 'am' : 'pm'}';
}

/// Back to the dashboard, clearing the job screens.
void _backToDashboard(BuildContext context) {
  Navigator.of(context).popUntil(
    (route) => route.settings.name == AppRoutes.riderHome || route.isFirst,
  );
}

// ---------------------------------------------------------------------------
// On your way
// ---------------------------------------------------------------------------

class OnTheWayScreen extends StatelessWidget {
  const OnTheWayScreen({super.key, required this.job});

  final DeliveryJob job;

  @override
  Widget build(BuildContext context) {
    final arrival = DateTime.now().add(Duration(minutes: job.etaMinutes));
    return JobScaffold(
      title: 'Active delivery',
      showBack: false,
      trailing: const StatusChip('On route'),
      actions: [
        PrimaryButton(
          label: 'I’ve reached the customer',
          onPressed: () => Navigator.of(context).pushReplacementNamed(
            AppRoutes.riderReachedCustomer,
            arguments: job,
          ),
        ),
        SecondaryButton(
          label: 'Call ${job.recipientName.split(' ').first}',
          height: 46,
          onPressed: () => fakeCall(context, job.recipientName),
        ),
      ],
      children: [
        JobHeading(
          'On your way to ${job.dropOffArea}',
          'All pickups collected. Drive safe and keep the goods upright.',
        ),
        const SizedBox(height: 14),
        JobCard(
          color: const Color(0xFFF3F8F3),
          bordered: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Arrive at ${_clock(arrival)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${job.etaMinutes} min · ${job.distanceKm} km remaining',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.45, end: 0.9),
          duration: const Duration(seconds: 12),
          builder: (context, value, _) => RouteMap(
            pickups: 0,
            progress: value,
            caption: 'Heading to ${job.dropOffArea}',
          ),
        ),
        const SizedBox(height: 16),
        const SectionLabel('Recipient'),
        JobCard(
          child: Column(
            children: [
              IconInfoRow(
                icon: Icons.person_outline,
                title: job.recipientName,
                subtitle: job.dropOff.name,
                trailing: PillButton(
                  label: 'Call',
                  icon: Icons.call_outlined,
                  onPressed: () => fakeCall(context, job.recipientName),
                ),
              ),
              const Divider(height: 22, color: AppColors.divider),
              IconInfoRow(
                icon: Icons.sticky_note_2_outlined,
                title: 'Handover note',
                subtitle: job.dropOff.detail,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const WarningNote(
          title: 'Verify at the door',
          message:
              'Ask the customer for their 4-digit code before handing over '
              'anything.',
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Reached the customer
// ---------------------------------------------------------------------------

class ReachedCustomerScreen extends StatelessWidget {
  const ReachedCustomerScreen({super.key, required this.job});

  final DeliveryJob job;

  @override
  Widget build(BuildContext context) {
    return JobScaffold(
      title: 'Customer handover',
      showBack: false,
      actions: [
        PrimaryButton(
          label: 'Continue to handover',
          trailingIcon: Icons.arrow_forward,
          onPressed: () => Navigator.of(context).pushReplacementNamed(
            AppRoutes.riderProofOfDelivery,
            arguments: job,
          ),
        ),
        SecondaryButton(
          label: 'Recipient unavailable',
          height: 46,
          onPressed: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.riderHandoverFailed, arguments: job),
        ),
      ],
      children: [
        const JobHeading(
          'You’ve reached the customer',
          'Let them know you’re at the door.',
        ),
        const SizedBox(height: 16),
        JobCard(
          child: Column(
            children: [
              IconInfoRow(
                icon: Icons.person_outline,
                title: job.recipientName,
                subtitle: 'Recipient · ${job.dropOffArea}',
                trailing: PillButton(
                  label: 'Call',
                  icon: Icons.call_outlined,
                  onPressed: () => fakeCall(context, job.recipientName),
                ),
              ),
              const Divider(height: 22, color: AppColors.divider),
              IconInfoRow(
                icon: Icons.place_outlined,
                title: job.dropOff.name,
                subtitle: job.dropOff.detail,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const SectionLabel('Before you hand over'),
        const JobCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Tip(
                Icons.badge_outlined,
                'Confirm you are speaking to '
                'the person named on the order.',
              ),
              SizedBox(height: 12),
              _Tip(
                Icons.pin_outlined,
                'Ask for their 4-digit code. Never '
                'share it or hand over without it.',
              ),
              SizedBox(height: 12),
              _Tip(
                Icons.shopping_basket_outlined,
                'Let them check the '
                'items before you leave.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Proof of delivery: code entry
// ---------------------------------------------------------------------------

class ProofOfDeliveryScreen extends StatefulWidget {
  const ProofOfDeliveryScreen({super.key, required this.job});

  final DeliveryJob job;

  @override
  State<ProofOfDeliveryScreen> createState() => _ProofOfDeliveryScreenState();
}

class _ProofOfDeliveryScreenState extends State<ProofOfDeliveryScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  bool _acknowledged = false;
  bool _asAgreed = false;
  bool _wrong = false;

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _ready => _code.text.length == 4 && _acknowledged && _asAgreed;

  void _confirm() {
    if (_code.text != widget.job.handoverCode) {
      setState(() => _wrong = true);
      HapticFeedback.mediumImpact();
      AppToast.show(context, 'That code doesn’t match. Ask again.');
      return;
    }
    Navigator.of(
      context,
    ).pushReplacementNamed(AppRoutes.riderDelivered, arguments: widget.job);
  }

  @override
  Widget build(BuildContext context) {
    return JobScaffold(
      title: 'Proof of delivery',
      actions: [
        PrimaryButton(
          label: 'Confirm delivery',
          onPressed: _ready ? _confirm : null,
        ),
      ],
      children: [
        const JobHeading(
          'Request for code',
          'Ask the customer to read out their 4-digit delivery code.',
        ),
        const SizedBox(height: 18),
        const SectionLabel('Delivery code'),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _focus.requestFocus,
          child: Stack(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    _CodeBox(
                      char: i < _code.text.length ? _code.text[i] : '',
                      active: _focus.hasFocus && i == _code.text.length,
                      error: _wrong,
                    ),
                  ],
                ],
              ),
              // Real field kept invisible so the number pad and paste work.
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: _code,
                    focusNode: _focus,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    onChanged: (_) => setState(() => _wrong = false),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_wrong)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Center(
              child: Text(
                'Incorrect code',
                style: TextStyle(fontSize: 12, color: AppColors.error),
              ),
            ),
          ),
        const SizedBox(height: 22),
        const SectionLabel('Recipient acknowledged'),
        JobCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              CheckboxListTile(
                value: _acknowledged,
                onChanged: (v) => setState(() => _acknowledged = v ?? false),
                activeColor: AppColors.primary,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                title: Text(
                  '${widget.job.recipientName} has received the order',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              CheckboxListTile(
                value: _asAgreed,
                onChanged: (v) => setState(() => _asAgreed = v ?? false),
                activeColor: AppColors.primary,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                title: const Text(
                  'Delivered in good condition, as agreed',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(
              context,
            ).pushNamed(AppRoutes.riderHandoverFailed, arguments: widget.job),
            child: const Text(
              'Can’t complete handover?',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({
    required this.char,
    required this.active,
    required this.error,
  });

  final String char;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error
        ? AppColors.error
        : active || char.isNotEmpty
        ? AppColors.primary
        : AppColors.border;
    return Container(
      height: 60,
      width: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: active ? 1.8 : 1.2),
      ),
      child: Text(
        char,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Delivered
// ---------------------------------------------------------------------------

class DeliveredScreen extends StatefulWidget {
  const DeliveredScreen({super.key, required this.job});

  final DeliveryJob job;

  @override
  State<DeliveredScreen> createState() => _DeliveredScreenState();
}

class _DeliveredScreenState extends State<DeliveredScreen> {
  final _time = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Earnings land as soon as the handover is confirmed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) RiderScope.read(context).completeJob();
    });
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    return JobScaffold(
      title: 'Delivery recorded',
      showBack: false,
      actions: [
        PrimaryButton(
          label: 'Send receipt to buyer',
          onPressed: () => Navigator.of(
            context,
          ).pushReplacementNamed(AppRoutes.riderOrderComplete, arguments: job),
        ),
      ],
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            height: 76,
            width: 76,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 40,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'Delivered with care',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            'Handed to ${job.recipientName} at ${_clock(_time)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 22),
        JobCard(
          child: Column(
            children: [
              _SummaryRow('Order', '#${job.id}'),
              const Divider(height: 20, color: AppColors.divider),
              _SummaryRow('Items', '${job.items.length} delivered'),
              const Divider(height: 20, color: AppColors.divider),
              _SummaryRow('Distance', '${job.distanceKm} km'),
              const Divider(height: 20, color: AppColors.divider),
              _SummaryRow(
                'You earned',
                formatNaira(job.payout),
                emphasise: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.emphasise = false});

  final String label;
  final String value;
  final bool emphasise;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasise ? 16 : 14,
            fontWeight: FontWeight.w700,
            color: emphasise ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Order complete
// ---------------------------------------------------------------------------

class OrderCompleteScreen extends StatelessWidget {
  const OrderCompleteScreen({super.key, required this.job});

  final DeliveryJob job;

  @override
  Widget build(BuildContext context) {
    final rider = RiderScope.of(context);
    return JobScaffold(
      title: 'Order complete',
      showBack: false,
      actions: [
        PrimaryButton(
          label: 'Find a new delivery',
          trailingIcon: Icons.arrow_forward,
          onPressed: () => _backToDashboard(context),
        ),
        QuietLink(
          label: 'Back to home',
          onPressed: () => _backToDashboard(context),
        ),
      ],
      children: [
        const JobHeading(
          'Buyer receipt confirmed',
          'The buyer has been sent their receipt and the order is closed.',
        ),
        const SizedBox(height: 18),
        const SectionLabel('Order summary'),
        JobCard(
          child: Column(
            children: [
              for (var i = 0; i < job.items.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        job.items[i].name,
                        style: const TextStyle(fontSize: 14),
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
        const SizedBox(height: 16),
        const SectionLabel('Today so far'),
        JobCard(
          color: const Color(0xFFF3F8F3),
          bordered: false,
          child: Row(
            children: [
              Expanded(child: _Stat('Deliveries', '${rider.completedToday}')),
              Expanded(child: _Stat('Earned', formatNaira(rider.earnedToday))),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
