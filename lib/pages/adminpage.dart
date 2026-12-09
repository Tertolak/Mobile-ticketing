import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';
import 'loginpage.dart';

class AdminPage extends StatefulWidget {
  final PasslyStore store;

  const AdminPage({super.key, required this.store});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _titleCtrl = TextEditingController();
  final _locCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  String _category = 'Entertainment';
  String _subCategory = 'bioskop';
  String _poster = 'poster/images/evil_dead.jpg';

  final List<String> _posterOptions = [
    'poster/images/evil_dead.jpg',
    'poster/images/summer_pretty.jpg',
    'poster/images/eras_tour.jpg',
    'poster/images/olivia.jpg',
    'poster/images/coldplay.jpg',
    'poster/images/f1_singapore.jpg',
    'poster/images/f1_silverstone.jpg',
    'poster/images/f1_monza.jpg',
    'poster/images/football.jpg',
    'poster/images/tennis.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _titleCtrl.dispose();
    _locCtrl.dispose();
    _dateCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _addEvent() {
    if (_titleCtrl.text.trim().isEmpty || _locCtrl.text.trim().isEmpty || _dateCtrl.text.trim().isEmpty) {
      return;
    }
    final price = int.tryParse(_priceCtrl.text.trim()) ?? 100000;
    widget.store.events.insert(
      0,
      EventItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        category: _category,
        subCategory: _subCategory,
        location: _locCtrl.text.trim(),
        date: _dateCtrl.text.trim(),
        posterPath: _poster,
        basePrice: price,
        duration: _subCategory == 'bioskop' ? '1h 45m' : null,
        rating: _subCategory == 'bioskop' ? '13+' : null,
        tiers: [
          TicketTier(name: 'Standard Pass', description: 'Tiket reguler sesuai jadwal', price: price),
          TicketTier(name: 'VIP Pass', description: 'Akses prioritas & posisi terbaik', price: (price * 1.8).round()),
        ],
      ),
    );
    _titleCtrl.clear();
    _locCtrl.clear();
    _dateCtrl.clear();
    _priceCtrl.clear();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Event baru ditambahkan!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120A22),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1238),
        foregroundColor: Colors.white,
        title: const Text('Passly Admin Console', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage(store: widget.store)));
            },
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          indicatorColor: Colors.purpleAccent,
          labelColor: Colors.purpleAccent,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(icon: Icon(Icons.add_box_outlined), text: 'Kelola Event'),
            Tab(icon: Icon(Icons.verified_user_outlined), text: 'Verifikasi Pesanan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: const Color(0xFF1E1238), borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    children: [
                      TextField(
                        controller: _titleCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: _dec('Judul Acara / Film'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _category,
                              dropdownColor: const Color(0xFF251745),
                              style: const TextStyle(color: Colors.white),
                              decoration: _dec('Kategori'),
                              items: const [
                                DropdownMenuItem(value: 'Entertainment', child: Text('Entertainment')),
                                DropdownMenuItem(value: 'Sport', child: Text('Sport')),
                              ],
                              onChanged: (v) {
                                if (v == null) return;
                                setState(() {
                                  _category = v;
                                  _subCategory = v == 'Entertainment' ? 'bioskop' : 'f1';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _subCategory,
                              dropdownColor: const Color(0xFF251745),
                              style: const TextStyle(color: Colors.white),
                              decoration: _dec('Sub-Kategori'),
                              items: _category == 'Entertainment'
                                  ? const [
                                      DropdownMenuItem(value: 'bioskop', child: Text('Bioskop')),
                                      DropdownMenuItem(value: 'konser', child: Text('Konser')),
                                    ]
                                  : const [
                                      DropdownMenuItem(value: 'f1', child: Text('F1')),
                                      DropdownMenuItem(value: 'fifa', child: Text('FIFA')),
                                      DropdownMenuItem(value: 'tennis', child: Text('Wimbledon')),
                                    ],
                              onChanged: (v) {
                                if (v != null) setState(() => _subCategory = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: _poster,
                        dropdownColor: const Color(0xFF251745),
                        style: const TextStyle(color: Colors.white),
                        decoration: _dec('Poster Asset'),
                        items: _posterOptions
                            .map((p) => DropdownMenuItem(value: p, child: Text(p.split('/').last)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _poster = v);
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _locCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: _dec('Lokasi / Venue'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _dateCtrl,
                              style: const TextStyle(color: Colors.white),
                              decoration: _dec('Tanggal'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _priceCtrl,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.white),
                              decoration: _dec('Harga Dasar (Rp)'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purpleAccent,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: _addEvent,
                          child: const Text('Tambah Event', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...widget.store.events.map((ev) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFF1E1238), borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${ev.title} (${ev.subCategory.toUpperCase()})',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () {
                            widget.store.events.removeWhere((item) => item.id == ev.id);
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          widget.store.orders.isEmpty
              ? const Center(child: Text('Belum ada pesanan masuk.', style: TextStyle(color: Colors.white60)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: widget.store.orders.length,
                  itemBuilder: (context, idx) {
                    final ord = widget.store.orders[idx];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: const Color(0xFF1E1238), borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${ord.orderCode} • ${ord.userName}', style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            '${ord.paymentMethod} (${ord.vaOrQrCode}) • ${ApiService.formatRupiah(ord.totalAmount)}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(ord.status, style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
                              TextButton(
                                onPressed: () => setState(() => ord.status = 'Redeemed / Verified'),
                                child: const Text('Tandai Selesai'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  InputDecoration _dec(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60, fontSize: 12),
      filled: true,
      fillColor: const Color(0xFF120A22),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    );
  }
}