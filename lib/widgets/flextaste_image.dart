import 'package:flutter/material.dart';

import '../theme/flextaste_colors.dart';

class FlexTasteImage extends StatelessWidget {
  const FlexTasteImage({
    super.key,
    required this.image,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.fastfood_rounded,
  });

  final String image;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final imageWidget = image.startsWith('assets/')
        ? Image.asset(
            image,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) => _fallback(),
          )
        : Image.network(
            image,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) => _fallback(),
          );

    if (borderRadius == null) return imageWidget;

    return ClipRRect(
      borderRadius: borderRadius!,
      child: imageWidget,
    );
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFFFE3D8),
      child: Icon(fallbackIcon, color: FlexTasteColors.orange),
    );
  }
}
