import 'package:flutter/material.dart';

import '../../../../core/widgets/illustration.dart';
import '../../models/product.dart';

/// Dark green promo banner. The copy changes with the shopping mode.
class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.mode, required this.onExplore});

  final ShopMode mode;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final retail = mode == ShopMode.retail;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      // Grows past the design height when the system text size is large.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 172),
        child: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFF0A2E0E), Color(0xFF16501D)],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                switchInCurve: Curves.easeOutBack,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.85, end: 1.0).animate(animation),
                    alignment: Alignment.centerRight,
                    child: child,
                  ),
                ),
                child: _ProduceArt(key: ValueKey(mode), mode: mode),
              ),
            ),
            // Darken the left side so the copy stays readable over the art.
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: [0.0, 0.5, 0.75],
                    colors: [
                      Color(0xF20A2E0E),
                      Color(0xB30A2E0E),
                      Color(0x000A2E0E),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.08),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topLeft,
                  children: [...previous, ?current],
                ),
                child: Column(
                  key: ValueKey(mode),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      retail
                          ? 'STRAIGHT FROM THE SOURCE'
                          : 'FOR SHOPS, RESTAURANTS & EVENTS',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      retail
                          ? 'Real food.\nReally fresh.'
                          : 'Buy in bulk.\nSave more.',
                      style: const TextStyle(
                        fontSize: 26,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        onTap: onExplore,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Text(
                            retail
                                ? 'Explore local markets'
                                : 'See wholesale deals',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0A2E0E),
                            ),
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
    );
  }
}

/// A loose pile of goods on the right of the banner: fresh produce for
/// retail, sacks and crates for wholesale.
class _ProduceArt extends StatelessWidget {
  const _ProduceArt({super.key, required this.mode});

  final ShopMode mode;

  // illustration, right, top, size, rotation
  static const _retail = [
    ('greens', -20.0, -18.0, 96.0, -0.35),
    ('tomato', 52.0, 4.0, 68.0, 0.15),
    ('pepper', 100.0, 50.0, 54.0, -0.3),
    ('carrot', -8.0, 54.0, 84.0, 0.2),
    ('onion', 62.0, 96.0, 66.0, 0.1),
    ('yam', -14.0, 104.0, 80.0, -0.2),
    ('tomato', 118.0, 112.0, 48.0, 0.4),
  ];

  static const _wholesale = [
    ('palm_oil', 124.0, 30.0, 58.0, 0.12),
    ('rice_bag', 6.0, -4.0, 112.0, -0.08),
    ('beans', 110.0, 96.0, 72.0, 0.0),
    ('crate', 26.0, 80.0, 100.0, 0.04),
    ('rice_bag', -26.0, 92.0, 84.0, 0.1),
  ];

  @override
  Widget build(BuildContext context) {
    final items = mode == ShopMode.retail ? _retail : _wholesale;
    return Stack(
      children: [
        for (final (art, right, top, size, angle) in items)
          Positioned(
            right: right,
            top: top,
            child: Transform.rotate(
              angle: angle,
              child: Illustration(art, width: size, height: size),
            ),
          ),
      ],
    );
  }
}
