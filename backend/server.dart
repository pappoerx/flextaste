import 'dart:convert';
import 'dart:io';
import 'dart:math';

const usersFile = 'backend/users.json';
const ordersFile = 'backend/orders.json';
const port = 8080;

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stderr.writeln('Backend server listening on http://127.0.0.1:$port');

  await for (final request in server) {
    _setCorsHeaders(request.response);

    if (request.method == 'OPTIONS') {
      request.response
        ..statusCode = HttpStatus.noContent
        ..close();
      continue;
    }

    try {
      final path = request.uri.path;
      if (request.method == 'POST' && path == '/login') {
        await _handleLogin(request);
      } else if (request.method == 'GET' && path == '/users') {
        await _handleUsers(request);
      } else if (request.method == 'GET' && path == '/profile') {
        await _handleProfile(request);
      } else if (request.method == 'POST' && path == '/orders') {
        await _handleCreateOrder(request);
      } else if (request.method == 'GET' && path == '/orders') {
        await _handleListOrders(request);
      } else if (request.method == 'GET' && path.startsWith('/orders/')) {
        await _handleGetOrder(request);
      } else {
        _sendJson(request.response, {
          'error': 'Endpoint not found',
        }, status: HttpStatus.notFound);
      }
    } catch (error, stackTrace) {
      stderr.writeln('Backend error: $error');
      stderr.writeln(stackTrace);
      _sendJson(request.response, {
        'error': 'Internal server error',
      }, status: HttpStatus.internalServerError);
    }
  }
}

Future<List<Map<String, dynamic>>> _readUsers() async {
  final file = File(usersFile);
  if (!await file.exists()) {
    return [];
  }
  final content = await file.readAsString();
  return List<Map<String, dynamic>>.from(jsonDecode(content) as List<dynamic>);
}

Future<List<Map<String, dynamic>>> _readOrders() async {
  final file = File(ordersFile);
  if (!await file.exists()) {
    await file.writeAsString('[]');
    return [];
  }
  final content = await file.readAsString();
  if (content.trim().isEmpty) return [];
  return List<Map<String, dynamic>>.from(jsonDecode(content) as List<dynamic>);
}

Future<void> _writeOrders(List<Map<String, dynamic>> orders) async {
  final file = File(ordersFile);
  await file.writeAsString(const JsonEncoder.withIndent('  ').convert(orders));
}

Future<void> _handleLogin(HttpRequest request) async {
  final payload = await utf8.decoder.bind(request).join();
  final body = jsonDecode(payload) as Map<String, dynamic>;
  final email = body['email'] as String?;
  final password = body['password'] as String?;

  if (email == null || password == null) {
    _sendJson(request.response, {
      'error': 'Missing email or password',
    }, status: HttpStatus.badRequest);
    return;
  }

  final users = await _readUsers();
  Map<String, dynamic>? user;
  for (final item in users) {
    if (item['email'] == email && item['password'] == password) {
      user = item;
      break;
    }
  }

  if (user == null) {
    _sendJson(request.response, {
      'error': 'Invalid email or password',
    }, status: HttpStatus.unauthorized);
    return;
  }

  final token = 'token-${user['id']}';
  _sendJson(request.response, {
    'user': {
      'id': user['id'],
      'name': user['name'],
      'email': user['email'],
      'role': user['role'],
    },
    'token': token,
  });
}

Future<void> _handleUsers(HttpRequest request) async {
  final token = _extractToken(request);
  if (token == null) {
    _sendJson(request.response, {
      'error': 'Missing authorization token',
    }, status: HttpStatus.unauthorized);
    return;
  }

  final users = await _readUsers();
  final decoded = _userFromToken(token, users);
  if (decoded == null) {
    _sendJson(request.response, {
      'error': 'Invalid token',
    }, status: HttpStatus.unauthorized);
    return;
  }

  if (decoded['role'] != 'admin') {
    _sendJson(request.response, {
      'error': 'Admin access required',
    }, status: HttpStatus.forbidden);
    return;
  }

  final safeUsers = users
      .map(
        (user) => {
          'id': user['id'],
          'name': user['name'],
          'email': user['email'],
          'role': user['role'],
        },
      )
      .toList();

  _sendJson(request.response, {'users': safeUsers});
}

Future<void> _handleProfile(HttpRequest request) async {
  final token = _extractToken(request);
  if (token == null) {
    _sendJson(request.response, {
      'error': 'Missing authorization token',
    }, status: HttpStatus.unauthorized);
    return;
  }

  final users = await _readUsers();
  final user = _userFromToken(token, users);
  if (user == null) {
    _sendJson(request.response, {
      'error': 'Invalid token',
    }, status: HttpStatus.unauthorized);
    return;
  }

  _sendJson(request.response, {
    'user': {
      'id': user['id'],
      'name': user['name'],
      'email': user['email'],
      'role': user['role'],
    },
  });
}

Future<void> _handleCreateOrder(HttpRequest request) async {
  final user = await _requireUser(request);
  if (user == null) return;

  final payload = await utf8.decoder.bind(request).join();
  final body = jsonDecode(payload) as Map<String, dynamic>;

  final kitchenName = body['kitchenName'] as String?;
  final items = body['items'] as List<dynamic>?;
  final address = body['address'] as String?;
  final phone = body['phone'] as String?;
  final paymentMethod = body['paymentMethod'] as String?;

  if (kitchenName == null ||
      items == null ||
      items.isEmpty ||
      address == null ||
      address.trim().isEmpty ||
      phone == null ||
      phone.trim().isEmpty ||
      paymentMethod == null) {
    _sendJson(request.response, {
      'error': 'Missing order details',
    }, status: HttpStatus.badRequest);
    return;
  }

  final orderId =
      'FT-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(900) + 100}';
  final order = {
    'id': orderId,
    'userId': user['id'],
    'kitchenName': kitchenName,
    'kitchenImage': body['kitchenImage'] ?? '',
    'items': items,
    'subtotal': body['subtotal'] ?? 0,
    'deliveryFee': body['deliveryFee'] ?? 0,
    'total': body['total'] ?? 0,
    'address': address.trim(),
    'phone': phone.trim(),
    'paymentMethod': paymentMethod,
    'status': 'placed',
    'createdAt': DateTime.now().toIso8601String(),
    'etaMinutes': body['etaMinutes'] ?? 35,
  };

  final orders = await _readOrders();
  orders.insert(0, order);
  await _writeOrders(orders);

  _sendJson(request.response, {'order': order}, status: HttpStatus.created);
}

Future<void> _handleListOrders(HttpRequest request) async {
  final user = await _requireUser(request);
  if (user == null) return;

  final orders = await _readOrders();
  final userOrders = orders.where((order) {
    if (user['role'] == 'admin') return true;
    return order['userId'] == user['id'];
  }).map(_withProgressedStatus).toList();

  _sendJson(request.response, {'orders': userOrders});
}

Future<void> _handleGetOrder(HttpRequest request) async {
  final user = await _requireUser(request);
  if (user == null) return;

  final orderId = request.uri.path.replaceFirst('/orders/', '');
  final orders = await _readOrders();
  Map<String, dynamic>? found;
  for (final order in orders) {
    if (order['id'] == orderId) {
      found = order;
      break;
    }
  }

  if (found == null) {
    _sendJson(request.response, {
      'error': 'Order not found',
    }, status: HttpStatus.notFound);
    return;
  }

  if (user['role'] != 'admin' && found['userId'] != user['id']) {
    _sendJson(request.response, {
      'error': 'Access denied',
    }, status: HttpStatus.forbidden);
    return;
  }

  _sendJson(request.response, {'order': _withProgressedStatus(found)});
}

Map<String, dynamic> _withProgressedStatus(Map<String, dynamic> order) {
  final createdAt = DateTime.tryParse(order['createdAt'] as String? ?? '');
  if (createdAt == null) return order;

  final minutes = DateTime.now().difference(createdAt).inMinutes;
  final status = minutes >= 45
      ? 'delivered'
      : minutes >= 25
      ? 'on_the_way'
      : minutes >= 8
      ? 'preparing'
      : 'placed';

  return {...order, 'status': status};
}

Future<Map<String, dynamic>?> _requireUser(HttpRequest request) async {
  final token = _extractToken(request);
  if (token == null) {
    _sendJson(request.response, {
      'error': 'Missing authorization token',
    }, status: HttpStatus.unauthorized);
    return null;
  }

  final users = await _readUsers();
  final user = _userFromToken(token, users);
  if (user == null) {
    _sendJson(request.response, {
      'error': 'Invalid token',
    }, status: HttpStatus.unauthorized);
    return null;
  }
  return user;
}

Map<String, dynamic>? _userFromToken(
  String token,
  List<Map<String, dynamic>> users,
) {
  final id = token.replaceFirst('token-', '');
  for (final item in users) {
    if (item['id'] == id) {
      return item;
    }
  }
  return null;
}

String? _extractToken(HttpRequest request) {
  final authHeader = request.headers.value('authorization');
  if (authHeader == null || !authHeader.startsWith('Bearer ')) {
    return null;
  }
  return authHeader.substring(7);
}

void _setCorsHeaders(HttpResponse response) {
  response.headers.set('Access-Control-Allow-Origin', '*');
  response.headers.set(
    'Access-Control-Allow-Methods',
    'GET, POST, OPTIONS',
  );
  response.headers.set(
    'Access-Control-Allow-Headers',
    'Origin, X-Requested-With, Content-Type, Accept, Authorization',
  );
}

void _sendJson(
  HttpResponse response,
  Object body, {
  int status = HttpStatus.ok,
}) {
  response
    ..statusCode = status
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(body))
    ..close();
}
