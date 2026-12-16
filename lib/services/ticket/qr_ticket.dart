import 'package:flutter/material.dart';
import '../../models/passly_models.dart';

enum PasslyQrTheme {
  wimbledonTennis,
  formula1,
  fifaFootball,
  entertainment,
}

const _cardBg = Color(0xFF2B1C14);
const _surfaceBrown = Color(0xFF3A261B);
const _borderBrown = Color(0xFF52392B);
const _accentBrown = Color(0xFF7F5539);
const _white = Color(0xFFFFFFFF);
const _whiteSoft = Color(0xFFF5ECE3);
const _whiteMuted = Color(0xFFCBB8A6);
const _qrDark = Color(0xFF241710);

class PasslyQrTicketCard extends StatelessWidget {
  final PasslyIssuedTicket ticket;

  const PasslyQrTicketCard({
    super.key,
    required this.ticket,
  });

  PasslyQrTheme get _theme {
    final text =
        '${ticket.eventTitle} ${ticket.categoryLabel} ${ticket.subCategoryLabel} ${ticket.packageName}'
            .toLowerCase();

    if (text.contains('wimbledon') ||
        text.contains('tennis') ||
        text.contains('tenis') ||
        text.contains('royal box') ||
        text.contains('centre court') ||
        text.contains('grounds pass') ||
        text.contains('debenture')) {
      return PasslyQrTheme.wimbledonTennis;
    }

    if (text.contains('f1') ||
        text.contains('formula') ||
        text.contains('silverstone') ||
        text.contains('monza') ||
        text.contains('singapore') ||
        text.contains('grand prix') ||
        text.contains('paddock club')) {
      return PasslyQrTheme.formula1;
    }

    if (text.contains('fifa') ||
        text.contains('world cup') ||
        text.contains('sepak bola') ||
        text.contains('football') ||
        text.contains('vip box')) {
      return PasslyQrTheme.fifaFootball;
    }

    return PasslyQrTheme.entertainment;
  }

  List<Color> get _borderColors {
    switch (_theme) {
      case PasslyQrTheme.wimbledonTennis:
        return const [Color(0xFF00703C), Color(0xFF542E91)];
      case PasslyQrTheme.formula1:
        return const [Color(0xFFE10600), Color(0xFFB91C1C)];
      case PasslyQrTheme.fifaFootball:
        return const [Color(0xFF1D4ED8), Color(0xFF0284C7)];
      case PasslyQrTheme.entertainment:
        return const [Color(0xFF7C3AED), Color(0xFFEC4899)];
    }
  }

  String get _badgeText {
    switch (_theme) {
      case PasslyQrTheme.wimbledonTennis:
        return 'TENNIS • WIMBLEDON QR PASS';
      case PasslyQrTheme.formula1:
        return 'FORMULA 1® • RACE QR PASS';
      case PasslyQrTheme.fifaFootball:
        return 'FIFA WORLD CUP • MATCH QR PASS';
      case PasslyQrTheme.entertainment:
        return 'ENTERTAINMENT • E-TICKET QR';
    }
  }

  List<String> get _resolvedPerks {
    if (ticket.facilities.isNotEmpty) {
      return ticket.facilities;
    }
    return const [
      'Akses masuk event sesuai jadwal & kategori tiket 2026',
      'Tunjukkan QR code di pintu masuk untuk verifikasi & penukaran',
    ];
  }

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
    final colors = _borderColors;
    final perks = _resolvedPerks;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.first.withValues(alpha: 0.7),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _badgeText,
                  style: const TextStyle(
                    color: _white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'x${ticket.quantity} PASS',
                  style: const TextStyle(
                    color: _white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Column(
              children: [
                Text(
                  ticket.eventTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ticket.packageName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _whiteSoft,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${ticket.scheduleLabel} • ${_formatIdr(ticket.totalPaidIdr)}',
                  style: const TextStyle(color: _whiteMuted, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: colors,
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _white,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: CustomPaint(
                      size: const Size(156, 156),
                      painter: _DeterministicQrPainter(
                        seedText:
                            '${ticket.bookingCode}|${ticket.eventTitle}|${ticket.packageName}|${ticket.recipientEmail}',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'QR CODE: ${ticket.bookingCode}',
                  style: const TextStyle(
                    color: _white,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Terverifikasi & dikirim ke ${ticket.recipientEmail}',
                  style: const TextStyle(
                    color: _whiteSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _surfaceBrown,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _borderBrown),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FASILITAS TIKET',
                        style: TextStyle(
                          color: _accentBrown,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...perks.map(
                        (perk) => Text(
                          '• $perk',
                          style: const TextStyle(
                            color: _whiteSoft,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeterministicQrPainter extends CustomPainter {
  final String seedText;
  const _DeterministicQrPainter({required this.seedText});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = _qrDark;
    const grid = 21;
    final cell = size.width / grid;

    void drawFinder(int startX, int startY) {
      canvas.drawRect(
        Rect.fromLTWH(startX * cell, startY * cell, 7 * cell, 7 * cell),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH(
            (startX + 1) * cell, (startY + 1) * cell, 5 * cell, 5 * cell),
        Paint()..color = _white,
      );
      canvas.drawRect(
        Rect.fromLTWH(
            (startX + 2) * cell, (startY + 2) * cell, 3 * cell, 3 * cell),
        paint,
      );
    }

    drawFinder(0, 0);
    drawFinder(grid - 7, 0);
    drawFinder(0, grid - 7);

    int hash =
        seedText.codeUnits.fold(17, (acc, c) => (acc * 31 + c) & 0x7fffffff);

    for (int y = 0; y < grid; y++) {
      for (int x = 0; x < grid; x++) {
        final inTopLeft = x < 8 && y < 8;
        final inTopRight = x >= grid - 8 && y < 8;
        final inBottomLeft = x < 8 && y >= grid - 8;
        if (inTopLeft || inTopRight || inBottomLeft) continue;

        hash = (hash * 1103515245 + 12345) & 0x7fffffff;
        if ((hash >> 16) % 2 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell * 0.92, cell * 0.92),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DeterministicQrPainter oldDelegate) =>
      oldDelegate.seedText != seedText;
}