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

const _bg = Color(0xFF1A110C);
const _appBarBg = Color(0xFF241710);
const _panel = Color(0xFF2B1C14);
const _panelAlt = Color(0xFF22150E);
const _cardBg = Color(0xFF3A261B);
const _borderColor = Color(0xFF52392B);
const _brownSelected = Color(0xFF7F5539);
const _brownAccent = Color(0xFF9C6644);
const _brownMarker = Color(0xFFB07D56);
const _white = Color(0xFFFFFFFF);
const _whiteSoft = Color(0xFFF5ECE3);
const _whiteMuted = Color(0xFFCBB8A6);

class _TicketVariant {
  final String id;
  final String name;
  final String note;
  final int price3Day;
  final int price1Day;
  final bool soldOut;
  final String daysLabel;
  final List<String> accessTags;
  final List<String> includedItems;

  const _TicketVariant({
    required this.id,
    required this.name,
    required this.note,
    required this.price3Day,
    required this.price1Day,
    this.soldOut = false,
    this.daysLabel = 'Friday - Sunday',
    this.accessTags = const ['Hospitality'],
    this.includedItems = const [],
  });
}

class _CircuitZone {
  final String id;
  final String label;
  final String type; // 'ga_grandstand' atau 'experiences'
  final String description;
  final List<_TicketVariant> variants;

  const _CircuitZone({
    required this.id,
    required this.label,
    required this.type,
    required this.description,
    required this.variants,
  });
}

class _F1CircuitConfig {
  final String key;
  final String circuitDisplayName;
  final String gpTitle;
  final String dateLabel;
  final String locationLabel;
  final List<_CircuitZone> zones;

  const _F1CircuitConfig({
    required this.key,
    required this.circuitDisplayName,
    required this.gpTitle,
    required this.dateLabel,
    required this.locationLabel,
    required this.zones,
  });
}

const List<_F1CircuitConfig> _f1Circuits = [
  _F1CircuitConfig(
    key: 'singapore',
    circuitDisplayName: 'Marina Bay Singapore',
    gpTitle: 'Formula 1 Singapore Airlines Singapore Grand Prix 2027',
    dateLabel: '08 Oct - 10 Oct, 2027',
    locationLabel: 'Marina Bay Street Circuit, Singapore',
    zones: [
      _CircuitZone(
        id: 'sg-z1',
        label: 'Zone 1 (Pit & Turn 1)',
        type: 'ga_grandstand',
        description: 'Area Pit Straight, Turn 1–2 & Chicane di Marina Bay',
        variants: [
          _TicketVariant(
            id: 'super-pit',
            name: 'Super Pit Grandstand',
            note: 'Pandangan langsung ke Pit Lane & Start/Finish straight',
            price3Day: 34800000,
            price1Day: 14200000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'pit-gs',
            name: 'Pit Grandstand',
            note: 'Grandstand utama menghadap garasi tim & pit stop',
            price3Day: 25200000,
            price1Day: 10500000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'pit-exit',
            name: 'Pit Exit Grandstand',
            note: 'Akselerasi keluar pit lane & area start grid',
            price3Day: 22600000,
            price1Day: 9400000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'turn-2',
            name: 'Turn 2 Grandstand',
            note: 'Pengereman keras menuju Tikungan 2',
            price3Day: 24000000,
            price1Day: 9900000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'chicane-t2',
            name: 'Chicane @ Turn 2',
            note: 'Sudut tikungan teknis awal lap',
            price3Day: 24000000,
            price1Day: 9900000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'republic',
            name: 'Republic Grandstand',
            note: 'Pemandangan tikungan cepat & big screen',
            price3Day: 13800000,
            price1Day: 5800000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'raffles',
            name: 'Raffles Grandstand',
            note: 'Grandstand klasik dekat area pit exit',
            price3Day: 15600000,
            price1Day: 6500000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'sg-z2',
        label: 'Zone 2 (Bayfront)',
        type: 'ga_grandstand',
        description: 'Sektor tepi teluk Bayfront, Promenade & Skyline',
        variants: [
          _TicketVariant(
            id: 'bayfront',
            name: 'Bayfront Grandstand',
            note: 'View lurus kencang & panorama Marina Bay',
            price3Day: 19800000,
            price1Day: 8200000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'promenade',
            name: 'Promenade Grandstand',
            note: 'Pemandangan tikungan lambat & lampu kota malam hari',
            price3Day: 16400000,
            price1Day: 6900000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'skyline',
            name: 'Skyline Viewing',
            note: 'Spot foto & viewing deck dengan latar gedung pencakar langit',
            price3Day: 12200000,
            price1Day: 5100000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'sg-z4',
        label: 'Zone 4 (Padang)',
        type: 'ga_grandstand',
        description: 'Padang, Connaught, Stamford, Empress & Zone 4 Walkabout',
        variants: [
          _TicketVariant(
            id: 'padang-gs',
            name: 'Padang Grandstand',
            note: 'Dekat area hiburan utama & akses walkabout luas',
            price3Day: 10200000,
            price1Day: 4300000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'empress-gs',
            name: 'Empress Grandstand',
            note: 'Sudut tikungan tepi sungai dengan atmosfer meriah',
            price3Day: 10200000,
            price1Day: 4300000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'z4-walkabout',
            name: 'Zone 4 Walkabout - General Admission',
            note: 'Akses jalan kaki bebas di area Zone 4 (tanpa kursi bernomor)',
            price3Day: 6400000,
            price1Day: 2800000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'sg-ga',
        label: 'General Admission',
        type: 'ga_grandstand',
        description: 'Akses standing area & jalur pejalan kaki di Marina Bay',
        variants: [
          _TicketVariant(
            id: 'ga-walkabout',
            name: 'Marina Bay General Admission Pass',
            note: 'Akses area standing & layar pantul balapan',
            price3Day: 6400000,
            price1Day: 2800000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'sg-paddock',
        label: 'Paddock Club',
        type: 'experiences',
        description: 'Hospitality eksklusif, pit lane walk & F1 Experiences',
        variants: [
          _TicketVariant(
            id: 'sg-pit-lane-exp',
            name: 'Pit Lane Experience',
            note: 'Akses Pit Lane Walk terjadwal & grandstand utama Marina Bay',
            price3Day: 54000000,
            price1Day: 23000000,
            daysLabel: 'Thursday - Sunday',
            accessTags: ['Grandstand', 'Hospitality'],
            includedItems: [
              'Reserved Pit / Turn 1 Grandstand seat',
              'Guided Pit Lane Walk access',
              'F1 Experiences insider appearances',
            ],
          ),
          _TicketVariant(
            id: 'sg-f1-exp',
            name: 'F1 Experiences • Champions Club',
            note: 'Hospitality lounge, akses paddock & jamuan premium',
            price3Day: 68000000,
            price1Day: 29500000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Hospitality'],
            includedItems: [
              'Champions Club hospitality suite with open bar & dining',
              'Guided F1 Paddock tour',
              'Prime trackside viewing & grid photo opportunity',
            ],
          ),
          _TicketVariant(
            id: 'sg-paddock-club',
            name: 'Formula 1 Paddock Club',
            note: 'Akses puncak di atas pit building & pit lane walk terjadwal',
            price3Day: 96000000,
            price1Day: 41000000,
            daysLabel: 'Thursday - Sunday',
            accessTags: ['Paddock Club', 'Hospitality'],
            includedItems: [
              'Full Formula 1 Paddock Club hospitality & gourmet catering',
              'Daily Pit Lane Walk & Paddock access',
              'Priority circuit shuttle & exclusive F1 gifts',
            ],
          ),
        ],
      ),
    ],
  ),
  _F1CircuitConfig(
    key: 'silverstone',
    circuitDisplayName: 'Silverstone',
    gpTitle: 'Formula 1 TAG Heuer British Grand Prix 2027',
    dateLabel: '02 Jul - 04 Jul 2027',
    locationLabel: 'Silverstone Circuit, United Kingdom',
    zones: [
      _CircuitZone(
        id: 'sl-hamilton',
        label: 'Main Straight',
        type: 'ga_grandstand',
        description: 'Lurus utama, Pit Straight & area Club Corner di Silverstone',
        variants: [
          _TicketVariant(
            id: 'ham-a',
            name: 'Hamilton Straight A - Covered Grandstand',
            note: 'Beratap, tepat di garis start/finish & jalur pit',
            price3Day: 23600000,
            price1Day: 9800000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'ham-b',
            name: 'Hamilton Straight B - Uncovered Grandstand',
            note: 'View lurus utama tanpa atap dengan atmosfer terbuka',
            price3Day: 19300000,
            price1Day: 8100000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'abbey-a',
            name: 'Abbey A - Uncovered Grandstand',
            note: 'Pengereman berkecepatan tinggi setelah lurus utama',
            price3Day: 17200000,
            price1Day: 7200000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'abbey-b',
            name: 'Abbey B - Covered Grandstand',
            note: 'Grandstand beratap di area masuk sekuens awal',
            price3Day: 20200000,
            price1Day: 8500000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'sl-village',
        label: 'Village',
        type: 'ga_grandstand',
        description: 'Kompleks Village A & B dekat lintasan dalam',
        variants: [
          _TicketVariant(
            id: 'village-b',
            name: 'Village B - Covered Grandstand',
            note: 'Grandstand beratap di area Village',
            price3Day: 16900000,
            price1Day: 7100000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'sl-woodcote',
        label: 'Woodcote',
        type: 'ga_grandstand',
        description: 'Woodcote A/B & National Pits Straight',
        variants: [
          _TicketVariant(
            id: 'woodcote-a',
            name: 'Woodcote A - Covered Grandstand',
            note: 'Pemandangan keluar tikungan akhir menuju lurus start',
            price3Day: 16200000,
            price1Day: 6800000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'woodcote-b',
            name: 'Woodcote B - Covered Grandstand',
            note: 'Grandstand beratap di sisi Woodcote',
            price3Day: 16000000,
            price1Day: 6700000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'nat-pits',
            name: 'National Pits Straight - Covered Grandstand',
            note: 'Area lurus penghubung dengan atap pelindung',
            price3Day: 13200000,
            price1Day: 5600000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'sl-copse',
        label: 'Copse Corner',
        type: 'ga_grandstand',
        description: 'Stirling A/B & Copse A/B — tikungan cepat khas Silverstone',
        variants: [
          _TicketVariant(
            id: 'stirling-a',
            name: 'Stirling A - Uncovered Grandstand',
            note: 'Sudut pengereman & masuk sekuens Copse',
            price3Day: 12900000,
            price1Day: 5400000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'stirling-b',
            name: 'Stirling B - Covered Grandstand',
            note: 'Grandstand beratap di sisi Stirling',
            price3Day: 15200000,
            price1Day: 6400000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'copse-a',
            name: 'Copse A - Covered Grandstand',
            note: 'Salah satu tikungan paling kencang di kalender F1',
            price3Day: 15600000,
            price1Day: 6600000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'copse-b',
            name: 'Copse B - Covered Grandstand',
            note: 'Grandstand beratap menghadap Copse',
            price3Day: 15900000,
            price1Day: 6700000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'sl-becketts',
        label: 'Becketts & Chapel',
        type: 'ga_grandstand',
        description: 'Kompleks Maggotts, Becketts & Chapel ikonik',
        variants: [
          _TicketVariant(
            id: 'becketts-gs',
            name: 'Becketts - Covered Grandstand',
            note: 'Menyaksikan perubahan arah super cepat S-bends',
            price3Day: 18300000,
            price1Day: 7700000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'chapel-gs',
            name: 'Chapel - Uncovered Grandstand',
            note: 'Keluar dari Becketts menuju Hangar Straight',
            price3Day: 13100000,
            price1Day: 5500000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'sl-ga',
        label: 'General Admission',
        type: 'ga_grandstand',
        description: 'Area rumput & viewing hillside di sekitar Silverstone',
        variants: [
          _TicketVariant(
            id: 'sl-ga-pass',
            name: 'Silverstone General Admission Pass',
            note: 'Akses area terbuka & hiburan akhir pekan balap',
            price3Day: 7900000,
            price1Day: 3400000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'sl-paddock',
        label: 'Paddock Club',
        type: 'experiences',
        description: 'F1 Experiences, hospitality & akses Silverstone Paddock',
        variants: [
          _TicketVariant(
            id: 'sl-pit-lane-walk',
            name: 'Pit Lane | Silverstone',
            note: 'Grandstand seating + Pit Lane Walk & pengalaman eksklusif',
            price3Day: 46000000,
            price1Day: 19500000,
            daysLabel: 'Thursday - Sunday',
            accessTags: ['Grandstand', 'Hospitality'],
            includedItems: [
              'Reserved Grandstand seat at Silverstone',
              'Guided Pit Lane Walk',
              'Podium photo opportunity & hospitality perks',
            ],
          ),
          _TicketVariant(
            id: 'sl-f1-exp',
            name: 'F1 Experiences • Trophy Lounge',
            note: 'Hospitality, photo opportunity & paket akhir pekan F1',
            price3Day: 64000000,
            price1Day: 27500000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Hospitality'],
            includedItems: [
              'Trophy Lounge hospitality with open bar & buffet',
              'F1 guest appearance & photo with championship trophy',
              'Dedicated trackside viewing',
            ],
          ),
          _TicketVariant(
            id: 'sl-paddock-club',
            name: 'Formula 1 Paddock Club • Silverstone',
            note: 'Hospitality premium & akses paddock eksklusif',
            price3Day: 92000000,
            price1Day: 39000000,
            daysLabel: 'Thursday - Sunday',
            accessTags: ['Paddock Club', 'Hospitality'],
            includedItems: [
              'Formula 1 Paddock Club suite access',
              'Guided Paddock tour & Pit Lane Walk',
              'Fine dining, champagne bar & VIP parking',
            ],
          ),
        ],
      ),
    ],
  ),
  _F1CircuitConfig(
    key: 'monza',
    circuitDisplayName: 'Autodromo Nazionale Monza',
    gpTitle: 'Formula 1 Pirelli Gran Premio d’Italia 2027',
    dateLabel: '03 Sep - 05 Sep 2027',
    locationLabel: 'Monza, Italy',
    zones: [
      _CircuitZone(
        id: 'mz-chicane-1',
        label: 'Chicane 1 (Turn 1-2)',
        type: 'ga_grandstand',
        description: 'Zona pengereman keras & tikungan pertama Monza',
        variants: [
          _TicketVariant(
            id: 'alta-velocita-6b',
            name: 'Uncovered Grandstand Alta Velocita B (6B)',
            note: 'Tribun terbuka dengan view kecepatan tinggi & tikungan awal',
            price3Day: 17500000,
            price1Day: 7400000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'alta-velocita-6c',
            name: 'Uncovered Grandstand Alta Velocita C (6C)',
            note: 'Posisi tribun terbuka dekat sekuens tikungan cepat',
            price3Day: 22800000,
            price1Day: 9600000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'variante-8a',
            name: 'Uncovered Grandstand Prima Variante Esterna A (8A)',
            note: 'Tribun luar di area tikungan pertama Monza',
            price3Day: 17500000,
            price1Day: 7400000,
            soldOut: true,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
          _TicketVariant(
            id: 'variante-8b',
            name: 'Uncovered Grandstand Prima Variante Esterna B (8B)',
            note: 'Sudut pandang pengereman & aksi menyalip awal lap',
            price3Day: 17500000,
            price1Day: 7400000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'mz-straight',
        label: 'Main Straight',
        type: 'ga_grandstand',
        description: 'Lurus start/finish & area pit lane Monza',
        variants: [
          _TicketVariant(
            id: 'mz-centrale',
            name: 'Main Straight Grandstand',
            note: 'Tepat di depan start/finish & pit lane Monza',
            price3Day: 19200000,
            price1Day: 8100000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'mz-ascari',
        label: 'Ascari Chicane',
        type: 'ga_grandstand',
        description: 'Kombinasi tikungan cepat di sektor tengah Monza',
        variants: [
          _TicketVariant(
            id: 'mz-ascari-gs',
            name: 'Ascari Grandstand',
            note: 'Menyaksikan perubahan arah kencang di sektor tengah',
            price3Day: 14500000,
            price1Day: 6100000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'mz-parabolica',
        label: 'Final Corner',
        type: 'ga_grandstand',
        description: 'Tikungan panjang terakhir menuju garis start Monza',
        variants: [
          _TicketVariant(
            id: 'mz-parabolica-gs',
            name: 'Final Corner Grandstand',
            note: 'Akselerasi keluar tikungan akhir menuju lurus utama',
            price3Day: 13800000,
            price1Day: 5800000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'mz-ga',
        label: 'General Admission',
        type: 'ga_grandstand',
        description: 'Area taman & tribun terbuka di dalam sirkuit Monza',
        variants: [
          _TicketVariant(
            id: 'mz-ga-pass',
            name: 'Monza General Admission Pass',
            note: 'Akses area terbuka & layar pantul di sekitar sirkuit',
            price3Day: 5800000,
            price1Day: 2500000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Grandstand'],
          ),
        ],
      ),
      _CircuitZone(
        id: 'mz-paddock',
        label: 'Paddock Club',
        type: 'experiences',
        description: 'F1 Experiences & hospitality di Monza',
        variants: [
          _TicketVariant(
            id: 'mz-champions-club',
            name: 'Champions Club • Monza',
            note: 'Hospitality lounge & trackside viewing di Autodromo Monza',
            price3Day: 56000000,
            price1Day: 24000000,
            daysLabel: 'Friday - Sunday',
            accessTags: ['Hospitality'],
            includedItems: [
              'Champions Club suite hospitality & open bar',
              'Guided Paddock access & Pit Lane Walk',
              'Reserved trackside viewing',
            ],
          ),
          _TicketVariant(
            id: 'mz-paddock-club',
            name: 'Formula 1 Paddock Club • Monza',
            note: 'Hospitality VIP & akses paddock di Monza',
            price3Day: 84000000,
            price1Day: 36000000,
            daysLabel: 'Thursday - Sunday',
            accessTags: ['Paddock Club', 'Hospitality'],
            includedItems: [
              'Formula 1 Paddock Club hospitality at Monza',
              'Daily Pit Lane Walk & Paddock tour',
              'Italian hospitality dining & VIP lounge',
            ],
          ),
        ],
      ),
    ],
  ),
];

class F1TicketPage extends StatefulWidget {
  final PasslyEvent event;
  const F1TicketPage({super.key, required this.event});

  @override
  State<F1TicketPage> createState() => _F1TicketPageState();
}

class _F1TicketPageState extends State<F1TicketPage> {
  static const int _maxCompare = 3;

  late int _circuitIdx;
  String _ticketType = 'ga_grandstand';
  int _zoneIdx = 0;
  int _durationDays = 3;
  final Map<String, int> _qty = {};
  bool _isAddingToCart = false;

  final Set<String> _compareKeys = {};
  String? _openExpFilterTab;
  String? _expDayFilter;
  bool _expFilterGrandstand = false;
  bool _expFilterPaddockClub = false;
  bool _expFilterHospitality = false;
  late double _expMinPrice;
  late double _expMaxPrice;
  late RangeValues _expPriceRange;
  final TransformationController _mapTransformCtrl = TransformationController();

  @override
  void initState() {
    super.initState();
    _circuitIdx = _detectInitialCircuitIndex(widget.event);
    _initExperiencePriceRange();
  }

  @override
  void dispose() {
    _mapTransformCtrl.dispose();
    super.dispose();
  }

  int _detectInitialCircuitIndex(PasslyEvent ev) {
    final hay = '${ev.title} ${ev.venue} ${ev.location}'.toLowerCase();
    if (hay.contains('silverstone') ||
        hay.contains('british') ||
        hay.contains('uk')) {
      return _f1Circuits.indexWhere((c) => c.key == 'silverstone');
    }
    if (hay.contains('monza') ||
        hay.contains('italy') ||
        hay.contains('italia')) {
      return _f1Circuits.indexWhere((c) => c.key == 'monza');
    }
    return 0;
  }

  _F1CircuitConfig get _circuit => _f1Circuits[_circuitIdx];

  String get _experiencesZoneId {
    final matches = _circuit.zones.where((z) => z.type == 'experiences');
    if (matches.isNotEmpty) return matches.first.id;
    return '${_circuit.key}-paddock';
  }

  String? _findExperienceZoneIdForVariant(String variantId) {
    for (final z in _circuit.zones.where((z) => z.type == 'experiences')) {
      if (z.variants.any((v) => v.id == variantId)) {
        return z.id;
      }
    }
    return _experiencesZoneId;
  }

  List<_TicketVariant> get _allExperienceVariants {
    final list = <_TicketVariant>[];
    for (final z in _circuit.zones.where((z) => z.type == 'experiences')) {
      list.addAll(z.variants);
    }
    return list;
  }

  void _initExperiencePriceRange() {
    final exps = _allExperienceVariants;
    if (exps.isEmpty) {
      _expMinPrice = 0;
      _expMaxPrice = 100000000;
    } else {
      int minP = exps.map((v) => _unitPrice(v)).reduce(min);
      int maxP = exps.map((v) => _unitPrice(v)).reduce(max);
      _expMinPrice = minP.toDouble();
      _expMaxPrice = maxP > minP ? maxP.toDouble() : (minP + 1000000).toDouble();
    }
    _expPriceRange = RangeValues(_expMinPrice, _expMaxPrice);
  }

  void _resetExperienceFilters() {
    setState(() {
      _expDayFilter = null;
      _expFilterGrandstand = false;
      _expFilterPaddockClub = false;
      _expFilterHospitality = false;
      _openExpFilterTab = null;
      _initExperiencePriceRange();
    });
  }

  void _zoomTrackMap(double factor) {
    final current = _mapTransformCtrl.value.clone();
    final currentScale = current.getMaxScaleOnAxis();
    final nextScale = (currentScale * factor).clamp(1.0, 3.0);
    final appliedFactor = nextScale / currentScale;
    current.scaleByDouble(appliedFactor, appliedFactor, 1.0, 1.0);
    setState(() {
      _mapTransformCtrl.value = current;
    });
  }

  void _resetTrackMapZoom() {
    setState(() {
      _mapTransformCtrl.value = Matrix4.identity();
    });
  }

  List<String> get _experienceDays {
    final set = <String>{};
    for (final v in _allExperienceVariants) {
      set.add(v.daysLabel);
    }
    return set.toList();
  }

  List<_TicketVariant> get _filteredExperienceVariants {
    final anyAccess =
        _expFilterGrandstand || _expFilterPaddockClub || _expFilterHospitality;
    return _allExperienceVariants.where((v) {
      final p = _unitPrice(v);
      if (p < _expPriceRange.start.round() || p > _expPriceRange.end.round()) {
        return false;
      }
      if (_expDayFilter != null && v.daysLabel != _expDayFilter) {
        return false;
      }
      if (anyAccess) {
        final matchGrandstand =
            _expFilterGrandstand && v.accessTags.contains('Grandstand');
        final matchPaddock =
            _expFilterPaddockClub && v.accessTags.contains('Paddock Club');
        final matchHospitality =
            _expFilterHospitality && v.accessTags.contains('Hospitality');
        if (!matchGrandstand && !matchPaddock && !matchHospitality) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<_CircuitZone> get _visibleZones =>
      _circuit.zones.where((z) => z.type == _ticketType).toList();

  _CircuitZone get _activeZone {
    final list = _visibleZones;
    if (list.isEmpty) return _circuit.zones.first;
    final safeIdx = _zoneIdx.clamp(0, list.length - 1);
    return list[safeIdx];
  }

  void _selectTicketType(String type) {
    setState(() {
      _ticketType = type;
      _zoneIdx = 0;
      if (type == 'experiences') {
        _initExperiencePriceRange();
      }
    });
  }

  int _unitPrice(_TicketVariant v) =>
      _durationDays == 3 ? v.price3Day : v.price1Day;

  String _itemKey(_TicketVariant v, {String? zoneId}) =>
      '${_circuit.key}|$_durationDays|${zoneId ?? _activeZone.id}|${v.id}';

  int get _totalTickets => _qty.values.fold(0, (a, b) => a + b);

  int get _totalPrice {
    var sum = 0;
    for (final c in _f1Circuits) {
      for (final z in c.zones) {
        for (final v in z.variants) {
          for (final days in const [1, 3]) {
            final k = '${c.key}|$days|${z.id}|${v.id}';
            final count = _qty[k] ?? 0;
            if (count > 0) {
              final p = days == 3 ? v.price3Day : v.price1Day;
              sum += count * p;
            }
          }
        }
      }
    }
    return sum;
  }

  void _changeQty(_TicketVariant v, int delta, {String? zoneId}) {
    if (v.soldOut) return;
    final resolvedZoneId = zoneId ??
        (_ticketType == 'experiences'
            ? _findExperienceZoneIdForVariant(v.id)
            : _activeZone.id);
    final k = _itemKey(v, zoneId: resolvedZoneId);
    final curr = _qty[k] ?? 0;
    final next = (curr + delta).clamp(0, 8);
    setState(() {
      if (next == 0) {
        _qty.remove(k);
      } else {
        _qty[k] = next;
      }
    });
  }

  void _toggleCompareVariant(_TicketVariant v) {
    setState(() {
      if (_compareKeys.contains(v.id)) {
        _compareKeys.remove(v.id);
      } else {
        if (_compareKeys.length >= _maxCompare) {
          _compareKeys.remove(_compareKeys.first);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text(
                  'Maksimal 3 paket F1 Experiences untuk dibandingkan.',
                  style: TextStyle(color: _white),
                ),
                backgroundColor: _brownSelected,
                behavior: SnackBarBehavior.floating,
                duration: Duration(seconds: 2),
              ),
            );
        }
        _compareKeys.add(v.id);
      }
    });
  }

  List<_TicketVariant> get _comparedVariants {
    return _allExperienceVariants
        .where((v) => _compareKeys.contains(v.id))
        .toList();
  }

  void _showWhatsIncluded(_TicketVariant v) {
    final items = v.includedItems.isNotEmpty
        ? v.includedItems
        : [
            v.note,
            'Access days: ${v.daysLabel}',
            'Access category: ${v.accessTags.join(", ")}',
          ];
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "WHAT'S INCLUDED?",
              style: TextStyle(
                color: _whiteMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              v.name,
              style: const TextStyle(
                color: _white,
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: items
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        size: 15,
                        color: _white,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(
                            color: _whiteSoft,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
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

  void _openCompareSheet() {
    final selected = _comparedVariants;
    if (selected.length < 2) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Pilih minimal 2 paket untuk membandingkan.',
              style: TextStyle(color: _white),
            ),
            backgroundColor: _brownSelected,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => _ComparePackagesSheetBody(
        circuitName: _circuit.circuitDisplayName,
        durationDays: _durationDays,
        packages: selected,
        unitPriceBuilder: _unitPrice,
        onSelectPackage: (v) {
          _changeQty(v, 1, zoneId: _findExperienceZoneIdForVariant(v.id));
          Navigator.pop(ctx);
        },
      ),
    );
  }

  Future<void> _addToCart() async {
    if (_isAddingToCart || _totalTickets == 0) return;
    setState(() => _isAddingToCart = true);

    try {
      final ev = widget.event;
      final api = PasslyApiService.instance;
      int addedCount = 0;

      for (final c in _f1Circuits) {
        for (final z in c.zones) {
          for (final v in z.variants) {
            for (final days in const [1, 3]) {
              final k = '${c.key}|$days|${z.id}|${v.id}';
              final count = _qty[k] ?? 0;
              if (count <= 0) continue;
              final unit = days == 3 ? v.price3Day : v.price1Day;
              final durLabel = days == 3 ? '3-day pass' : '1-day pass';
              api.addToCart(
                PasslyCartItem(
                  id: '${ev.id}-${c.key}-${z.id}-${v.id}-${days}d-${DateTime.now().microsecondsSinceEpoch}',
                  eventId: ev.id,
                  eventTitle: c.gpTitle,
                  categoryLabel: ev.mainCategory.label,
                  subCategoryLabel: ev.subCategory.label,
                  packageName:
                      '${c.circuitDisplayName} • ${z.label} • ${v.name}',
                  scheduleLabel: '${c.dateLabel} ($durLabel)',
                  unitPriceIdr: unit,
                  quantity: count,
                  facilities: [
                    'Sirkuit: ${c.circuitDisplayName} (${c.locationLabel})',
                    'Zona: ${z.label} — ${v.name}',
                    'Durasi: $durLabel (No booking fees)',
                    if (v.includedItems.isNotEmpty) ...v.includedItems,
                  ],
                ),
              );
              addedCount += count;
            }
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _qty.clear();
        _isAddingToCart = false;
      });

      if (addedCount > 0) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                '$addedCount tiket masuk ke keranjang.',
                style: const TextStyle(color: _white),
              ),
              backgroundColor: _brownAccent,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 1),
            ),
          );
      }

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CartPage()),
      );
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      setState(() => _isAddingToCart = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Gagal memasukkan tiket ke keranjang: $e',
              style: const TextStyle(color: _white),
            ),
            backgroundColor: _brownSelected,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Widget _buildTrackMapCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _panelAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 6),
            child: Row(
              children: [
                const Icon(
                  Icons.map_outlined,
                  size: 16,
                  color: _whiteSoft,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'CIRCUIT MAP • ${_circuit.circuitDisplayName.toUpperCase()}',
                    style: const TextStyle(
                      color: _white,
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                _mapControlBtn(
                  icon: Icons.my_location,
                  onTap: _resetTrackMapZoom,
                ),
                const SizedBox(width: 4),
                _mapControlBtn(
                  icon: Icons.add,
                  onTap: () => _zoomTrackMap(1.25),
                ),
                const SizedBox(width: 4),
                _mapControlBtn(
                  icon: Icons.remove,
                  onTap: () => _zoomTrackMap(0.8),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(14)),
            child: SizedBox(
              height: 195,
              width: double.infinity,
              child: Stack(
                children: [
                  InteractiveViewer(
                    transformationController: _mapTransformCtrl,
                    minScale: 1.0,
                    maxScale: 3.0,
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _F1TrackMapPainter(circuitKey: _circuit.key),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _bg.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _borderColor),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _MapLegendDot(
                            color: _brownMarker,
                            label: 'F1® Experiences',
                          ),
                          SizedBox(width: 10),
                          _MapLegendDot(
                            color: _whiteSoft,
                            label: 'Grandstand',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapControlBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: _borderColor),
        ),
        child: Icon(icon, size: 15, color: _white),
      ),
    );
  }

  Widget _buildExperiencesSection() {
    final expList = _filteredExperienceVariants;
    final activeAccessCount = (_expFilterGrandstand ? 1 : 0) +
        (_expFilterPaddockClub ? 1 : 0) +
        (_expFilterHospitality ? 1 : 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTrackMapCard(),
        Container(
          decoration: BoxDecoration(
            color: _panelAlt,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                child: Row(
                  children: [
                    const Text(
                      'Filters',
                      style: TextStyle(
                        color: _white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: _resetExperienceFilters,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _white,
                        side: const BorderSide(color: _borderColor),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        visualDensity: VisualDensity.compact,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Reset All',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Text(
                      'Price:',
                      style: TextStyle(color: _whiteSoft, fontSize: 11.5),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${_idr(_expPriceRange.start.round())} – ${_idr(_expPriceRange.end.round())}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: _brownAccent,
                  inactiveTrackColor: _borderColor,
                  thumbColor: _white,
                  overlayColor: _brownAccent.withValues(alpha: 0.25),
                  trackHeight: 3,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 7),
                ),
                child: RangeSlider(
                  values: _expPriceRange,
                  min: _expMinPrice,
                  max: _expMaxPrice,
                  onChanged: (values) =>
                      setState(() => _expPriceRange = values),
                ),
              ),
              const Divider(color: _borderColor, height: 1),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() {
                        _openExpFilterTab =
                            _openExpFilterTab == 'DAYS' ? null : 'DAYS';
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: _openExpFilterTab == 'DAYS'
                              ? _cardBg
                              : Colors.transparent,
                          border: const Border(
                            right: BorderSide(color: _borderColor),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _expDayFilter != null ? 'DAYS (1)' : 'DAYS',
                              style: const TextStyle(
                                color: _white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _openExpFilterTab == 'DAYS'
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: _whiteSoft,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() {
                        _openExpFilterTab =
                            _openExpFilterTab == 'ACCESS' ? null : 'ACCESS';
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        color: _openExpFilterTab == 'ACCESS'
                            ? _cardBg
                            : Colors.transparent,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              activeAccessCount > 0
                                  ? 'ACCESS ($activeAccessCount)'
                                  : 'ACCESS',
                              style: const TextStyle(
                                color: _white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _openExpFilterTab == 'ACCESS'
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: _whiteSoft,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_openExpFilterTab == 'DAYS') ...[
                const Divider(color: _borderColor, height: 1),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All Days'),
                        selected: _expDayFilter == null,
                        onSelected: (_) =>
                            setState(() => _expDayFilter = null),
                        selectedColor: _brownAccent,
                        backgroundColor: _panel,
                        side: BorderSide(
                          color: _expDayFilter == null
                              ? _white
                              : _borderColor,
                        ),
                        labelStyle: const TextStyle(
                          color: _white,
                          fontSize: 12,
                        ),
                      ),
                      ..._experienceDays.map((day) {
                        final sel = _expDayFilter == day;
                        return ChoiceChip(
                          label: Text(day),
                          selected: sel,
                          onSelected: (_) => setState(() {
                            _expDayFilter = sel ? null : day;
                          }),
                          selectedColor: _brownAccent,
                          backgroundColor: _panel,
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
                ),
              ],
              if (_openExpFilterTab == 'ACCESS') ...[
                const Divider(color: _borderColor, height: 1),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Column(
                    children: [
                      _expSwitchRow(
                        label: 'Grandstand',
                        value: _expFilterGrandstand,
                        onChanged: (v) =>
                            setState(() => _expFilterGrandstand = v),
                      ),
                      _expSwitchRow(
                        label: 'Paddock Club',
                        value: _expFilterPaddockClub,
                        onChanged: (v) =>
                            setState(() => _expFilterPaddockClub = v),
                      ),
                      _expSwitchRow(
                        label: 'Hospitality',
                        value: _expFilterHospitality,
                        onChanged: (v) =>
                            setState(() => _expFilterHospitality = v),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '${expList.length} Options Available • ${_circuit.circuitDisplayName.toUpperCase()}',
          style: const TextStyle(
            color: _whiteSoft,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        if (expList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _panel,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _borderColor),
            ),
            child: const Text(
              'Tidak ada paket F1® Experiences yang sesuai filter.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _whiteSoft, fontSize: 12.5),
            ),
          )
        else
          ...expList.map((v) {
            final zoneId = _findExperienceZoneIdForVariant(v.id);
            final count = _qty[_itemKey(v, zoneId: zoneId)] ?? 0;
            final isCompared = _compareKeys.contains(v.id);
            final price = _unitPrice(v);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _panel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isCompared || count > 0 ? _white : _borderColor,
                  width: isCompared || count > 0 ? 1.5 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v.name,
                              style: const TextStyle(
                                color: _white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              v.daysLabel.toUpperCase(),
                              style: const TextStyle(
                                color: _whiteMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _toggleCompareVariant(v),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isCompared
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                size: 17,
                                color: isCompared ? _white : _whiteMuted,
                              ),
                              const SizedBox(width: 5),
                              const Text(
                                'Compare Package',
                                style: TextStyle(
                                  color: _white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    v.note,
                    style: const TextStyle(color: _whiteMuted, fontSize: 11.5),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _showWhatsIncluded(v),
                    child: const Text(
                      "What's Included?",
                      style: TextStyle(
                        color: _whiteSoft,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor: _whiteSoft,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        _idr(price),
                        style: const TextStyle(
                          color: _white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                      const Spacer(),
                      if (v.soldOut)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _cardBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'SOLD OUT',
                            style: TextStyle(
                              color: _whiteMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _QtyCircleBtn(
                              icon: Icons.remove,
                              onTap: count > 0
                                  ? () => _changeQty(v, -1, zoneId: zoneId)
                                  : null,
                            ),
                            SizedBox(
                              width: 28,
                              child: Text(
                                '$count',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: _white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            _QtyCircleBtn(
                              icon: Icons.add,
                              filledBrown: true,
                              onTap: () => _changeQty(v, 1, zoneId: zoneId),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _expSwitchRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: _white,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: _white,
          activeTrackColor: _brownAccent,
          inactiveThumbColor: _whiteSoft,
          inactiveTrackColor: _cardBg,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = PasslyApiService.instance.totalCartCount;
    final visibleZones = _visibleZones;
    final activeZone = _activeZone;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _appBarBg,
        foregroundColor: _white,
        title: const Text(
          'Formula 1® Tickets',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            ).then((_) {
              if (mounted) setState(() {});
            }),
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Text(
            _circuit.gpTitle,
            style: const TextStyle(
              color: _white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_circuit.dateLabel} • ${_circuit.locationLabel}',
            style: const TextStyle(color: _whiteMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'SIRKUIT FORMULA 1',
            style: TextStyle(
              color: _whiteSoft,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _brownAccent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _white),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check, color: _white, size: 15),
                const SizedBox(width: 6),
                Text(
                  _circuit.circuitDisplayName,
                  style: const TextStyle(
                    color: _white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            '1. PILIH JENIS TIKET',
            style: TextStyle(
              color: _whiteSoft,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _TypeCard(
                  title: 'General Admission & Grandstand',
                  subtitle: '1-day & 3-day pass',
                  selected: _ticketType == 'ga_grandstand',
                  onTap: () => _selectTicketType('ga_grandstand'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TypeCard(
                  title: 'F1® Experiences',
                  subtitle: 'Hospitality & Paddock Club',
                  selected: _ticketType == 'experiences',
                  onTap: () => _selectTicketType('experiences'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (_ticketType == 'ga_grandstand') ...[
            Text(
              '2. PILIH ZONA SIRKUIT (${_circuit.circuitDisplayName.toUpperCase()})',
              style: const TextStyle(
                color: _whiteSoft,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(visibleZones.length, (i) {
                final z = visibleZones[i];
                final selected =
                    i == _zoneIdx.clamp(0, visibleZones.length - 1);
                return GestureDetector(
                  onTap: () => setState(() => _zoneIdx = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? _brownAccent : _panel,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? _white : _borderColor,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (selected) ...[
                          const Icon(Icons.check, color: _white, size: 15),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          z.label,
                          style: const TextStyle(
                            color: _white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
          ],
          const Text(
            '3. PILIH DURASI PASS (NO BOOKING FEES)',
            style: TextStyle(
              color: _whiteSoft,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _DurationPill(
                  label: '1-day pass',
                  selected: _durationDays == 1,
                  onTap: () {
                    setState(() {
                      _durationDays = 1;
                      if (_ticketType == 'experiences') {
                        _initExperiencePriceRange();
                      }
                    });
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DurationPill(
                  label: '3-day pass',
                  selected: _durationDays == 3,
                  onTap: () {
                    setState(() {
                      _durationDays = 3;
                      if (_ticketType == 'experiences') {
                        _initExperiencePriceRange();
                      }
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (_ticketType == 'experiences')
            _buildExperiencesSection()
          else ...[
            Text(
              'VARIAN • ${activeZone.label.toUpperCase()} (${_circuit.circuitDisplayName.toUpperCase()})',
              style: const TextStyle(
                color: _white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              activeZone.description,
              style: const TextStyle(color: _whiteMuted, fontSize: 11.5),
            ),
            const SizedBox(height: 10),
            ...activeZone.variants.map((v) {
              final count = _qty[_itemKey(v)] ?? 0;
              final price = _unitPrice(v);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _panel,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: count > 0 ? _white : _borderColor,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            v.name,
                            style: const TextStyle(
                              color: _white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            v.note,
                            style: const TextStyle(
                              color: _whiteMuted,
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _idr(price),
                            style: const TextStyle(
                              color: _white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (v.soldOut)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'SOLD OUT',
                          style: TextStyle(
                            color: _whiteMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _QtyCircleBtn(
                            icon: Icons.remove,
                            onTap: count > 0 ? () => _changeQty(v, -1) : null,
                          ),
                          SizedBox(
                            width: 28,
                            child: Text(
                              '$count',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          _QtyCircleBtn(
                            icon: Icons.add,
                            filledBrown: true,
                            onTap: () => _changeQty(v, 1),
                          ),
                        ],
                      ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: _appBarBg,
          border: Border(top: BorderSide(color: _borderColor)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_ticketType == 'experiences' && _compareKeys.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: const BoxDecoration(
                    color: _cardBg,
                    border: Border(bottom: BorderSide(color: _borderColor)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Compare (${_compareKeys.length}/$_maxCompare): ${_comparedVariants.map((e) => e.name).join(' vs ')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(_compareKeys.clear),
                        child: const Text(
                          'Reset',
                          style: TextStyle(color: _whiteSoft, fontSize: 11.5),
                        ),
                      ),
                      ElevatedButton(
                        onPressed:
                            _compareKeys.length >= 2 ? _openCompareSheet : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brownAccent,
                          foregroundColor: _white,
                          disabledBackgroundColor: _panel,
                          disabledForegroundColor: _whiteMuted,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          _compareKeys.length >= 2
                              ? 'Compare (${_compareKeys.length})'
                              : 'Pilih 2+',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_totalTickets tiket dipilih',
                          style: const TextStyle(
                            color: _whiteSoft,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          _idr(_totalPrice),
                          style: const TextStyle(
                            color: _white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16.5,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: (_totalTickets == 0 || _isAddingToCart)
                          ? null
                          : _addToCart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _brownAccent,
                        disabledBackgroundColor: _cardBg,
                        foregroundColor: _white,
                        disabledForegroundColor: _whiteMuted,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isAddingToCart
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _white,
                              ),
                            )
                          : const Text(
                              'Masukkan ke Keranjang',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComparePackagesSheetBody extends StatefulWidget {
  final String circuitName;
  final int durationDays;
  final List<_TicketVariant> packages;
  final int Function(_TicketVariant) unitPriceBuilder;
  final void Function(_TicketVariant) onSelectPackage;

  const _ComparePackagesSheetBody({
    required this.circuitName,
    required this.durationDays,
    required this.packages,
    required this.unitPriceBuilder,
    required this.onSelectPackage,
  });

  @override
  State<_ComparePackagesSheetBody> createState() =>
      _ComparePackagesSheetBodyState();
}

class _ComparePackagesSheetBodyState extends State<_ComparePackagesSheetBody> {
  final ScrollController _scrollCtrl = ScrollController();
  bool _canScrollLeft = false;
  bool _canScrollRight = false;

  static const double _cardWidth = 240;
  static const double _cardGap = 12;
  static const double _stepOffset = _cardWidth + _cardGap;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_syncScrollButtons);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncScrollButtons());
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_syncScrollButtons);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _syncScrollButtons() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    final nextLeft = pos.pixels > 4;
    final nextRight =
        pos.maxScrollExtent > 4 && pos.pixels < (pos.maxScrollExtent - 4);
    if (nextLeft != _canScrollLeft || nextRight != _canScrollRight) {
      setState(() {
        _canScrollLeft = nextLeft;
        _canScrollRight = nextRight;
      });
    }
  }

  void _scrollBy(double delta) {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    final target = (pos.pixels + delta).clamp(0.0, pos.maxScrollExtent);
    _scrollCtrl.animateTo(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildSwipeBtn({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled
            ? _cardBg.withValues(alpha: 0.95)
            : _panelAlt.withValues(alpha: 0.65),
        shape: CircleBorder(
          side: BorderSide(
            color: enabled ? _white : _borderColor,
          ),
        ),
        elevation: enabled ? 4 : 0,
        child: InkWell(
          onTap: enabled ? onTap : null,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              icon,
              color: enabled ? _white : _whiteMuted,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final durLabel = widget.durationDays == 3 ? '3-day pass' : '1-day pass';

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'COMPARE F1® EXPERIENCES PACKAGES',
                          style: TextStyle(
                            color: _white,
                            fontWeight: FontWeight.w900,
                            fontSize: 14.5,
                          ),
                        ),
                        Text(
                          '${widget.circuitName} • $durLabel',
                          style: const TextStyle(
                            color: _whiteSoft,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: _white),
                  ),
                ],
              ),
              const Divider(color: _borderColor, height: 14),
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ListView.separated(
                      controller: _scrollCtrl,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: widget.packages.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: _cardGap),
                      itemBuilder: (ctx, i) {
                        final v = widget.packages[i];
                        final price = widget.unitPriceBuilder(v);
                        final inc = v.includedItems.isNotEmpty
                            ? v.includedItems
                            : [v.note];

                        return SizedBox(
                          width: _cardWidth,
                          child: SingleChildScrollView(
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: _panel,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: _borderColor),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    v.name,
                                    style: const TextStyle(
                                      color: _white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _idr(price),
                                    style: const TextStyle(
                                      color: _white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const Divider(color: _borderColor, height: 16),
                                  const Text(
                                    'DAYS',
                                    style: TextStyle(
                                      color: _whiteMuted,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    v.daysLabel,
                                    style: const TextStyle(
                                      color: _white,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'ACCESS',
                                    style: TextStyle(
                                      color: _whiteMuted,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    v.accessTags.join(' • '),
                                    style: const TextStyle(
                                      color: _white,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    "WHAT'S INCLUDED",
                                    style: TextStyle(
                                      color: _whiteMuted,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  ...inc.map(
                                    (line) => Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(
                                        '• $line',
                                        style: const TextStyle(
                                          color: _whiteSoft,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: v.soldOut
                                          ? null
                                          : () => widget.onSelectPackage(v),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _brownAccent,
                                        foregroundColor: _white,
                                        disabledBackgroundColor: _cardBg,
                                        disabledForegroundColor: _whiteMuted,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: Text(
                                        v.soldOut
                                            ? 'SOLD OUT'
                                            : 'Pilih Paket (+1)',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12.5,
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
                    Positioned(
                      left: 0,
                      child: _buildSwipeBtn(
                        icon: Icons.chevron_left,
                        enabled: _canScrollLeft,
                        tooltip: 'Geser ke kiri',
                        onTap: () => _scrollBy(-_stepOffset),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: _buildSwipeBtn(
                        icon: Icons.chevron_right,
                        enabled: _canScrollRight,
                        tooltip: 'Geser ke kanan',
                        onTap: () => _scrollBy(_stepOffset),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapLegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _MapLegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: _whiteSoft,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _F1TrackMapPainter extends CustomPainter {
  final String circuitKey;
  const _F1TrackMapPainter({required this.circuitKey});

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = _white.withValues(alpha: 0.08);
    for (double x = 12; x < size.width; x += 14) {
      for (double y = 12; y < size.height; y += 14) {
        canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
      }
    }

    final w = size.width;
    final h = size.height;

    final trackOuter = Paint()
      ..color = _white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final trackInner = Paint()
      ..color = _panelAlt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final expBlockPaint = Paint()..color = _brownMarker;
    final stdBlockPaint = Paint()..color = _whiteMuted;

    final path = Path();

    if (circuitKey == 'silverstone') {
      path.moveTo(w * 0.22, h * 0.30);
      path.lineTo(w * 0.44, h * 0.26);
      path.quadraticBezierTo(w * 0.50, h * 0.25, w * 0.55, h * 0.30);
      path.lineTo(w * 0.78, h * 0.56);
      path.quadraticBezierTo(w * 0.82, h * 0.62, w * 0.74, h * 0.68);
      path.lineTo(w * 0.64, h * 0.78);
      path.quadraticBezierTo(w * 0.58, h * 0.84, w * 0.50, h * 0.76);
      path.lineTo(w * 0.42, h * 0.64);
      path.quadraticBezierTo(w * 0.38, h * 0.56, w * 0.42, h * 0.48);
      path.lineTo(w * 0.34, h * 0.44);
      path.lineTo(w * 0.24, h * 0.66);
      path.quadraticBezierTo(w * 0.20, h * 0.72, w * 0.17, h * 0.62);
      path.lineTo(w * 0.17, h * 0.36);
      path.quadraticBezierTo(w * 0.17, h * 0.30, w * 0.22, h * 0.30);

      canvas.drawPath(path, trackOuter);
      canvas.drawPath(path, trackInner);

      canvas.drawRect(Rect.fromLTWH(w * 0.26, h * 0.19, 26, 6), expBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.44, h * 0.18, 22, 6), expBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.55, h * 0.79, 28, 6), expBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.45, h * 0.69, 22, 6), expBlockPaint);

      canvas.drawRect(Rect.fromLTWH(w * 0.11, h * 0.42, 6, 22), stdBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.64, h * 0.34, 18, 6), stdBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.73, h * 0.70, 18, 6), stdBlockPaint);
    } else if (circuitKey == 'monza') {
      path.moveTo(w * 0.20, h * 0.70);
      path.lineTo(w * 0.74, h * 0.70);
      path.quadraticBezierTo(w * 0.84, h * 0.68, w * 0.80, h * 0.54);
      path.lineTo(w * 0.68, h * 0.32);
      path.quadraticBezierTo(w * 0.63, h * 0.24, w * 0.54, h * 0.26);
      path.lineTo(w * 0.32, h * 0.26);
      path.quadraticBezierTo(w * 0.24, h * 0.28, w * 0.26, h * 0.40);
      path.lineTo(w * 0.20, h * 0.54);
      path.quadraticBezierTo(w * 0.14, h * 0.66, w * 0.20, h * 0.70);

      canvas.drawPath(path, trackOuter);
      canvas.drawPath(path, trackInner);

      canvas.drawRect(Rect.fromLTWH(w * 0.36, h * 0.74, 34, 6), expBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.68, h * 0.74, 24, 6), expBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.40, h * 0.18, 26, 6), stdBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.78, h * 0.42, 6, 20), stdBlockPaint);
    } else {
      path.moveTo(w * 0.22, h * 0.68);
      path.lineTo(w * 0.68, h * 0.68);
      path.quadraticBezierTo(w * 0.78, h * 0.68, w * 0.78, h * 0.54);
      path.lineTo(w * 0.78, h * 0.34);
      path.quadraticBezierTo(w * 0.78, h * 0.24, w * 0.66, h * 0.24);
      path.lineTo(w * 0.46, h * 0.24);
      path.lineTo(w * 0.42, h * 0.38);
      path.lineTo(w * 0.26, h * 0.38);
      path.quadraticBezierTo(w * 0.18, h * 0.38, w * 0.18, h * 0.50);
      path.lineTo(w * 0.18, h * 0.62);
      path.quadraticBezierTo(w * 0.18, h * 0.68, w * 0.22, h * 0.68);

      canvas.drawPath(path, trackOuter);
      canvas.drawPath(path, trackInner);

      canvas.drawRect(Rect.fromLTWH(w * 0.38, h * 0.72, 36, 6), expBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.72, h * 0.72, 22, 6), expBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.52, h * 0.16, 26, 6), stdBlockPaint);
      canvas.drawRect(Rect.fromLTWH(w * 0.12, h * 0.44, 6, 22), stdBlockPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _F1TrackMapPainter oldDelegate) =>
      oldDelegate.circuitKey != circuitKey;
}

class _TypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _TypeCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? _brownAccent : _panel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? _white : _borderColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: _white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle_outline,
                    color: _white,
                    size: 18,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: const TextStyle(color: _whiteSoft, fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DurationPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? _brownAccent : _panel,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? _white : _borderColor,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              const Icon(Icons.check, color: _white, size: 16),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(
                color: _white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool filledBrown;

  const _QtyCircleBtn({
    required this.icon,
    required this.onTap,
    this.filledBrown = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: filledBrown && enabled ? _brownAccent : _cardBg,
          shape: BoxShape.circle,
          border: Border.all(
            color: filledBrown && enabled ? _white : _borderColor,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? _white : _whiteMuted,
        ),
      ),
    );
  }
}