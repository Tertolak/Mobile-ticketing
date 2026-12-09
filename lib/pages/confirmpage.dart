import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';
import 'homepage.dart';

class ConfirmPage extends StatelessWidget {
  final OrderRecord order;
  final PasslyStore store;

  const ConfirmPage({super.key, required this.order, required this.store});

  @override
  Widget build(BuildContext context) {
    final isQr = order.paymentMethod == 'QR';

    return Scaffold(
      backgroundColor: const Color(0xFF120A22),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1238),
        foregroundColor: Colors.white,
        title: const Text('Konfirmasi Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1238),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.35)),
          ),
          child: Column(
            children: [
              Icon(isQr ? Icons.qr_code_2 : Icons.account_balance, size: 52, color: Colors.purpleAccent),
              const SizedBox(height: 8),
              Text(
                isQr ? 'QR Tukar Tiket Siap Digunakan' : 'Virtual Account ${order.bankName ?? "BCA"}',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                isQr
                    ? 'Tunjukkan kode QR ini di loket/gate untuk menukarkan tiketmu.'
                    : 'Selesaikan transfer sesuai nominal ke nomor Virtual Account di bawah ini.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 20),
              if (isQr)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    children: [
                      const Icon(Icons.qr_code_2, size: 150, color: Colors.black),
                      const SizedBox(height: 8),
                      Text(
                        order.vaOrQrCode,
                        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF120A22),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    children: [
                      Text('Nomor VA ${order.bankName}', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      const SizedBox(height: 6),
                      SelectableText(
                        order.vaOrQrCode,
                        style: const TextStyle(color: Colors.purpleAccent, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              const Divider(color: Colors.white12),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Kode Order', style: TextStyle(color: Colors.white70)),
                  Text(order.orderCode, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Bayar', style: TextStyle(color: Colors.white70)),
                  Text(
                    ApiService.formatRupiah(order.totalAmount),
                    style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purpleAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => HomePage(store: store)),
                      (route) => false,
                    );
                  },
                  child: const Text('Kembali ke Homepage', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}