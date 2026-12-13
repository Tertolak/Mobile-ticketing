import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';
import 'cartpage.dart';
import 'loginpage.dart';
import 'profile_page.dart';
import 'event_details_page.dart';


class HomePage extends StatefulWidget {
  final PasslyStore store;

  const HomePage({super.key, required this.store});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedSubCategory = 'all';
  bool _loadingEvents = true;

    @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    try {
      final events = await ApiService.fetchEvents();
      if (!mounted) return;

      setState(() {
        widget.store.events
          ..clear()
          ..addAll(events);
        _loadingEvents = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadingEvents = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }


  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EventItem> get _filteredEvents {
    final q = _searchController.text.trim().toLowerCase();
    return widget.store.events.where((e) {
      final matchCat = _selectedCategory == 'All' || e.category == _selectedCategory;
      final matchSub = _selectedSubCategory == 'all' || e.subCategory == _selectedSubCategory;
      final matchQuery = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.location.toLowerCase().contains(q) ||
          e.subCategory.toLowerCase().contains(q);
      return matchCat && matchSub && matchQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final events = _filteredEvents;

    return Scaffold(
      backgroundColor: const Color(0xFF120A22),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1238),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PASSLY',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2, fontSize: 18),
            ),
            Text(
              'Hai, ${widget.store.currentUserName} • Cinema, Concert, F1, FIFA & Wimbledon',
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfilePage(store: widget.store)),
              );
              setState(() {});
            },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Cart',
                icon: const Icon(Icons.shopping_bag_outlined),
                onPressed: () async {
                  await Navigator.push(
                    context,
                   MaterialPageRoute(builder: (_) => CartPage(store: widget.store)),
                  );
                  setState(() {});
                },
              ),
              if (widget.store.cartTotalTickets > 0)
                Positioned(
                  right: 6,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.deepPurpleAccent, shape: BoxShape.circle),
                    child: Text(
                      '${widget.store.cartTotalTickets}',
                      style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => LoginPage(store: widget.store)),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF1A1030),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Cari film bioskop, konser, F1, FIFA, Wimbledon, atau lokasi...',
                    hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, color: Colors.purpleAccent),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear, color: Colors.white54),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          ),
                    filled: true,
                    fillColor: const Color(0xFF120A22),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: ['All', 'Entertainment', 'Sport'].map((cat) {
                    final active = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: active,
                        selectedColor: Colors.purpleAccent,
                        backgroundColor: const Color(0xFF120A22),
                        labelStyle: TextStyle(
                          color: active ? Colors.black : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        onSelected: (_) => setState(() {
                          _selectedCategory = cat;
                          _selectedSubCategory = 'all';
                        }),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _subFilterChip('all', 'Semua'),
                      _subFilterChip('bioskop', 'Bioskop'),
                      _subFilterChip('konser', 'Konser'),
                      _subFilterChip('f1', 'Formula 1'),
                      _subFilterChip('fifa', 'FIFA World Cup'),
                      _subFilterChip('tennis', 'Wimbledon'),
                    ],
                  ),
                ),
              ],
            ),
          ),
                  Expanded(
            child: _loadingEvents
                ? const Center(child: CircularProgressIndicator())
                : events.isEmpty
                    ? const Center(
                        child: Text(
                          'Acara tidak ditemukan.',
                          style: TextStyle(color: Colors.white60),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(14),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 260,
                          childAspectRatio: 0.62,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemCount: events.length,
                        itemBuilder: (context, index) => _buildPosterCard(events[index]),
                      ),
          ),
        ]
      ),
    );
  }

  Widget _subFilterChip(String key, String label) {
    final active = _selectedSubCategory == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: active,
        selectedColor: Colors.deepPurpleAccent,
        checkmarkColor: Colors.white,
        backgroundColor: const Color(0xFF251745),
        labelStyle: const TextStyle(color: Colors.white, fontSize: 11),
        onSelected: (_) => setState(() => _selectedSubCategory = key),
      ),
    );
  }

  Widget _buildPosterCard(EventItem event) {
    return GestureDetector(
                 onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EventDetailPage(
              event: event,
              store: widget.store,
            ),
          ),
        );
        setState(() {});
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1238),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.deepPurpleAccent.withValues(alpha: 0.28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.asset(
                      event.posterPath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF2A1952),
                        alignment: Alignment.center,
                        child: const Icon(Icons.broken_image, color: Colors.white38, size: 36),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        event.subCategory.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.purpleAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  if (event.rating != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade700,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          event.rating!,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${event.date} • ${event.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Mulai ${ApiService.formatRupiah(event.basePrice)}',
                    style: const TextStyle(
                      color: Colors.deepPurpleAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}