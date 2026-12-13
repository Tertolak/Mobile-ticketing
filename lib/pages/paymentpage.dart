// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';
import 'confirmpage.dart';

class PaymentPage extends StatefulWidget {
  final PasslyStore store;

  const PaymentPage({super.key, required this.store});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String _paymentMethod = 'QR';
  String _selectedBank = 'BCA';
  bool _submitting = false;

    Future<void> _confirmPayment() async {
    setState(() => _submitting = true);

    try {
      final order = await ApiService.submitOrder(
        store: widget.store,
        paymentMethod: _paymentMethod,
        bankName: _paymentMethod == 'VA' ? _selectedBank : null,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ConfirmPage(order: order, store: widget.store),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120A22),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1238),
        foregroundColor: Colors.white,
        title: const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFF1E1238), borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Tagihan', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    ApiService.formatRupiah(widget.store.cartTotalAmount),
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            RadioListTile<String>(
              value: 'QR',
              groupValue: _paymentMethod,
              activeColor: Colors.deepPurpleAccent,
              tileColor: const Color(0xFF1E1238),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: const Text('QR Code / QRIS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: const Text('Dapatkan QR untuk menukarkan tiket fisik/digital', style: TextStyle(color: Colors.white60, fontSize: 12)),
              onChanged: (v) {
                if (v != null) setState(() => _paymentMethod = v);
              },
            ),
            const SizedBox(height: 10),
            RadioListTile<String>(
              value: 'VA',
              groupValue: _paymentMethod,
              activeColor: Colors.deepPurpleAccent,
              tileColor: const Color(0xFF1E1238),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: const Text('Virtual Account', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: const Text('Bayar via BCA Virtual Account atau BNI Virtual Account', style: TextStyle(color: Colors.white60, fontSize: 12)),
              onChanged: (v) {
                if (v != null) setState(() => _paymentMethod = v);
              },
            ),
            if (_paymentMethod == 'VA') ...[
              const SizedBox(height: 14),
              const Text('Pilih Bank VA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: ['BCA', 'BNI'].map((bank) {
                  final active = _selectedBank == bank;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: bank == 'BCA' ? 8 : 0, left: bank == 'BNI' ? 8 : 0),
                      child: ChoiceChip(
                        label: Center(child: Text('$bank VA')),
                        selected: active,
                        selectedColor: Colors.purpleAccent,
                        backgroundColor: const Color(0xFF1E1238),
                        labelStyle: TextStyle(color: active ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                        onSelected: (_) => setState(() => _selectedBank = bank),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _submitting ? null : _confirmPayment,
                child: Text(
                  _submitting ? 'Memproses...' : 'Bayar & Dapatkan Kode',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}