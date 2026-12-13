import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gofeira_logo.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';

/// First screen for delivery partners, shown after picking "Driver" on role
/// selection. Riders get this single page rather than the shopper slides.
class RiderWelcomeScreen extends StatefulWidget {
  const RiderWelcomeScreen({super.key});

  /// Swap this file for a photo of one of your own riders.
  static const photo = 'assets/rider/welcome.jpg';

  @override
  State<RiderWelcomeScreen> createState() => _RiderWelcomeScreenState();
}

class _RiderWelcomeScreenState extends State<RiderWelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  /// Slow push-in on the photo so the page doesn't feel static.
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _intro.dispose();
    _zoom.dispose();
    super.dispose();
  }

  /// Fades and lifts [child] in during its slice of the intro.
  Widget _reveal(double start, Widget child) {
    final animation = CurvedAnimation(
      parent: _intro,
      curve: Interval(start, (start + 0.45).clamp(0, 1), curve: Curves.easeOut),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _reveal(0, const GofeiraLogo(height: 28)),
                      const SizedBox(height: 22),
                      _reveal(0.08, const _Heading()),
                      const SizedBox(height: 16),
                      _reveal(
                        0.2,
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: AspectRatio(
                            aspectRatio: 4 / 3,
                            child: AnimatedBuilder(
                              animation: _zoom,
                              builder: (context, child) => Transform.scale(
                                scale:
                                    1.03 +
                                    0.06 *
                                        Curves.easeInOut.transform(_zoom.value),
                                child: child,
                              ),
                              child: Image.asset(
                                RiderWelcomeScreen.photo,
                                fit: BoxFit.cover,
                                semanticLabel:
                                    'Trader at a busy Nigerian market',
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _reveal(0.32, const _Highlights()),
                      const SizedBox(height: 14),
                      _reveal(
                        0.42,
                        const Text(
                          'Have your ID, driving licence and vehicle documents '
                          'ready to apply.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _reveal(
                0.5,
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Column(
                    children: [
                      PrimaryButton(
                        label: 'Become a Gofeira rider',
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.riderSignup),
                      ),
                      const SizedBox(height: 10),
                      SecondaryButton(
                        label: 'I already have an account',
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.riderLogin),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DELIVERY PARTNERS · LAGOS',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: AppColors.primary,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Fresh from market.\nDelivered with care.',
          style: TextStyle(
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Move good food across Lagos with Gofeira.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _Highlights extends StatelessWidget {
  const _Highlights();

  static const _items = [
    (
      Icons.alt_route_rounded,
      'One clear route',
      'Collect from vendors, check out at the hub, deliver safely.',
    ),
    (
      Icons.verified_user_outlined,
      'Verified and supported',
      'Identity checks and dispatch help every step.',
    ),
    (
      Icons.schedule_rounded,
      'Your shift, made simple',
      'Choose your availability and stay in control.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8F3),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          for (final (icon, title, detail) in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 30,
                    width: 30,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 16, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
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
                          detail,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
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
