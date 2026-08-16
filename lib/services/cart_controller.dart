import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/meal.dart';

class CartController extends ChangeNotifier {
  String? kitchenName;
  String? kitchenImage;
  String? kitchenDelivery;
  String? kitchenEta;
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.lineTotal);

  double get deliveryFee {
    final label = kitchenDelivery?.toLowerCase() ?? '';
    if (label.contains('free')) return 0;
    final match = RegExp(r'(\d+)').firstMatch(label);
    if (match == null) return 6;
    return double.parse(match.group(1)!);
  }

  double get total => subtotal + deliveryFee;

  bool isSameKitchen(String name) =>
      kitchenName == null || kitchenName == name;

  /// Returns false if the meal belongs to a different kitchen and was not added.
  bool tryAddMeal({
    required Meal meal,
    required String kitchen,
    required String image,
    required String delivery,
    required String eta,
  }) {
    if (!isSameKitchen(kitchen) && _items.isNotEmpty) {
      return false;
    }

    kitchenName = kitchen;
    kitchenImage = image;
    kitchenDelivery = delivery;
    kitchenEta = eta;

    final existing = _items.where((item) => item.meal.id == meal.id);
    if (existing.isNotEmpty) {
      existing.first.quantity += 1;
    } else {
      _items.add(CartItem(meal: meal));
    }
    notifyListeners();
    return true;
  }

  void clearAndAddMeal({
    required Meal meal,
    required String kitchen,
    required String image,
    required String delivery,
    required String eta,
  }) {
    _items.clear();
    kitchenName = kitchen;
    kitchenImage = image;
    kitchenDelivery = delivery;
    kitchenEta = eta;
    _items.add(CartItem(meal: meal));
    notifyListeners();
  }

  void setQuantity(String mealId, int quantity) {
    if (quantity <= 0) {
      _items.removeWhere((item) => item.meal.id == mealId);
      if (_items.isEmpty) {
        kitchenName = null;
        kitchenImage = null;
        kitchenDelivery = null;
        kitchenEta = null;
      }
    } else {
      final item = _items.firstWhere((entry) => entry.meal.id == mealId);
      item.quantity = quantity;
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    kitchenName = null;
    kitchenImage = null;
    kitchenDelivery = null;
    kitchenEta = null;
    notifyListeners();
  }
}
