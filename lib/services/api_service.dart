import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/passly_models.dart';

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiService {
  // Kalau pakai HP fisik, ganti dengan IP PC kamu,
  // contoh: 'http://192.168.1.10:8000'
  static const String _overrideBaseUrl = '';

  static String get baseUrl {
    if (_overrideBaseUrl.isNotEmpty) return _overrideBaseUrl;
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  static String formatRupiah(int amount) {
    final formatted = amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }

  static Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    var uri = Uri.parse('$baseUrl/$path');
    if (query != null) uri = uri.replace(queryParameters: query);

    const headers = {'Content-Type': 'application/json'};
    late http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await http
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        case 'POST':
          response = await http
              .post(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(const Duration(seconds: 15));
          break;
        case 'PATCH':
          response = await http
              .patch(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(const Duration(seconds: 15));
          break;
        case 'DELETE':
          response = await http
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        default:
          throw ApiException('Method HTTP tidak didukung: $method');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Tidak bisa konek ke API ($baseUrl). '
        'Pastikan server PHP dan MariaDB/MySQL sudah jalan.',
      );
    }

    Map<String, dynamic> data = {};
    if (response.body.trim().isNotEmpty) {
      try {
        data = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        throw ApiException(
          'Respons API tidak valid (${response.statusCode}). '
          'Cek log PHP dan pastikan tidak ada warning.',
        );
      }
    }

    if (response.statusCode >= 400 || data['success'] == false) {
      throw ApiException(
        (data['message'] ?? 'Request gagal (${response.statusCode})').toString(),
      );
    }

    return data;
  }

  static Future<AccountUser> login({
    required String username,
    required String password,
    required String role,
  }) async {
    final data = await _request('POST', 'login.php', body: {
      'username': username,
      'password': password,
      'role': role,
    });

    final user = Map<String, dynamic>.from(data['user'] as Map);
    return AccountUser(
      id: (user['id'] ?? '').toString(),
      name: (user['name'] ?? '').toString(),
      usernameOrEmail: (user['username'] ?? '').toString(),
      password: password,
      role: (user['role'] ?? role).toString(),
    );
  }

  static Future<AccountUser> register({
    required String name,
    required String username,
    required String password,
  }) async {
    final data = await _request('POST', 'register.php', body: {
      'name': name,
      'username': username,
      'password': password,
    });

    final user = Map<String, dynamic>.from(data['user'] as Map);
    return AccountUser(
      id: (user['id'] ?? '').toString(),
      name: (user['name'] ?? name).toString(),
      usernameOrEmail: (user['username'] ?? username).toString(),
      password: password,
      role: (user['role'] ?? 'user').toString(),
    );
  }

  static Future<List<EventItem>> fetchEvents() async {
    final data = await _request('GET', 'events.php');
    final rows = (data['events'] as List?) ?? const [];

    return rows
        .map((row) => _eventFromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  static Future<EventItem> createEvent(EventItem event) async {
    final data = await _request('POST', 'events.php', body: _eventToJson(event));
    return _eventFromJson(Map<String, dynamic>.from(data['event'] as Map));
  }

  static Future<void> deleteEvent(String id) async {
    await _request('DELETE', 'events.php', query: {'id': id});
  }

  static Future<OrderRecord> submitOrder({
    required PasslyStore store,
    required String paymentMethod,
    String? bankName,
  }) async {
    final items = store.cart.map(_cartItemToJson).toList();

    final data = await _request('POST', 'bookings.php', body: {
      'customerName': store.currentUserName,
      'paymentMethod': paymentMethod,
      'bankName': paymentMethod == 'VA' ? (bankName ?? 'BCA') : null,
      'items': items,
    });

    final order = _orderFromJson(Map<String, dynamic>.from(data['order'] as Map));
    store.orders.insert(0, order);
    store.cart.clear();
    return order;
  }

  static Future<List<OrderRecord>> fetchOrders({String? userName}) async {
    final data = await _request(
      'GET',
      'bookings.php',
      query: (userName == null || userName.isEmpty) ? null : {'user': userName},
    );

    final rows = (data['orders'] as List?) ?? const [];
    return rows
        .map((row) => _orderFromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  static Future<void> updateOrderStatus(String orderCode, String status) async {
    await _request('PATCH', 'bookings.php', body: {
      'orderCode': orderCode,
      'status': status,
    });
  }

  static Map<String, dynamic> _eventToJson(EventItem event) {
    return {
      'id': event.id,
      'title': event.title,
      'category': event.category,
      'subCategory': event.subCategory,
      'location': event.location,
      'date': event.date,
      'posterPath': event.posterPath,
      'basePrice': event.basePrice,
      'duration': event.duration,
      'rating': event.rating,
      'tiers': event.tiers
          .map((tier) => {
                'name': tier.name,
                'description': tier.description,
                'price': tier.price,
              })
          .toList(),
    };
  }

  static EventItem _eventFromJson(Map<String, dynamic> json) {
    final basePrice = (json['basePrice'] as num?)?.toInt() ?? 0;
    final rawTiers = (json['tiers'] as List?) ?? const [];

    final tiers = rawTiers.map((raw) {
      final tier = Map<String, dynamic>.from(raw as Map);
      return TicketTier(
        name: (tier['name'] ?? 'Regular').toString(),
        description: (tier['description'] ?? '').toString(),
        price: (tier['price'] as num?)?.toInt() ?? basePrice,
      );
    }).toList();

    if (tiers.isEmpty) {
      tiers.add(TicketTier(
        name: 'Regular',
        description: 'Tiket reguler',
        price: basePrice,
      ));
    }

    return EventItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? 'Entertainment').toString(),
      subCategory: (json['subCategory'] ?? 'bioskop').toString(),
      location: (json['location'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      posterPath: (json['posterPath'] ?? '').toString(),
      basePrice: basePrice,
      duration: json['duration']?.toString(),
      rating: json['rating']?.toString(),
      tiers: tiers,
    );
  }

  static Map<String, dynamic> _cartItemToJson(CartItem item) {
    return {
      'event': _eventToJson(item.event),
      'selectedTier': item.selectedTier,
      'selectedSeats': item.selectedSeats,
      'quantity': item.quantity,
      'totalPrice': item.totalPrice,
      'showtime': item.showtime,
    };
  }

  static CartItem _cartItemFromJson(Map<String, dynamic> json) {
    final eventJson = Map<String, dynamic>.from(json['event'] as Map);

    return CartItem(
      event: _eventFromJson(eventJson),
      selectedTier: (json['selectedTier'] ?? 'Regular').toString(),
      selectedSeats: ((json['selectedSeats'] as List?) ?? const [])
          .map((seat) => seat.toString())
          .toList(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      showtime: json['showtime']?.toString(),
    );
  }

  static OrderRecord _orderFromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List?) ?? const [];

    return OrderRecord(
      orderCode: (json['orderCode'] ?? '').toString(),
      userName: (json['userName'] ?? '').toString(),
      paymentMethod: (json['paymentMethod'] ?? 'QR').toString(),
      bankName: json['bankName']?.toString(),
      vaOrQrCode: (json['vaOrQrCode'] ?? '').toString(),
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      items: rawItems
          .map((item) => _cartItemFromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList(),
      status: (json['status'] ?? 'Waiting Transfer').toString(),
    );
  }
}