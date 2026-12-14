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

const _bg = Color(0xFF140529);
const _panel = Color(0xFF220A42);
const _panelAlt = Color(0xFF1B0836);
const _sheetBg = Color(0xFF1D0738);
const _cardBg = Color(0xFF2B0E4E);
const _violet = Color(0xFF8B5CF6);
const _purpleWarningBg = Color(0xFF6D28D9);
const _teal = Color(0xFF0D9488);
const _greenPrice = Color(0xFF4ADE80);
const _amberNote = Color(0xFFFBBF24);
const _occupiedRed = Color(0xFFEF4444);
const _bookedGrey = Color(0xFF6B7280);
const _expiredSlotBg = Color(0xFF374151);
const _availableSeat = Color(0xFF33145C);

class _DateSlot {
  final String topLabel;
  final String dayNum;
  final String fullDate;
  final DateTime dateValue;
  final bool isToday;

  const _DateSlot({
    required this.topLabel,
    required this.dayNum,
    required this.fullDate,
    required this.dateValue,
    this.isToday = false,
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

final List<_DateSlot> _dateSlots = [
  _DateSlot(
    topLabel: 'Hari ini',
    dayNum: '13',
    fullDate: 'Min, 13 Des 2026',
    dateValue: DateTime(2026, 12, 13),
    isToday: true,
  ),
  _DateSlot(
    topLabel: 'Sen',
    dayNum: '14',
    fullDate: 'Sen, 14 Des 2026',
    dateValue: DateTime(2026, 12, 14),
  ),
  _DateSlot(
    topLabel: 'Sel',
    dayNum: '15',
    fullDate: 'Sel, 15 Des 2026',
    dateValue: DateTime(2026, 12, 15),
  ),
  _DateSlot(
    topLabel: 'Rab',
    dayNum: '16',
    fullDate: 'Rab, 16 Des 2026',
    dateValue: DateTime(2026, 12, 16),
  ),
  _DateSlot(
    topLabel: 'Kam',
    dayNum: '17',
    fullDate: 'Kam, 17 Des 2026',
    dateValue: DateTime(2026, 12, 17),
  ),
  _DateSlot(
    topLabel: 'Jum',
    dayNum: '18',
    fullDate: 'Jum, 18 Des 2026',
    dateValue: DateTime(2026, 12, 18),
  ),
  _DateSlot(
    topLabel: 'Sab',
    dayNum: '19',
    fullDate: 'Sab, 19 Des 2026',
    dateValue: DateTime(2026, 12, 19),
  ),
];

const List<String> _cities = [
  'Jakarta',
  'Bogor',
  'Depok',
  'Tangerang',
  'Bekasi',
];

const List<_CinemaLocationItem> _cinemaLocations = [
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
    id: 'agora-premiere',
    name: 'AGORA PREMIERE',
    distanceLabel: '(4.10 km)',
    city: 'Jakarta',
    brand: 'The Premiere',
    infoText:
        'Agora Mall, Jakarta Pusat • Studio Premier eksklusif dengan konfigurasi kursi lebar.',
    studios: [
      _StudioShowGroup(
        studioName: 'The Premiere',
        priceIdr: 135000,
        times: ['14:55', '18:45', '21:15', '23:30'],
      ),
    ],
    seatLayout: _CinemaSeatLayoutConfig(
      rowsFromTop: ['H', 'G', 'F', 'E', 'D', 'C', 'B', 'A'],
      leftCols: [10, 9, 8, 7, 6],
      rightCols: [5, 4, 3, 2, 1],
      occupiedSeats: {'E7', 'E6'},
      bookedSeats: {'D4'},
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
  final Set<String> _expandedIds = {'kokas-xxi', 'gandaria-xxi', 'lotte-xxi'};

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

  bool get _hasPendingSelection =>
      _activeShowtime != null || _selectedSeats.isNotEmpty || _targetSeatCount > 0;

  bool get _isDate13Selected => _dateSlots[_dateIndex].dayNum == '13';

  /// Untuk tanggal 13 dibuat "kosong dikit aja": mayoritas tersedia,
  /// hanya sedikit kursi terisi (dan tidak ada bookedSeats bawaan yang ramai).
  _CinemaSeatLayoutConfig _effectiveLayout(_CinemaLocationItem cinema) {
    final base = cinema.seatLayout;
    if (!_isDate13Selected) return base;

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

  bool _isShowtimePast(String timeStr) {
    final slot = _dateSlots[_dateIndex];
    final parts = timeStr.split(':');
    if (parts.length != 2) return false;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return false;

    final showDt = DateTime(
      slot.dateValue.year,
      slot.dateValue.month,
      slot.dateValue.day,
      hour,
      minute,
    );
    return showDt.isBefore(DateTime.now());
  }

  void _showPastShowtimeMessage() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Sudah lewat jam tayang',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: _purpleWarningBg,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  List<_CinemaLocationItem> get _filteredCinemas {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _cinemaLocations.where((c) {
      if (c.city != _selectedCity) return false;
      if (_selectedBrand != null) {
        if (_selectedBrand == 'The Premiere') {
          final hasPremiere =
              c.brand == 'The Premiere' ||
              c.studios.any((s) => s.studioName == 'The Premiere');
          if (!hasPremiere) return false;
        } else if (c.brand != _selectedBrand) {
          return false;
        }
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

  /// Saat klik "Ya, balik": batalkan pesanan kursi & kembali ke pilihan bioskop & jam tayang.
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
                  color: Colors.white.withValues(alpha: 0.12),
                ),
                child: const Center(
                  child: Text(
                    'i',
                    style: TextStyle(
                      color: Colors.white70,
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
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pesananmu bakal dibatalin, tapi kalau berubah pikiran bisa pesen ulang, kok.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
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
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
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
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF140529),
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
            color: Colors.white,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          cinema.infoText,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Tutup',
              style: TextStyle(color: Color(0xFFC084FC)),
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
          const formats = ['Reguler 2D', 'IMAX', 'The Premiere'];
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
                      color: Colors.white,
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
                        selectedColor: _violet,
                        backgroundColor: _cardBg,
                        labelStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      ...formats.map((fmt) {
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
                          selectedColor: _violet,
                          backgroundColor: _cardBg,
                          labelStyle: const TextStyle(
                            color: Colors.white,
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
    if (_isShowtimePast(time)) {
      _showPastShowtimeMessage();
      return;
    }

    final chosen = _SelectedShowtime(
      cinema: cinema,
      studio: studio,
      time: time,
      dateLabel: _dateSlots[_dateIndex].fullDate,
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
              border: Border(top: BorderSide(color: Colors.white12)),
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
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text(
                            'How many seats needed?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: Colors.white12, height: 1),
                    const SizedBox(height: 14),
                    Text(
                      _movieTitle.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${chosen.dateLabel} • ${cinema.name} • ${studio.studioName}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• Tiket yang sudah dipesan tidak dapat ditukar atau dikembalikan.',
                      style: TextStyle(
                        color: _amberNote,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      '• Penonton usia 2 tahun ke atas wajib memiliki tiket.',
                      style: TextStyle(
                        color: _amberNote,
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
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            time,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            _idr(studio.priceIdr),
                            style: const TextStyle(
                              color: _greenPrice,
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
                              color: Colors.white,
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
                          backgroundColor: _violet,
                          disabledBackgroundColor: Colors.white12,
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white38,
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
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Atur jumlah kursi (> 0) terlebih dahulu dengan tombol + di atas denah.',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            backgroundColor: _purpleWarningBg,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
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
    Color border = Colors.white24;
    Color textColor = const Color(0xFF93C5FD);

    if (isOccupied) {
      fill = _occupiedRed;
      border = _occupiedRed;
      textColor = Colors.white;
    } else if (isBooked) {
      fill = _bookedGrey;
      border = _bookedGrey;
      textColor = Colors.white;
    } else if (isSelected) {
      fill = _violet;
      border = Colors.white;
      textColor = Colors.white;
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
        border: Border.all(color: _violet),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${show.cinema.name} • ${show.studio.studioName} (${show.time})',
                  style: const TextStyle(
                    color: Colors.white,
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
                    color: Color(0xFFC084FC),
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
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jumlah kursi:',
                  style: TextStyle(
                    color: Colors.white70,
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
                          color: Colors.white,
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
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.white24),
            ),
            child: const Column(
              children: [
                Text(
                  'Area Layar',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'Cinema XXI',
                  style: TextStyle(
                    color: Colors.white38,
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
            style: const TextStyle(color: Colors.white70, fontSize: 12),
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
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _movieTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.event.subCategory.label} • ${_dateSlots[_dateIndex].fullDate}',
            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          Text(
            widget.event.subtitle.isNotEmpty
                ? widget.event.subtitle
                : 'Pilih jadwal tayang pada tab Jadwal, tentukan jumlah kursi (mulai dari 0), lalu pilih kursi sesuai denah bioskop.',
            style: const TextStyle(
              color: Colors.white70,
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
          backgroundColor: const Color(0xFF1A0736),
          foregroundColor: Colors.white,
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
            const Divider(color: Colors.white12, height: 1),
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
                      onTap: () => setState(() {
                        _dateIndex = i;
                        _selectedSeats.clear();
                        _targetSeatCount = 0;
                      }),
                      child: Container(
                        width: 56,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: selected ? _teal : _panel,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? Colors.white : Colors.white12,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              d.topLabel,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.white60,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              d.dayNum,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.white38,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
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
              Row(
                children: [
                  InkWell(
                    onTap: _openFilterSheet,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 40,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _selectedStudioFilter != null ? _violet : _panel,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Icon(
                        Icons.tune,
                        color: Colors.white,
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
                    label: 'The Premiere',
                    selected: _selectedBrand == 'The Premiere',
                    onTap: () => setState(() {
                      _selectedBrand = _selectedBrand == 'The Premiere'
                          ? null
                          : 'The Premiere';
                    }),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => setState(() => _showSearch = !_showSearch),
                    icon: const Icon(Icons.search, color: Colors.white),
                  ),
                ],
              ),
              if (_showSearch) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Cari nama bioskop...',
                    hintStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: _panel,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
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
                          color: selected ? _teal : _panel,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? Colors.white : Colors.white24,
                          ),
                        ),
                        child: Text(
                          city,
                          style: const TextStyle(
                            color: Colors.white,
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
                    border: Border.all(color: Colors.white12),
                  ),
                  child: const Text(
                    'Tidak ada jadwal bioskop untuk filter yang dipilih.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                )
              else
                ...cinemas.map((cinema) {
                  final isExpanded = _expandedIds.contains(cinema.id);
                  final visibleStudios = _selectedStudioFilter == null
                      ? cinema.studios
                      : cinema.studios
                          .where((s) => s.studioName == _selectedStudioFilter)
                          .toList();

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: _panel,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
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
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' ${cinema.distanceLabel}',
                                          style: const TextStyle(
                                            color: Colors.white54,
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
                                  color: Colors.white70,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isExpanded) ...[
                          const Divider(color: Colors.white12, height: 1),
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
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(color: _teal),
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
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              _idr(studio.priceIdr),
                                              style: const TextStyle(
                                                color: _greenPrice,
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
                                            final isPast = _isShowtimePast(t);
                                            final isChosen = !isPast &&
                                                _activeShowtime?.cinema.id ==
                                                    cinema.id &&
                                                _activeShowtime?.studio
                                                        .studioName ==
                                                    studio.studioName &&
                                                _activeShowtime?.time == t &&
                                                _activeShowtime?.dateLabel ==
                                                    _dateSlots[_dateIndex]
                                                        .fullDate;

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
                                                  color: isPast
                                                      ? _expiredSlotBg
                                                      : (isChosen
                                                          ? _violet
                                                          : _panelAlt),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: isPast
                                                        ? _bookedGrey
                                                        : (isChosen
                                                            ? Colors.white
                                                            : Colors.white24),
                                                  ),
                                                ),
                                                child: Text(
                                                  t,
                                                  style: TextStyle(
                                                    color: isPast
                                                        ? Colors.white60
                                                        : Colors.white,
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
              color: Color(0xFF1A0736),
              border: Border(top: BorderSide(color: Colors.white12)),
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
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _idr(total),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: canAddToCart ? _addToCart : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _violet,
                    disabledBackgroundColor: Colors.white12,
                    foregroundColor: Colors.white,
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
            border: Border.all(color: Colors.white24),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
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
              color: active ? _teal : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.white54,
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
          color: selected ? _violet : _panel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Colors.white : Colors.white24),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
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
          color:
              enabled ? Colors.white.withValues(alpha: 0.06) : Colors.transparent,
          border: Border.all(
            color: enabled ? Colors.white38 : Colors.white12,
            width: 1.4,
          ),
        ),
        child: Icon(
          icon,
          color: enabled ? Colors.white : Colors.white30,
          size: 20,
        ),
      ),
    );
  }
}