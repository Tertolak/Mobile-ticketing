import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';
import 'confirmpage.dart';

const _payDarkBrown = Color(0xFF160E0A);
const _payBarBrown = Color(0xFF241710);
const _payCardBrown = Color(0xFF2E1E15);
const _paySelectedBrown = Color(0xFF3D281C);
const _payBorderBrown = Color(0xFF52392B);
const _payBrownBtn = Color(0xFF9C6644);
const _payWhite = Color(0xFFFFFFFF);
const _payWhiteSoft = Color(0xFFF5ECE3);
const _payWhiteMuted = Color(0xFFCBB8A6);

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

enum _PayMethod { qr, virtualAccount }

class _PaymentPageState extends State<PaymentPage> {
  _PayMethod _method = _PayMethod.qr;
  String _selectedBank = 'BCA Virtual Account';
  bool _isProcessing = false;

  static const _banks = [
    'BCA Virtual Account',
    'Mandiri Virtual Account',
    'BNI Virtual Account',
  ];

  String _formatIdr(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'IDR ${buf.toString()}';
  }

  String _vaNumberFor(String bank, int total) {
    final suffix = (total % 900000 + 100000).toString();
    if (bank.startsWith('BCA')) return '827708$suffix';
    if (bank.startsWith('VISA')) return '880129$suffix';
    return '988104$suffix';
  }

  Future<void> _confirmPayment(List<PasslyCartItem> items, int total) async {
    if (items.isEmpty || _isProcessing) return;
    setState(() => _isProcessing = true);

    final methodLabel = _method == _PayMethod.qr
        ? 'QRIS / QR Code'
        : '$_selectedBank (${_vaNumberFor(_selectedBank, total)})';

    final api = PasslyApiService.instance;
    final recipientEmail = api.currentUser?.email ?? 'user@passly.id';
    final issuedTickets = await api.checkoutAndSendEmailTickets(
      paymentMethod: methodLabel,
      targetEmail: recipientEmail,
    );

    if (!mounted) return;
    setState(() => _isProcessing = false);

    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmPage(
          issuedTickets: issuedTickets,
          recipientEmail: recipientEmail,
          paymentMethod: methodLabel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final api = PasslyApiService.instance;
    final items = List<PasslyCartItem>.from(api.cartItems);
    final totalQty = api.totalCartCount;
    final totalPrice = api.totalCartPriceIdr;
    final vaCode = _vaNumberFor(_selectedBank, totalPrice);

    return Scaffold(
      backgroundColor: _payDarkBrown,
      appBar: AppBar(
        backgroundColor: _payBarBrown,
        foregroundColor: _payWhite,
        title: const Text(
          'Pembayaran',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'Tidak ada tagihan untuk dibayar.',
                style: TextStyle(color: _payWhiteSoft),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _payCardBrown,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _payBorderBrown),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RINGKASAN PESANAN',
                        style: TextStyle(
                          color: _payWhiteSoft,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...items.map(
                        (it) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${it.eventTitle} (${it.quantity}x)',
                                      style: const TextStyle(
                                        color: _payWhite,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Text(
                                      it.packageName,
                                      style: const TextStyle(
                                        color: _payWhiteSoft,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      it.scheduleLabel,
                                      style: const TextStyle(
                                        color: _payWhiteMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _formatIdr(it.subtotalIdr),
                                style: const TextStyle(
                                  color: _payWhite,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(color: _payBorderBrown),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total ($totalQty tiket)',
                            style: const TextStyle(
                              color: _payWhiteSoft,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            _formatIdr(totalPrice),
                            style: const TextStyle(
                              color: _payWhite,
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'PILIH METODE PEMBAYARAN',
                  style: TextStyle(
                    color: _payWhiteSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _methodCard(
                        title: 'QR Code (QRIS)',
                        subtitle: 'Scan & bayar instan',
                        icon: Icons.qr_code_2,
                        selected: _method == _PayMethod.qr,
                        onTap: () => setState(() => _method = _PayMethod.qr),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _methodCard(
                        title: 'Virtual Account',
                        subtitle: 'Transfer bank otomatis',
                        icon: Icons.account_balance,
                        selected: _method == _PayMethod.virtualAccount,
                        onTap: () =>
                            setState(() => _method = _PayMethod.virtualAccount),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _payCardBrown,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _payBorderBrown),
                  ),
                  child: _method == _PayMethod.qr
                      ? Column(
                          children: [
                            Container(
                              width: 156,
                              height: 156,
                              decoration: BoxDecoration(
                                color: _payWhite,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.qr_code_2,
                                size: 128,
                                color: _payDarkBrown,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'PASSLY QRIS PAYMENT',
                              style: TextStyle(
                                color: _payWhite,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Nominal: ${_formatIdr(totalPrice)}',
                              style: const TextStyle(
                                color: _payWhiteSoft,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _banks.map((b) {
                                final active = _selectedBank == b;
                                return ChoiceChip(
                                  label: Text(b.split(' ').first),
                                  selected: active,
                                  onSelected: (_) =>
                                      setState(() => _selectedBank = b),
                                  selectedColor: _payBrownBtn,
                                  backgroundColor: _payDarkBrown,
                                  side: BorderSide(
                                    color: active
                                        ? _payWhite
                                        : _payBorderBrown,
                                  ),
                                  labelStyle: const TextStyle(
                                    color: _payWhite,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              _selectedBank,
                              style: const TextStyle(
                                color: _payWhiteSoft,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    vaCode,
                                    style: const TextStyle(
                                      color: _payWhite,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: vaCode),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        backgroundColor: _paySelectedBrown,
                                        content: Text(
                                          'Nomor Virtual Account disalin.',
                                          style: TextStyle(color: _payWhite),
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.copy,
                                    color: _payWhiteSoft,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
              ],
            ),
      bottomNavigationBar: items.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: _payBarBrown,
                border: Border(top: BorderSide(color: _payBorderBrown)),
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isProcessing
                        ? null
                        : () => _confirmPayment(items, totalPrice),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _payBrownBtn,
                      foregroundColor: _payWhite,
                      disabledBackgroundColor: _paySelectedBrown,
                      disabledForegroundColor: _payWhiteMuted,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      _isProcessing
                          ? 'Memproses...'
                          : 'Konfirmasi Pembayaran • ${_formatIdr(totalPrice)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _methodCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? _paySelectedBrown : _payCardBrown,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? _payWhite : _payBorderBrown,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: _payWhiteSoft, size: 22),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: _payWhite,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(color: _payWhiteMuted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}