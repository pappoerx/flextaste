import 'package:flutter/material.dart';

import 'models/kitchen.dart';
import 'models/user.dart';
import 'pages/cart_page.dart';
import 'pages/kitchen_menu_page.dart';
import 'pages/login_page.dart';
import 'pages/orders_page.dart';
import 'pages/profile_page.dart';
import 'pages/users_page.dart';
import 'services/auth_service.dart';
import 'services/cart_controller.dart';
import 'services/food_search.dart';
import 'services/session_store.dart';

const orange = Color(0xFFFF6B35);
const ink = Color(0xFF18211A);

void main() => runApp(const FlexTasteApp());

class FlexTasteApp extends StatefulWidget {
  const FlexTasteApp({super.key});

  @override
  State<FlexTasteApp> createState() => _FlexTasteAppState();
}

class _FlexTasteAppState extends State<FlexTasteApp> {
  User? _currentUser;
  final CartController _cart = CartController();
  bool _isRestoringSession = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final stored = await SessionStore.loadUser();
    if (stored == null) {
      if (!mounted) return;
      setState(() => _isRestoringSession = false);
      return;
    }

    try {
      final fresh = await AuthService.fetchProfile(stored.token);
      await SessionStore.saveUser(fresh);
      if (!mounted) return;
      setState(() {
        _currentUser = fresh;
        _isRestoringSession = false;
      });
    } catch (_) {
      // Backend may be briefly offline; keep the local session so a hard
      // restart still lands on home instead of forcing login again.
      if (!mounted) return;
      setState(() {
        _currentUser = stored;
        _isRestoringSession = false;
      });
    }
  }

  Future<void> _onLogin(User user) async {
    await SessionStore.saveUser(user);
    if (!mounted) return;
    setState(() {
      _currentUser = user;
    });
  }

  Future<void> _logout() async {
    _cart.clear();
    await SessionStore.clear();
    if (!mounted) return;
    setState(() {
      _currentUser = null;
    });
  }

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlexTaste',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF6B35)),
        scaffoldBackgroundColor: const Color(0xFFF8F7F3),
        useMaterial3: true,
      ),
      home: _isRestoringSession
          ? const _SessionSplash()
          : _currentUser == null
          ? LoginPage(onLogin: _onLogin)
          : FlexTasteHomePage(
              currentUser: _currentUser!,
              onLogout: _logout,
              cart: _cart,
            ),
    );
  }
}

class _SessionSplash extends StatelessWidget {
  const _SessionSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF8F7F3),
      body: Center(child: CircularProgressIndicator(color: orange)),
    );
  }
}

class FlexTasteHomePage extends StatefulWidget {
  const FlexTasteHomePage({
    super.key,
    required this.currentUser,
    required this.onLogout,
    required this.cart,
  });

  final User currentUser;
  final VoidCallback onLogout;
  final CartController cart;

  @override
  State<FlexTasteHomePage> createState() => _FlexTasteHomePageState();
}

class _FlexTasteHomePageState extends State<FlexTasteHomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _favoriteIndexes = {};
  int selectedCategory = 0;
  String _searchQuery = '';

  static const categories = [
    ('All', Icons.grid_view_rounded),
    ('Local', Icons.soup_kitchen_outlined),
    ('Healthy', Icons.eco_outlined),
    ('Bakery', Icons.bakery_dining_outlined),
    ('Vegan', Icons.spa_outlined),
  ];

  static const localKitchens = [
    Kitchen(
      name: 'Ama\'s Jollof House',
      type: 'Jollof rice • Chicken',
      rating: '4.9',
      time: '25–35 min',
      delivery: 'GH₵ 7 delivery',
      image:
          'https://images.unsplash.com/photo-1543353071-087092ec393a?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Accra Banku & Tilapia',
      type: 'Banku • Tilapia',
      rating: '4.8',
      time: '30–40 min',
      delivery: 'Free delivery',
      image:
          'https://images.unsplash.com/photo-1550547660-d9450f859349?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Fufu & Light Soup Co.',
      type: 'Fufu • Light soup',
      rating: '4.9',
      time: '20–30 min',
      delivery: 'GH₵ 6 delivery',
      image:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Red Red Corner',
      type: 'Red red • Plantain',
      rating: '4.7',
      time: '20–30 min',
      delivery: 'GH₵ 5 delivery',
      image:
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Waakye Express',
      type: 'Waakye • Fish',
      rating: '4.6',
      time: '25–35 min',
      delivery: 'GH₵ 6 delivery',
      image:
          'https://images.unsplash.com/photo-1598514982655-677fdd14118d?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Kontomire Kitchen',
      type: 'Kontomire stew • Yam',
      rating: '4.8',
      time: '20–30 min',
      delivery: 'Free delivery',
      image:
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Kenkey & Fish Local',
      type: 'Kenkey • Fried fish',
      rating: '4.7',
      time: '30–40 min',
      delivery: 'GH₵ 5 delivery',
      image:
          'https://images.unsplash.com/photo-1584270354949-a6edc2865f13?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Kelewele House',
      type: 'Kelewele • Spicy plantain',
      rating: '4.6',
      time: '15–25 min',
      delivery: 'GH₵ 4 delivery',
      image:
          'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Ampesi & Garden Egg',
      type: 'Ampesi • Garden egg stew',
      rating: '4.7',
      time: '20–30 min',
      delivery: 'GH₵ 5 delivery',
      image:
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Gari Foto Kitchen',
      type: 'Gari foto • Egg',
      rating: '4.8',
      time: '15–25 min',
      delivery: 'GH₵ 4 delivery',
      image:
          'https://images.unsplash.com/photo-1568605114967-8130f3a36994?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Boiled Yam & Palava',
      type: 'Yam • Palava sauce',
      rating: '4.7',
      time: '25–35 min',
      delivery: 'GH₵ 6 delivery',
      image:
          'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Light Soup & Fante',
      type: 'Fante fante • Light soup',
      rating: '4.8',
      time: '25–35 min',
      delivery: 'Free delivery',
      image:
          'https://images.unsplash.com/photo-1617196032756-a8f61df4d575?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Nkate nkwan Delight',
      type: 'Peanut soup • Plantain',
      rating: '4.6',
      time: '20–30 min',
      delivery: 'GH₵ 5 delivery',
      image:
          'https://images.unsplash.com/photo-1525755662778-989d0524087e?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Abom & Rice',
      type: 'Abom stew • Rice',
      rating: '4.7',
      time: '30–40 min',
      delivery: 'GH₵ 7 delivery',
      image:
          'https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Fried Rice & Shito',
      type: 'Ghana fried rice • Shito',
      rating: '4.8',
      time: '20–30 min',
      delivery: 'GH₵ 6 delivery',
      image:
          'https://images.unsplash.com/photo-1571091718767-18c2f2c93f05?auto=format&fit=crop&w=800&q=85',
    ),
  ];

  static const healthyKitchens = [
    Kitchen(
      name: 'Green Garden Bowl',
      type: 'Salad • Avocado',
      rating: '4.9',
      time: '15–25 min',
      delivery: 'Free delivery',
      image:
          'https://images.unsplash.com/photo-1478145046317-39f10e56b5e9?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Quinoa Jollof',
      type: 'Quinoa • Veg blend',
      rating: '4.8',
      time: '20–30 min',
      delivery: 'GH₵ 6 delivery',
      image:
          'https://images.unsplash.com/photo-1553621042-f6e147245754?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Grilled Tilapia Plate',
      type: 'Tilapia • Veggies',
      rating: '4.7',
      time: '25–35 min',
      delivery: 'GH₵ 7 delivery',
      image:
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Millet Porridge',
      type: 'Millet • Banana',
      rating: '4.8',
      time: '15–20 min',
      delivery: 'GH₵ 5 delivery',
      image:
          'https://images.unsplash.com/photo-1504754524776-8f4f37790ca0?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Avocado Toast Ghana',
      type: 'Avocado • Whole grain',
      rating: '4.6',
      time: '15–25 min',
      delivery: 'GH₵ 4 delivery',
      image:
          'https://images.unsplash.com/photo-1511689660979-160d5be30c6f?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Nut & Seed Bowl',
      type: 'Nuts • Seeds',
      rating: '4.8',
      time: '15–20 min',
      delivery: 'Free delivery',
      image:
          'https://images.unsplash.com/photo-1512624040448-4f28c1362f4f?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Grilled Chicken Wrap',
      type: 'Chicken • Greens',
      rating: '4.7',
      time: '20–30 min',
      delivery: 'GH₵ 5 delivery',
      image:
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Keto Banku Bowl',
      type: 'Plantain • Greens',
      rating: '4.6',
      time: '20–30 min',
      delivery: 'GH₵ 6 delivery',
      image:
          'https://images.unsplash.com/photo-1511689986-3a3dd747b3f6?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Grilled Vegetable Plate',
      type: 'Veggies • Quinoa',
      rating: '4.8',
      time: '18–28 min',
      delivery: 'Free delivery',
      image:
          'https://images.unsplash.com/photo-1546069901-eacef0df6022?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Tiger Nut Smoothie',
      type: 'Tiger nut • Oats',
      rating: '4.7',
      time: '10–15 min',
      delivery: 'GH₵ 3 delivery',
      image:
          'https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Collard Greens Stew',
      type: 'Spinach • Peanut',
      rating: '4.9',
      time: '20–30 min',
      delivery: 'GH₵ 5 delivery',
      image:
          'https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Grilled Plantain Salad',
      type: 'Plantain • Greens',
      rating: '4.7',
      time: '18–25 min',
      delivery: 'GH₵ 5 delivery',
      image:
          'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Pearl Couscous Bowl',
      type: 'Couscous • Veggies',
      rating: '4.8',
      time: '20–30 min',
      delivery: 'GH₵ 6 delivery',
      image:
          'https://images.unsplash.com/photo-1529156069898-49953e39b3ac?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Light Tilapia Stew',
      type: 'Tilapia • Tomato',
      rating: '4.7',
      time: '25–35 min',
      delivery: 'GH₵ 6 delivery',
      image:
          'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Mango Chia Pudding',
      type: 'Mango • Chia',
      rating: '4.9',
      time: '10–15 min',
      delivery: 'GH₵ 3 delivery',
      image:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=800&q=85',
    ),
  ];

  static const bakeryKitchens = [
    Kitchen(
      name: 'Nana\'s Bakehouse',
      type: 'Pastries • Fresh bread',
      rating: '4.7',
      time: '15–25 min',
      delivery: 'GH₵ 6 delivery',
      image:
          'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Sunrise Bakery',
      type: 'Bread • Croissants',
      rating: '4.8',
      time: '15–20 min',
      delivery: 'Free delivery',
      image:
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Cocoa Rolls',
      type: 'Rolls • Chocolate',
      rating: '4.6',
      time: '15–25 min',
      delivery: 'GH₵ 5 delivery',
      image:
          'https://images.unsplash.com/photo-1527515637464-6ca2c4d4d99f?auto=format&fit=crop&w=800&q=85',
    ),
  ];

  static const veganKitchens = [
    Kitchen(
      name: 'Plant Power Vegan',
      type: 'Vegan • Bowls',
      rating: '4.8',
      time: '20–30 min',
      delivery: 'Free delivery',
      image:
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=800&q=85',
    ),
    Kitchen(
      name: 'Cocoa Vegan Kitchen',
      type: 'Vegan • Smoothies',
      rating: '4.7',
      time: '15–25 min',
      delivery: 'GH₵ 5 delivery',
      image:
          'https://images.unsplash.com/photo-1556911073-52527ac437f5?auto=format&fit=crop&w=800&q=85',
    ),
  ];

  static const allKitchens = [
    ...localKitchens,
    ...healthyKitchens,
    ...bakeryKitchens,
    ...veganKitchens,
  ];

  List<Kitchen> _kitchensForCategory(int index) {
    if (index == 0) return allKitchens;
    if (index == 1) return localKitchens;
    if (index == 2) return healthyKitchens;
    if (index == 3) return bakeryKitchens;
    if (index == 4) return veganKitchens;
    return allKitchens;
  }

  List<Kitchen> get _visibleKitchens =>
      FoodSearch.filterKitchens(allKitchens, _searchQuery);

  int _kitchenIndex(Kitchen kitchen) =>
      allKitchens.indexWhere((item) => item.name == kitchen.name);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _openKitchen(Kitchen kitchen) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => KitchenMenuPage(
          kitchenName: kitchen.name,
          kitchenType: kitchen.type,
          kitchenImage: kitchen.image,
          rating: kitchen.rating,
          time: kitchen.time,
          delivery: kitchen.delivery,
          cart: widget.cart,
          authToken: widget.currentUser.token,
        ),
      ),
    );
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            CartPage(cart: widget.cart, authToken: widget.currentUser.token),
      ),
    );
  }

  void _navigateToCategory(int index) {
    final kitchens = _kitchensForCategory(index);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SectionPage(
          title: categories[index].$1,
          icon: categories[index].$2,
          kitchens: kitchens,
          emptyMessage: 'No kitchens available for ${categories[index].$1}.',
          onKitchenTap: _openKitchen,
        ),
      ),
    );
  }

  void _navigateToFavorites() {
    final favoriteKitchens = _favoriteIndexes
        .map((index) => allKitchens[index])
        .toList();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SectionPage(
          title: 'Favorites',
          icon: Icons.favorite_rounded,
          kitchens: favoriteKitchens,
          emptyMessage: 'You have not favorited any kitchens yet.',
          onKitchenTap: _openKitchen,
        ),
      ),
    );
  }

  void _navigateToOrders() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrdersPage(authToken: widget.currentUser.token),
      ),
    );
  }

  Future<void> _navigateToManageUsers() async {
    try {
      final users = await AuthService.fetchUsers(widget.currentUser.token);
      if (!mounted) return;
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => UsersPage(users: users)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is AuthException ? error.message : 'Unable to load users.',
          ),
        ),
      );
    }
  }

  void _navigateToProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProfilePage(user: widget.currentUser)),
    );
  }

  void _navigateToNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ContentPage(
          title: 'Notifications',
          icon: Icons.notifications_rounded,
          content: 'Here are your latest updates and offers.',
        ),
      ),
    );
  }

  void _navigateToLocation() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ContentPage(
          title: 'Delivery Location',
          icon: Icons.location_on_rounded,
          content: 'Choose or update your preferred delivery address.',
        ),
      ),
    );
  }

  void _toggleFavorite(int index) {
    setState(() {
      if (_favoriteIndexes.contains(index)) {
        _favoriteIndexes.remove(index);
      } else {
        _favoriteIndexes.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.cart,
      builder: (context, _) {
        return ColoredBox(
          color: const Color(0xFFE9E7E0),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Scaffold(
                  key: _scaffoldKey,
                  drawer: _buildDrawer(context),
                  floatingActionButton: widget.cart.isEmpty
                      ? null
                      : FloatingActionButton.extended(
                          onPressed: _openCart,
                          backgroundColor: orange,
                          foregroundColor: Colors.white,
                          icon: Badge(
                            label: Text('${widget.cart.itemCount}'),
                            child: const Icon(Icons.shopping_bag_outlined),
                          ),
                          label: Text(
                            'GH₵ ${widget.cart.total.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                  body: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: _header()),
                      SliverToBoxAdapter(child: _search()),
                      SliverToBoxAdapter(child: _hero()),
                      SliverToBoxAdapter(child: _categoryList()),
                      SliverToBoxAdapter(child: _sectionTitle()),
                      if (_searchQuery.trim().isNotEmpty &&
                          _visibleKitchens.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                            child: Text(
                              'No kitchens or meals found for "$_searchQuery".',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF858985),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                      else
                        SliverList.builder(
                          itemCount: _visibleKitchens.length,
                          itemBuilder: (_, index) {
                            final kitchen = _visibleKitchens[index];
                            final originalIndex = _kitchenIndex(kitchen);

                            return KitchenCard(
                              kitchen: kitchen,
                              isFavorited: _favoriteIndexes.contains(
                                originalIndex,
                              ),
                              onFavoriteToggle: () =>
                                  _toggleFavorite(originalIndex),
                              onTap: () => _openKitchen(kitchen),
                              matchedMealNames:
                                  FoodSearch.matchingMealsForKitchen(
                                    kitchen,
                                    _searchQuery,
                                  ).map((meal) => meal.name).toList(),
                            );
                          },
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 88)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: orange),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person_rounded, color: orange, size: 32),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.currentUser.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.currentUser.email,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          _drawerItem(
            context,
            icon: Icons.person_rounded,
            title: 'My profile',
            subtitle: 'View account details',
            onTap: () {
              Navigator.pop(context);
              _navigateToProfile();
            },
          ),
          _drawerItem(
            context,
            icon: Icons.home_rounded,
            title: 'Home',
            subtitle: 'Back to the main feed',
            onTap: () => Navigator.pop(context),
          ),
          _drawerItem(
            context,
            icon: Icons.soup_kitchen_outlined,
            title: 'Local kitchens',
            subtitle: 'Home-cooked local meals',
            onTap: () {
              Navigator.pop(context);
              _navigateToCategory(1);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.eco_outlined,
            title: 'Healthy meals',
            subtitle: 'Nutritious and green options',
            onTap: () {
              Navigator.pop(context);
              _navigateToCategory(2);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.bakery_dining_outlined,
            title: 'Bakery',
            subtitle: 'Fresh breads and pastries',
            onTap: () {
              Navigator.pop(context);
              _navigateToCategory(3);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.spa_outlined,
            title: 'Vegan',
            subtitle: 'Plant-based kitchen picks',
            onTap: () {
              Navigator.pop(context);
              _navigateToCategory(4);
            },
          ),
          const Divider(height: 1),
          _drawerItem(
            context,
            icon: Icons.favorite_rounded,
            title: 'Favorites',
            subtitle: 'Your saved kitchens',
            onTap: () {
              Navigator.pop(context);
              _navigateToFavorites();
            },
          ),
          _drawerItem(
            context,
            icon: Icons.receipt_long_rounded,
            title: 'Your orders',
            subtitle: 'Track deliveries',
            onTap: () {
              Navigator.pop(context);
              _navigateToOrders();
            },
          ),
          if (widget.currentUser.isAdmin)
            _drawerItem(
              context,
              icon: Icons.admin_panel_settings_rounded,
              title: 'Manage users',
              subtitle: 'View registered users',
              onTap: () {
                Navigator.pop(context);
                _navigateToManageUsers();
              },
            ),
          _drawerItem(
            context,
            icon: Icons.logout_rounded,
            title: 'Log out',
            subtitle: 'Sign out of the app',
            onTap: () {
              Navigator.pop(context);
              widget.onLogout();
            },
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: ink),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      onTap: onTap,
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 20, 18, 10),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: IconButton(
              onPressed: _openDrawer,
              icon: const Icon(Icons.menu_rounded),
            ),
          ),
          const SizedBox(width: 10),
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
                        color: ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  "Hi, ${widget.currentUser.name.split(' ').first}",
                  style: const TextStyle(
                    color: Color(0xFF606560),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 11),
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
                  onTap: _navigateToLocation,
                  child: const Row(
                    children: [
                      Icon(Icons.location_on_rounded, color: orange, size: 17),
                      SizedBox(width: 3),
                      Text(
                        'East Legon, Accra',
                        style: TextStyle(
                          color: ink,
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
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: IconButton(
              onPressed: _openCart,
              tooltip: 'Cart',
              icon: Badge(
                isLabelVisible: widget.cart.itemCount > 0,
                label: Text('${widget.cart.itemCount}'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Stack(
            children: [
              Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: IconButton(
                  onPressed: _navigateToNotifications,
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
                    color: orange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 7),
          GestureDetector(
            onTap: _navigateToProfile,
            child: const CircleAvatar(
              radius: 23,
              backgroundColor: Color(0xFFFFD9CB),
              child: Icon(Icons.person_rounded, color: orange, size: 27),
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
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search meals, chefs or kitchens',
          hintStyle: const TextStyle(color: Color(0xFF9A9D98), fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: ink),
          suffixIcon: _searchQuery.trim().isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(6),
                  child: Container(
                    decoration: BoxDecoration(
                      color: ink,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.tune_rounded, color: Colors.white),
                  ),
                )
              : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  icon: const Icon(Icons.close_rounded, color: ink),
                  tooltip: 'Clear search',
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
        color: ink,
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
                color: orange,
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
                  color: orange,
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
                    color: orange,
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
              onTap: () {
                setState(() => selectedCategory = index);
                _navigateToCategory(index);
              },
              borderRadius: BorderRadius.circular(18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 72,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? orange : Colors.white,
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
                      color: selected ? Colors.white : ink,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      categories[index].$1,
                      style: TextStyle(
                        color: selected ? Colors.white : ink,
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
    final isSearching = _searchQuery.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(21, 27, 13, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSearching ? 'Search results' : 'Popular near you',
                  style: const TextStyle(
                    color: ink,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isSearching
                      ? '${_visibleKitchens.length} kitchens found for "$_searchQuery"'
                      : 'Freshly made by trusted local chefs',
                  style: const TextStyle(
                    color: Color(0xFF858985),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (!isSearching)
            TextButton(
              onPressed: () => _navigateToCategory(selectedCategory),
              child: const Text(
                'See all',
                style: TextStyle(color: orange, fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }
}

class SectionPage extends StatelessWidget {
  const SectionPage({
    super.key,
    required this.title,
    required this.icon,
    required this.kitchens,
    required this.emptyMessage,
    required this.onKitchenTap,
  });

  final String title;
  final IconData icon;
  final List<Kitchen> kitchens;
  final String emptyMessage;
  final ValueChanged<Kitchen> onKitchenTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: false,
        backgroundColor: orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(icon),
            onPressed: () {},
            tooltip: '$title icon',
          ),
        ],
      ),
      body: kitchens.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF5A5E57),
                  ),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 16, bottom: 20),
              itemCount: kitchens.length,
              itemBuilder: (context, index) => KitchenCard(
                kitchen: kitchens[index],
                isFavorited: false,
                onTap: () => onKitchenTap(kitchens[index]),
                onFavoriteToggle: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Saved ${kitchens[index].name} to favorites',
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class ContentPage extends StatelessWidget {
  const ContentPage({
    super.key,
    required this.title,
    required this.icon,
    required this.content,
  });

  final String title;
  final IconData icon;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: orange),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 64, color: orange),
            const SizedBox(height: 20),
            Text(content, style: const TextStyle(fontSize: 16, height: 1.5)),
          ],
        ),
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 31,
      height: 31,
      decoration: BoxDecoration(
        color: orange,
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

class KitchenCard extends StatelessWidget {
  const KitchenCard({
    super.key,
    required this.kitchen,
    this.isFavorited = false,
    required this.onFavoriteToggle,
    this.onTap,
    this.matchedMealNames = const [],
  });

  final Kitchen kitchen;
  final bool isFavorited;
  final VoidCallback onFavoriteToggle;
  final VoidCallback? onTap;
  final List<String> matchedMealNames;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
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
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 116,
                    color: const Color(0xFFFFE3D8),
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: Color(0xFFFF6B35),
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
                        color: Color(0xFF18211A),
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
                        color: Color(0xFF858985),
                        fontSize: 11,
                      ),
                    ),
                    if (matchedMealNames.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Matches: ${matchedMealNames.take(2).join(', ')}'
                        '${matchedMealNames.length > 2 ? ' +${matchedMealNames.length - 2} more' : ''}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFF6B35),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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
                  onPressed: onFavoriteToggle,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    isFavorited
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 20,
                    color: isFavorited ? orange : const Color(0xFFB2B4B1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
