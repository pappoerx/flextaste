import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/models/kitchen.dart';
import 'package:flutter_application_1/models/meal.dart';
import 'package:flutter_application_1/services/food_search.dart';

void main() {
  const bakery = Kitchen(
    name: 'Nana\'s Bakehouse',
    type: 'Pastries • Fresh bread',
    rating: '4.7',
    time: '15–25 min',
    delivery: 'GH₵ 6 delivery',
    image: 'https://example.com/bakery.jpg',
  );

  test('filters kitchens by meal name', () {
    final results = FoodSearch.filterKitchens([bakery], 'croissant');

    expect(results, hasLength(1));
    expect(results.first.name, bakery.name);
  });

  test('filters meals by name and category', () {
    const meals = [
      Meal(
        id: '1',
        name: 'Butter Croissant',
        description: 'Flaky croissant',
        price: 18,
        image: 'asset',
        category: 'Pastries',
      ),
      Meal(
        id: '2',
        name: 'Meat Pie',
        description: 'Spiced beef pie',
        price: 15,
        image: 'asset',
        category: 'Savory',
      ),
    ];

    final results = FoodSearch.filterMeals(meals, 'croissant');

    expect(results, hasLength(1));
    expect(results.first.name, 'Butter Croissant');
  });
}
