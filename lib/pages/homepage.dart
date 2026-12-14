import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';
import 'cartpage.dart';
import 'event_details_page.dart';
import 'loginpage.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedMainFilter = 'All';
  String _selectedSubFilter = 'Semua';

  static const List<String> _mainFilters = [
    'All',
    'Entertainment',
    'Sport',
  ];

  static const List<String> _sportSubFilters = [
    'Semua',
    'Formula 1',
    'FIFA World Cup',
    'Wimbledon',
  ];

  bool get _showSportSubMenu => _selectedMainFilter == 'Sport';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PasslyEvent> get _filteredEvents {
    final q = _searchController.text.trim().toLowerCase();

    return kPasslyDefaultEvents2026.where((ev) {
      final matchesMain = switch (_selectedMainFilter) {
        'All' => true,
        'Entertainment' => ev.mainCategory == PasslyMainCategory.entertainment,
        'Sport' => ev.mainCategory == PasslyMainCategory.sport,
        _ => true,
      };
      if (!matchesMain) return false;

      if (_showSportSubMenu) {
        final matchesSportSub = switch (_selectedSubFilter) {
          'Semua' => true,
          'Formula 1' => ev.subCategory == PasslySubCategory.formula1,
          'FIFA World Cup' => ev.subCategory == PasslySubCategory.fifaWorldCup,
          'Wimbledon' => ev.subCategory == PasslySubCategory.wimbledonTennis,
          _ => true,
        };
        if (!matchesSportSub) return false;
      }

      if (q.isEmpty) return true;
      final hay =
          '${ev.title} ${ev.subtitle} ${ev.venue} ${ev.location} ${ev.dateLabel}'
              .toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  String _subBadgeText(PasslySubCategory sub) {
    switch (sub) {
      case PasslySubCategory.formula1:
        return 'F1';
      case PasslySubCategory.fifaWorldCup:
        return 'FIFA';
      case PasslySubCategory.wimbledonTennis:
        return 'TENNIS';
      case PasslySubCategory.concert2026:
        return 'KONSER';
      case PasslySubCategory.cinema:
        return 'BIOSKOP';
    }
  }

  Color _subBadgeColor(PasslySubCategory sub) {
    switch (sub) {
      case PasslySubCategory.formula1:
        return const Color(0xFFDC2626);
      case PasslySubCategory.fifaWorldCup:
        return const Color(0xFF2563EB);
      case PasslySubCategory.wimbledonTennis:
        return const Color(0xFF15803D);
      case PasslySubCategory.concert2026:
        return const Color(0xFF9333EA);
      case PasslySubCategory.cinema:
        return const Color(0xFFDB2777);
    }
  }

  String _formatShortIdr(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Mulai Rp ${buf.toString()}';
  }

  int _crossAxisCountForWidth(double width) {
    if (width >= 1100) return 4;
    if (width >= 760) return 3;
    return 2;
  }

  List<String> _posterCandidates(PasslyEvent ev) {
    final raw = ev.assetPath.trim();
    final candidates = <String>[];

    void addPath(String p) {
      if (p.isEmpty) return;
      final cleaned = p.startsWith('assets/') ? p.substring(7) : p;
      if (!candidates.contains(cleaned)) candidates.add(cleaned);
      final withAssets = 'assets/$cleaned';
      if (!candidates.contains(withAssets)) candidates.add(withAssets);
    }

    addPath(raw);

    switch (ev.id) {
      case 'mov-obsession':
        addPath('poster/images/obsession.jpg');
        break;
      case 'mov-annabell':
        addPath('poster/images/annabel.jpg');
        break;
      case 'mov-evil-dead-burn':
        addPath('poster/images/evil_dead.jpg');
        break;
      case 'conc-eras-2026':
        addPath('poster/images/eras_tour.jpg');
        break;
      case 'conc-guts-2026':
        addPath('poster/images/olivia.jpg');
        addPath('poster/images/coldplay.jpg');
        break;
      case 'f1-sg-2026':
        addPath('poster/images/f1_singapore.jpg');
        break;
      case 'f1-gb-2026':
        addPath('poster/images/f1_silverstone.jpg');
        break;
      case 'f1-it-2026':
        addPath('poster/images/f1_monza.jpg');
        break;
      case 'fifa-wc-2026':
        addPath('poster/images/football.jpg');
        break;
      case 'wimbledon-2026':
        addPath('poster/images/tennis.jpg');
        break;
      default:
        break;
    }

    return candidates;
  }

  Widget _buildSingleAsset(String path, Widget onErrorWidget) {
    final webPath = path.startsWith('assets/') ? path : 'assets/$path';
    if (kIsWeb) {
      return Image.network(
        webPath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => onErrorWidget,
        ),
      );
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Image.asset(
        webPath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => onErrorWidget,
      ),
    );
  }

  Widget _buildPosterImage(PasslyEvent ev) {
    final fallbackBox = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _subBadgeColor(ev.subCategory).withValues(alpha: 0.65),
            const Color(0xFF2E1759),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 36, 12, 10),
      alignment: Alignment.center,
      child: Text(
        ev.title,
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );

    final candidates = _posterCandidates(ev);
    Widget current = fallbackBox;
    for (int i = candidates.length - 1; i >= 0; i--) {
      current = _buildSingleAsset(candidates[i], current);
    }
    return current;
  }

  @override
  Widget build(BuildContext context) {
    final api = PasslyApiService.instance;
    final cartCount = api.totalCartCount;
    final ticketCount = api.issuedTickets.length;
    final events = _filteredEvents;
    final usernameLabel = api.currentUser?.username.isNotEmpty == true
        ? api.currentUser!.username
        : 'user';

    return Scaffold(
      backgroundColor: const Color(0xFF120826),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D0D3B),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PASSLY',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            Text(
              'Hai, $usernameLabel',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              ).then((_) => setState(() {}));
            },
            icon: Badge(
              isLabelVisible: ticketCount > 0,
              label: Text('$ticketCount'),
              child: const Icon(Icons.person_outline),
            ),
            tooltip: 'Profile & QR Tickets',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartPage()),
              ).then((_) => setState(() {}));
            },
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            tooltip: 'Keranjang',
          ),
          IconButton(
            onPressed: () {
              api.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final cols = _crossAxisCountForWidth(constraints.maxWidth);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: Colors.white, fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'Cari',
                  hintStyle:
                      const TextStyle(color: Colors.white54, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF241247),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        BorderSide(color: Colors.white.withValues(alpha: 0.16)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        BorderSide(color: Colors.white.withValues(alpha: 0.16)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFA855F7)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _mainFilters.map((f) {
                  final active = _selectedMainFilter == f;
                  return ChoiceChip(
                    label: Text(active ? '✓ $f' : f),
                    selected: active,
                    onSelected: (_) => setState(() {
                      _selectedMainFilter = f;
                      _selectedSubFilter = 'Semua';
                    }),
                    selectedColor: const Color(0xFF7E22CE),
                    backgroundColor: const Color(0xFF241247),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: active
                            ? const Color(0xFFC084FC)
                            : Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    labelStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  );
                }).toList(),
              ),
              if (_showSportSubMenu) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _sportSubFilters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final sub = _sportSubFilters[idx];
                      final active = _selectedSubFilter == sub;
                      return ChoiceChip(
                        label: Text(active ? '✓ $sub' : sub),
                        selected: active,
                        onSelected: (_) =>
                            setState(() => _selectedSubFilter = sub),
                        selectedColor: const Color(0xFF6D28D9),
                        backgroundColor: const Color(0xFF1D0E3A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: active
                                ? const Color(0xFFD8B4FE)
                                : Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        labelStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 11.5,
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: events.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (_, idx) {
                  final ev = events[idx];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventDetailsPage(event: ev),
                        ),
                      ).then((_) => setState(() {}));
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF211042),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                _buildPosterImage(ev),
                                Positioned(
                                  left: 8,
                                  top: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _subBadgeColor(ev.subCategory),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      _subBadgeText(ev.subCategory),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ev.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${ev.dateLabel} • ${ev.venue}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 10.5,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _formatShortIdr(ev.basePriceIdr),
                                  style: const TextStyle(
                                    color: Color(0xFFC084FC),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}