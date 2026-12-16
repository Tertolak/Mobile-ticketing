import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';
import '../services/ticket/qr_ticket.dart';
import 'homepage.dart';
import 'profile_page.dart';

const _confirmDarkBrown = Color(0xFF160E0A);
const _confirmBarBrown = Color(0xFF241710);
const _confirmBannerBrown = Color(0xFF332117);
const _confirmBorderBrown = Color(0xFF5C4030);
const _confirmBrownBtn = Color(0xFF9C6644);
const _confirmWhite = Color(0xFFFFFFFF);
const _confirmWhiteSoft = Color(0xFFF5ECE3);
const _confirmWhiteMuted = Color(0xFFD6C5B5);

class ConfirmPage extends StatelessWidget {
  final List<PasslyIssuedTicket> issuedTickets;
  final String recipientEmail;
  final String paymentMethod;

  const ConfirmPage({
    super.key,
    required this.issuedTickets,
    required this.recipientEmail,
    required this.paymentMethod,
  });

  int get _grandTotalIdr =>
      issuedTickets.fold(0, (sum, item) => sum + item.totalPaidIdr);

  String _formatIdr(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'IDR ${buf.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final displayEmail = recipientEmail.trim().isNotEmpty
        ? recipientEmail.trim()
        : (PasslyApiService.instance.currentUser?.email ?? 'user@passly.id');

    return Scaffold(
      backgroundColor: _confirmDarkBrown,
      appBar: AppBar(
        backgroundColor: _confirmBarBrown,
        foregroundColor: _confirmWhite,
        automaticallyImplyLeading: false,
        title: const Text(
          'Passly • E-Ticket Confirmed',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _confirmBannerBrown,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _confirmBorderBrown),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.verified,
                      color: _confirmWhite,
                      size: 22,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pembayaran Berhasil & Tiket Terverifikasi',
                        style: TextStyle(
                          color: _confirmWhite,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'E-ticket beserta QR penukaran telah diverifikasi dan dikirim ke $displayEmail.',
                  style: const TextStyle(
                    color: _confirmWhiteSoft,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Metode: $paymentMethod',
                      style: const TextStyle(
                        color: _confirmWhiteMuted,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _formatIdr(_grandTotalIdr),
                      style: const TextStyle(
                        color: _confirmWhite,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'QR CODE TIKET ANDA',
            style: TextStyle(
              color: _confirmWhiteSoft,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...issuedTickets.map((t) => PasslyQrTicketCard(ticket: t)),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
            icon: const Icon(Icons.qr_code_2),
            label: const Text('Lihat Semua QR Tiket di Profile'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _confirmBrownBtn,
              foregroundColor: _confirmWhite,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomePage()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.home_outlined),
            label: const Text('Kembali ke Beranda'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _confirmWhite,
              side: const BorderSide(color: _confirmBorderBrown),
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}