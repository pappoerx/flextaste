enum OrderStatus { placed, preparing, onTheWay, delivered }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
    OrderStatus.placed => 'Order placed',
    OrderStatus.preparing => 'Preparing',
    OrderStatus.onTheWay => 'On the way',
    OrderStatus.delivered => 'Delivered',
  };

  String get apiValue => switch (this) {
    OrderStatus.placed => 'placed',
    OrderStatus.preparing => 'preparing',
    OrderStatus.onTheWay => 'on_the_way',
    OrderStatus.delivered => 'delivered',
  };

  static OrderStatus fromApi(String value) => switch (value) {
    'preparing' => OrderStatus.preparing,
    'on_the_way' => OrderStatus.onTheWay,
    'delivered' => OrderStatus.delivered,
    _ => OrderStatus.placed,
  };
}

class OrderLine {
  const OrderLine({
    required this.mealId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  final String mealId;
  final String name;
  final double price;
  final int quantity;

  double get lineTotal => price * quantity;

  Map<String, dynamic> toJson() => {
    'mealId': mealId,
    'name': name,
    'price': price,
    'quantity': quantity,
  };

  factory OrderLine.fromJson(Map<String, dynamic> json) {
    return OrderLine(
      mealId: json['mealId'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int,
    );
  }
}

class FoodOrder {
  const FoodOrder({
    required this.id,
    required this.userId,
    required this.kitchenName,
    required this.kitchenImage,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.address,
    required this.phone,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.etaMinutes,
  });

  final String id;
  final String userId;
  final String kitchenName;
  final String kitchenImage;
  final List<OrderLine> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String address;
  final String phone;
  final String paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;
  final int etaMinutes;

  String get totalLabel => 'GH₵ ${total.toStringAsFixed(0)}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'kitchenName': kitchenName,
    'kitchenImage': kitchenImage,
    'items': items.map((item) => item.toJson()).toList(),
    'subtotal': subtotal,
    'deliveryFee': deliveryFee,
    'total': total,
    'address': address,
    'phone': phone,
    'paymentMethod': paymentMethod,
    'status': status.apiValue,
    'createdAt': createdAt.toIso8601String(),
    'etaMinutes': etaMinutes,
  };

  factory FoodOrder.fromJson(Map<String, dynamic> json) {
    return FoodOrder(
      id: json['id'] as String,
      userId: json['userId'] as String,
      kitchenName: json['kitchenName'] as String,
      kitchenImage: json['kitchenImage'] as String? ?? '',
      items: (json['items'] as List<dynamic>)
          .map((item) => OrderLine.fromJson(item as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      address: json['address'] as String,
      phone: json['phone'] as String,
      paymentMethod: json['paymentMethod'] as String,
      status: OrderStatusX.fromApi(json['status'] as String? ?? 'placed'),
      createdAt: DateTime.parse(json['createdAt'] as String),
      etaMinutes: json['etaMinutes'] as int? ?? 35,
    );
  }
}
