import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/passly_models.dart';

class PasslyApiService {
  PasslyApiService._();
  static final PasslyApiService instance = PasslyApiService._();

  // Server API dijalankan dengan: php -S 0.0.0.0:8090 -t api
  // Android emulator memakai 10.0.2.2 untuk menjangkau komputer.
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8090/api.php';
    }
    return 'http://localhost:8090/api.php';
  }

  PasslyUser? _currentUser;
  String? _lastErrorMessage;
  final List<PasslyCartItem> _cartItems = [];
  final List<PasslyIssuedTicket> _issuedTickets = [];
  final List<PasslyIssuedTicket> _extraBookings = [];
  final Map<String, String> _bookingStatuses = {};

  final Map<String, Map<String, String>> _localAccounts = {
    'admin': {
      'name': 'Passly Admin',
      'username': 'admin',
      'email': 'admin@passly.id',
      'password': '123',
      'role': 'admin',
    },
    'annisa': {
      'name': 'Annisa',
      'username': 'annisa',
      'email': 'annisa@passly.id',
      'password': '123',
      'role': 'user',
    },
    'nasya': {
      'name': 'Nasya',
      'username': 'nasya',
      'email': 'nasya@passly.id',
      'password': '123',
      'role': 'user',
    },
  };

  PasslyUser? get currentUser => _currentUser;
  String? get lastErrorMessage => _lastErrorMessage;
  bool get isCurrentUserAdmin =>
      (_currentUser?.role ?? '').trim().toLowerCase() == 'admin';

  List<PasslyCartItem> get cartItems => List.unmodifiable(_cartItems);
  List<PasslyIssuedTicket> get issuedTickets =>
      List.unmodifiable(_issuedTickets);

  List<PasslyIssuedTicket> get allBookings => List.unmodifiable([
        ..._issuedTickets,
        ..._extraBookings,
      ]);

  int get totalCartCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  int get totalCartPriceIdr =>
      _cartItems.fold(0, (sum, item) => sum + item.subtotalIdr);

  String bookingStatusOf(String bookingCode) =>
      _bookingStatuses[bookingCode] ?? 'Lunas';

  void setBookingStatus(String bookingCode, String status) {
    _bookingStatuses[bookingCode] = status;
  }

  void removeBooking(String bookingCode) {
    _issuedTickets.removeWhere((t) => t.bookingCode == bookingCode);
    _extraBookings.removeWhere((t) => t.bookingCode == bookingCode);
    _bookingStatuses.remove(bookingCode);
  }

  void setSessionUser(PasslyUser user) {
    final normalizedRole =
        user.role.trim().toLowerCase() == 'admin' ? 'admin' : 'user';
    _currentUser = PasslyUser(
      id: user.id,
      name: user.name,
      username: user.username,
      email: user.email,
      role: normalizedRole,
      isEmailVerified: user.isEmailVerified,
    );
    _lastErrorMessage = null;
  }

  void logout() {
    _currentUser = null;
    _lastErrorMessage = null;
  }

  bool _isResponseSuccess(Map<String, dynamic> data) {
    if (data['success'] == true || data['ok'] == true) return true;
    final statusStr = (data['status'] ?? '').toString().trim().toLowerCase();
    return statusStr == 'success' || statusStr == 'ok' || statusStr == 'true';
  }

  Map<String, dynamic> _extractUserMap(Map<String, dynamic> data) {
    if (data['user'] is Map<String, dynamic>) {
      return Map<String, dynamic>.from(data['user'] as Map);
    }
    if (data['data'] is Map<String, dynamic>) {
      final inner = Map<String, dynamic>.from(data['data'] as Map);
      if (inner['user'] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(inner['user'] as Map);
      }
      return inner;
    }
    return data;
  }

  Future<bool> login({
    required String username,
    required String password,
    String role = 'user',
  }) async {
    _lastErrorMessage = null;
    final cleanUser = username.trim().toLowerCase();
    final requestedRole =
        role.trim().toLowerCase() == 'admin' ? 'admin' : 'user';

    try {
      final res = await http
          .post(
            Uri.parse(baseUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'login',
              'username': username.trim(),
              'password': password,
              'role': requestedRole,
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          if (_isResponseSuccess(decoded)) {
            final rawUser = _extractUserMap(decoded);
            final dbRole = (rawUser['role'] ?? decoded['role'] ?? 'user')
                .toString()
                .trim()
                .toLowerCase();

            if (requestedRole == 'admin' && dbRole != 'admin') {
              _lastErrorMessage =
                  'Akses ditolak: akun ini ber-role "$dbRole" dan tidak bisa masuk ke Admin Page.';
              return false;
            }

            final resolvedUsername =
                (rawUser['username'] ?? username.trim()).toString();
            final resolvedEmail =
                (rawUser['email'] ?? '$cleanUser@passly.id').toString();

            _currentUser = PasslyUser(
              id: (rawUser['id'] ?? 'usr-$cleanUser').toString(),
              name: (rawUser['name'] ?? resolvedUsername).toString(),
              username: resolvedUsername,
              email: resolvedEmail,
              role: dbRole == 'admin' ? 'admin' : 'user',
              isEmailVerified: true,
            );
            return true;
          } else {
            _lastErrorMessage = (decoded['message'] ??
                    decoded['error'] ??
                    'Username atau password salah / tidak ditemukan di database.')
                .toString();
            return false;
          }
        } else {
          _lastErrorMessage = 'Format respons API tidak valid: ${res.body}';
          return false;
        }
      } else {
        _lastErrorMessage = 'Server XAMPP mengembalikan HTTP ${res.statusCode}.';
        return false;
      }
    } catch (e) {
      if (e is FormatException) {
        _lastErrorMessage = 'Respons API XAMPP bukan JSON valid.';
        return false;
      }
    }

    final acc = _localAccounts[cleanUser];
    if (acc != null && acc['password'] == password) {
      final localRole = (acc['role'] ?? 'user').toLowerCase();
      if (requestedRole == 'admin' && localRole != 'admin') {
        _lastErrorMessage = 'Akses ditolak: akun "$cleanUser" bukan admin.';
        return false;
      }
      _currentUser = PasslyUser(
        id: 'usr-$cleanUser',
        name: acc['name']!,
        username: acc['username']!,
        email: acc['email']!,
        role: localRole,
        isEmailVerified: true,
      );
      return true;
    }

    _lastErrorMessage =
        'Tidak dapat terhubung ke API XAMPP dan akun tidak terdaftar.';
    return false;
  }

  Future<bool> registerUser({
    required String username,
    required String email,
    required String password,
  }) async {
    _lastErrorMessage = null;
    final cleanUser = username.trim().toLowerCase();
    final cleanEmail = email.trim();
    bool serverReachable = false;

    try {
      final res = await http
          .post(
            Uri.parse(baseUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'register',
              'username': username.trim(),
              'email': cleanEmail,
              'password': password,
              'role': 'user',
            }),
          )
          .timeout(const Duration(seconds: 4));

      serverReachable = true;

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          if (_isResponseSuccess(decoded)) {
            _currentUser = PasslyUser(
              id: 'usr-$cleanUser',
              name: username.trim(),
              username: username.trim(),
              email: cleanEmail,
              role: 'user',
              isEmailVerified: true,
            );
            return true;
          } else {
            _lastErrorMessage = (decoded['message'] ??
                    decoded['error'] ??
                    'Registrasi gagal.')
                .toString();
            return false;
          }
        }
      } else {
        _lastErrorMessage = 'Server XAMPP mengembalikan HTTP ${res.statusCode}.';
        return false;
      }
    } catch (_) {
      serverReachable = false;
    }

    if (!serverReachable) {
      if (_localAccounts.containsKey(cleanUser)) {
        _lastErrorMessage = 'Username "$cleanUser" sudah digunakan.';
        return false;
      }
      _localAccounts[cleanUser] = {
        'name': username.trim(),
        'username': username.trim(),
        'email': cleanEmail,
        'password': password,
        'role': 'user',
      };
      _currentUser = PasslyUser(
        id: 'usr-$cleanUser',
        name: username.trim(),
        username: username.trim(),
        email: cleanEmail,
        role: 'user',
        isEmailVerified: true,
      );
      return true;
    }

    return false;
  }

  void addToCart(PasslyCartItem item) {
    final existingIdx = _cartItems.indexWhere(
      (c) =>
          c.eventId == item.eventId &&
          c.packageName == item.packageName &&
          c.scheduleLabel == item.scheduleLabel,
    );

    if (existingIdx >= 0) {
      final current = _cartItems[existingIdx];
      _cartItems[existingIdx] =
          current.copyWith(quantity: current.quantity + item.quantity);
    } else {
      _cartItems.add(item);
    }
  }

  void updateCartQuantity(String itemId, int delta) {
    final idx = _cartItems.indexWhere((c) => c.id == itemId);
    if (idx < 0) return;
    final nextQty = _cartItems[idx].quantity + delta;
    if (nextQty <= 0) {
      _cartItems.removeAt(idx);
    } else {
      _cartItems[idx] = _cartItems[idx].copyWith(quantity: nextQty);
    }
  }

  void removeCartItem(String itemId) {
    _cartItems.removeWhere((c) => c.id == itemId);
  }

  void clearCart() {
    _cartItems.clear();
  }

  Future<List<PasslyIssuedTicket>> fetchUserTickets() async {
    return _issuedTickets;
  }

  Future<List<PasslyIssuedTicket>> fetchAllBookingsForAdmin() async {
    return allBookings;
  }

  Future<bool> _saveBookingToDatabase({
    required String bookingCode,
    required String invoiceNumber,
    required String customerName,
    required String paymentMethod,
    required int totalAmount,
    required Map<String, dynamic> itemPayload,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse(baseUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'create_booking',
              'booking_code': bookingCode,
              'invoice_number': invoiceNumber,
              'customer_name': customerName,
              'payment_method': paymentMethod,
              'total_amount': totalAmount,
              'items_json': jsonEncode([itemPayload]),
              'status': 'CONFIRMED',
            }),
          )
          .timeout(const Duration(seconds: 5));

      debugPrint('CREATE_BOOKING [${res.statusCode}]: ${res.body}');

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic> && _isResponseSuccess(decoded)) {
          _lastErrorMessage = null;
          return true;
        }
        _lastErrorMessage = (decoded is Map<String, dynamic>
                ? (decoded['message'] ?? 'Gagal menyimpan booking ke DB.')
                : 'Respons create_booking tidak valid.')
            .toString();
        return false;
      }

      _lastErrorMessage = 'HTTP ${res.statusCode} saat menyimpan booking.';
      return false;
    } catch (e) {
      _lastErrorMessage = 'Gagal terhubung ke API booking: $e';
      debugPrint('CREATE_BOOKING ERROR: $e');
      return false;
    }
  }

  Future<List<PasslyIssuedTicket>> checkoutAndSendEmailTickets({
    required String paymentMethod,
    required String targetEmail,
    List<PasslyCartItem>? overrideItems,
  }) async {
    final now = DateTime.now();
    final sourceItems = overrideItems ?? List<PasslyCartItem>.from(_cartItems);
    final verifiedEmail = targetEmail.trim().isNotEmpty
        ? targetEmail.trim()
        : (_currentUser?.email ?? 'user@passly.id');
    final customerName = (_currentUser?.name.trim().isNotEmpty == true)
        ? _currentUser!.name.trim()
        : (_currentUser?.username.trim().isNotEmpty == true
            ? _currentUser!.username.trim()
            : 'Guest');

    if (_currentUser != null) {
      _currentUser = PasslyUser(
        id: _currentUser!.id,
        name: _currentUser!.name,
        username: _currentUser!.username,
        email: verifiedEmail,
        role: _currentUser!.role,
        isEmailVerified: true,
      );
    }

    final invoiceNumber =
        'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(7)}';

    final List<PasslyIssuedTicket> newlyIssued = [];
    for (int i = 0; i < sourceItems.length; i++) {
      final item = sourceItems[i];
      final code = PasslyIssuedTicket.generateUniqueBookingCode(
        prefix: item.subCategoryLabel,
        index: i,
        timestamp: now,
      );

      await _saveBookingToDatabase(
        bookingCode: code,
        invoiceNumber: invoiceNumber,
        customerName: customerName,
        paymentMethod: paymentMethod,
        totalAmount: item.subtotalIdr,
        itemPayload: {
          'booking_code': code,
          'event_id': item.eventId,
          'event_title': item.eventTitle,
          'category': item.categoryLabel,
          'sub_category': item.subCategoryLabel,
          'package_name': item.packageName,
          'schedule': item.scheduleLabel,
          'quantity': item.quantity,
          'unit_price_idr': item.unitPriceIdr,
          'subtotal_idr': item.subtotalIdr,
          'recipient_email': verifiedEmail,
          'facilities': item.facilities,
        },
      );

      _bookingStatuses[code] = 'Lunas';

      newlyIssued.add(
        PasslyIssuedTicket(
          bookingCode: code,
          eventId: item.eventId,
          eventTitle: item.eventTitle,
          categoryLabel: item.categoryLabel,
          subCategoryLabel: item.subCategoryLabel,
          packageName: item.packageName,
          scheduleLabel: item.scheduleLabel,
          quantity: item.quantity,
          totalPaidIdr: item.subtotalIdr,
          paymentMethod: paymentMethod,
          recipientEmail: verifiedEmail,
          emailVerified: true,
          issuedAt: now,
          facilities: item.facilities,
        ),
      );
    }

    _issuedTickets.insertAll(0, newlyIssued);
    if (overrideItems == null) {
      _cartItems.clear();
    }
    return newlyIssued;
  }
}