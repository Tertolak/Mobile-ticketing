enum PasslyCinemaFormat {
  reguler2d('Regular 2D', 50000, 8, [4, 6, 4]),
  premiere('Premiere', 110000, 6, [3, 4, 3]),
  imax('IMAX', 85000, 8, [4, 8, 4]);

  final String label;
  final int price;
  final int rows;
  final List<int> blocks;

  const PasslyCinemaFormat(this.label, this.price, this.rows, this.blocks);
}

class PasslyCinemaShowing {
  final String studio;
  final PasslyCinemaFormat format;
  final List<String> times;

  const PasslyCinemaShowing({
    required this.studio,
    required this.format,
    required this.times,
  });
}

class PasslyCinemaVenue {
  final String name;
  final String area;
  final List<PasslyCinemaShowing> showings;

  const PasslyCinemaVenue({
    required this.name,
    required this.area,
    required this.showings,
  });
}

const List<String> kPasslyImaxVenues = [
  'Gandaria City',
  'Agora Mall',
  'Kota Kasablanca',
  'Lotte',
];

bool passlyVenueSupportsImax(String venueName) {
  final lower = venueName.toLowerCase();
  return kPasslyImaxVenues.any((v) => lower.contains(v.toLowerCase()));
}

const List<PasslyCinemaVenue> kPasslyCinemaVenues = [
  PasslyCinemaVenue(
    name: 'Kuningan City',
    area: 'Jakarta Selatan',
    showings: [
      PasslyCinemaShowing(
        studio: '1',
        format: PasslyCinemaFormat.reguler2d,
        times: ['13:15', '15:45', '18:30', '21:00'],
      ),
      PasslyCinemaShowing(
        studio: 'VIP 2',
        format: PasslyCinemaFormat.premiere,
        times: ['16:15', '19:15'],
      ),
    ],
  ),
  PasslyCinemaVenue(
    name: 'Kota Kasablanca',
    area: 'Jakarta Selatan',
    showings: [
      PasslyCinemaShowing(
        studio: '2',
        format: PasslyCinemaFormat.reguler2d,
        times: ['13:45', '16:15', '19:00', '21:20'],
      ),
      PasslyCinemaShowing(
        studio: 'IMAX',
        format: PasslyCinemaFormat.imax,
        times: ['14:30', '17:30', '20:30'],
      ),
    ],
  ),
  PasslyCinemaVenue(
    name: 'Gandaria City',
    area: 'Jakarta Selatan',
    showings: [
      PasslyCinemaShowing(
        studio: '3',
        format: PasslyCinemaFormat.reguler2d,
        times: ['14:00', '16:30', '19:15', '21:30'],
      ),
      PasslyCinemaShowing(
        studio: 'IMAX',
        format: PasslyCinemaFormat.imax,
        times: ['15:00', '18:00', '20:45'],
      ),
    ],
  ),
  PasslyCinemaVenue(
    name: 'Agora Mall',
    area: 'Jakarta Pusat',
    showings: [
      PasslyCinemaShowing(
        studio: '1',
        format: PasslyCinemaFormat.reguler2d,
        times: ['14:15', '17:00', '19:45'],
      ),
      PasslyCinemaShowing(
        studio: 'IMAX',
        format: PasslyCinemaFormat.imax,
        times: ['15:30', '18:30', '21:10'],
      ),
    ],
  ),
  PasslyCinemaVenue(
    name: 'Lotte',
    area: 'Jakarta Selatan',
    showings: [
      PasslyCinemaShowing(
        studio: '2',
        format: PasslyCinemaFormat.reguler2d,
        times: ['13:30', '16:00', '18:45'],
      ),
      PasslyCinemaShowing(
        studio: 'IMAX',
        format: PasslyCinemaFormat.imax,
        times: ['14:45', '17:45', '20:30'],
      ),
    ],
  ),
];