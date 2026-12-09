import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';

class ProfilePage extends StatelessWidget {
  final PasslyStore store;

  const ProfilePage({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120A22),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1238),
        foregroundColor: Colors.white,
        title: const Text('Profil & Riwayat Tiket', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1E1238), borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(store.currentUserName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(store.currentUserEmail, style: const TextStyle(color: Colors.white60, fontSize: 13)),
                const SizedBox(height: 6),
                Text('Role: ${store.currentUserRole.toUpperCase()}', style: const TextStyle(color: Colors.purpleAccent, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('Riwayat Pesanan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),
          if (store.orders.isEmpty)
            const Text('Belum ada transaksi tiket.', style: TextStyle(color: Colors.white60))
          else
            ...store.orders.map((o) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFF1E1238), borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(o.orderCode, style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
                        Text(o.status, style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Metode: ${o.paymentMethod}${o.bankName != null ? " (${o.bankName})" : ""} • ${o.vaOrQrCode}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total: ${ApiService.formatRupiah(o.totalAmount)}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}