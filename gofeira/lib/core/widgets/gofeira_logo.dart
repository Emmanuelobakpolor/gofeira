import 'package:flutter/material.dart';

class AppAssets {
  AppAssets._();

  static const String logoIcon = 'lib/assets/image2.png';
  static const String logoWordmark = 'lib/assets/image.png';
}

/// Gofeira logo: icon mark followed by the wordmark.
class GofeiraLogo extends StatelessWidget {
  const GofeiraLogo({super.key, this.height = 34});

  /// Height of the icon mark. The wordmark scales with it.
  final double height;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(AppAssets.logoIcon, height: height),
        SizedBox(width: height * 0.08),
        Image.asset(AppAssets.logoWordmark, height: height * 0.95),
      ],
    );
  }
}
