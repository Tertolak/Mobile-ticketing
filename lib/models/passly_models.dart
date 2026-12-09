class AccountUser {
  final String id;
  final String name;
  final String usernameOrEmail;
  final String password;
  final String role; // 'user' atau 'admin'

  const AccountUser({
    required this.id,
    required this.name,
    required this.usernameOrEmail,
    required this.password,
    required this.role,
  });
}

class TicketTier {
  final String name;
  final String description;
  final int price;

  const TicketTier({
    required this.name,
    required this.description,
    required this.price,
  });
}

class EventItem {
  final String id;
  final String title;
  final String category; // 'Entertainment' atau 'Sport'
  final String subCategory; // 'bioskop', 'konser', 'f1', 'fifa', 'tennis'
  final String location;
  final String date;
  final String posterPath;
  final int basePrice;
  final String? duration;
  final String? rating;
  final List<TicketTier> tiers;

  const EventItem({
    required this.id,
    required this.title,
    required this.category,
    required this.subCategory,
    required this.location,
    required this.date,
    required this.posterPath,
    required this.basePrice,
    this.duration,
    this.rating,
    required this.tiers,
  });
}

class CartItem {
  final EventItem event;
  final String selectedTier;
  final List<String> selectedSeats;
  final int quantity;
  final int totalPrice;
  final String? showtime;

  const CartItem({
    required this.event,
    required this.selectedTier,
    this.selectedSeats = const [],
    required this.quantity,
    required this.totalPrice,
    this.showtime,
  });
}

class OrderRecord {
  final String orderCode;
  final String userName;
  final String paymentMethod; // 'QR' atau 'VA'
  final String? bankName; // 'BCA' atau 'BNI'
  final String vaOrQrCode;
  final int totalAmount;
  final List<CartItem> items;
  String status;

  OrderRecord({
    required this.orderCode,
    required this.userName,
    required this.paymentMethod,
    this.bankName,
    required this.vaOrQrCode,
    required this.totalAmount,
    required this.items,
    this.status = 'Paid / Ready Redeem',
  });
}

class PasslyStore {
  String currentUserName = 'Nisa';
  String currentUserRole = 'user'; // 'user' atau 'admin'
  String currentUserEmail = 'nisa@passly.id';

  // --- TAMBAHAN DAFTAR AKUN (ADMIN & USER) ---
  final List<AccountUser> accounts = [
    const AccountUser(
      id: 'Admin1',
      name: 'Annisa Nur Qalbi',
      usernameOrEmail: 'annisa',
      password: 'admin110',
      role: 'admin',
    ),
    const AccountUser(
      id: 'Admin2',
      name: 'Ibrahim Abdillah',
      usernameOrEmail: 'baim',
      password: 'admin115',
      role: 'admin',
    ),
    const AccountUser(
      id: 'Admin3',
      name: 'Ferdiansa',
      usernameOrEmail: 'ferdi',
      password: 'admin117',
      role: 'admin',
    ),
    const AccountUser(
      id: 'USR-1796352802',
      name: 'nasyaoctarianti',
      usernameOrEmail: 'nasya',
      password: 'No3',
      role: 'user',
    ),
  ];

  final List<CartItem> cart = [];
  final List<OrderRecord> orders = [];

  final List<EventItem> events = [
    const EventItem(
      id: 'bio-1',
      title: 'Evil Dead Burn',
      category: 'Entertainment',
      subCategory: 'bioskop',
      location: 'XXI Plaza Festival, Jakarta',
      date: '12 Des 2026',
      posterPath: 'poster/images/evil_dead.jpg',
      basePrice: 55000,
      duration: '1h 42m',
      rating: '17+',
      tiers: [
        TicketTier(name: 'Regular 2D', description: 'Studio reguler dengan audio Dolby Surround', price: 55000),
        TicketTier(name: 'The Premiere', description: 'Kursi recliner luas dan layanan lounge eksklusif', price: 135000),
      ],
    ),
    const EventItem(
      id: 'bio-2',
      title: 'The Summer I Turned Pretty: Finale',
      category: 'Entertainment',
      subCategory: 'bioskop',
      location: 'CGV Grand Indonesia, Jakarta',
      date: '14 Des 2026',
      posterPath: 'poster/images/summer_pretty.jpg',
      basePrice: 60000,
      duration: '2h 05m',
      rating: '13+',
      tiers: [
        TicketTier(name: 'Regular 2D', description: 'Kursi standar auditorium bioskop', price: 60000),
        TicketTier(name: 'Velvet Class', description: 'Kursi sofa nyaman dengan selimut dan bantal', price: 125000),
      ],
    ),
    const EventItem(
      id: 'kon-1',
      title: 'Taylor Swift | The Eras Tour',
      category: 'Entertainment',
      subCategory: 'konser',
      location: 'National Stadium, Singapore',
      date: '18 Feb 2027',
      posterPath: 'poster/images/eras_tour.jpg',
      basePrice: 2400000,
      tiers: [
        TicketTier(name: 'CAT 4', description: 'Tribun atas dengan pandangan panggung penuh', price: 2400000),
        TicketTier(name: 'Floor / Standing', description: 'Area lantai dekat panggung utama', price: 4800000),
        TicketTier(name: 'VIP Package', description: 'Akses early entry dan merchandise eksklusif', price: 7900000),
      ],
    ),
    const EventItem(
      id: 'kon-2',
      title: 'Olivia Rodrigo - GUTS World Tour',
      category: 'Entertainment',
      subCategory: 'konser',
      location: 'KSPN Arena, Jakarta',
      date: '25 Mar 2027',
      posterPath: 'poster/images/olivia.jpg',
      basePrice: 1850000,
      tiers: [
        TicketTier(name: 'CAT 2', description: 'Tribun samping dengan visibilitas jelas', price: 1850000),
        TicketTier(name: 'Festival A', description: 'Area standing depan stage', price: 3400000),
      ],
    ),
    const EventItem(
      id: 'kon-3',
      title: 'Coldplay - Music of the Spheres',
      category: 'Entertainment',
      subCategory: 'konser',
      location: 'Wembley Stadium, London',
      date: '10 Apr 2027',
      posterPath: 'poster/images/coldplay.jpg',
      basePrice: 2100000,
      tiers: [
        TicketTier(name: 'Standard Seating', description: 'Kursi tribun stadion bernomor', price: 2100000),
        TicketTier(name: 'Infinity / Standing', description: 'Area standing dengan LED wristband', price: 3750000),
      ],
    ),
    const EventItem(
      id: 'f1-1',
      title: 'Formula 1 Singapore Airlines Grand Prix',
      category: 'Sport',
      subCategory: 'f1',
      location: 'Marina Bay Street Circuit',
      date: '18-20 Sep 2027',
      posterPath: 'poster/images/f1_singapore.jpg',
      basePrice: 4600000,
      tiers: [
        TicketTier(name: '3-Day Zone 4 Walkabout', description: 'Akses jalan kaki area sirkuit malam selama 3 hari', price: 4600000),
        TicketTier(name: 'Pit Grandstand', description: 'Kursi tribun menghadap pit lane dan garis start/finish', price: 14500000),
        TicketTier(name: 'F1 Paddock Club™', description: 'Hospitality atas pit lane, gourmet dining, dan pit walk', price: 112000000),
      ],
    ),
    const EventItem(
      id: 'f1-2',
      title: 'Formula 1 British Grand Prix',
      category: 'Sport',
      subCategory: 'f1',
      location: 'Silverstone Circuit, UK',
      date: '04 Jul 2027',
      posterPath: 'poster/images/f1_silverstone.jpg',
      basePrice: 5200000,
      tiers: [
        TicketTier(name: 'General Admission', description: 'Akses area bukit dan tikungan Silverstone', price: 5200000),
        TicketTier(name: 'Hamilton Straight Grandstand', description: 'Pandangan langsung ke lurus utama dan tikungan Copse', price: 12800000),
        TicketTier(name: 'Champions Club', description: 'Lounge hospitality premium dengan akses paddock', price: 56000000),
      ],
    ),
    const EventItem(
      id: 'f1-3',
      title: 'Formula 1 Gran Premio d’Italia Monza',
      category: 'Sport',
      subCategory: 'f1',
      location: 'Autodromo Nazionale Monza, Italy',
      date: '05 Sep 2027',
      posterPath: 'poster/images/f1_monza.jpg',
      basePrice: 4100000,
      tiers: [
        TicketTier(name: 'Prato / General Admission', description: 'Akses taman sirkuit bersejarah Monza', price: 4100000),
        TicketTier(name: 'Tribuna Centrale', description: 'Tribun utama dekat pit building Monza', price: 11900000),
      ],
    ),
    const EventItem(
      id: 'fifa-1',
      title: 'FIFA World Cup Matchday Pass',
      category: 'Sport',
      subCategory: 'fifa',
      location: 'MetLife Stadium & Host Venues',
      date: '19 Jun 2027',
      posterPath: 'poster/images/football.jpg',
      basePrice: 2800000,
      tiers: [
        TicketTier(name: 'Category 3', description: 'Tribun belakang gawang (upper/lower bowl)', price: 2800000),
        TicketTier(name: 'Category 2', description: 'Tribun sudut lapangan dengan sudut pandang luas', price: 5100000),
        TicketTier(name: 'Category 1', description: 'Tribun utama sisi lapangan terbaik', price: 8400000),
      ],
    ),
    const EventItem(
      id: 'ten-1',
      title: 'The Championships, Wimbledon',
      category: 'Sport',
      subCategory: 'tennis',
      location: 'All England Lawn Tennis Club, London',
      date: '02 Jul 2027',
      posterPath: 'poster/images/tennis.jpg',
      basePrice: 2200000,
      tiers: [
        TicketTier(name: 'Grounds Pass', description: 'Akses lapangan luar (outside courts) dan layar Hill', price: 2200000),
        TicketTier(name: 'No.1 Court Ticket', description: 'Tiket pertandingan resmi di No.1 Court', price: 14500000),
        TicketTier(name: 'Centre Court Debenture', description: 'Kursi utama Centre Court dengan akses lounge debenture', price: 34000000),
      ],
    ),
  ];

  int get cartTotalAmount => cart.fold(0, (sum, item) => sum + item.totalPrice);
  int get cartTotalTickets => cart.fold(0, (sum, item) => sum + item.quantity);
}