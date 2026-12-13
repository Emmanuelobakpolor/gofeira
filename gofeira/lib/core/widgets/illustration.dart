import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// One of the bundled flat illustrations in `assets/illustrations/`,
/// referenced by file name without the extension (e.g. `'tomato'`).
class Illustration extends StatelessWidget {
  const Illustration(
    this.name, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.semanticLabel,
  });

  final String name;
  final double? width;
  final double? height;
  final BoxFit fit;
  final String? semanticLabel;

  static String path(String name) => 'assets/illustrations/$name.svg';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      path(name),
      width: width,
      height: height,
      fit: fit,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
