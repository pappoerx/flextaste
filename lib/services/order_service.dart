import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cart_item.dart';
import '../models/order.dart';

class OrderService {
  static const _baseUrl = 'http://127.0.0.1:8080';

  static Future<FoodOrder> placeOrder({
    required String token,
    required String kitchenName,
    required String kitchenImage,
    required List<CartItem> items,
    required double subtotal,
    required double deliveryFee,
    required double total,
    required String address,
    required String phone,
    required String paymentMethod,
    required int etaMinutes,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/orders'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'kitchenName': kitchenName,
        'kitchenImage': kitchenImage,
        'items': items
            .map(
              (item) => {
                'mealId': item.meal.id,
                'name': item.meal.name,
                'price': item.meal.price,
                'quantity': item.quantity,
              },
            )
            .toList(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'total': total,
        'address': address,
        'phone': phone,
        'paymentMethod': paymentMethod,
        'etaMinutes': etaMinutes,
      }),
    );

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw OrderException(body['error'] as String? ?? 'Could not place order');
    }

    return FoodOrder.fromJson(body['order'] as Map<String, dynamic>);
  }

  static Future<List<FoodOrder>> fetchOrders(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/orders'),
      headers: {'Authorization': 'Bearer $token'},
    );

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw OrderException(body['error'] as String? ?? 'Could not load orders');
    }

    final orders = List<Map<String, dynamic>>.from(
      body['orders'] as List<dynamic>,
    );
    return orders.map(FoodOrder.fromJson).toList();
  }

  static Future<FoodOrder> fetchOrder(String token, String orderId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/orders/$orderId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw OrderException(body['error'] as String? ?? 'Could not load order');
    }

    return FoodOrder.fromJson(body['order'] as Map<String, dynamic>);
  }
}

class OrderException implements Exception {
  OrderException(this.message);

  final String message;

  @override
  String toString() => 'OrderException: $message';
}
