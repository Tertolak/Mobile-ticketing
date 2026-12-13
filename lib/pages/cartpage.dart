import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';
import 'paymentpage.dart';

class CartPage extends StatefulWidget {
  final PasslyStore store;

  const CartPage({super.key, required this.store});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const Color primaryPurple = Color(0xFF3B1E6D);
  static const Color accentPurple = Color(0xFF6A35B8);
  static const Color darkStage = Color(0xFF130B24);
  static const Color cardPurple = Color(0xFF1F1238);

  int get totalPrice => widget.store.cartTotalAmount;

  @override
  Widget build(BuildContext context) {
    final items = widget.store.cart;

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
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...List.generate(items.length, (i) {
                  final it = items[i];
                  final detail = [
                    it.selectedTier,
                    '${it.quantity} tiket',
                    if (it.selectedSeats.isNotEmpty)
                      it.selectedSeats.join(', '),
                    if (it.showtime != null) it.showtime!,
                  ].join(' • ');

                  return Card(
                    color: cardPurple,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  it.event.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  detail,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  ApiService.formatRupiah(it.totalPrice),
                                  style: const TextStyle(
                                    color: Colors.amber,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.deepPurpleAccent,
                            ),
                            onPressed: () => setState(
                              () => widget.store.cart.removeAt(i),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardPurple,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Data Pemesan',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.store.currentUserName,
                        style: const TextStyle(color: Colors.white),
                      ),
                      Text(
                        widget.store.currentUserEmail,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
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
                    ApiService.formatRupiah(totalPrice),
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
                          builder: (_) => PaymentPage(store: widget.store),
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