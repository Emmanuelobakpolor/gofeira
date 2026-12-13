import 'package:flutter/material.dart';

/// Window widths where the layout changes.
class Breakpoints {
  Breakpoints._();

  /// From here the customer app shows a sidebar instead of the bottom bar.
  static const double wide = 900;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wide;
}

/// Centres [child] and caps its width, so phone-shaped screens don't
/// stretch across a desktop browser. Does nothing when the space is
/// narrower than [maxWidth].
///
/// The child sees the capped width through [MediaQuery], so anything that
/// sizes itself from the screen width stays in proportion.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = 560,
    this.background = const Color(0xFFF1F5F1),
  });

  final Widget child;
  final double maxWidth;

  /// Colour of the space on either side.
  final Color background;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width < maxWidth ? media.size.width : maxWidth;
    return ColoredBox(
      color: background,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: width,
          child: MediaQuery(
            data: media.copyWith(size: Size(width, media.size.height)),
            child: child,
          ),
        ),
      ),
    );
  }
}
