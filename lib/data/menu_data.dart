import '../models/meal.dart';

/// Builds a realistic menu for any kitchen using its name/type.
List<Meal> menuForKitchen({
  required String kitchenName,
  required String kitchenType,
  required String kitchenImage,
}) {
  final key = '${kitchenName.toLowerCase()} ${kitchenType.toLowerCase()}';
  final slug = kitchenName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

  final templates = _templatesFor(key);
  return [
    for (var i = 0; i < templates.length; i++)
      Meal(
        id: '$slug-$i',
        name: templates[i].name,
        description: templates[i].description,
        price: templates[i].price,
        image: i == 0 ? kitchenImage : templates[i].image,
        category: templates[i].category,
      ),
  ];
}

class _MealTemplate {
  _MealTemplate({
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
  });

  final String name;
  final String description;
  final double price;
  final String image;
  final String category;
}

List<_MealTemplate> _templatesFor(String key) {
  if (key.contains('bakery') ||
      key.contains('bake') ||
      key.contains('bread') ||
      key.contains('croissant') ||
      key.contains('rolls')) {
    return _bakery;
  }
  if (key.contains('vegan') || key.contains('plant')) {
    return _vegan;
  }
  if (key.contains('healthy') ||
      key.contains('salad') ||
      key.contains('quinoa') ||
      key.contains('smoothie') ||
      key.contains('avocado') ||
      key.contains('bowl') ||
      key.contains('keto') ||
      key.contains('chia') ||
      key.contains('millet') ||
      key.contains('couscous') ||
      key.contains('collard') ||
      key.contains('garden')) {
    return _healthy;
  }
  if (key.contains('jollof')) return _jollof;
  if (key.contains('banku') || key.contains('tilapia')) return _banku;
  if (key.contains('fufu')) return _fufu;
  if (key.contains('waakye')) return _waakye;
  if (key.contains('kelewele')) return _kelewele;
  if (key.contains('fried rice')) return _friedRice;
  return _local;
}

const butterCroissantImage = 'assets/images/butter_croissant.png';

const _img = {
  'jollof':
      'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?auto=format&fit=crop&w=800&q=85',
  'chicken':
      'https://images.unsplash.com/photo-1598103442097-8b6901842140?auto=format&fit=crop&w=800&q=85',
  'banku':
      'https://images.unsplash.com/photo-1550547660-d9450f859349?auto=format&fit=crop&w=800&q=85',
  'fufu':
      'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?auto=format&fit=crop&w=800&q=85',
  'waakye':
      'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=800&q=85',
  'salad':
      'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=800&q=85',
  'pastry':
      'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=800&q=85',
  'drink':
      'https://images.unsplash.com/photo-1544145945-f90425340c7e?auto=format&fit=crop&w=800&q=85',
  'plantain':
      'https://images.unsplash.com/photo-1604329760661-e71dc83f8f26?auto=format&fit=crop&w=800&q=85',
  'vegan':
      'https://images.unsplash.com/photo-1512624040448-4f28c1362f4f?auto=format&fit=crop&w=800&q=85',
};

final _jollof = [
  _MealTemplate(
    name: 'Party Jollof',
    description: 'Smoky Ghana jollof with chicken and coleslaw.',
    price: 45,
    image: _img['jollof']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Jollof + Grilled Chicken',
    description: 'Classic plate with spicy grilled chicken.',
    price: 55,
    image: _img['chicken']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Beef Jollof Bowl',
    description: 'Jollof rice topped with slow-cooked beef.',
    price: 60,
    image: _img['waakye']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Fried Plantain Side',
    description: 'Crispy golden plantain portions.',
    price: 15,
    image: _img['plantain']!,
    category: 'Sides',
  ),
  _MealTemplate(
    name: 'Sobolo Drink',
    description: 'Chilled hibiscus drink with ginger.',
    price: 12,
    image: _img['drink']!,
    category: 'Drinks',
  ),
];

final _banku = [
  _MealTemplate(
    name: 'Banku & Tilapia',
    description: 'Soft banku with grilled tilapia and pepper.',
    price: 70,
    image: _img['banku']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Banku & Okro Stew',
    description: 'Hot okro stew with crab and fish.',
    price: 55,
    image: _img['fufu']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Grilled Tilapia Only',
    description: 'Whole tilapia, charcoal-grilled.',
    price: 50,
    image: _img['chicken']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Pepper Sauce Extra',
    description: 'Extra shito and fresh pepper.',
    price: 8,
    image: _img['plantain']!,
    category: 'Sides',
  ),
  _MealTemplate(
    name: 'Fresh Coconut Water',
    description: 'Cold coconut water in cup.',
    price: 10,
    image: _img['drink']!,
    category: 'Drinks',
  ),
];

final _fufu = [
  _MealTemplate(
    name: 'Fufu & Light Soup',
    description: 'Smooth fufu with goat light soup.',
    price: 65,
    image: _img['fufu']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Fufu & Groundnut Soup',
    description: 'Rich peanut soup with chicken.',
    price: 60,
    image: _img['waakye']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Fufu & Palm Nut Soup',
    description: 'Palm nut soup with assorted meat.',
    price: 70,
    image: _img['jollof']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Extra Meat Portion',
    description: 'Add goat or chicken to your bowl.',
    price: 20,
    image: _img['chicken']!,
    category: 'Sides',
  ),
  _MealTemplate(
    name: 'Asaana',
    description: 'Fermented corn drink, lightly sweet.',
    price: 10,
    image: _img['drink']!,
    category: 'Drinks',
  ),
];

final _waakye = [
  _MealTemplate(
    name: 'Waakye Special',
    description: 'Rice & beans with gari, spaghetti and egg.',
    price: 40,
    image: _img['waakye']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Waakye + Fish',
    description: 'Waakye plate with fried fish and shito.',
    price: 50,
    image: _img['banku']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Waakye + Beef',
    description: 'Beef stew waakye with salad.',
    price: 55,
    image: _img['chicken']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Wele Side',
    description: 'Spiced cow skin portion.',
    price: 12,
    image: _img['plantain']!,
    category: 'Sides',
  ),
  _MealTemplate(
    name: 'Ice Kenkey Drink',
    description: 'Chilled kenkey smoothie.',
    price: 12,
    image: _img['drink']!,
    category: 'Drinks',
  ),
];

final _kelewele = [
  _MealTemplate(
    name: 'Spicy Kelewele Box',
    description: 'Peppered fried plantain cubes.',
    price: 25,
    image: _img['plantain']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Kelewele + Groundnuts',
    description: 'Classic night-market combo.',
    price: 30,
    image: _img['salad']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Kelewele Family Pack',
    description: 'Large share box for 3–4 people.',
    price: 55,
    image: _img['jollof']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Grilled Sausage Add-on',
    description: 'Two spicy grilled sausages.',
    price: 18,
    image: _img['chicken']!,
    category: 'Sides',
  ),
  _MealTemplate(
    name: 'Malta Drink',
    description: 'Chilled malta guinness.',
    price: 12,
    image: _img['drink']!,
    category: 'Drinks',
  ),
];

final _friedRice = [
  _MealTemplate(
    name: 'Ghana Fried Rice',
    description: 'Vegetable fried rice with shito.',
    price: 40,
    image: _img['jollof']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Chicken Fried Rice',
    description: 'Fried rice with grilled chicken.',
    price: 50,
    image: _img['chicken']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Seafood Fried Rice',
    description: 'Shrimp and fish fried rice.',
    price: 65,
    image: _img['banku']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Extra Shito',
    description: 'House black pepper sauce.',
    price: 6,
    image: _img['plantain']!,
    category: 'Sides',
  ),
  _MealTemplate(
    name: 'Pineapple Juice',
    description: 'Fresh pressed pineapple.',
    price: 15,
    image: _img['drink']!,
    category: 'Drinks',
  ),
];

final _local = [
  _MealTemplate(
    name: 'Chef Special Plate',
    description: 'House favorite with rice and protein.',
    price: 48,
    image: _img['jollof']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Grilled Chicken Combo',
    description: 'Chicken, fries and salad.',
    price: 55,
    image: _img['chicken']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Rice & Stew',
    description: 'Tomato stew with boiled egg.',
    price: 35,
    image: _img['waakye']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Fried Yam Side',
    description: 'Crispy yam with pepper.',
    price: 18,
    image: _img['plantain']!,
    category: 'Sides',
  ),
  _MealTemplate(
    name: 'Bissap Drink',
    description: 'Sweet hibiscus cooler.',
    price: 12,
    image: _img['drink']!,
    category: 'Drinks',
  ),
];

final _healthy = [
  _MealTemplate(
    name: 'Garden Power Bowl',
    description: 'Greens, grains, avocado and seeds.',
    price: 45,
    image: _img['salad']!,
    category: 'Bowls',
  ),
  _MealTemplate(
    name: 'Grilled Protein Plate',
    description: 'Lean protein with steamed veggies.',
    price: 55,
    image: _img['chicken']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Quinoa Veg Mix',
    description: 'Quinoa, roasted veg and tahini.',
    price: 48,
    image: _img['vegan']!,
    category: 'Bowls',
  ),
  _MealTemplate(
    name: 'Fresh Fruit Cup',
    description: 'Seasonal cut fruit.',
    price: 20,
    image: _img['plantain']!,
    category: 'Sides',
  ),
  _MealTemplate(
    name: 'Green Smoothie',
    description: 'Spinach, banana and pineapple blend.',
    price: 22,
    image: _img['drink']!,
    category: 'Drinks',
  ),
];

final _bakery = [
  _MealTemplate(
    name: 'Butter Croissant',
    description: 'Flaky croissant, baked this morning.',
    price: 18,
    image: butterCroissantImage,
    category: 'Pastries',
  ),
  _MealTemplate(
    name: 'Chocolate Roll',
    description: 'Soft roll filled with cocoa cream.',
    price: 20,
    image: _img['pastry']!,
    category: 'Pastries',
  ),
  _MealTemplate(
    name: 'Meat Pie',
    description: 'Spiced beef pie, golden crust.',
    price: 15,
    image: _img['jollof']!,
    category: 'Savory',
  ),
  _MealTemplate(
    name: 'Sausage Roll Pack',
    description: 'Two warm sausage rolls.',
    price: 22,
    image: _img['chicken']!,
    category: 'Savory',
  ),
  _MealTemplate(
    name: 'Iced Latte',
    description: 'Cold brew milk coffee.',
    price: 25,
    image: _img['drink']!,
    category: 'Drinks',
  ),
];

final _vegan = [
  _MealTemplate(
    name: 'Plant Protein Bowl',
    description: 'Beans, greens, tofu and grains.',
    price: 48,
    image: _img['vegan']!,
    category: 'Bowls',
  ),
  _MealTemplate(
    name: 'Vegan Jollof',
    description: 'Smoky jollof with vegetable stew.',
    price: 42,
    image: _img['jollof']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Chickpea Wrap',
    description: 'Spiced chickpeas in wholegrain wrap.',
    price: 38,
    image: _img['salad']!,
    category: 'Mains',
  ),
  _MealTemplate(
    name: 'Roasted Veg Side',
    description: 'Oven vegetables with herbs.',
    price: 18,
    image: _img['plantain']!,
    category: 'Sides',
  ),
  _MealTemplate(
    name: 'Cocoa Smoothie',
    description: 'Banana, cocoa and oat milk.',
    price: 24,
    image: _img['drink']!,
    category: 'Drinks',
  ),
];
