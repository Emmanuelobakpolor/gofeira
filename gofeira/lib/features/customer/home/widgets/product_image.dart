import 'package:flutter/material.dart';

import '../../../../core/widgets/illustration.dart';
import '../../models/product.dart';

/// Product artwork tile: the product's illustration on a soft tint.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.size,
    this.borderRadius = 12,
  });

  final Product product;

  /// Square edge. When null the tile fills its parent.
  final double? size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: product.tint,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final edge = constraints.biggest.shortestSide;
          return Padding(
            padding: EdgeInsets.all(edge * 0.12),
            child: Illustration(product.art, semanticLabel: product.name),
          );
        },
      ),
    );
  }
}
