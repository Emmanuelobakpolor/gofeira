import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/primary_button.dart';

class _Slide {
  const _Slide({
    required this.image,
    required this.fallback,
    required this.title,
    required this.message,
  });

  /// Hero picture from the design. Drop the real artwork in at this path
  /// and it replaces the illustrated stand-in below.
  final String image;

  /// Illustrations shown until the hero picture exists.
  final List<String> fallback;
  final String title;
  final String message;
}

/// Two intro slides: a hero picture on a soft grey backdrop, and a white
/// card with the copy, a page marker and the two ways in.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _backdrop = Color(0xFFD9D8D4);
  static const _paleGreen = Color(0xFFCBD8CB);

  static const _slides = [
    _Slide(
      image: 'lib/assets/2ffb91686c4b98d99c8f4f60bc959ea588066ee0.png',
      fallback: ['tomato', 'shopping_bag', 'pepper', 'jollof'],
      title: 'Fresh Groceries &\nReady-to-Eat Meals',
      message:
          'Shop, package what you want and get it delivered to you in '
          'minutes.',
    ),
    _Slide(
      image: 'lib/assets/bea28fa67e908567aec76c8d03a0f123a7385962.png',
      fallback: ['small_chops', 'shopping_bag', 'crate'],
      title: 'Your groceries,\npacked with care.',
      message: 'Would you like your raw food packaged? Let us know.',
    ),
  ];

  final _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// The app picks Customer or Rider; the web picks Buyer or Seller.
  void _toRoleSelection() => Navigator.of(
    context,
  ).pushReplacementNamed(kIsWeb ? AppRoutes.webRole : AppRoutes.roleSelection);

  void _signUp() =>
      Navigator.of(context).pushReplacementNamed(AppRoutes.customerSignup);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _backdrop,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 20, 0),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    child: InkWell(
                      onTap: _toRoleSelection,
                      borderRadius: BorderRadius.circular(100),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (p) => setState(() => _page = p),
                  itemBuilder: (context, i) => _Hero(slide: _slides[i]),
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Copy follows the page; the card itself stays put.
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Column(
                          key: ValueKey(_page),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _slides[_page].title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 25,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _slides[_page].message,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _PageMarker(count: _slides.length, page: _page),
                      const SizedBox(height: 28),
                      PrimaryButton(
                        label: 'Continue to App',
                        onPressed: _toRoleSelection,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton(
                          onPressed: _signUp,
                          style: FilledButton.styleFrom(
                            backgroundColor: _paleGreen,
                            foregroundColor: AppColors.textSecondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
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

/// The slide picture, soft-shadowed on the backdrop.
class _Hero extends StatelessWidget {
  const _Hero({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 8, 36, 12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ground shadow under the picture.
          Positioned(
            bottom: 6,
            child: Container(
              height: 26,
              width: 190,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 28,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),
          ),
          Image.asset(
            slide.image,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stack) =>
                _Fallback(names: slide.fallback),
          ),
        ],
      ),
    );
  }
}

/// Illustrated stand-in for the hero picture.
class _Fallback extends StatelessWidget {
  const _Fallback({required this.names});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 14,
      runSpacing: 14,
      children: [for (final n in names) Illustration(n, height: 84, width: 84)],
    );
  }
}

/// Short pill for the current page, small dots for the rest.
class _PageMarker extends StatelessWidget {
  const _PageMarker({required this.count, required this.page});

  final int count;
  final int page;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            height: 4,
            width: i == page ? 26 : 6,
            decoration: BoxDecoration(
              color: i == page ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
      ],
    );
  }
}
