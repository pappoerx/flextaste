import 'package:flutter/material.dart';

import '../models/kitchen.dart';
import '../theme/flextaste_colors.dart';

class KitchenCard extends StatelessWidget {
  const KitchenCard({super.key, required this.kitchen});

  final Kitchen kitchen;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 128,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 13),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              kitchen.image,
              width: 116,
              height: 110,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 116,
                color: const Color(0xFFFFE3D8),
                child: const Icon(
                  Icons.restaurant_rounded,
                  color: FlexTasteColors.orange,
                  size: 42,
                ),
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  kitchen.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: FlexTasteColors.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  kitchen.type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: FlexTasteColors.muted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFB020),
                      size: 16,
                    ),
                    Text(
                      kitchen.rating,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      '  •  ',
                      style: TextStyle(color: Color(0xFFB2B4B1)),
                    ),
                    Flexible(
                      child: Text(
                        kitchen.time,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF606560),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF7EC),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    kitchen.delivery,
                    style: const TextStyle(
                      color: Color(0xFF3C8247),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: IconButton(
              onPressed: () {},
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.favorite_border_rounded, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
