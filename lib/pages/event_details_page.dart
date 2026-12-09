import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';

class EventDetailPage extends StatefulWidget {
  final EventItem event;
  final PasslyStore store;

  const EventDetailPage({
    super.key,
    required this.event,
    required this.store,
  });

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  int _selectedTierIndex = 0;
  int _quantity = 1;
  String _selectedShowtime = '16:30';
  final List<String> _selectedSeats = [];
  final List<String> _bookedSeats = ['A2', 'A3', 'B4'];
  final List<String> _showtimes = ['13:30', '16:30', '19:15', '21:30'];

  bool get _isCinema => widget.event.subCategory == 'bioskop';
  bool get _isF1 => widget.event.subCategory == 'f1';

  List<TicketTier> get _f1Tiers {
    if (widget.event.tiers.isNotEmpty) return widget.event.tiers;
    return const [
      TicketTier(
        name: 'F1 Paddock Club™',
        description: '3-day (Friday to Sunday) Pass • Pit lane walk, hospitality lounge & gourmet dining',
        price: 112000000,
      ),
      TicketTier(
        name: 'Champions Club',
        description: '3-day (Friday to Sunday) Pass • Trackside suite & guided paddock access',
        price: 56000000,
      ),
      TicketTier(
        name: 'Grandstand',
        description: '3-day (Friday to Sunday) Pass • Reserved grandstand seat with big screen view',
        price: 12800000,
      ),
      TicketTier(
        name: 'General Admission',
        description: '3-day (Friday to Sunday) Pass • Access across circuit viewing areas',
        price: 4600000,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tiers = _isF1 ? _f1Tiers : widget.event.tiers;
    final safeIndex = _selectedTierIndex < tiers.length ? _selectedTierIndex : 0;
    final tier = tiers[safeIndex];
    final total = _isCinema ? tier.price * _selectedSeats.length : tier.price * _quantity;
    final canAdd = _isCinema ? _selectedSeats.isNotEmpty : _quantity > 0;

    return Scaffold(
      backgroundColor: const Color(0xFF120A22),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1238),
        foregroundColor: Colors.white,
        title: Text(
          widget.event.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 16),
              if (_isF1)
                _buildF1SelectTicketTypeSection(tiers, safeIndex, tier, total)
              else
                _buildStandardEventSection(tier, total),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _isF1
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E1238),
                  border: Border(top: BorderSide(color: Colors.white12)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isCinema
                                ? (_selectedSeats.isEmpty
                                    ? 'Pilih minimal 1 kursi'
                                    : 'Kursi: ${_selectedSeats.join(", ")} ($_selectedShowtime)')
                                : '${tier.name} x$_quantity',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          Text(
                            ApiService.formatRupiah(total),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purpleAccent,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: canAdd ? () => _addTicketToCart(tier, total) : null,
                      icon: const Icon(Icons.add_shopping_cart, size: 18),
                      label: const Text('Tambah ke Cart', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildF1SelectTicketTypeSection(
    List<TicketTier> tiers,
    int safeIndex,
    TicketTier tier,
    int total,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF191624),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF231F30),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.confirmation_number_outlined, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'SELECT TICKET TYPE',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: List.generate(tiers.length, (index) {
                    final item = tiers[index];
                    final isSelected = index == safeIndex;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedTierIndex = index;
                        _quantity = 1;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                        decoration: BoxDecoration(
                          color: const Color(0xFF14111E),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFD9E64E) : Colors.white24,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          item.name.toUpperCase(),
                          style: TextStyle(
                            color: isSelected ? const Color(0xFFD9E64E) : Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 18),
                const Divider(color: Colors.white12),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF211D2D),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '3-day (Friday to Sunday)\nPass',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                tier.name,
                                style: const TextStyle(
                                  color: Color(0xFFD9E64E),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tier.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white60, fontSize: 11),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                ApiService.formatRupiah(tier.price),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 110,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: CustomPaint(painter: _DashedVerticalPainter()),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _circleQtyBtn(
                              icon: Icons.remove,
                              onTap: _quantity > 1 ? () => setState(() => _quantity--) : null,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                '$_quantity',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            _circleQtyBtn(
                              icon: Icons.add,
                              onTap: _quantity < 8 ? () => setState(() => _quantity++) : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF3F3F5),
                      foregroundColor: const Color(0xFF14111E),
                      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    ),
                    onPressed: () => _addTicketToCart(tier, total),
                    child: Text(
                      '${ApiService.formatRupiah(total)} — GET IT',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Official Hospitality & Experience Pass',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleQtyBtn({required IconData icon, VoidCallback? onTap}) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: enabled ? Colors.white54 : Colors.white24),
        ),
        child: Icon(icon, size: 18, color: enabled ? Colors.white : Colors.white30),
      ),
    );
  }

  Widget _buildStandardEventSection(TicketTier tier, int total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCategoryInfoBanner(),
        const SizedBox(height: 16),
        const Text(
          'Pilih Kategori / Paket Tiket',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 10),
        ...List.generate(widget.event.tiers.length, (i) {
          final t = widget.event.tiers[i];
          final selected = _selectedTierIndex == i;
          return GestureDetector(
            onTap: () => setState(() => _selectedTierIndex = i),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF331D63) : const Color(0xFF1E1238),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? Colors.purpleAccent : Colors.white12,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text(t.description, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    ApiService.formatRupiah(t.price),
                    style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          );
        }),
        if (_isCinema) ...[
          const SizedBox(height: 12),
          const Text('Pilih Jam Tayang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _showtimes.map((time) {
              final active = _selectedShowtime == time;
              return ChoiceChip(
                label: Text(time),
                selected: active,
                selectedColor: Colors.purpleAccent,
                backgroundColor: const Color(0xFF1E1238),
                labelStyle: TextStyle(color: active ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                onSelected: (_) => setState(() => _selectedShowtime = time),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.purpleAccent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'SCREEN AREA (LAYAR BIOSKOP)',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.5),
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              children: ['A', 'B', 'C'].map((row) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(6, (idx) {
                      final seat = '$row${idx + 1}';
                      final booked = _bookedSeats.contains(seat);
                      final picked = _selectedSeats.contains(seat);
                      return GestureDetector(
                        onTap: booked
                            ? null
                            : () {
                                setState(() {
                                  picked ? _selectedSeats.remove(seat) : _selectedSeats.add(seat);
                                });
                              },
                        child: Container(
                          margin: EdgeInsets.only(right: idx == 2 ? 16 : 6),
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: booked ? Colors.grey.shade800 : (picked ? Colors.purpleAccent : const Color(0xFF2A1952)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            seat,
                            style: TextStyle(
                              color: booked ? Colors.white38 : (picked ? Colors.black : Colors.white),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }).toList(),
            ),
          ),
        ] else ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFF1E1238), borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Jumlah Tiket', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.purpleAccent),
                      onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                    ),
                    Text('$_quantity', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Colors.purpleAccent),
                      onPressed: _quantity < 8 ? () => setState(() => _quantity++) : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _addTicketToCart(TicketTier tier, int total) {
    widget.store.cart.add(
      CartItem(
        event: widget.event,
        selectedTier: tier.name,
        selectedSeats: _isCinema ? List.from(_selectedSeats) : [],
        quantity: _isCinema ? _selectedSeats.length : _quantity,
        totalPrice: total,
        showtime: _isCinema ? _selectedShowtime : null,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${widget.event.title} (${tier.name}) ditambahkan ke Cart!')),
    );
    Navigator.pop(context);
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1238),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              widget.event.posterPath,
              width: 96,
              height: 136,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 96,
                height: 136,
                color: const Color(0xFF2B1B52),
                child: const Icon(Icons.confirmation_number, color: Colors.white54),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.event.category.toUpperCase()} • ${widget.event.subCategory.toUpperCase()}',
                  style: const TextStyle(color: Colors.purpleAccent, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.event.title,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('📍 ${widget.event.location}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                Text('🗓️ ${widget.event.date}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                if (widget.event.duration != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '⏱️ ${widget.event.duration}  •  Rating ${widget.event.rating ?? "13+"}',
                    style: const TextStyle(color: Colors.amberAccent, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryInfoBanner() {
    if (widget.event.subCategory == 'tennis') {
      return _infoBox(
        Icons.sports_tennis,
        Colors.greenAccent,
        'The Championships, Wimbledon — Pilih Grounds Pass, No.1 Court, atau Centre Court Debenture.',
      );
    }
    if (widget.event.subCategory == 'bioskop') {
      return _infoBox(
        Icons.movie_filter,
        Colors.purpleAccent,
        'Bioskop — Pilih kelas studio, jam tayang, lalu ketuk kursi di bawah layar.',
      );
    }
    return _infoBox(
      Icons.confirmation_number,
      Colors.purpleAccent,
      'Pilih kategori tiket dan jumlah tiket untuk melanjutkan ke keranjang.',
    );
  }

  Widget _infoBox(IconData icon, Color color, String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12))),
        ],
      ),
    );
  }
}

class _DashedVerticalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white30
      ..strokeWidth = 1.2;
    const dashHeight = 5.0;
    const dashSpace = 4.0;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(0, y + dashHeight), paint);
      y += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
