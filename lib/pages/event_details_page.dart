import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';
import '../services/ticket/cinemabooking_page.dart';
import '../services/ticket/f1_ticketpage.dart';
import '../services/ticket/wimbldon_ticket.dart';
import 'cartpage.dart';

const _detailDarkBrown = Color(0xFF160E0A);
const _detailBarBrown = Color(0xFF241710);
const _detailCardBrown = Color(0xFF2E1E15);
const _detailFieldBrown = Color(0xFF1E130D);
const _detailBorderBrown = Color(0xFF52392B);
const _detailBrownAccent = Color(0xFF9C6644);
const _detailWhite = Color(0xFFFFFFFF);
const _detailWhiteSoft = Color(0xFFF5ECE3);
const _detailWhiteMuted = Color(0xFFCBB8A6);

class EventDetailsPage extends StatelessWidget {
  final PasslyEvent event;
  const EventDetailsPage({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    switch (event.subCategory) {
      case PasslySubCategory.formula1:
        return F1TicketPage(event: event);
      case PasslySubCategory.cinema:
        return CinemaBookingPage(event: event);
      case PasslySubCategory.wimbledonTennis:
        return WimbledonTicketPage(event: event);
      case PasslySubCategory.fifaWorldCup:
      case PasslySubCategory.concert2026:
        return _GenericTicketPage(event: event);
    }
  }
}

class _TicketChoiceItem {
  final String id;
  final String name;
  final String subtitle;
  final int priceIdr;
  final List<String> facilities;

  const _TicketChoiceItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.priceIdr,
    required this.facilities,
  });
}

class _GenericTicketPage extends StatefulWidget {
  final PasslyEvent event;
  const _GenericTicketPage({required this.event});

  @override
  State<_GenericTicketPage> createState() => _GenericTicketPageState();
}

class _GenericTicketPageState extends State<_GenericTicketPage> {
  final Map<String, int> _quantities = {};

  List<_TicketChoiceItem> get _choices {
    if (widget.event.subCategory == PasslySubCategory.fifaWorldCup) {
      return const [
        _TicketChoiceItem(
          id: 'fifa-cat1',
          name: 'Supporter Tier • Category 1–3',
          subtitle: 'Kursi stadion resmi sesuai zona pertandingan',
          priceIdr: 8500000,
          facilities: [
            'Kursi tribun sesuai kategori yang dipilih',
            'Akses masuk stadion hari pertandingan & fan zone',
          ],
        ),
        _TicketChoiceItem(
          id: 'fifa-hosp',
          name: 'Match Hospitality Lounge',
          subtitle: 'Kursi nyaman + lounge hospitality & canapés',
          priceIdr: 24500000,
          facilities: [
            'Kursi tribun nyaman + akses lounge hospitality',
            'Hidangan prasmanan/canapés & pilihan minuman',
            'Akses masuk lounge sebelum & sesudah laga',
          ],
        ),
        _TicketChoiceItem(
          id: 'fifa-vip-box',
          name: 'VIP Box / Private Suite',
          subtitle: 'Private suite tertutup, in-suite catering & host khusus',
          priceIdr: 68000000,
          facilities: [
            'Private box / suite tertutup dengan kursi balkon pribadi',
            'In-suite catering, minuman premium & host khusus',
            'Akses masuk prioritas & fasilitas area VIP',
          ],
        ),
      ];
    }
    return const [
      _TicketChoiceItem(
        id: 'conc-vip',
        name: 'VIP Package',
        subtitle: 'Akses prioritas, merch eksklusif & wristband',
        priceIdr: 8500000,
        facilities: [
          'Akses zona VIP / early entry sesuai jadwal konser',
          'Paket merchandise resmi & wristband konser',
        ],
      ),
      _TicketChoiceItem(
        id: 'conc-cat1',
        name: 'CAT 1',
        subtitle: 'Area depan/tengah dekat panggung utama',
        priceIdr: 4200000,
        facilities: [
          'Kursi/area CAT 1 dengan pandangan ke panggung utama',
          'Termasuk concert wristband resmi',
        ],
      ),
      _TicketChoiceItem(
        id: 'conc-cat2',
        name: 'CAT 2',
        subtitle: 'Tribun tengah dengan pandangan luas',
        priceIdr: 3400000,
        facilities: [
          'Kursi bernomor kategori CAT 2',
          'Termasuk concert wristband resmi',
        ],
      ),
      _TicketChoiceItem(
        id: 'conc-cat3',
        name: 'CAT 3',
        subtitle: 'Tribun atas dengan layar LED penuh',
        priceIdr: 2600000,
        facilities: [
          'Kursi bernomor kategori CAT 3',
          'Termasuk concert wristband resmi',
        ],
      ),
    ];
  }

  int _qtyOf(String id) => _quantities[id] ?? 0;

  void _changeQty(String id, int delta) {
    setState(() => _quantities[id] = (_qtyOf(id) + delta).clamp(0, 8));
  }

  int get _totalQty => _choices.fold(0, (s, c) => s + _qtyOf(c.id));
  int get _totalPrice =>
      _choices.fold(0, (s, c) => s + _qtyOf(c.id) * c.priceIdr);

  String _formatIdr(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'IDR $buf';
  }

  void _addAndOpenCart() {
    final ev = widget.event;
    for (final c in _choices) {
      final q = _qtyOf(c.id);
      if (q <= 0) continue;
      PasslyApiService.instance.addToCart(
        PasslyCartItem(
          id: '${ev.id}-${c.name}-${DateTime.now().microsecondsSinceEpoch}',
          eventId: ev.id,
          eventTitle: ev.title,
          categoryLabel: ev.mainCategory.label,
          subCategoryLabel: ev.subCategory.label,
          packageName: c.name,
          scheduleLabel: '${ev.dateLabel} • ${ev.venue}',
          unitPriceIdr: c.priceIdr,
          quantity: q,
          facilities: c.facilities,
        ),
      );
      _quantities[c.id] = 0;
    }
    setState(() {});
    Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage()))
        .then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final ev = widget.event;
    final cartCount = PasslyApiService.instance.totalCartCount;

    return Scaffold(
      backgroundColor: _detailDarkBrown,
      appBar: AppBar(
        backgroundColor: _detailBarBrown,
        foregroundColor: _detailWhite,
        title: Text(
          ev.subCategory.label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            ).then((_) => setState(() {})),
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _detailCardBrown,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _detailBorderBrown),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${ev.mainCategory.label.toUpperCase()} • ${ev.subCategory.label.toUpperCase()}',
                  style: const TextStyle(
                    color: _detailWhiteSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  ev.title,
                  style: const TextStyle(
                    color: _detailWhite,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ev.subtitle,
                  style: const TextStyle(
                    color: _detailWhiteSoft,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${ev.dateLabel} • ${ev.venue} (${ev.location})',
                  style: const TextStyle(
                    color: _detailWhiteMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'PILIH TIPE TIKET & FASILITAS',
            style: TextStyle(
              color: _detailWhiteSoft,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          ..._choices.map((item) {
            final qty = _qtyOf(item.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _detailCardBrown,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: qty > 0 ? _detailWhite : _detailBorderBrown,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      color: _detailWhite,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: const TextStyle(
                      color: _detailWhiteMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatIdr(item.priceIdr),
                    style: const TextStyle(
                      color: _detailWhite,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...item.facilities.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        '• $f',
                        style: const TextStyle(
                          color: _detailWhiteSoft,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed:
                            qty > 0 ? () => _changeQty(item.id, -1) : null,
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: _detailWhiteSoft,
                        ),
                      ),
                      Text(
                        '$qty',
                        style: const TextStyle(
                          color: _detailWhite,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _changeQty(item.id, 1),
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: _detailWhite,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: _detailBarBrown,
          border: Border(top: BorderSide(color: _detailBorderBrown)),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_totalQty tiket dipilih',
                    style: const TextStyle(
                      color: _detailWhiteMuted,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    _formatIdr(_totalPrice),
                    style: const TextStyle(
                      color: _detailWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: _totalQty == 0 ? null : _addAndOpenCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _detailBrownAccent,
                  foregroundColor: _detailWhite,
                  disabledBackgroundColor: _detailFieldBrown,
                  disabledForegroundColor: _detailWhiteMuted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                child: const Text(
                  'Masukkan ke Keranjang',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}