import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/models/controller_model.dart';
import '../presentation/controller_brand.dart';

class ControllerBrandLogo extends StatelessWidget {
  const ControllerBrandLogo({super.key, required this.family, this.size = 52});

  final ControllerFamily family;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brand = ControllerBrand.of(family);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: brand.color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: FaIcon(
        brand.logo,
        size: size * 0.5,
        color: brand.color,
        semanticLabel: brand.label,
      ),
    );
  }
}

/// Brand name above the model name.
class ControllerTitle extends StatelessWidget {
  const ControllerTitle({super.key, required this.model});

  final ControllerModel model;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final brand = ControllerBrand.of(model.family);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          brand.label.toUpperCase(),
          style: textTheme.labelMedium?.copyWith(
            color: brand.color,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        Text(
          model.name,
          style: textTheme.titleMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
