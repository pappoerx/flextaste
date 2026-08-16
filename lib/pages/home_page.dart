import 'package:flutter/material.dart';

import '../models/kitchen.dart';
import '../theme/flextaste_colors.dart';
import '../widgets/brand_mark.dart';
import '../widgets/kitchen_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedCategory = 0;

  static const categories = [
    ('All', Icons.grid_view_rounded),
    ('Local', Icons.soup_kitchen_outlined),
    ('Healthy', Icons.eco_outlined),
    ('Bakery', Icons.bakery_dining_outlined),
    ('Vegan', Icons.spa_outlined),
  ];

  static const kitchens = [
    Kitchen(
      name: 'Ama\'s Home Kitchen',
      type: 'Ghanaian • Home cooked',
      rating: '4.9',
      time: '20–30 min',
      delivery: 'GH₵ 8 delivery',
      image:
          'https://images.unsplash.com/photo-1601050690597-df0568f70950?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'The Green Bowl',
      type: 'Healthy • Vegan friendly',
      rating: '4.8',
      time: '25–35 min',
      delivery: 'Free delivery',
      image:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Nana\'s Bakehouse',
      type: 'Pastries • Fresh bread',
      rating: '4.7',
      time: '15–25 min',
      delivery: 'GH₵ 6 delivery',
      image:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=800&q=85',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _header()),
        SliverToBoxAdapter(child: _search()),
        SliverToBoxAdapter(child: _hero()),
        SliverToBoxAdapter(child: _categoryList()),
        SliverToBoxAdapter(child: _sectionTitle()),
        SliverList.builder(
          itemCount: kitchens.length,
          itemBuilder: (_, index) => KitchenCard(kitchen: kitchens[index]),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 20, 18, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    BrandMark(),
                    SizedBox(width: 8),
                    Text(
                      'FlexTaste',
                      style: TextStyle(
                        color: FlexTasteColors.ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                const Text(
                  'DELIVERING TO',
                  style: TextStyle(
                    color: Color(0xFF92958F),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                InkWell(
                  onTap: () {},
                  child: const Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: FlexTasteColors.orange,
                        size: 17,
                      ),
                      SizedBox(width: 3),
                      Text(
                        'East Legon, Accra',
                        style: TextStyle(
                          color: FlexTasteColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down_rounded, size: 19),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Stack(
            children: [
              Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: IconButton(
                  onPressed: () {},
                  tooltip: 'Notifications',
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
              ),
              Positioned(
                right: 8,
                top: 7,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: FlexTasteColors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 7),
          const CircleAvatar(
            radius: 23,
            backgroundColor: Color(0xFFFFD9CB),
            child: Icon(
              Icons.person_rounded,
              color: FlexTasteColors.orange,
              size: 27,
            ),
          ),
        ],
      ),
    );
  }

  Widget _search() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search meals, chefs or kitchens',
          hintStyle: const TextStyle(color: Color(0xFF9A9D98), fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: FlexTasteColors.ink),
          suffixIcon: Padding(
            padding: const EdgeInsets.all(6),
            child: Container(
              decoration: BoxDecoration(
                color: FlexTasteColors.ink,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.tune_rounded, color: Colors.white),
            ),
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _hero() {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: FlexTasteColors.ink,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2418211A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -35,
            bottom: -50,
            child: Container(
              width: 215,
              height: 215,
              decoration: const BoxDecoration(
                color: FlexTasteColors.orange,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 23,
            top: 34,
            child: Transform.rotate(
              angle: -0.12,
              child: Container(
                width: 116,
                height: 116,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E8),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 7),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 12),
                  ],
                ),
                child: const Icon(
                  Icons.rice_bowl_rounded,
                  color: FlexTasteColors.orange,
                  size: 64,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 21, 170, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: FlexTasteColors.orange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'TASTE LOCAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Real food.\nMade nearby.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                  ),
                ),
                const Spacer(),
                const Row(
                  children: [
                    Text(
                      'Explore kitchens',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryList() {
    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: SizedBox(
        height: 82,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (_, index) {
            final selected = selectedCategory == index;
            return InkWell(
              onTap: () => setState(() => selectedCategory = index),
              borderRadius: BorderRadius.circular(18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 72,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? FlexTasteColors.orange : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: selected
                      ? const [
                          BoxShadow(
                            color: Color(0x33FF6B35),
                            blurRadius: 12,
                            offset: Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      categories[index].$2,
                      size: 22,
                      color: selected ? Colors.white : FlexTasteColors.ink,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      categories[index].$1,
                      style: TextStyle(
                        color: selected ? Colors.white : FlexTasteColors.ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _sectionTitle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(21, 27, 13, 14),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Popular near you',
                  style: TextStyle(
                    color: FlexTasteColors.ink,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Freshly made by trusted local chefs',
                  style: TextStyle(color: FlexTasteColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'See all',
              style: TextStyle(
                color: FlexTasteColors.orange,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
