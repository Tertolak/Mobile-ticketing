import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/passly_models.dart';
import '../api_service.dart';
import '../../pages/cartpage.dart';

String _idr(int amount) {
  final s = amount.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'IDR $buf';
}

const _bg = Color(0xFF160E09);
const _appBarBg = Color(0xFF1E130D);
const _panel = Color(0xFF281A12);
const _cardBg = Color(0xFF362318);
const _borderBrown = Color(0xFF543726);
const _brownAccent = Color(0xFF7F5539);
const _brownWarm = Color(0xFF9C6644);
const _brownDeep = Color(0xFF4A2F20);
const _white = Color(0xFFFFFFFF);
const _whiteSoft = Color(0xFFF5ECE3);
const _whiteMuted = Color(0xFFCBB8A6);

class _CourtItem {
  final String id;
  final String name;
  final String tagline;
  final double priceFactor;
  final bool isGrounds;
  const _CourtItem(
    this.id,
    this.name,
    this.tagline,
    this.priceFactor, {
    this.isGrounds = false,
  });
}

const List<_CourtItem> _courts = [
  _CourtItem('centre', 'Centre Court', 'Showpiece roof court & Royal Box VIP', 1.0),
  _CourtItem('no1', 'No.1 Court', 'Second largest championship court', 0.82),
  _CourtItem(
    'grounds',
    'Grounds Pass',
    'Area luar, outside courts & The Hill',
    1.0,
    isGrounds: true,
  ),
];

class _SeatBlock {
  final String code;
  final String hall;
  final int level;
  final int basePrice;
  final int rows;
  final int cols;
  final bool accessible;
  final bool royal;

  const _SeatBlock(
    this.code,
    this.hall,
    this.level,
    this.basePrice, {
    this.rows = 7,
    this.cols = 10,
    this.accessible = false,
    this.royal = false,
  });
}

const List<_SeatBlock> _centreSeatBlocks = [
  _SeatBlock('104', 'NORTH WEST HALL', 1, 34000000),
  _SeatBlock('105', 'NORTH WEST HALL', 1, 34000000),
  _SeatBlock('106', 'NORTH WEST HALL', 1, 34000000),
  _SeatBlock('204', 'NORTH WEST HALL', 2, 26500000),
  _SeatBlock('205', 'NORTH WEST HALL', 2, 26500000),
  _SeatBlock('206', 'NORTH WEST HALL', 2, 26500000),
  _SeatBlock('306', 'NORTH WEST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('307', 'NORTH WEST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('308', 'NORTH WEST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('309', 'NORTH WEST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('107', 'NORTH EAST HALL', 1, 34000000),
  _SeatBlock('108', 'NORTH EAST HALL', 1, 35500000),
  _SeatBlock('109', 'NORTH EAST HALL', 1, 34000000, accessible: true),
  _SeatBlock('110', 'NORTH EAST HALL', 1, 35500000),
  _SeatBlock('111', 'NORTH EAST HALL', 1, 34000000),
  _SeatBlock('112', 'NORTH EAST HALL', 1, 34000000),
  _SeatBlock('113', 'NORTH EAST HALL', 1, 34000000),
  _SeatBlock('207', 'NORTH EAST HALL', 2, 27500000),
  _SeatBlock('208', 'NORTH EAST HALL', 2, 27500000),
  _SeatBlock('209', 'NORTH EAST HALL', 2, 27500000, accessible: true),
  _SeatBlock('310', 'NORTH EAST HALL', 3, 19000000, rows: 8, cols: 12),
  _SeatBlock('311', 'NORTH EAST HALL', 3, 19000000, rows: 8, cols: 12),
  _SeatBlock('312', 'NORTH EAST HALL', 3, 19000000, rows: 8, cols: 12),
  _SeatBlock('313', 'NORTH EAST HALL', 3, 19000000, rows: 8, cols: 12),
  _SeatBlock('314', 'NORTH EAST HALL', 3, 19000000, rows: 8, cols: 12),
  _SeatBlock('114', 'SOUTH EAST HALL', 1, 34000000),
  _SeatBlock('115', 'SOUTH EAST HALL', 1, 34000000),
  _SeatBlock('210', 'SOUTH EAST HALL', 2, 26500000),
  _SeatBlock('211', 'SOUTH EAST HALL', 2, 26500000),
  _SeatBlock('212', 'SOUTH EAST HALL', 2, 26500000),
  _SeatBlock('315', 'SOUTH EAST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('316', 'SOUTH EAST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('317', 'SOUTH EAST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('318', 'SOUTH EAST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('101', 'SOUTH WEST HALL', 1, 34000000, accessible: true),
  _SeatBlock('102', 'SOUTH WEST HALL', 1, 34000000),
  _SeatBlock('103', 'SOUTH WEST HALL', 1, 34000000),
  _SeatBlock(
    'ROYAL',
    'SOUTH WEST HALL',
    1,
    145000000,
    rows: 4,
    cols: 8,
    royal: true,
  ),
  _SeatBlock('201', 'SOUTH WEST HALL', 2, 26500000),
  _SeatBlock('202', 'SOUTH WEST HALL', 2, 26500000),
  _SeatBlock('203', 'SOUTH WEST HALL', 2, 26500000),
  _SeatBlock('301', 'SOUTH WEST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('302', 'SOUTH WEST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('303', 'SOUTH WEST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('304', 'SOUTH WEST HALL', 3, 18500000, rows: 8, cols: 12),
  _SeatBlock('305', 'SOUTH WEST HALL', 3, 18500000, rows: 8, cols: 12),
];

const List<_SeatBlock> _no1SeatBlocks = [
  _SeatBlock('28', 'NORTH WEST HALL', 2, 24000000),
  _SeatBlock('30', 'NORTH WEST HALL', 2, 24000000, accessible: true),
  _SeatBlock('32', 'NORTH WEST HALL', 2, 24000000),
  _SeatBlock('34', 'NORTH WEST HALL', 2, 24000000),
  _SeatBlock('36', 'NORTH WEST HALL', 2, 24000000),
  _SeatBlock('33', 'NORTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('35', 'NORTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('37', 'NORTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('39', 'NORTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('41', 'NORTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('43', 'NORTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('2', 'NORTH EAST HALL', 2, 25000000),
  _SeatBlock('4', 'NORTH EAST HALL', 2, 25000000),
  _SeatBlock('6', 'NORTH EAST HALL', 2, 25000000),
  _SeatBlock('8', 'NORTH EAST HALL', 2, 25000000, accessible: true),
  _SeatBlock('10', 'NORTH EAST HALL', 2, 25000000),
  _SeatBlock('1', 'NORTH EAST HALL', 3, 17000000, rows: 8, cols: 12),
  _SeatBlock('3', 'NORTH EAST HALL', 3, 17000000, rows: 8, cols: 12),
  _SeatBlock('5', 'NORTH EAST HALL', 3, 17000000, rows: 8, cols: 12),
  _SeatBlock('7', 'NORTH EAST HALL', 3, 17000000, rows: 8, cols: 12),
  _SeatBlock('9', 'NORTH EAST HALL', 3, 17000000, rows: 8, cols: 12),
  _SeatBlock('11', 'NORTH EAST HALL', 3, 17000000, rows: 8, cols: 12),
  _SeatBlock('10', 'SOUTH EAST HALL', 2, 24000000),
  _SeatBlock('12', 'SOUTH EAST HALL', 2, 24000000, accessible: true),
  _SeatBlock('14', 'SOUTH EAST HALL', 2, 24000000),
  _SeatBlock('16', 'SOUTH EAST HALL', 2, 24000000),
  _SeatBlock('18', 'SOUTH EAST HALL', 2, 24000000),
  _SeatBlock('11', 'SOUTH EAST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('13', 'SOUTH EAST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('15', 'SOUTH EAST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('17', 'SOUTH EAST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('19', 'SOUTH EAST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('21', 'SOUTH EAST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('20', 'SOUTH WEST HALL', 2, 24000000),
  _SeatBlock('22', 'SOUTH WEST HALL', 2, 24000000),
  _SeatBlock('24', 'SOUTH WEST HALL', 2, 24000000),
  _SeatBlock('26', 'SOUTH WEST HALL', 2, 24000000, accessible: true),
  _SeatBlock('28', 'SOUTH WEST HALL', 2, 24000000),
  _SeatBlock('23', 'SOUTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('25', 'SOUTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('27', 'SOUTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('29', 'SOUTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('31', 'SOUTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
  _SeatBlock('33', 'SOUTH WEST HALL', 3, 16500000, rows: 8, cols: 12),
];

const List<String> _halls = [
  'NORTH WEST HALL',
  'NORTH EAST HALL',
  'SOUTH EAST HALL',
  'SOUTH WEST HALL',
];

class _MatchDay {
  final String label;
  final double multiplier;
  const _MatchDay(this.label, this.multiplier);
}

const List<_MatchDay> _matchDays = [
  _MatchDay('Mon 28 Jun • Day 1', 1.0),
  _MatchDay('Tue 29 Jun • Day 2', 1.0),
  _MatchDay('Wed 30 Jun • Day 3', 1.0),
  _MatchDay('Thu 1 Jul • Day 4', 1.0),
  _MatchDay('Fri 2 Jul • Day 5', 1.1),
  _MatchDay('Sat 3 Jul • Day 6', 1.2),
  _MatchDay('Sun 4 Jul • Day 7', 1.2),
  _MatchDay('Mon 5 Jul • Day 8', 1.5),
  _MatchDay('Tue 6 Jul • Quarter-finals', 1.7),
  _MatchDay('Wed 7 Jul • Quarter-finals', 1.7),
  _MatchDay('Thu 8 Jul • Semi-finals (Ladies)', 2.0),
  _MatchDay('Fri 9 Jul • Semi-finals (Gentlemen)', 2.0),
  _MatchDay('Sat 10 Jul • Ladies’ Final', 2.4),
  _MatchDay('Sun 11 Jul • Gentlemen’s Final', 2.8),
];

class _MapHitZone {
  final String code;
  final Path path;
  const _MapHitZone({required this.code, required this.path});
}

class WimbledonTicketPage extends StatefulWidget {
  final PasslyEvent event;
  const WimbledonTicketPage({super.key, required this.event});

  @override
  State<WimbledonTicketPage> createState() => _WimbledonTicketPageState();
}

class _WimbledonTicketPageState extends State<WimbledonTicketPage> {
  int _courtIdx = 0;
  int _dayIdx = 0;
  String _selectedHall = 'NORTH EAST HALL';
  int _selectedLevel = 1;
  int _groundsQty = 0;

  final Map<String, Set<String>> _picked = {};
  final List<_MapHitZone> _mapZones = [];
  static const int _maxSeats = 4;

  _CourtItem get _court => _courts[_courtIdx];
  _MatchDay get _day => _matchDays[_dayIdx];
  bool get _groundsMode => _court.isGrounds;
  bool get _isNo1Court => _court.id == 'no1';

  List<_SeatBlock> get _activeCourtBlocks =>
      _isNo1Court ? _no1SeatBlocks : _centreSeatBlocks;

  List<int> get _availableLevels => _isNo1Court ? const [2, 3] : const [1, 2, 3];

  int get _groundsPrice =>
      (6200000 * (_day.multiplier > 1.5 ? 1.4 : 1.0)).round();

  String _gKey(_SeatBlock g) =>
      '${_court.id}|$_dayIdx|${g.hall}|${g.level}|${g.code}';

  int _priceOf(_SeatBlock g) {
    final factor = _isNo1Court ? 1.0 : _court.priceFactor;
    return (g.basePrice * factor * _day.multiplier).round();
  }

  List<_SeatBlock> get _currentSeatBlocks {
    return _activeCourtBlocks
        .where((g) => g.hall == _selectedHall && g.level == _selectedLevel)
        .toList();
  }

  String _seatRangeLabel(String hall, int level) {
    final codes = _activeCourtBlocks
        .where((g) => g.hall == hall && g.level == level && !g.royal)
        .map((g) => g.code)
        .toList();
    if (codes.isEmpty) return 'Seat Number';
    if (codes.length == 1) return codes.first;
    return '${codes.first}–${codes.last}';
  }

  int get _seatPickedCount => _picked.values.fold(0, (a, s) => a + s.length);

  int get _seatTotalPrice {
    var total = 0;
    for (final g in _activeCourtBlocks) {
      final s = _picked[_gKey(g)];
      if (s != null && s.isNotEmpty) {
        total += s.length * _priceOf(g);
      }
    }
    return total;
  }

  int get _totalQty => _groundsMode ? _groundsQty : _seatPickedCount;
  int get _totalPrice =>
      _groundsMode ? _groundsQty * _groundsPrice : _seatTotalPrice;

  Set<String> _soldFor(_SeatBlock g) {
    var seed = 19 + _dayIdx * 97 + g.level * 31 + _courtIdx * 13;
    for (final c in g.code.codeUnits) {
      seed = (seed * 31 + c) & 0x7fffffff;
    }
    final rnd = Random(seed);
    final sold = <String>{};
    final rate = g.royal
        ? 0.12
        : (0.18 + (_day.multiplier - 1.0) * 0.16).clamp(0.18, 0.55);
    for (int r = 0; r < g.rows; r++) {
      for (int c = 1; c <= g.cols; c++) {
        if (rnd.nextDouble() < rate) {
          sold.add('${String.fromCharCode(65 + r)}$c');
        }
      }
    }
    return sold;
  }

  Future<void> _openSeatSheet(_SeatBlock g) async {
    setState(() {
      _selectedHall = g.hall;
      _selectedLevel = g.level;
    });

    final sold = _soldFor(g);
    final key = _gKey(g);
    final current = {...(_picked[key] ?? <String>{})};

    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        final sel = {...current};
        return StatefulBuilder(
          builder: (ctx, setM) {
            final others = _seatPickedCount - current.length;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_court.name} • ${g.hall} • Level ${g.level}',
                      style: const TextStyle(
                        color: _whiteSoft,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      g.royal ? 'Royal Box VIP' : 'Seat Number ${g.code}',
                      style: const TextStyle(
                        color: _white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${_idr(_priceOf(g))} / kursi • ${_day.label}',
                      style: const TextStyle(
                        color: _whiteSoft,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (g.royal) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _white),
                        ),
                        child: const Text(
                          'VIP Lounge, hidangan hospitality & akses masuk prioritas ke area Royal Box.',
                          style: TextStyle(
                            color: _white,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                    if (g.accessible) ...[
                      const SizedBox(height: 4),
                      const Text(
                        'Termasuk akses kursi ramah disabilitas (Accessible viewing)',
                        style: TextStyle(color: _whiteMuted, fontSize: 11.5),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _brownAccent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _borderBrown),
                      ),
                      child: Text(
                        'MENGHADAP ${_court.name.toUpperCase()}',
                        style: const TextStyle(
                          color: _white,
                          fontSize: 10,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Column(
                        children: List.generate(g.rows, (r) {
                          final letter = String.fromCharCode(65 + r);
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 20,
                                child: Text(
                                  letter,
                                  style: const TextStyle(
                                    color: _whiteMuted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              ...List.generate(g.cols, (i) {
                                final num = i + 1;
                                final seatId = '$letter$num';
                                final isSold = sold.contains(seatId);
                                final isSel = sel.contains(seatId);
                                return GestureDetector(
                                  onTap: isSold
                                      ? null
                                      : () {
                                          setM(() {
                                            if (isSel) {
                                              sel.remove(seatId);
                                            } else if (others + sel.length >=
                                                _maxSeats) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Maksimal 4 kursi per transaksi.',
                                                    style:
                                                        TextStyle(color: _white),
                                                  ),
                                                  backgroundColor: _brownAccent,
                                                ),
                                              );
                                            } else {
                                              sel.add(seatId);
                                            }
                                          });
                                        },
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    margin: const EdgeInsets.all(2),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSold
                                          ? _bg
                                          : isSel
                                              ? _brownWarm
                                              : _cardBg,
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        color: isSel
                                            ? _white
                                            : isSold
                                                ? _borderBrown.withValues(
                                                    alpha: 0.35)
                                                : _borderBrown,
                                      ),
                                    ),
                                    child: isSold
                                        ? const Icon(
                                            Icons.close,
                                            size: 11,
                                            color: _whiteMuted,
                                          )
                                        : Text(
                                            '$num',
                                            style: const TextStyle(
                                              color: _white,
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                );
                              }),
                            ],
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, <String>{}),
                          child: const Text(
                            'Kosongkan',
                            style: TextStyle(color: _whiteSoft),
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, sel),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _brownAccent,
                            foregroundColor: _white,
                          ),
                          child: Text('Simpan (${sel.length} kursi)'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        if (result.isEmpty) {
          _picked.remove(key);
        } else {
          _picked[key] = result;
        }
      });
    }
  }

  void _handleMapTap(Offset localPos) {
    for (final z in _mapZones.reversed) {
      if (z.path.contains(localPos)) {
        final match = _activeCourtBlocks.where((b) => b.code == z.code).toList();
        if (match.isNotEmpty) {
          _openSeatSheet(match.first);
        }
        return;
      }
    }
  }

  void _addToCart() {
    final ev = widget.event;
    final api = PasslyApiService.instance;

    if (_groundsMode) {
      api.addToCart(
        PasslyCartItem(
          id: '${ev.id}-grounds-${DateTime.now().microsecondsSinceEpoch}',
          eventId: ev.id,
          eventTitle: ev.title,
          categoryLabel: ev.mainCategory.label,
          subCategoryLabel: ev.subCategory.label,
          packageName: 'Grounds Pass • Wimbledon',
          scheduleLabel: _day.label,
          unitPriceIdr: _groundsPrice,
          quantity: _groundsQty,
          facilities: const [
            'Akses area Grounds, outside courts, The Hill & big screen',
            'Akses kios makanan/minuman & toko resmi Wimbledon',
          ],
        ),
      );
      setState(() => _groundsQty = 0);
    } else {
      for (final g in _activeCourtBlocks) {
        final s = _picked[_gKey(g)];
        if (s == null || s.isEmpty) continue;
        final seats = s.toList()
          ..sort((a, b) {
            final r = a.codeUnitAt(0).compareTo(b.codeUnitAt(0));
            return r != 0
                ? r
                : int.parse(a.substring(1)).compareTo(int.parse(b.substring(1)));
          });
        api.addToCart(
          PasslyCartItem(
            id: '${ev.id}-${_court.id}-${g.code}-${DateTime.now().microsecondsSinceEpoch}',
            eventId: ev.id,
            eventTitle: ev.title,
            categoryLabel: ev.mainCategory.label,
            subCategoryLabel: ev.subCategory.label,
            packageName: g.royal
                ? '${_court.name} • Royal Box VIP • Seat ${seats.join(", ")}'
                : '${_court.name} • ${g.hall} • Level ${g.level} • Seat Number ${g.code} (${seats.join(", ")})',
            scheduleLabel: _day.label,
            unitPriceIdr: _priceOf(g),
            quantity: seats.length,
            facilities: [
              g.royal
                  ? '${_court.name} — Royal Box VIP Lounge & hospitality'
                  : '${_court.name} — ${g.hall}, Level ${g.level}, Seat Number ${g.code}',
              'Kursi: ${seats.join(", ")}',
              if (g.royal) 'Royal Box hospitality & layanan tamu khusus',
              if (g.accessible) 'Accessible viewing seat block',
            ],
          ),
        );
      }
      setState(() => _picked.clear());
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartPage()),
    );
  }

  Widget _buildCourtVisualPreview() {
    final pickedCodes = <String>{};
    for (final g in _activeCourtBlocks) {
      final s = _picked[_gKey(g)];
      if (s != null && s.isNotEmpty) {
        pickedCodes.add(g.code);
      }
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderBrown),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'DENAH LAPANGAN & SEAT PLAN',
                style: TextStyle(
                  color: _white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                _court.name,
                style: const TextStyle(
                  color: _whiteSoft,
                  fontWeight: FontWeight.bold,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _isNo1Court
                ? 'Denah No.1 Court (Level 2 & Level 3 • Seat 1–43). Klik langsung nomor seat untuk pilih kursi.'
                : 'Denah Centre Court (Level 1–3 & Level 5 • Royal Box). Klik langsung nomor seat untuk pilih kursi.',
            style: const TextStyle(color: _whiteMuted, fontSize: 10.5),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: _white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _borderBrown),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth.clamp(280.0, 520.0);
                final h = w * 0.9;
                return Center(
                  child: GestureDetector(
                    onTapDown: (details) => _handleMapTap(details.localPosition),
                    child: SizedBox(
                      width: w,
                      height: h,
                      child: CustomPaint(
                        painter: _isNo1Court
                            ? _No1CourtPainter(
                                selectedHall: _selectedHall,
                                selectedLevel: _selectedLevel,
                                pickedCodes: pickedCodes,
                                onZonesBuilt: (zones) {
                                  _mapZones
                                    ..clear()
                                    ..addAll(zones);
                                },
                              )
                            : _CentreCourtPainter(
                                selectedHall: _selectedHall,
                                selectedLevel: _selectedLevel,
                                pickedCodes: pickedCodes,
                                onZonesBuilt: (zones) {
                                  _mapZones
                                    ..clear()
                                    ..addAll(zones);
                                },
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ev = widget.event;
    final cartCount = PasslyApiService.instance.totalCartCount;
    final seatBlocks = _currentSeatBlocks;
    final levels = _availableLevels;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _appBarBg,
        foregroundColor: _white,
        title: const Text(
          'Wimbledon • Courts & Seat Plan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            ev.title,
            style: const TextStyle(
              color: _white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${ev.dateLabel} • ${ev.venue} (${ev.location})',
            style: const TextStyle(color: _whiteMuted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          const Text(
            '1. PILIH LAPANGAN (COURT)',
            style: TextStyle(
              color: _whiteSoft,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _courts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final item = _courts[i];
                final active = _courtIdx == i;
                return GestureDetector(
                  onTap: () => setState(() {
                    _courtIdx = i;
                    if (item.id == 'no1' && _selectedLevel == 1) {
                      _selectedLevel = 2;
                    } else if (item.id == 'centre' && _selectedLevel == 2) {
                      _selectedLevel = 1;
                    }
                  }),
                  child: Container(
                    width: 160,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: active ? _brownAccent : _panel,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: active ? _white : _borderBrown,
                        width: active ? 1.8 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  color: _white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Icon(
                              item.isGrounds
                                  ? Icons.park_outlined
                                  : Icons.arrow_forward,
                              color: _whiteSoft,
                              size: 15,
                            ),
                          ],
                        ),
                        Text(
                          item.tagline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _whiteSoft,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            '2. PILIH HARI PERTANDINGAN',
            style: TextStyle(
              color: _whiteSoft,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _matchDays.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(_matchDays[i].label),
                selected: _dayIdx == i,
                onSelected: (_) => setState(() => _dayIdx = i),
                selectedColor: _brownAccent,
                backgroundColor: _panel,
                side: BorderSide(
                  color: _dayIdx == i ? _white : _borderBrown,
                ),
                labelStyle: const TextStyle(color: _white, fontSize: 11.5),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_groundsMode) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _panel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _borderBrown),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Grounds Pass',
                          style: TextStyle(
                            color: _white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          _idr(_groundsPrice),
                          style: const TextStyle(
                            color: _whiteSoft,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _groundsQty > 0
                        ? () => setState(() => _groundsQty--)
                        : null,
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: _whiteMuted,
                    ),
                  ),
                  Text(
                    '$_groundsQty',
                    style: const TextStyle(
                      color: _white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    onPressed: _groundsQty < _maxSeats
                        ? () => setState(() => _groundsQty++)
                        : null,
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: _white,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            _buildCourtVisualPreview(),
            const SizedBox(height: 14),
            Text(
              '3. PILIH BAGIAN HALL (${_court.name.toUpperCase()})',
              style: const TextStyle(
                color: _whiteSoft,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _halls.map((h) {
                final active = _selectedHall == h;
                return ChoiceChip(
                  label: Text(h),
                  selected: active,
                  onSelected: (_) => setState(() => _selectedHall = h),
                  selectedColor: _brownAccent,
                  backgroundColor: _panel,
                  side: BorderSide(
                    color: active ? _white : _borderBrown,
                  ),
                  labelStyle: const TextStyle(
                    color: _white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const Text(
              '4. PILIH LEVEL / LANTAI',
              style: TextStyle(
                color: _whiteSoft,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: levels.asMap().entries.map((entry) {
                final idx = entry.key;
                final lvl = entry.value;
                final active = _selectedLevel == lvl;
                final rangeText = _seatRangeLabel(_selectedHall, lvl);
                return Expanded(
                  child: Padding(
                    padding:
                        EdgeInsets.only(right: idx < levels.length - 1 ? 8 : 0),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedLevel = lvl),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: active ? _brownAccent : _panel,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: active ? _white : _borderBrown,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Level $lvl',
                              style: const TextStyle(
                                color: _white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rangeText,
                              style: const TextStyle(
                                color: _whiteSoft,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text(
              'SEAT NUMBER • $_selectedHall • LEVEL $_selectedLevel',
              style: const TextStyle(
                color: _white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            ...seatBlocks.map((g) {
              final count = _picked[_gKey(g)]?.length ?? 0;
              final unitPrice = _priceOf(g);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: _panel,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: count > 0 ? _white : _borderBrown,
                  ),
                ),
                child: ListTile(
                  onTap: () => _openSeatSheet(g),
                  title: Row(
                    children: [
                      Text(
                        g.royal ? 'Royal Box VIP' : 'Seat Number ${g.code}',
                        style: const TextStyle(
                          color: _white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                      if (g.royal) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _brownWarm,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: _white),
                          ),
                          child: const Text(
                            'VIP',
                            style: TextStyle(color: _white, fontSize: 10),
                          ),
                        ),
                      ],
                      if (g.accessible) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _cardBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: _borderBrown),
                          ),
                          child: const Text(
                            'Accessible',
                            style: TextStyle(color: _whiteSoft, fontSize: 10),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    '${g.hall} • Level ${g.level} • ${_idr(unitPrice)} / kursi',
                    style: const TextStyle(color: _whiteMuted, fontSize: 12),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: count > 0 ? _brownAccent : _cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: count > 0 ? _white : _borderBrown,
                      ),
                    ),
                    child: Text(
                      count > 0 ? '$count kursi' : 'Pilih Kursi',
                      style: const TextStyle(
                        color: _white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: _appBarBg,
          border: Border(top: BorderSide(color: _borderBrown)),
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
                    style: const TextStyle(color: _whiteSoft, fontSize: 12),
                  ),
                  Text(
                    _idr(_totalPrice),
                    style: const TextStyle(
                      color: _white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: _totalQty == 0 ? null : _addToCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _brownAccent,
                  disabledBackgroundColor: _cardBg,
                  foregroundColor: _white,
                  disabledForegroundColor: _whiteMuted,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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

class _CentreCourtPainter extends CustomPainter {
  final String selectedHall;
  final int selectedLevel;
  final Set<String> pickedCodes;
  final void Function(List<_MapHitZone> zones) onZonesBuilt;

  _CentreCourtPainter({
    required this.selectedHall,
    required this.selectedLevel,
    required this.pickedCodes,
    required this.onZonesBuilt,
  });

  static const Set<String> _accessibleCodes = {
    '101',
    '109',
    '209',
    '507',
    '517',
    '521',
  };

  @override
  void paint(Canvas canvas, Size size) {
    final zones = <_MapHitZone>[];
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final s = min(size.width / 360.0, size.height / 324.0);

    Offset p(double x, double y) => Offset(cx + x * s, cy + y * s);

    const hallLabelColor = _brownDeep;
    _drawLabel(
      canvas,
      'NORTH WEST\nHALL',
      p(-108, -126),
      color: hallLabelColor,
      fontSize: 9.2 * s,
      bold: true,
    );
    _drawLabel(
      canvas,
      'NORTH EAST\nHALL',
      p(108, -126),
      color: hallLabelColor,
      fontSize: 9.2 * s,
      bold: true,
    );
    _drawLabel(
      canvas,
      'SOUTH WEST\nHALL',
      p(-108, 128),
      color: hallLabelColor,
      fontSize: 9.2 * s,
      bold: true,
    );
    _drawLabel(
      canvas,
      'SOUTH EAST\nHALL',
      p(108, 128),
      color: hallLabelColor,
      fontSize: 9.2 * s,
      bold: true,
    );

    canvas.drawRect(
      Rect.fromLTRB(
        p(-32, -46).dx,
        p(-32, -46).dy,
        p(32, 46).dx,
        p(32, 46).dy,
      ),
      Paint()..color = _whiteSoft,
    );
    final courtRect = Rect.fromLTRB(
      p(-22, -36).dx,
      p(-22, -36).dy,
      p(22, 36).dx,
      p(22, 36).dy,
    );
    canvas.drawRect(courtRect, Paint()..color = _brownAccent);
    canvas.drawRect(
      courtRect,
      Paint()
        ..color = _white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * s,
    );
    canvas.drawRect(
      Rect.fromLTRB(
        courtRect.left + 6 * s,
        courtRect.top + 13 * s,
        courtRect.right - 6 * s,
        courtRect.bottom - 13 * s,
      ),
      Paint()
        ..color = _white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85 * s,
    );
    canvas.drawLine(
      Offset(courtRect.left - 2.5 * s, cy),
      Offset(courtRect.right + 2.5 * s, cy),
      Paint()
        ..color = _white
        ..strokeWidth = 1.8 * s,
    );

    void addPoly(
      String code,
      List<Offset> pts, {
      int level = 1,
      bool isRoyal = false,
      bool isOuter = false,
      double fontSize = 7.5,
      bool showStairsBox = false,
      bool showLiftBox = false,
      double boxSide = 1,
    }) {
      final path = Path()..addPolygon(pts, true);
      final isPicked = pickedCodes.contains(code);
      final isActiveLevel = !isOuter && selectedLevel == level;

      Color fill = _brownDeep;
      if (isRoyal) {
        fill = isPicked ? _brownWarm : _brownAccent;
      } else if (_accessibleCodes.contains(code)) {
        fill = isPicked ? _brownWarm : _cardBg;
      } else if (isPicked) {
        fill = _brownWarm;
      } else if (isOuter) {
        fill = _panel;
      } else if (isActiveLevel) {
        fill = _brownAccent;
      }

      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(
        path,
        Paint()
          ..color = isPicked || isActiveLevel ? _white : _borderBrown
          ..style = PaintingStyle.stroke
          ..strokeWidth = (isPicked || isActiveLevel ? 1.4 : 0.75) * s,
      );

      double sx = 0, sy = 0;
      for (final pt in pts) {
        sx += pt.dx;
        sy += pt.dy;
      }
      final center = Offset(sx / pts.length, sy / pts.length);

      _drawLabel(
        canvas,
        isRoyal ? 'Royal\nBox' : code,
        center,
        color: _white,
        fontSize: fontSize * s,
        bold: true,
      );

      if (showStairsBox || showLiftBox) {
        final boxW = 13 * s;
        final boxH = 13 * s;
        final midY = center.dy;
        if (showStairsBox && showLiftBox) {
          final firstX = boxSide < 0
              ? pts.map((e) => e.dx).reduce(min) - 27 * s
              : pts.map((e) => e.dx).reduce(max) + 2 * s;
          final secondX = firstX + boxW + 1 * s;
          _drawAccessBox(
            canvas,
            Icons.stairs,
            Rect.fromLTWH(firstX, midY - boxH * 0.5, boxW, boxH),
            _brownDeep,
            9.5 * s,
          );
          _drawAccessBox(
            canvas,
            Icons.elevator,
            Rect.fromLTWH(secondX, midY - boxH * 0.5, boxW, boxH),
            _brownAccent,
            9.5 * s,
          );
        } else if (showStairsBox) {
          final bx = boxSide < 0
              ? pts.map((e) => e.dx).reduce(min) - 14 * s
              : pts.map((e) => e.dx).reduce(max) + 2 * s;
          _drawAccessBox(
            canvas,
            Icons.stairs,
            Rect.fromLTWH(bx, midY - boxH * 0.5, boxW, boxH),
            _brownDeep,
            9.5 * s,
          );
        }
      }

      zones.add(_MapHitZone(code: code, path: path));
    }

    // LEVEL 1
    addPoly('106', [p(-32, -64), p(-16, -64), p(-16, -46), p(-32, -46)],
        level: 1);
    addPoly('108', [p(-16, -64), p(0, -64), p(0, -46), p(-16, -46)],
        level: 1);
    addPoly('110', [p(0, -64), p(16, -64), p(16, -46), p(0, -46)], level: 1);
    addPoly('109', [p(16, -64), p(32, -64), p(32, -46), p(16, -46)],
        level: 1);

    addPoly('107', [p(-48, -46), p(-32, -46), p(-32, -26), p(-48, -26)],
        level: 1);
    addPoly('105', [p(-48, -26), p(-32, -26), p(-32, -13), p(-48, -13)],
        level: 1);
    addPoly('104', [p(-48, -13), p(-32, -13), p(-32, 0), p(-48, 0)],
        level: 1);
    addPoly('103', [p(-48, 0), p(-32, 0), p(-32, 13), p(-48, 13)], level: 1);
    addPoly('102', [p(-48, 13), p(-32, 13), p(-32, 26), p(-48, 26)],
        level: 1);
    addPoly('101', [p(-48, 26), p(-32, 26), p(-32, 46), p(-48, 46)],
        level: 1);

    addPoly('111', [p(32, -46), p(48, -46), p(48, -24), p(32, -24)],
        level: 1);
    addPoly('112', [p(32, -24), p(48, -24), p(48, -4), p(32, -4)], level: 1);
    addPoly('113', [p(32, -4), p(48, -4), p(48, 12), p(32, 12)], level: 1);
    addPoly('114', [p(32, 12), p(48, 12), p(48, 46), p(32, 46)], level: 1);

    addPoly('201', [p(-32, 46), p(-14, 46), p(-14, 64), p(-32, 64)],
        level: 1);
    addPoly(
      'ROYAL',
      [p(-14, 46), p(14, 46), p(14, 64), p(-14, 64)],
      level: 1,
      isRoyal: true,
      fontSize: 6.7,
    );
    addPoly('212', [p(14, 46), p(32, 46), p(32, 64), p(14, 64)], level: 1);

    // LEVEL 2
    addPoly('206', [p(-46, -82), p(-14, -82), p(-14, -64), p(-32, -64)],
        level: 2);
    addPoly('207', [p(-14, -82), p(16, -82), p(16, -64), p(-14, -64)],
        level: 2);
    addPoly('208', [p(16, -82), p(38, -82), p(32, -64), p(16, -64)],
        level: 2);
    addPoly('209', [p(48, -24), p(66, -24), p(66, -4), p(48, -4)], level: 2);

    addPoly('205', [p(-64, -46), p(-48, -46), p(-48, -20), p(-64, -20)],
        level: 2);
    addPoly('204', [p(-64, -20), p(-48, -20), p(-48, 4), p(-64, 4)],
        level: 2);
    addPoly('203', [p(-64, 4), p(-48, 4), p(-48, 26), p(-64, 26)], level: 2);
    addPoly('202', [p(-64, 26), p(-48, 26), p(-48, 46), p(-64, 46)],
        level: 2);

    addPoly('210', [p(48, -4), p(66, -4), p(66, 46), p(48, 46)], level: 2);
    addPoly('211', [p(32, 46), p(48, 46), p(56, 64), p(32, 64)], level: 2);

    // LEVEL 3
    addPoly('309', [p(-46, -100), p(-14, -100), p(-14, -82), p(-46, -82)],
        level: 3);
    addPoly('310', [p(-14, -100), p(16, -100), p(16, -82), p(-14, -82)],
        level: 3);
    addPoly('311', [p(16, -100), p(46, -100), p(38, -82), p(16, -82)],
        level: 3);

    addPoly(
      '308',
      [p(-74, -76), p(-54, -82), p(-46, -82), p(-64, -46), p(-82, -56)],
      level: 3,
    );
    addPoly('307', [p(-82, -56), p(-64, -46), p(-64, -34), p(-86, -34)],
        level: 3);
    addPoly('306', [p(-86, -34), p(-64, -34), p(-64, 12), p(-86, 12)],
        level: 3);
    addPoly('305', [p(-86, 12), p(-64, 12), p(-64, 24), p(-86, 24)],
        level: 3);
    addPoly('304', [p(-86, 24), p(-64, 24), p(-64, 42), p(-86, 42)],
        level: 3);
    addPoly(
      '303',
      [p(-86, 42), p(-64, 42), p(-64, 46), p(-76, 62), p(-90, 52)],
      level: 3,
    );
    addPoly('302', [p(-76, 62), p(-64, 46), p(-44, 64), p(-56, 82)],
        level: 3);

    addPoly('301', [p(-56, 82), p(-44, 64), p(-14, 64), p(-14, 82)],
        level: 3);
    addPoly('318', [p(-14, 82), p(-14, 64), p(14, 64), p(14, 82)], level: 3);
    addPoly('317', [p(14, 82), p(14, 64), p(32, 64), p(46, 82)], level: 3);

    addPoly(
      '312',
      [
        p(46, -100),
        p(68, -76),
        p(68, -44),
        p(48, -46),
        p(48, -68),
        p(38, -82),
      ],
      level: 3,
    );
    addPoly(
      '313',
      [p(68, -44), p(84, -44), p(84, -24), p(66, -24), p(48, -46)],
      level: 3,
    );
    addPoly('314', [p(66, -24), p(84, -24), p(84, -4), p(66, -4)], level: 3);
    addPoly('315', [p(66, -4), p(84, -4), p(84, 30), p(66, 30)], level: 3);
    addPoly('316', [p(66, 30), p(84, 30), p(64, 64), p(56, 64)], level: 3);

    // LEVEL 5 / LUAR + TANGGA & LIFT
    addPoly('510', [p(-46, -116), p(-14, -116), p(-14, -100), p(-46, -100)],
        isOuter: true);
    addPoly('511', [p(-14, -116), p(16, -116), p(16, -100), p(-14, -100)],
        isOuter: true);
    addPoly(
      '512',
      [p(16, -116), p(46, -116), p(56, -104), p(46, -100), p(16, -100)],
      isOuter: true,
    );
    addPoly('513', [p(46, -100), p(56, -104), p(74, -84), p(68, -76)],
        isOuter: true);
    addPoly('514', [p(68, -76), p(74, -84), p(88, -68), p(68, -56)],
        isOuter: true);

    addPoly('509', [p(-64, -104), p(-46, -116), p(-46, -100), p(-54, -82)],
        isOuter: true);
    addPoly('508', [p(-82, -88), p(-64, -104), p(-54, -82), p(-74, -76)],
        isOuter: true);
    addPoly(
      '507',
      [p(-98, -72), p(-82, -88), p(-74, -76), p(-82, -56)],
      isOuter: true,
      showStairsBox: true,
      showLiftBox: true,
      boxSide: -1,
    );
    addPoly('506', [p(-104, -54), p(-98, -72), p(-82, -56), p(-86, -34)],
        isOuter: true);
    addPoly('505', [p(-104, -34), p(-104, -54), p(-86, -34), p(-86, -6)],
        isOuter: true);
    addPoly('504', [p(-104, -6), p(-86, -6), p(-86, 12), p(-104, 12)],
        isOuter: true);
    addPoly('503', [p(-104, 12), p(-86, 12), p(-86, 28), p(-104, 28)],
        isOuter: true);
    addPoly('502', [p(-104, 28), p(-86, 28), p(-86, 44), p(-104, 44)],
        isOuter: true);
    addPoly(
      '501',
      [p(-104, 44), p(-86, 44), p(-86, 62), p(-104, 62)],
      isOuter: true,
      showStairsBox: true,
      boxSide: -1,
    );

    addPoly('515', [p(68, -56), p(88, -68), p(98, -50), p(84, -44)],
        isOuter: true);
    addPoly('516', [p(84, -44), p(98, -50), p(102, -32), p(84, -32)],
        isOuter: true);
    addPoly(
      '517',
      [p(84, -32), p(102, -32), p(102, -16), p(84, -16)],
      isOuter: true,
      showStairsBox: true,
      showLiftBox: true,
      boxSide: 1,
    );
    addPoly('518', [p(84, -16), p(102, -16), p(102, 0), p(84, 0)],
        isOuter: true);
    addPoly('519', [p(84, 0), p(102, 0), p(102, 15), p(84, 15)],
        isOuter: true);
    addPoly(
      '520',
      [p(84, 15), p(102, 15), p(102, 30), p(84, 30)],
      isOuter: true,
      showStairsBox: true,
      showLiftBox: true,
      boxSide: 1,
    );
    addPoly('521', [p(84, 30), p(102, 30), p(98, 45), p(84, 42)],
        isOuter: true);
    addPoly('522', [p(84, 42), p(98, 45), p(88, 60), p(74, 52)],
        isOuter: true);
    addPoly('523', [p(74, 52), p(88, 60), p(72, 72), p(64, 56)],
        isOuter: true);

    onZonesBuilt(zones);
  }

  void _drawAccessBox(
    Canvas canvas,
    IconData icon,
    Rect rect,
    Color iconColor,
    double iconSize,
  ) {
    canvas.drawRect(rect, Paint()..color = _white);
    canvas.drawRect(
      rect,
      Paint()
        ..color = _brownDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: iconColor,
          fontSize: iconSize,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(rect.center.dx - tp.width * 0.5, rect.center.dy - tp.height * 0.5),
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset center, {
    required Color color,
    required double fontSize,
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
          height: 1.05,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width * 0.5, center.dy - tp.height * 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant _CentreCourtPainter oldDelegate) {
    return oldDelegate.selectedHall != selectedHall ||
        oldDelegate.selectedLevel != selectedLevel ||
        oldDelegate.pickedCodes != pickedCodes;
  }
}

class _No1CourtPainter extends CustomPainter {
  final String selectedHall;
  final int selectedLevel;
  final Set<String> pickedCodes;
  final void Function(List<_MapHitZone> zones) onZonesBuilt;

  _No1CourtPainter({
    required this.selectedHall,
    required this.selectedLevel,
    required this.pickedCodes,
    required this.onZonesBuilt,
  });

  static const Set<String> _accessible = {'8', '12', '26', '30'};

  @override
  void paint(Canvas canvas, Size size) {
    final zones = <_MapHitZone>[];
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final s = min(size.width / 360.0, size.height / 324.0);
    Offset p(double x, double y) => Offset(cx + x * s, cy + y * s);

    const hallColor = _brownDeep;
    _drawLabel(
      canvas,
      'NORTH WEST\nHALL',
      p(-104, -124),
      color: hallColor,
      fontSize: 9.2 * s,
      bold: true,
    );
    _drawLabel(
      canvas,
      'NORTH EAST\nHALL',
      p(104, -124),
      color: hallColor,
      fontSize: 9.2 * s,
      bold: true,
    );
    _drawLabel(
      canvas,
      'SOUTH WEST\nHALL',
      p(-104, 126),
      color: hallColor,
      fontSize: 9.2 * s,
      bold: true,
    );
    _drawLabel(
      canvas,
      'SOUTH EAST\nHALL',
      p(104, 126),
      color: hallColor,
      fontSize: 9.2 * s,
      bold: true,
    );

    canvas.drawRect(
      Rect.fromLTRB(
        p(-30, -48).dx,
        p(-30, -48).dy,
        p(30, 48).dx,
        p(30, 48).dy,
      ),
      Paint()..color = _whiteSoft,
    );
    final courtRect = Rect.fromLTRB(
      p(-21, -38).dx,
      p(-21, -38).dy,
      p(21, 38).dx,
      p(21, 38).dy,
    );
    canvas.drawRect(courtRect, Paint()..color = _brownAccent);
    canvas.drawRect(
      courtRect,
      Paint()
        ..color = _white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * s,
    );
    canvas.drawRect(
      Rect.fromLTRB(
        courtRect.left + 5.5 * s,
        courtRect.top + 13 * s,
        courtRect.right - 5.5 * s,
        courtRect.bottom - 13 * s,
      ),
      Paint()
        ..color = _white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85 * s,
    );
    canvas.drawLine(
      Offset(courtRect.left - 2.5 * s, cy),
      Offset(courtRect.right + 2.5 * s, cy),
      Paint()
        ..color = _white
        ..strokeWidth = 1.8 * s,
    );

    void addPoly(
      String code,
      List<Offset> pts, {
      required int level,
      double fontSize = 7.8,
    }) {
      final path = Path()..addPolygon(pts, true);
      final isPicked = pickedCodes.contains(code);
      final isActiveLevel = selectedLevel == level;

      Color fill = _brownDeep;
      if (_accessible.contains(code)) {
        fill = isPicked ? _brownWarm : _cardBg;
      } else if (isPicked) {
        fill = _brownWarm;
      } else if (isActiveLevel) {
        fill = _brownAccent;
      }

      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(
        path,
        Paint()
          ..color = isPicked || isActiveLevel ? _white : _borderBrown
          ..style = PaintingStyle.stroke
          ..strokeWidth = (isPicked || isActiveLevel ? 1.4 : 0.75) * s,
      );

      double sx = 0, sy = 0;
      for (final pt in pts) {
        sx += pt.dx;
        sy += pt.dy;
      }
      _drawLabel(
        canvas,
        code,
        Offset(sx / pts.length, sy / pts.length),
        color: _white,
        fontSize: fontSize * s,
        bold: true,
      );
      zones.add(_MapHitZone(code: code, path: path));
    }

    // NO.1 COURT • LEVEL 2 (genap: 2..36)
    addPoly('36', [p(-30, -76), p(-10, -76), p(-10, -48), p(-30, -48)],
        level: 2);
    addPoly('2', [p(-10, -76), p(12, -76), p(12, -48), p(-10, -48)],
        level: 2);
    addPoly('4', [p(12, -76), p(34, -76), p(24, -56), p(12, -48)], level: 2);
    addPoly('6', [p(34, -76), p(48, -62), p(36, -46), p(24, -56)], level: 2);

    addPoly('34', [p(-52, -72), p(-30, -76), p(-30, -48), p(-42, -56)],
        level: 2);
    addPoly('32', [p(-66, -54), p(-52, -72), p(-42, -56), p(-52, -40)],
        level: 2);
    addPoly('30', [p(-42, -56), p(-30, -48), p(-30, -2), p(-42, -2)],
        level: 2);
    addPoly('28', [p(-56, -40), p(-42, -40), p(-42, -2), p(-56, -2)],
        level: 2);
    addPoly('26', [p(-42, -2), p(-30, -2), p(-30, 48), p(-42, 48)],
        level: 2);
    addPoly('24', [p(-56, -2), p(-42, -2), p(-42, 26), p(-62, 18)],
        level: 2);
    addPoly('22', [p(-62, 18), p(-42, 26), p(-30, 48), p(-44, 58)],
        level: 2);
    addPoly('20', [p(-30, 48), p(-10, 48), p(-10, 76), p(-30, 76)],
        level: 2);

    addPoly('8', [p(30, -48), p(42, -48), p(42, -2), p(30, -2)], level: 2);
    addPoly('10', [p(42, -48), p(56, -48), p(56, -2), p(42, -2)], level: 2);
    addPoly('12', [p(30, -2), p(42, -2), p(42, 48), p(30, 48)], level: 2);
    addPoly('14', [p(42, -2), p(56, -2), p(56, 22), p(42, 34)], level: 2);
    addPoly('16', [p(56, 22), p(42, 34), p(30, 48), p(20, 66)], level: 2);
    addPoly('18', [p(-10, 48), p(12, 48), p(12, 76), p(-10, 76)], level: 2);

    // NO.1 COURT • LEVEL 3 (ganjil: 1..43)
    addPoly('43', [p(-52, -96), p(-12, -96), p(-12, -76), p(-52, -72)],
        level: 3);
    addPoly('1', [p(-12, -96), p(34, -96), p(34, -76), p(-12, -76)], level: 3);
    addPoly('3', [p(34, -96), p(56, -84), p(48, -62), p(34, -76)], level: 3);
    addPoly('5', [p(56, -84), p(74, -68), p(60, -52), p(48, -62)], level: 3);

    addPoly('41', [p(-72, -82), p(-52, -96), p(-52, -72), p(-62, -62)],
        level: 3);
    addPoly('39', [p(-88, -64), p(-72, -82), p(-62, -62), p(-72, -46)],
        level: 3);
    addPoly('37', [p(-72, -46), p(-52, -72), p(-66, -54), p(-78, -32)],
        level: 3);
    addPoly('35', [p(-96, -32), p(-78, -32), p(-66, -2), p(-96, -2)],
        level: 3);
    addPoly('33', [p(-74, -2), p(-56, -2), p(-56, 22), p(-74, 22)],
        level: 3);
    addPoly('31', [p(-96, -2), p(-74, -2), p(-74, 34), p(-96, 34)],
        level: 3);
    addPoly('29', [p(-74, 22), p(-62, 18), p(-44, 58), p(-64, 68)],
        level: 3);
    addPoly('27', [p(-96, 34), p(-74, 34), p(-64, 68), p(-84, 54)],
        level: 3);
    addPoly('25', [p(-64, 68), p(-44, 58), p(-30, 76), p(-46, 94)],
        level: 3);
    addPoly('23', [p(-46, 94), p(-30, 76), p(-10, 76), p(-10, 96)],
        level: 3);

    addPoly('7', [p(74, -68), p(88, -48), p(70, -36), p(60, -52)], level: 3);
    addPoly('9', [p(88, -48), p(98, -24), p(76, -18), p(70, -36)], level: 3);
    addPoly('11', [p(56, -48), p(70, -36), p(70, 6), p(56, 6)], level: 3);
    addPoly('13', [p(98, -24), p(98, 16), p(76, 16), p(76, -18)], level: 3);
    addPoly('15', [p(76, -18), p(76, 32), p(56, 22), p(56, -2)], level: 3);
    addPoly('17', [p(98, 16), p(84, 54), p(66, 42), p(76, 16)], level: 3);
    addPoly('19', [p(66, 42), p(84, 54), p(48, 94), p(34, 76)], level: 3);
    addPoly('21', [p(-10, 76), p(34, 76), p(48, 94), p(-10, 96)],
        level: 3);

    onZonesBuilt(zones);
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset center, {
    required Color color,
    required double fontSize,
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
          height: 1.05,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width * 0.5, center.dy - tp.height * 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant _No1CourtPainter oldDelegate) {
    return oldDelegate.selectedHall != selectedHall ||
        oldDelegate.selectedLevel != selectedLevel ||
        oldDelegate.pickedCodes != pickedCodes;
  }
}