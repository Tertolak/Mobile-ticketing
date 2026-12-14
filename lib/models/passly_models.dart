enum PasslyMainCategory {
  entertainment('Entertainment'),
  sport('Sport');

  final String label;
  const PasslyMainCategory(this.label);
}

enum PasslySubCategory {
  cinema('Bioskop'),
  concert2026('Konser'),
  formula1('Formula 1'),
  fifaWorldCup('FIFA World Cup'),
  wimbledonTennis('Wimbledon');

  final String label;
  const PasslySubCategory(this.label);
}

class PasslyUser {
  final String id;
  final String name;
  final String username;
  final String email;
  final String role;
  final bool isEmailVerified;

  const PasslyUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.role,
    this.isEmailVerified = true,
  });
}

class PasslyEvent {
  final String id;
  final String title;
  final String subtitle;
  final PasslyMainCategory mainCategory;
  final PasslySubCategory subCategory;
  final String dateLabel;
  final String venue;
  final String location;
  final int basePriceIdr;
  final String assetPath;

  const PasslyEvent({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.mainCategory,
    required this.subCategory,
    required this.dateLabel,
    required this.venue,
    required this.location,
    required this.basePriceIdr,
    required this.assetPath,
  });
}

class PasslyCartItem {
  final String id;
  final String eventId;
  final String eventTitle;
  final String categoryLabel;
  final String subCategoryLabel;
  final String packageName;
  final String scheduleLabel;
  final int unitPriceIdr;
  final int quantity;
  final List<String> facilities;

  const PasslyCartItem({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.categoryLabel,
    required this.subCategoryLabel,
    required this.packageName,
    required this.scheduleLabel,
    required this.unitPriceIdr,
    required this.quantity,
    required this.facilities,
  });

  int get subtotalIdr => unitPriceIdr * quantity;

  PasslyCartItem copyWith({
    String? id,
    String? eventId,
    String? eventTitle,
    String? categoryLabel,
    String? subCategoryLabel,
    String? packageName,
    String? scheduleLabel,
    int? unitPriceIdr,
    int? quantity,
    List<String>? facilities,
  }) {
    return PasslyCartItem(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      eventTitle: eventTitle ?? this.eventTitle,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      subCategoryLabel: subCategoryLabel ?? this.subCategoryLabel,
      packageName: packageName ?? this.packageName,
      scheduleLabel: scheduleLabel ?? this.scheduleLabel,
      unitPriceIdr: unitPriceIdr ?? this.unitPriceIdr,
      quantity: quantity ?? this.quantity,
      facilities: facilities ?? this.facilities,
    );
  }
}

class PasslyIssuedTicket {
  final String bookingCode;
  final String eventId;
  final String eventTitle;
  final String categoryLabel;
  final String subCategoryLabel;
  final String packageName;
  final String scheduleLabel;
  final int quantity;
  final int totalPaidIdr;
  final String paymentMethod;
  final String recipientEmail;
  final bool emailVerified;
  final DateTime issuedAt;
  final List<String> facilities;

  const PasslyIssuedTicket({
    required this.bookingCode,
    required this.eventId,
    required this.eventTitle,
    required this.categoryLabel,
    required this.subCategoryLabel,
    required this.packageName,
    required this.scheduleLabel,
    required this.quantity,
    required this.totalPaidIdr,
    required this.paymentMethod,
    required this.recipientEmail,
    required this.emailVerified,
    required this.issuedAt,
    required this.facilities,
  });

  static String generateUniqueBookingCode({
    required String prefix,
    int index = 0,
    DateTime? timestamp,
  }) {
    final ts = timestamp ?? DateTime.now();
    final cleanPrefix = prefix
        .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
        .toUpperCase();
    final tag = cleanPrefix.isEmpty
        ? 'PSLY'
        : cleanPrefix.substring(0, cleanPrefix.length >= 4 ? 4 : cleanPrefix.length);
    final ms = ts.millisecondsSinceEpoch % 1000000;
    final seq = (index + 1).toString().padLeft(2, '0');
    return 'PSL-$tag-$ms-$seq';
  }
}

const List<PasslyEvent> kPasslyDefaultEvents2026 = [
  PasslyEvent(
    id: 'mov-obsession',
    title: 'Obsession',
    subtitle: 'Drama romansa penuh obsesi di layar lebar',
    mainCategory: PasslyMainCategory.entertainment,
    subCategory: PasslySubCategory.cinema,
    dateLabel: 'Tayang 2026',
    venue: 'Kuningan City & Kota Kasablanca',
    location: 'Jakarta',
    basePriceIdr: 50000,
    assetPath: 'poster/images/obsession.jpg',
  ),
  PasslyEvent(
    id: 'mov-annabell',
    title: 'Annabell',
    subtitle: 'Horor supranatural penuh ketegangan',
    mainCategory: PasslyMainCategory.entertainment,
    subCategory: PasslySubCategory.cinema,
    dateLabel: 'Tayang 2026',
    venue: 'Gandaria City & Kota Kasablanca',
    location: 'Jakarta',
    basePriceIdr: 50000,
    assetPath: 'poster/images/annabel.jpg',
  ),
  PasslyEvent(
    id: 'mov-evil-dead-burn',
    title: 'Evil Dead Burn',
    subtitle: 'Horor brutal penuh teror di studio bioskop',
    mainCategory: PasslyMainCategory.entertainment,
    subCategory: PasslySubCategory.cinema,
    dateLabel: 'Tayang 2026',
    venue: 'Gandaria City & Agora Mall',
    location: 'Jakarta',
    basePriceIdr: 50000,
    assetPath: 'poster/images/evil_dead.jpg',
  ),
  PasslyEvent(
    id: 'conc-eras-2026',
    title: 'The Eras Tour 2026',
    subtitle: 'Tur konser spektakuler lintas era',
    mainCategory: PasslyMainCategory.entertainment,
    subCategory: PasslySubCategory.concert2026,
    dateLabel: '2026',
    venue: 'National Stadium',
    location: 'Singapore',
    basePriceIdr: 2600000,
    assetPath: 'poster/images/eras_tour.jpg',
  ),
  PasslyEvent(
    id: 'conc-guts-2026',
    title: 'GUTS World Tour 2026',
    subtitle: 'Pertunjukan musik live penuh energi',
    mainCategory: PasslyMainCategory.entertainment,
    subCategory: PasslySubCategory.concert2026,
    dateLabel: '2026',
    venue: 'Indoor Arena',
    location: 'Jakarta',
    basePriceIdr: 2600000,
    assetPath: 'poster/images/olivia.jpg',
  ),
  PasslyEvent(
    id: 'f1-sg-2026',
    title: 'Formula 1 Singapore GP 2026',
    subtitle: 'Balapan malam jalan raya paling ikonik',
    mainCategory: PasslyMainCategory.sport,
    subCategory: PasslySubCategory.formula1,
    dateLabel: 'Sep 2026',
    venue: 'Marina Bay Street Circuit',
    location: 'Singapore',
    basePriceIdr: 4500000,
    assetPath: 'poster/images/f1_singapore.jpg',
  ),
  PasslyEvent(
    id: 'f1-gb-2026',
    title: 'Formula 1 British GP 2026',
    subtitle: 'Kecepatan tinggi di sirkuit bersejarah Silverstone',
    mainCategory: PasslyMainCategory.sport,
    subCategory: PasslySubCategory.formula1,
    dateLabel: 'Jul 2026',
    venue: 'Silverstone Circuit',
    location: 'United Kingdom',
    basePriceIdr: 4200000,
    assetPath: 'poster/images/f1_silverstone.jpg',
  ),
  PasslyEvent(
    id: 'f1-it-2026',
    title: 'Formula 1 Italy GP 2026',
    subtitle: 'Temple of Speed di Autodromo Nazionale Monza',
    mainCategory: PasslyMainCategory.sport,
    subCategory: PasslySubCategory.formula1,
    dateLabel: 'Sep 2026',
    venue: 'Autodromo Nazionale Monza',
    location: 'Italy',
    basePriceIdr: 4300000,
    assetPath: 'poster/images/f1_monza.jpg',
  ),
  PasslyEvent(
    id: 'fifa-wc-2026',
    title: 'FIFA World Cup 2026',
    subtitle: 'Turnamen sepak bola dunia resmi',
    mainCategory: PasslyMainCategory.sport,
    subCategory: PasslySubCategory.fifaWorldCup,
    dateLabel: 'Jun–Jul 2026',
    venue: 'Official Stadiums',
    location: 'North America',
    basePriceIdr: 8500000,
    assetPath: 'poster/images/football.jpg',
  ),
  PasslyEvent(
    id: 'wimbledon-2026',
    title: 'Wimbledon Championships 2026',
    subtitle: 'Kejuaraan tenis lapangan rumput paling bergengsi',
    mainCategory: PasslyMainCategory.sport,
    subCategory: PasslySubCategory.wimbledonTennis,
    dateLabel: 'Jul 2026',
    venue: 'All England Lawn Tennis Club',
    location: 'London',
    basePriceIdr: 3500000,
    assetPath: 'poster/images/tennis.jpg',
  ),
];