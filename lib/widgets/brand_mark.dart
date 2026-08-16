import 'package:flutter/material.dart';

import '../theme/flextaste_colors.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 31,
      height: 31,
      decoration: BoxDecoration(
        color: FlexTasteColors.orange,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Icon(
        Icons.restaurant_rounded,
        color: Colors.white,
        size: 18,
      ),
    );
  }
}
