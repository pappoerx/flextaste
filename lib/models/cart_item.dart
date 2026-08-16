import 'meal.dart';

class CartItem {
  CartItem({required this.meal, this.quantity = 1});

  final Meal meal;
  int quantity;

  double get lineTotal => meal.price * quantity;
}
