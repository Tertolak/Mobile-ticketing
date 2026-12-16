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

const _bg = Color(0xFF160E0A);
const _appBarBg = Color(0xFF1E130D);
const _panel = Color(0xFF2B1C14);
const _panelAlt = Color(0xFF22150E);
const _sheetBg = Color(0xFF241710);
const _cardBg = Color(0xFF3A261B);
const _borderColor = Color(0xFF52392B);
const _brownAccent = Color(0xFF9C6644);
const _brownActive = Color(0xFF7F5539);
const _brownWarningBg = Color(0xFF7F5539);
const _white = Color(0xFFFFFFFF);
const _whiteSoft = Color(0xFFF5ECE3);
const _whiteMuted = Color(0xFFCBB8A6);
const _occupiedRed = Color(0xFFB91C1C);
const _bookedGrey = Color(0xFF6E6259);
const _expiredSlotBg = Color(0xFF3A2E27);
const _availableSeat = Color(0xFF3D281C);

class _DateSlot {
  final String topLabel;
  final String dayNum;
  final String fullDate;
  final DateTime dateValue;
  final bool isBookable;

  const _DateSlot({
    required this.topLabel,
    required this.dayNum,
    required this.fullDate,
    required this.dateValue,
    required this.isBookable,
  });
}

class _StudioShowGroup {
  final String studioName;
  final int priceIdr;
  final List<String> times;

  const _StudioShowGroup({
    required this.studioName,
    required this.priceIdr,
    required this.times,
  });
}

class _CinemaSeatLayoutConfig {
  final List<String> rowsFromTop;
  final List<int> leftCols;
  final List<int> rightCols;
  final Map<String, Set<int>> extraRowSeats;
  final Set<String> hiddenSeats;
  final Set<String> occupiedSeats;
  final Set<String> bookedSeats;

  const _CinemaSeatLayoutConfig({
    required this.rowsFromTop,
    required this.leftCols,
    required this.rightCols,
    this.extraRowSeats = const {},
    this.hiddenSeats = const {},
    this.occupiedSeats = const {},
    this.bookedSeats = const {},
  });
}

class _CinemaLocationItem {
  final String id;
  final String name;
  final String distanceLabel;
  final String city;
  final String brand;
  final String infoText;
  final List<_StudioShowGroup> studios;
  final _CinemaSeatLayoutConfig seatLayout;

  const _CinemaLocationItem({
    required this.id,
    required this.name,
    required this.distanceLabel,
    required this.city,
    required this.brand,
    required this.infoText,
    required this.studios,
    required this.seatLayout,
  });
}

class _SelectedShowtime {
  final _CinemaLocationItem cinema;
  final _StudioShowGroup studio;
  final String time;
  final String dateLabel;

  const _SelectedShowtime({
    required this.cinema,
    required this.studio,
    required this.time,
    required this.dateLabel,
  });
}

/// Tanggal 13–15 dapat dipesan; tanggal 16–19 belum dibuka / tidak bisa dipesan.
final List<_DateSlot> _dateSlots = [
  _DateSlot(
    topLabel: 'Hari ini',
    dayNum: '13',
    fullDate: 'Min, 13 Des 2026',
    dateValue: DateTime(2026, 12, 13),
    isBookable: true,
  ),
  _DateSlot(
    topLabel: 'Sen',
    dayNum: '14',
    fullDate: 'Sen, 14 Des 2026',
    dateValue: DateTime(2026, 12, 14),
    isBookable: true,
  ),
  _DateSlot(
    topLabel: 'Sel',
    dayNum: '15',
    fullDate: 'Sel, 15 Des 2026',
    dateValue: DateTime(2026, 12, 15),
    isBookable: true,
  ),
  _DateSlot(
    topLabel: 'Rab',
    dayNum: '16',
    fullDate: 'Rab, 16 Des 2026',
    dateValue: DateTime(2026, 12, 16),
    isBookable: false,
  ),
  _DateSlot(
    topLabel: 'Kam',
    dayNum: '17',
    fullDate: 'Kam, 17 Des 2026',
    dateValue: DateTime(2026, 12, 17),
    isBookable: false,
  ),
  _DateSlot(
    topLabel: 'Jum',
    dayNum: '18',
    fullDate: 'Jum, 18 Des 2026',
    dateValue: DateTime(2026, 12, 18),
    isBookable: false,
  ),
  _DateSlot(
    topLabel: 'Sab',
    dayNum: '19',
    fullDate: 'Sab, 19 Des 2026',
    dateValue: DateTime(2026, 12, 19),
    isBookable: false,
  ),
];

const List<String> _cities = [
  'Jakarta',
  'Bogor',
  'Depok',
  'Tangerang',
  'Bekasi',
];

const List<String> _studioFormats = [
  'Reguler 2D',
  'IMAX',
  'The Premiere',
  'ScreenX',
];

const List<_CinemaLocationItem> _cinemaLocations = [
  _CinemaLocationItem(
    id: 'setiabudi-xxi',
    name: 'SETIABUDI ONE XXI',
    distanceLabel: '(1.15 km)',
    city: 'Jakarta',
    brand: 'XXI',
    infoText:
        'Setiabudi One Lt. 2, Jl. H.R. Rasuna Said Kav. 62, Setiabudi, Jakarta Selatan • Tersedia Reguler 2D & The Premiere.',
    studios: [
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 55000,
        times: ['13:00', '15:25', '18:00', '20:30'],
      ),
      _StudioShowGroup(
        studioName: 'The Premiere',
        priceIdr: 135000,
        times: ['14:15', '17:15', '20:15'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['J', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [14, 13, 12, 11, 10, 9, 8, 7],
      rightCols: [6, 5, 4, 3, 2, 1],
      occupiedSeats: {'F8', 'D5'},
      bookedSeats: {'E7', 'E6'},
    ),
  ),
  _CinemaLocationItem(
    id: 'kokas-xxi',
    name: 'KOTA KASABLANKA XXI',
    distanceLabel: '(1.37 km)',
    city: 'Jakarta',
    brand: 'XXI',
    infoText:
        'Jl. Casablanca Raya Kav. 88, Tebet, Jakarta Selatan • Tersedia Reguler 2D, IMAX & The Premiere (12 baris A–L dengan sayap kiri B17 & A17).',
    studios: [
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 55000,
        times: ['12:30', '14:55', '17:20', '19:45'],
      ),
      _StudioShowGroup(
        studioName: 'IMAX',
        priceIdr: 85000,
        times: ['15:10', '18:30', '21:15'],
      ),
      _StudioShowGroup(
        studioName: 'The Premiere',
        priceIdr: 135000,
        times: ['14:00', '17:15', '20:30', '23:15'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['L', 'K', 'J', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [16, 15, 14, 13, 12, 11, 10, 9],
      rightCols: [8, 7, 6, 5, 4, 3],
      extraRowSeats: {
        'B': {17},
        'A': {17},
      },
      occupiedSeats: {'H12', 'F6'},
      bookedSeats: {'J13', 'E5'},
    ),
  ),
  _CinemaLocationItem(
    id: 'gandaria-xxi',
    name: 'GANDARIA CITY XXI',
    distanceLabel: '(2.10 km)',
    city: 'Jakarta',
    brand: 'XXI',
    infoText:
        'Gandaria City Mall Lt. 2, Kebayoran Lama, Jakarta Selatan • Tersedia Reguler 2D, IMAX & The Premiere (10 baris A–J dengan celah tengah di baris A).',
    studios: [
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 60000,
        times: ['13:00', '15:25', '18:00', '20:30'],
      ),
      _StudioShowGroup(
        studioName: 'IMAX',
        priceIdr: 85000,
        times: ['14:30', '17:45', '20:45', '23:10'],
      ),
      _StudioShowGroup(
        studioName: 'The Premiere',
        priceIdr: 135000,
        times: ['13:45', '16:40', '19:30', '22:45'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['J', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [14, 13, 12, 11, 10, 9, 8, 7],
      rightCols: [6, 5, 4, 3, 2, 1],
      hiddenSeats: {'A7', 'A6'},
      occupiedSeats: {'G8', 'D4'},
      bookedSeats: {'C10', 'C9', 'C8', 'C7'},
    ),
  ),
  _CinemaLocationItem(
    id: 'plaza-indonesia-xxi',
    name: 'PLAZA INDONESIA XXI',
    distanceLabel: '(3.45 km)',
    city: 'Jakarta',
    brand: 'XXI',
    infoText:
        'Plaza Indonesia Lt. 4, Jl. M.H. Thamrin Kav. 28–30, Jakarta Pusat • Tersedia The Premiere, Reguler 2D & IMAX.',
    studios: [
      _StudioShowGroup(
        studioName: 'The Premiere',
        priceIdr: 150000,
        times: ['13:15', '16:15', '19:15', '22:00'],
      ),
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 65000,
        times: ['12:45', '15:10', '17:40', '20:15'],
      ),
      _StudioShowGroup(
        studioName: 'IMAX',
        priceIdr: 90000,
        times: ['14:20', '17:30', '20:40'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['K', 'J', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [14, 13, 12, 11, 10, 9, 8],
      rightCols: [7, 6, 5, 4, 3, 2, 1],
      extraRowSeats: {
        'B': {15},
        'A': {15},
      },
      occupiedSeats: {'F9', 'D6'},
      bookedSeats: {'H8', 'H7'},
    ),
  ),
  _CinemaLocationItem(
    id: 'lotte-xxi',
    name: 'LOTTE SHOPPING AVENUE XXI',
    distanceLabel: '(3.63 km)',
    city: 'Jakarta',
    brand: 'XXI',
    infoText:
        'Ciputra World Jakarta Lt. 4, Kuningan, Jakarta Selatan • Studio besar 14 baris (A–N) dengan blok depan 17.',
    studios: [
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 60000,
        times: ['12:00', '15:00', '18:00', '21:00'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: [
        'N',
        'M',
        'L',
        'K',
        'J',
        'H',
        'G',
        'F',
        'E',
        'D',
        'C',
        'B',
        'A',
      ],
      leftCols: [16, 15, 14, 13, 12, 11, 10, 9],
      rightCols: [8, 7, 6, 5, 4, 3, 2, 1],
      extraRowSeats: {
        'D': {17},
        'C': {17},
        'B': {17},
        'A': {17},
      },
      occupiedSeats: {'K10', 'D5'},
      bookedSeats: {'F8', 'F7', 'F6', 'F5', 'F4', 'F3'},
    ),
  ),
  _CinemaLocationItem(
    id: 'cinepolis-senayan-park',
    name: 'CINÉPOLIS SENAYAN PARK',
    distanceLabel: '(2.85 km)',
    city: 'Jakarta',
    brand: 'Cinépolis',
    infoText:
        'Senayan Park Lt. 1, Jl. Gerbang Pemuda No. 3, Gelora, Jakarta Pusat • Dilengkapi studio ScreenX 270 derajat & Reguler 2D.',
    studios: [
      _StudioShowGroup(
        studioName: 'ScreenX',
        priceIdr: 95000,
        times: ['13:30', '16:20', '19:10', '21:50'],
      ),
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 55000,
        times: ['12:50', '15:30', '18:20', '21:00'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['K', 'J', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [14, 13, 12, 11, 10, 9, 8],
      rightCols: [7, 6, 5, 4, 3, 2, 1],
      occupiedSeats: {'G9', 'E5'},
      bookedSeats: {'F8', 'F7'},
    ),
  ),
  _CinemaLocationItem(
    id: 'cinepolis-pejaten-village',
    name: 'CINÉPOLIS PEJATEN VILLAGE',
    distanceLabel: '(4.40 km)',
    city: 'Jakarta',
    brand: 'Cinépolis',
    infoText:
        'Pejaten Village Lt. 3, Pasar Minggu, Jakarta Selatan • Tersedia ScreenX & Reguler 2D.',
    studios: [
      _StudioShowGroup(
        studioName: 'ScreenX',
        priceIdr: 85000,
        times: ['14:15', '17:05', '19:55'],
      ),
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 50000,
        times: ['13:10', '15:45', '18:30', '21:15'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['J', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [13, 12, 11, 10, 9, 8, 7],
      rightCols: [6, 5, 4, 3, 2, 1],
      occupiedSeats: {'F6', 'C8'},
      bookedSeats: {'E7'},
    ),
  ),
  _CinemaLocationItem(
    id: 'botani-xxi',
    name: 'BOTANI SQUARE XXI',
    distanceLabel: '(2.15 km)',
    city: 'Bogor',
    brand: 'XXI',
    infoText: 'Jl. Raya Pajajaran No. 40, Bogor Tengah.',
    studios: [
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 45000,
        times: ['13:15', '16:00', '19:00'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['J', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [14, 13, 12, 11, 10, 9, 8, 7],
      rightCols: [6, 5, 4, 3, 2, 1],
      hiddenSeats: {'A7', 'A6'},
      bookedSeats: {'F9', 'F8'},
    ),
  ),
  _CinemaLocationItem(
    id: 'margo-xxi',
    name: 'MARGOCITY XXI',
    distanceLabel: '(1.90 km)',
    city: 'Depok',
    brand: 'XXI',
    infoText: 'Jl. Margonda Raya No. 358, Beji, Depok.',
    studios: [
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 45000,
        times: ['14:00', '17:15', '20:10'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['L', 'K', 'J', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [16, 15, 14, 13, 12, 11, 10, 9],
      rightCols: [8, 7, 6, 5, 4, 3],
      extraRowSeats: {'A': {17}},
      occupiedSeats: {'G11'},
    ),
  ),
  _CinemaLocationItem(
    id: 'sumarecon-serpong-xxi',
    name: 'SUMMARECON MALL SERPONG XXI',
    distanceLabel: '(3.05 km)',
    city: 'Tangerang',
    brand: 'XXI',
    infoText: 'Gading Serpong, Tangerang.',
    studios: [
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 50000,
        times: ['13:45', '16:30', '19:30'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['K', 'J', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [15, 14, 13, 12, 11, 10, 9],
      rightCols: [8, 7, 6, 5, 4, 3, 2],
      bookedSeats: {'E8', 'E7'},
    ),
  ),
  _CinemaLocationItem(
    id: 'sumarecon-bekasi-xxi',
    name: 'SUMMARECON MALL BEKASI XXI',
    distanceLabel: '(2.75 km)',
    city: 'Bekasi',
    brand: 'XXI',
    infoText: 'Bulevar Ahmad Yani, Bekasi Utara.',
    studios: [
      _StudioShowGroup(
        studioName: 'Reguler 2D',
        priceIdr: 45000,
        times: ['14:55', '17:45', '20:30'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['J', 'H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [14, 13, 12, 11, 10, 9, 8, 7],
      rightCols: [6, 5, 4, 3, 2, 1],
      hiddenSeats: {'A7', 'A6'},
      occupiedSeats: {'H5', 'H4'},
    ),
  ),
];

class CinemaBookingPage extends StatefulWidget {
  final PasslyEvent event;
  const CinemaBookingPage({super.key, required this.event});

  @override
  State<CinemaBookingPage> createState() => _CinemaBookingPageState();
}

class _CinemaBookingPageState extends State<CinemaBookingPage> {
  final GlobalKey _seatMapKey = GlobalKey();
  final GlobalKey _showtimeListKey = GlobalKey();
  int _tabIndex = 0;
  int _dateIndex = 0;
  String _selectedCity = 'Jakarta';
  String? _selectedBrand;
  String? _selectedStudioFilter;
  bool _showSearch = false;
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<String> _expandedIds = {
    'setiabudi-xxi',
    'kokas-xxi',
    'gandaria-xxi',
    'plaza-indonesia-xxi',
    'lotte-xxi',
    'cinepolis-senayan-park',
    'cinepolis-pejaten-village',
  };

  _SelectedShowtime? _activeShowtime;
  int _targetSeatCount = 0;
  final List<String> _selectedSeats = [];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String get _movieTitle =>
      widget.event.title.isNotEmpty ? widget.event.title : 'OBSESSION';

  _DateSlot get _currentSlot => _dateSlots[_dateIndex];

  bool get _hasPendingSelection =>
      _activeShowtime != null || _selectedSeats.isNotEmpty || _targetSeatCount > 0;

  _CinemaSeatLayoutConfig _effectiveLayout(_CinemaLocationItem cinema) {
    final base = cinema.seatLayout;
    final lightOccupied = base.occupiedSeats.isNotEmpty
        ? base.occupiedSeats.take(2).toSet()
        : <String>{'E8', 'E9'};

    return _CinemaSeatLayoutConfig(
      rowsFromTop: base.rowsFromTop,
      leftCols: base.leftCols,
      rightCols: base.rightCols,
      extraRowSeats: base.extraRowSeats,
      hiddenSeats: base.hiddenSeats,
      occupiedSeats: lightOccupied,
      bookedSeats: const {},
    );
  }

  void _showWarningSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: _white,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: _brownWarningBg,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  List<_StudioShowGroup> _studiosForCinema(_CinemaLocationItem cinema) {
    if (_selectedStudioFilter == null) return cinema.studios;
    return cinema.studios
        .where((s) => s.studioName == _selectedStudioFilter)
        .toList();
  }

  List<_CinemaLocationItem> get _filteredCinemas {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _cinemaLocations.where((c) {
      if (c.city != _selectedCity) return false;
      if (_selectedBrand != null && c.brand != _selectedBrand) {
        return false;
      }
      if (_selectedStudioFilter != null &&
          !c.studios.any((s) => s.studioName == _selectedStudioFilter)) {
        return false;
      }
      if (q.isNotEmpty && !c.name.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
  }

  void _scrollToKey(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = key.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _updateTargetCount(int newCount) {
    final clamped = newCount.clamp(0, 8);
    setState(() {
      _targetSeatCount = clamped;
      if (_selectedSeats.length > _targetSeatCount) {
        _selectedSeats.removeRange(_targetSeatCount, _selectedSeats.length);
      }
    });
  }

  Future<bool> _confirmBackToShowtime() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: _sheetBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _white.withValues(alpha: 0.12),
                ),
                child: const Center(
                  child: Text(
                    'i',
                    style: TextStyle(
                      color: _whiteSoft,
                      fontSize: 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Mau ke halaman sebelumnya',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pesananmu bakal dibatalin, tapi kalau berubah pikiran bisa pesen ulang, kok.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _whiteSoft,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _white,
                        side: const BorderSide(color: _borderColor),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Gak jadi',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _white,
                        foregroundColor: _bg,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Ya, balik',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    final confirmed = result ?? false;
    if (confirmed && mounted) {
      setState(() {
        _selectedSeats.clear();
        _targetSeatCount = 0;
        _activeShowtime = null;
      });
      _scrollToKey(_showtimeListKey);
    }
    return confirmed;
  }

  void _showCinemaInfo(_CinemaLocationItem cinema) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          cinema.name,
          style: const TextStyle(
            color: _white,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          cinema.infoText,
          style: const TextStyle(color: _whiteSoft, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Tutup',
              style: TextStyle(color: _white),
            ),
          ),
        ],
      ),
    );
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filter Format Studio',
                    style: TextStyle(
                      color: _white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Semua'),
                        selected: _selectedStudioFilter == null,
                        onSelected: (_) {
                          setState(() => _selectedStudioFilter = null);
                          setSheetState(() {});
                        },
                        selectedColor: _brownAccent,
                        backgroundColor: _cardBg,
                        side: BorderSide(
                          color: _selectedStudioFilter == null
                              ? _white
                              : _borderColor,
                        ),
                        labelStyle: const TextStyle(
                          color: _white,
                          fontSize: 12,
                        ),
                      ),
                      ..._studioFormats.map((fmt) {
                        final sel = _selectedStudioFilter == fmt;
                        return ChoiceChip(
                          label: Text(fmt),
                          selected: sel,
                          onSelected: (_) {
                            setState(() {
                              _selectedStudioFilter = sel ? null : fmt;
                            });
                            setSheetState(() {});
                          },
                          selectedColor: _brownAccent,
                          backgroundColor: _cardBg,
                          side: BorderSide(
                            color: sel ? _white : _borderColor,
                          ),
                          labelStyle: const TextStyle(
                            color: _white,
                            fontSize: 12,
                          ),
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _onTapShowtime(
    _CinemaLocationItem cinema,
    _StudioShowGroup studio,
    String time,
  ) async {
    final slot = _currentSlot;
    if (!slot.isBookable) {
      _showWarningSnack(
        'Tanggal ${slot.dayNum} belum bisa dipesan. Pemesanan dibuka untuk tanggal 13–15.',
      );
      return;
    }

    final chosen = _SelectedShowtime(
      cinema: cinema,
      studio: studio,
      time: time,
      dateLabel: slot.fullDate,
    );

    final sameShowtime = _activeShowtime?.cinema.id == cinema.id &&
        _activeShowtime?.studio.studioName == studio.studioName &&
        _activeShowtime?.time == time &&
        _activeShowtime?.dateLabel == chosen.dateLabel;

    int tempCount = sameShowtime ? _targetSeatCount : 0;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final total = tempCount * studio.priceIdr;
          final canContinue = tempCount > 0;

          return Container(
            decoration: const BoxDecoration(
              color: _sheetBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              border: Border(top: BorderSide(color: _borderColor)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.close,
                            color: _white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text(
                            'How many seats needed?',
                            style: TextStyle(
                              color: _white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: _borderColor, height: 1),
                    const SizedBox(height: 14),
                    Text(
                      _movieTitle.toUpperCase(),
                      style: const TextStyle(
                        color: _white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${chosen.dateLabel} • ${cinema.name} • ${studio.studioName}',
                      style: const TextStyle(
                        color: _whiteSoft,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• Tiket yang sudah dipesan tidak dapat ditukar atau dikembalikan.',
                      style: TextStyle(
                        color: _whiteSoft,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      '• Penonton usia 2 tahun ke atas wajib memiliki tiket.',
                      style: TextStyle(
                        color: _whiteSoft,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _borderColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            time,
                            style: const TextStyle(
                              color: _white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            _idr(studio.priceIdr),
                            style: const TextStyle(
                              color: _white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _SeatStepBtn(
                          icon: Icons.remove,
                          onTap: tempCount > 0
                              ? () => setModalState(() => tempCount--)
                              : null,
                        ),
                        SizedBox(
                          width: 64,
                          child: Text(
                            '$tempCount',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: _white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        _SeatStepBtn(
                          icon: Icons.add,
                          onTap: tempCount < 8
                              ? () => setModalState(() => tempCount++)
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: canContinue
                            ? () {
                                setState(() {
                                  if (!sameShowtime) {
                                    _selectedSeats.clear();
                                  }
                                  _activeShowtime = chosen;
                                  _targetSeatCount = tempCount;
                                  if (_selectedSeats.length > _targetSeatCount) {
                                    _selectedSeats.removeRange(
                                      _targetSeatCount,
                                      _selectedSeats.length,
                                    );
                                  }
                                });
                                Navigator.pop(ctx);
                                _scrollToKey(_seatMapKey);
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brownAccent,
                          disabledBackgroundColor: _cardBg,
                          foregroundColor: _white,
                          disabledForegroundColor: _whiteMuted,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Text(
                          'Continue • ${_idr(total)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _toggleSeat(String code, _CinemaSeatLayoutConfig layout) {
    if (layout.occupiedSeats.contains(code) ||
        layout.bookedSeats.contains(code)) {
      return;
    }
    if (_activeShowtime == null || _targetSeatCount <= 0) {
      _showWarningSnack(
        'Atur jumlah kursi (> 0) terlebih dahulu dengan tombol + di atas denah.',
      );
      return;
    }

    setState(() {
      if (_selectedSeats.contains(code)) {
        _selectedSeats.remove(code);
      } else {
        if (_selectedSeats.length >= _targetSeatCount) {
          _selectedSeats.removeAt(0);
        }
        _selectedSeats.add(code);
      }
    });
  }

  void _addToCart() {
    final show = _activeShowtime;
    if (show == null ||
        _selectedSeats.length != _targetSeatCount ||
        _selectedSeats.isEmpty) {
      return;
    }

    final sorted = List<String>.from(_selectedSeats)..sort();
    PasslyApiService.instance.addToCart(
      PasslyCartItem(
        id: '${widget.event.id}-${show.cinema.id}-${show.time}-${DateTime.now().microsecondsSinceEpoch}',
        eventId: widget.event.id,
        eventTitle: _movieTitle,
        categoryLabel: widget.event.mainCategory.label,
        subCategoryLabel: widget.event.subCategory.label,
        packageName: '${show.studio.studioName} • Kursi ${sorted.join(", ")}',
        scheduleLabel: '${show.dateLabel} • ${show.time}',
        unitPriceIdr: show.studio.priceIdr,
        quantity: sorted.length,
        facilities: [
          'Bioskop: ${show.cinema.name}',
          'Studio: ${show.studio.studioName}',
          'Nomor Kursi: ${sorted.join(", ")}',
        ],
      ),
    );

    setState(() {
      _selectedSeats.clear();
      _targetSeatCount = 0;
      _activeShowtime = null;
    });

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartPage()),
    );
  }

  Widget _buildSeatBox(String code, _CinemaSeatLayoutConfig layout) {
    final isOccupied = layout.occupiedSeats.contains(code);
    final isBooked = layout.bookedSeats.contains(code);
    final isSelected = _selectedSeats.contains(code);

    Color fill = _availableSeat;
    Color border = _borderColor;
    Color textColor = _whiteSoft;

    if (isOccupied) {
      fill = _occupiedRed;
      border = _occupiedRed;
      textColor = _white;
    } else if (isBooked) {
      fill = _bookedGrey;
      border = _bookedGrey;
      textColor = _white;
    } else if (isSelected) {
      fill = _brownAccent;
      border = _white;
      textColor = _white;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.5),
      child: InkWell(
        onTap: (isOccupied || isBooked)
            ? null
            : () => _toggleSeat(code, layout),
        borderRadius: BorderRadius.circular(5),
        child: Container(
          width: 34,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: border),
          ),
          child: Text(
            code,
            style: TextStyle(
              color: textColor,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSeatMapCard() {
    final show = _activeShowtime!;
    final layout = _effectiveLayout(show.cinema);

    return Container(
      key: _seatMapKey,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _brownAccent),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${show.cinema.name} • ${show.studio.studioName} (${show.time})',
                  style: const TextStyle(
                    color: _white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
              TextButton(
                onPressed: _confirmBackToShowtime,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text(
                  'Ganti tempat',
                  style: TextStyle(
                    color: _whiteSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jumlah kursi:',
                  style: TextStyle(
                    color: _whiteSoft,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  children: [
                    _SeatStepBtn(
                      icon: Icons.remove,
                      onTap: _targetSeatCount > 0
                          ? () => _updateTargetCount(_targetSeatCount - 1)
                          : null,
                    ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        '$_targetSeatCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    _SeatStepBtn(
                      icon: Icons.add,
                      onTap: _targetSeatCount < 8
                          ? () => _updateTargetCount(_targetSeatCount + 1)
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SeatLegendItem(color: _availableSeat, label: 'Tersedia'),
              SizedBox(width: 14),
              _SeatLegendItem(color: _bookedGrey, label: 'Dibooking'),
              SizedBox(width: 14),
              _SeatLegendItem(color: _occupiedRed, label: 'Terisi'),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _borderColor),
            ),
            child: Column(
              children: [
                const Text(
                  'Area Layar',
                  style: TextStyle(
                    color: _whiteSoft,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  show.cinema.brand == 'Cinépolis' ? 'Cinépolis' : 'Cinema XXI',
                  style: const TextStyle(
                    color: _whiteMuted,
                    fontSize: 9.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: layout.rowsFromTop.map((row) {
                final extraLeft = (layout.extraRowSeats[row] ?? <int>{})
                    .where((n) => n > layout.leftCols.first)
                    .toList()
                  ..sort((a, b) => b.compareTo(a));

                final leftWidgets = <Widget>[
                  ...extraLeft.map((n) => _buildSeatBox('$row$n', layout)),
                  // ignore: avoid_types_as_parameter_names
                  ...layout.leftCols.map((num) {
                    final code = '$row$num';
                    if (layout.hiddenSeats.contains(code)) {
                      return const SizedBox(width: 39, height: 32);
                    }
                    return _buildSeatBox(code, layout);
                  }),
                ];

                final rightWidgets = <Widget>[
                  // ignore: avoid_types_as_parameter_names
                  ...layout.rightCols.map((num) {
                    final code = '$row$num';
                    if (layout.hiddenSeats.contains(code)) {
                      return const SizedBox(width: 39, height: 32);
                    }
                    return _buildSeatBox(code, layout);
                  }),
                ];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...leftWidgets,
                      const SizedBox(width: 22),
                      ...rightWidgets,
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kursi dipilih (${_selectedSeats.length}/$_targetSeatCount): ${_selectedSeats.isEmpty ? "-" : _selectedSeats.join(", ")}',
            style: const TextStyle(color: _whiteSoft, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailTab() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _movieTitle,
            style: const TextStyle(
              color: _white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.event.subCategory.label} • ${_currentSlot.fullDate}',
            style: const TextStyle(color: _whiteSoft, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          Text(
            widget.event.subtitle.isNotEmpty
                ? widget.event.subtitle
                : 'Tiket dapat dipesan untuk tanggal 13–15. Pilih jadwal tayang, tentukan jumlah kursi, lalu pilih kursi pada denah.',
            style: const TextStyle(
              color: _whiteSoft,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = PasslyApiService.instance.totalCartCount;
    final cinemas = _filteredCinemas;
    final activeSlot = _currentSlot;
    final unitPrice = _activeShowtime?.studio.priceIdr ?? 0;
    final total = _selectedSeats.length * unitPrice;
    final canAddToCart = _activeShowtime != null &&
        _targetSeatCount > 0 &&
        _selectedSeats.length == _targetSeatCount;

    return PopScope(
      canPop: !_hasPendingSelection,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _confirmBackToShowtime();
      },
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _appBarBg,
          foregroundColor: _white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              if (_hasPendingSelection) {
                await _confirmBackToShowtime();
              } else if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            _movieTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
            Row(
              children: [
                _TopTabItem(
                  label: 'Jadwal',
                  active: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                const SizedBox(width: 22),
                _TopTabItem(
                  label: 'Detail',
                  active: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
              ],
            ),
            const Divider(color: _borderColor, height: 1),
            const SizedBox(height: 14),
            if (_tabIndex == 1)
              _buildDetailTab()
            else ...[
              if (_activeShowtime != null && _targetSeatCount > 0) ...[
                _buildSeatMapCard(),
                const SizedBox(height: 16),
              ],
              SizedBox(
                key: _showtimeListKey,
                height: 62,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _dateSlots.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    final d = _dateSlots[i];
                    final selected = i == _dateIndex;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _dateIndex = i;
                          _selectedSeats.clear();
                          _targetSeatCount = 0;
                          if (!d.isBookable) {
                            _activeShowtime = null;
                          }
                        });
                        if (!d.isBookable) {
                          _showWarningSnack(
                            'Tanggal ${d.dayNum} belum bisa dipesan.',
                          );
                        }
                      },
                      child: Opacity(
                        opacity: d.isBookable ? 1.0 : 0.55,
                        child: Container(
                          width: 56,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: selected
                                ? (d.isBookable ? _brownAccent : _expiredSlotBg)
                                : _panel,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected ? _white : _borderColor,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                d.topLabel,
                                style: TextStyle(
                                  color: selected ? _white : _whiteMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                d.dayNum,
                                style: const TextStyle(
                                  color: _white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    InkWell(
                      onTap: _openFilterSheet,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 40,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _selectedStudioFilter != null
                              ? _brownAccent
                              : _panel,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _borderColor),
                        ),
                        child: const Icon(
                          Icons.tune,
                          color: _white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _BrandPill(
                      label: 'Cinema XXI',
                      selected: _selectedBrand == 'XXI',
                      onTap: () => setState(() {
                        _selectedBrand = _selectedBrand == 'XXI' ? null : 'XXI';
                      }),
                    ),
                    const SizedBox(width: 8),
                    _BrandPill(
                      label: 'Cinépolis',
                      selected: _selectedBrand == 'Cinépolis',
                      onTap: () => setState(() {
                        _selectedBrand =
                            _selectedBrand == 'Cinépolis' ? null : 'Cinépolis';
                      }),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: () => setState(() => _showSearch = !_showSearch),
                      icon: const Icon(Icons.search, color: _white),
                    ),
                  ],
                ),
              ),
              if (_showSearch) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: _white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Cari nama bioskop...',
                    hintStyle: const TextStyle(color: _whiteMuted),
                    filled: true,
                    fillColor: _panel,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _white),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _cities.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    final city = _cities[i];
                    final selected = city == _selectedCity;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCity = city),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? _brownAccent : _panel,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? _white : _borderColor,
                          ),
                        ),
                        child: Text(
                          city,
                          style: const TextStyle(
                            color: _white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              if (cinemas.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _panel,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _borderColor),
                  ),
                  child: const Text(
                    'Tidak ada jadwal bioskop untuk filter yang dipilih.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _whiteSoft, fontSize: 12.5),
                  ),
                )
              else
                ...cinemas.map((cinema) {
                  final isExpanded = _expandedIds.contains(cinema.id);
                  final visibleStudios = _studiosForCinema(cinema);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: _panel,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => setState(() {
                            if (isExpanded) {
                              _expandedIds.remove(cinema.id);
                            } else {
                              _expandedIds.add(cinema.id);
                            }
                          }),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: cinema.name,
                                          style: const TextStyle(
                                            color: _white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' ${cinema.distanceLabel}',
                                          style: const TextStyle(
                                            color: _whiteMuted,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: _whiteSoft,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isExpanded) ...[
                          const Divider(color: _borderColor, height: 1),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => _showCinemaInfo(cinema),
                                  icon: const Icon(Icons.info_outline, size: 15),
                                  label: const Text(
                                    'Cinema Info',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _white,
                                    side: const BorderSide(color: _brownAccent),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ...visibleStudios.map(
                                  (studio) => Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              studio.studioName,
                                              style: const TextStyle(
                                                color: _white,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              _idr(studio.priceIdr),
                                              style: const TextStyle(
                                                color: _whiteSoft,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: studio.times.map((t) {
                                            final isLocked =
                                                !activeSlot.isBookable;
                                            final isChosen = !isLocked &&
                                                _activeShowtime?.cinema.id ==
                                                    cinema.id &&
                                                _activeShowtime?.studio
                                                        .studioName ==
                                                    studio.studioName &&
                                                _activeShowtime?.time == t &&
                                                _activeShowtime?.dateLabel ==
                                                    activeSlot.fullDate;

                                            return InkWell(
                                              onTap: () => _onTapShowtime(
                                                cinema,
                                                studio,
                                                t,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Container(
                                                width: 82,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 10,
                                                ),
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  color: isLocked
                                                      ? _expiredSlotBg
                                                      : (isChosen
                                                          ? _brownAccent
                                                          : _panelAlt),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: isLocked
                                                        ? _bookedGrey
                                                        : (isChosen
                                                            ? _white
                                                            : _borderColor),
                                                  ),
                                                ),
                                                child: Text(
                                                  t,
                                                  style: TextStyle(
                                                    color: isLocked
                                                        ? _whiteMuted
                                                        : _white,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
            ],
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: _appBarBg,
              border: Border(top: BorderSide(color: _borderColor)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_selectedSeats.length} kursi dipilih',
                      style: const TextStyle(
                        color: _whiteSoft,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _idr(total),
                      style: const TextStyle(
                        color: _white,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: canAddToCart ? _addToCart : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _brownAccent,
                    disabledBackgroundColor: _cardBg,
                    foregroundColor: _white,
                    disabledForegroundColor: _whiteMuted,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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
      ),
    );
  }
}

class _SeatLegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _SeatLegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: _borderColor),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: _whiteSoft, fontSize: 11),
        ),
      ],
    );
  }
}

class _TopTabItem extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TopTabItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? _brownAccent : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? _white : _whiteMuted,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _BrandPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BrandPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? _brownAccent : _panel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? _white : _borderColor),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: _white,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _SeatStepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _SeatStepBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled ? _brownActive.withValues(alpha: 0.35) : Colors.transparent,
          border: Border.all(
            color: enabled ? _borderColor : _panelAlt,
            width: 1.4,
          ),
        ),
        child: Icon(
          icon,
          color: enabled ? _white : _whiteMuted,
          size: 20,
        ),
      ),
    );
  }
}