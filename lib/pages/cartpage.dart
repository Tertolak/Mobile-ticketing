import 'package:flutter/material.dart';
import '../models/passly_models.dart';

String formatRupiah(int amount) {
  final digits = amount.abs().toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'Rp${amount < 0 ? '-$formatted' : formatted}';
}

class AppState {
  static final List<CartItem> cartItems = <CartItem>[];
}

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const Color primaryPurple = Color(0xFF3B1E6D);
  static const Color accentPurple = Color(0xFF6A35B8);
  static const Color darkStage = Color(0xFF130B24);
  static const Color cardPurple = Color(0xFF1F1238);

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: 'Annisa');
    _emailCtrl = TextEditingController(text: 'annisa@passly.id');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  int get totalPrice =>
      AppState.cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  @override
  Widget build(BuildContext context) {
    final items = AppState.cartItems;

    return Scaffold(
      backgroundColor: darkStage,
      appBar: AppBar(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        title: const Text('Keranjang Tiket'),
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'Keranjang masih kosong',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ...List.generate(items.length, (i) {
                    final it = items[i];
                    return Card(
                      color: cardPurple,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(
                          it.event.title,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          formatRupiah(it.totalPrice),
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.deepPurpleAccent),
                          onPressed: () =>
                              setState(() => AppState.cartItems.removeAt(i)),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardPurple,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _nameCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Nama Pemesan',
                            labelStyle: TextStyle(color: Colors.amber),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _emailCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Email Penerima E-Ticket & QR',
                            labelStyle: TextStyle(color: Colors.amber),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: items.isEmpty
          ? null
          : Container(
              color: primaryPurple,
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatRupiah(totalPrice),
                    style: const TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentPurple,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentPage(
                            buyerName: _nameCtrl.text.trim().isEmpty
                                ? 'Annisa'
                                : _nameCtrl.text.trim(),
                            buyerEmail: _emailCtrl.text.trim().isEmpty
                                ? 'annisa@passly.id'
                                : _emailCtrl.text.trim(),
                            items: List<CartItem>.from(AppState.cartItems),
                            totalAmount: totalPrice,
                          ),
                        ),
                      ).then((_) {
                        if (mounted) setState(() {});
                      });
                    },
                    child: const Text('Lanjut ke Payment →'),
                  ),
                ],
              ),
            ),
    );
  }
}

class PaymentPage extends StatelessWidget {
  const PaymentPage({
    super.key,
    required this.buyerName,
    required this.buyerEmail,
    required this.items,
    required this.totalAmount,
  });

  final String buyerName;
  final String buyerEmail;
  final List<CartItem> items;
  final int totalAmount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF130B24),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3B1E6D),
        foregroundColor: Colors.white,
        title: const Text('Pembayaran'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pemesan: $buyerName',
                style: const TextStyle(color: Colors.white)),
            Text('Email: $buyerEmail',
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${item.event.title} — ${formatRupiah(item.totalPrice)}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            const Spacer(),
            Text(
              'Total: ${formatRupiah(totalAmount)}',
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}