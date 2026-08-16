import 'package:flutter/material.dart';

import '../data/menu_data.dart';
import '../models/meal.dart';
import '../services/cart_controller.dart';
import '../services/food_search.dart';
import '../theme/flextaste_colors.dart';
import '../widgets/flextaste_image.dart';
import 'cart_page.dart';

class KitchenMenuPage extends StatefulWidget {
  const KitchenMenuPage({
    super.key,
    required this.kitchenName,
    required this.kitchenType,
    required this.kitchenImage,
    required this.rating,
    required this.time,
    required this.delivery,
    required this.cart,
    required this.authToken,
  });

  final String kitchenName;
  final String kitchenType;
  final String kitchenImage;
  final String rating;
  final String time;
  final String delivery;
  final CartController cart;
  final String authToken;

  @override
  State<KitchenMenuPage> createState() => _KitchenMenuPageState();
}

class _KitchenMenuPageState extends State<KitchenMenuPage> {
  late final List<Meal> _meals;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _meals = menuForKitchen(
      kitchenName: widget.kitchenName,
      kitchenType: widget.kitchenType,
      kitchenImage: widget.kitchenImage,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Meal> get _visibleMeals => FoodSearch.filterMeals(_meals, _searchQuery);

  Future<void> _addMeal(Meal meal) async {
    final added = widget.cart.tryAddMeal(
      meal: meal,
      kitchen: widget.kitchenName,
      image: widget.kitchenImage,
      delivery: widget.delivery,
      eta: widget.time,
    );

    if (!added) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Start a new cart?'),
          content: Text(
            'Your cart has items from ${widget.cart.kitchenName}. '
            'Clear it to order from ${widget.kitchenName}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Clear cart'),
            ),
          ],
        ),
      );

      if (replace != true || !mounted) return;

      widget.cart.clearAndAddMeal(
        meal: meal,
        kitchen: widget.kitchenName,
        image: widget.kitchenImage,
        delivery: widget.delivery,
        eta: widget.time,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${meal.name} added to cart'),
        duration: const Duration(seconds: 1),
        action: SnackBarAction(label: 'View', onPressed: _openCart),
      ),
    );
    setState(() {});
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            CartPage(cart: widget.cart, authToken: widget.authToken),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleMeals = _visibleMeals;
    final categories = <String>{for (final meal in visibleMeals) meal.category};

    return ListenableBuilder(
      listenable: widget.cart,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: FlexTasteColors.cream,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: FlexTasteColors.orange,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    widget.kitchenName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        widget.kitchenImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: const Color(0xFFFFE3D8),
                          child: const Icon(
                            Icons.restaurant_rounded,
                            size: 64,
                            color: FlexTasteColors.orange,
                          ),
                        ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black54],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  if (widget.cart.itemCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Badge(
                        label: Text('${widget.cart.itemCount}'),
                        child: IconButton(
                          onPressed: _openCart,
                          icon: const Icon(Icons.shopping_bag_outlined),
                        ),
                      ),
                    ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.kitchenType,
                        style: const TextStyle(
                          color: FlexTasteColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _InfoChip(
                            icon: Icons.star_rounded,
                            label: widget.rating,
                            color: const Color(0xFFFFB020),
                          ),
                          _InfoChip(
                            icon: Icons.schedule_rounded,
                            label: widget.time,
                          ),
                          _InfoChip(
                            icon: Icons.delivery_dining_rounded,
                            label: widget.delivery,
                            color: const Color(0xFF3C8247),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Search menu items',
                          hintStyle: const TextStyle(
                            color: Color(0xFF9A9D98),
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: FlexTasteColors.ink,
                          ),
                          suffixIcon: _searchQuery.trim().isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                  tooltip: 'Clear search',
                                ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Menu',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: FlexTasteColors.ink,
                        ),
                      ),
                      if (_searchQuery.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            visibleMeals.isEmpty
                                ? 'No menu items found for "$_searchQuery".'
                                : '${visibleMeals.length} item${visibleMeals.length == 1 ? '' : 's'} found',
                            style: const TextStyle(
                              color: FlexTasteColors.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              for (final category in categories) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: Text(
                      category,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: FlexTasteColors.ink,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildListDelegate([
                    for (final meal in visibleMeals.where(
                      (m) => m.category == category,
                    ))
                      _MealTile(meal: meal, onAdd: () => _addMeal(meal)),
                  ]),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
          bottomNavigationBar: widget.cart.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: ElevatedButton(
                      onPressed: _openCart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FlexTasteColors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'View cart · ${widget.cart.itemCount} items · '
                        'GH₵ ${widget.cart.subtotal.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    this.color = FlexTasteColors.ink,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _MealTile extends StatelessWidget {
  const _MealTile({required this.meal, required this.onAdd});

  final Meal meal;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          FlexTasteImage(
            image: meal.image,
            width: 88,
            height: 88,
            borderRadius: BorderRadius.circular(14),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: FlexTasteColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meal.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: FlexTasteColors.muted,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      meal.priceLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: FlexTasteColors.ink,
                      ),
                    ),
                    const Spacer(),
                    FilledButton.tonal(
                      onPressed: onAdd,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFE3D8),
                        foregroundColor: FlexTasteColors.orange,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text(
                        'Add',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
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
}
