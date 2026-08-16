class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    this.category = 'Popular',
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String category;

  String get priceLabel => 'GH₵ ${price.toStringAsFixed(0)}';
}
