import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/ticket/qr_ticket.dart';
import 'homepage.dart';
import 'loginpage.dart';

const _profileDarkBrown = Color(0xFF160E0A);
const _profileBarBrown = Color(0xFF241710);
const _profileCardBrown = Color(0xFF2E1E15);
const _profileBorderBrown = Color(0xFF52392B);
const _profileBrownBtn = Color(0xFF9C6644);
const _profileWhite = Color(0xFFFFFFFF);
const _profileWhiteSoft = Color(0xFFF5ECE3);
const _profileWhiteMuted = Color(0xFFCBB8A6);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    _refreshTickets();
  }

  Future<void> _refreshTickets() async {
    await PasslyApiService.instance.fetchUserTickets();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final api = PasslyApiService.instance;
    final user = api.currentUser;
    final tickets = api.issuedTickets;

    final displayName = user?.name.isNotEmpty == true
        ? user!.name
        : (user?.username.isNotEmpty == true ? user!.username : 'Passly Guest');
    final displayEmail =
        user?.email.isNotEmpty == true ? user!.email : 'user@passly.id';
    final isVerified = user?.isEmailVerified ?? tickets.isNotEmpty;

    return Scaffold(
      backgroundColor: _profileDarkBrown,
      appBar: AppBar(
        backgroundColor: _profileBarBrown,
        foregroundColor: _profileWhite,
        title: const Text(
          'Passly • Profile & QR Tickets',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            onPressed: _refreshTickets,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh QR Tickets',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _profileCardBrown,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _profileBorderBrown),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: _profileBrownBtn,
                  child: Text(
                    displayName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: _profileWhite,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          color: _profileWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayEmail,
                        style: const TextStyle(
                          color: _profileWhiteSoft,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            isVerified
                                ? Icons.verified_user
                                : Icons.mail_outline,
                            size: 14,
                            color: isVerified
                                ? _profileWhite
                                : _profileWhiteMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isVerified
                                ? 'Email Terverifikasi'
                                : 'Belum Verifikasi Email',
                            style: TextStyle(
                              color: isVerified
                                  ? _profileWhite
                                  : _profileWhiteMuted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TIKET & QR CODE SAYA',
                style: TextStyle(
                  color: _profileWhiteSoft,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${tickets.length} tiket',
                style: const TextStyle(
                  color: _profileWhiteMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (tickets.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _profileCardBrown,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _profileBorderBrown),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.qr_code_scanner,
                    color: _profileWhiteMuted,
                    size: 40,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Belum ada tiket QR yang diterbitkan.',
                    style: TextStyle(
                      color: _profileWhiteSoft,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const HomePage()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _profileBrownBtn,
                      foregroundColor: _profileWhite,
                    ),
                    child: const Text('Cari Event Tiket'),
                  ),
                ],
              ),
            )
          else
            ...tickets.map((t) => PasslyQrTicketCard(ticket: t)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              api.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Keluar / Ganti Akun'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _profileWhite,
              side: const BorderSide(color: _profileBorderBrown),
              padding: const EdgeInsets.symmetric(vertical: 12),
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