import 'dart:math';
import '../models/passly_models.dart';

class ApiService {
  static String formatRupiah(int amount) {
    final formatted = amount.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return 'Rp $formatted';
  }

  static String generateOrderCode() {
    final rand = Random().nextInt(8999) + 1000;
    return 'PSL-$rand-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
  }

  static String generateVirtualAccount(String bank) {
    final suffix = DateTime.now().millisecondsSinceEpoch.toString().substring(5);
    if (bank == 'BNI') {
      return '8810 0851 $suffix';
    }
    return '8277 0851 $suffix';
  }

  static Future<OrderRecord> submitOrder({
    required PasslyStore store,
    required String paymentMethod,
    String? bankName,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final orderCode = generateOrderCode();
    final isQr = paymentMethod == 'QR';
    final codeValue = isQr ? 'QR-REDEEM-$orderCode' : generateVirtualAccount(bankName ?? 'BCA');

    final record = OrderRecord(
      orderCode: orderCode,
      userName: store.currentUserName,
      paymentMethod: paymentMethod,
      bankName: isQr ? null : (bankName ?? 'BCA'),
      vaOrQrCode: codeValue,
      totalAmount: store.cartTotalAmount,
      items: List<CartItem>.from(store.cart),
      status: isQr ? 'Paid / Ready Redeem' : 'Waiting Transfer',
    );

    store.orders.insert(0, record);
    store.cart.clear();
    return record;
  }
}