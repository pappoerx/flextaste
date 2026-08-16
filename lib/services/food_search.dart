import '../data/menu_data.dart';
import '../models/kitchen.dart';
import '../models/meal.dart';

class FoodSearch {
  static String normalize(String query) => query.trim().toLowerCase();

  static bool matchesMeal(Meal meal, String query) {
    final q = normalize(query);
    if (q.isEmpty) return true;

    return meal.name.toLowerCase().contains(q) ||
        meal.description.toLowerCase().contains(q) ||
        meal.category.toLowerCase().contains(q);
  }

  static List<Meal> filterMeals(List<Meal> meals, String query) {
    final q = normalize(query);
    if (q.isEmpty) return meals;
    return meals.where((meal) => matchesMeal(meal, query)).toList();
  }

  static bool matchesKitchen(Kitchen kitchen, String query) {
    final q = normalize(query);
    if (q.isEmpty) return true;

    return kitchen.name.toLowerCase().contains(q) ||
        kitchen.type.toLowerCase().contains(q);
  }

  static List<Meal> matchingMealsForKitchen(Kitchen kitchen, String query) {
    final q = normalize(query);
    if (q.isEmpty) return const [];

    final meals = menuForKitchen(
      kitchenName: kitchen.name,
      kitchenType: kitchen.type,
      kitchenImage: kitchen.image,
    );

    return filterMeals(meals, q);
  }

  static bool kitchenHasMatchingFood(Kitchen kitchen, String query) {
    return matchingMealsForKitchen(kitchen, query).isNotEmpty;
  }

  static List<Kitchen> filterKitchens(List<Kitchen> kitchens, String query) {
    final q = normalize(query);
    if (q.isEmpty) return kitchens;

    return [
      for (final kitchen in kitchens)
        if (matchesKitchen(kitchen, q) || kitchenHasMatchingFood(kitchen, q))
          kitchen,
    ];
  }
}
