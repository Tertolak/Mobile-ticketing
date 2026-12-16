import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import '../services/api_service.dart';
import 'loginpage.dart';

const _espressoBg = Color(0xFF160E0A);
const _espressoBar = Color(0xFF1E130D);
const _mochaCard = Color(0xFF251811);
const _mochaElevated = Color(0xFF2F1F16);
const _espressoInput = Color(0xFF1B110B);
const _espressoBorder = Color(0xFF4A3325);
const _caramelAccent = Color(0xFFC68B59);
const _caramelDeep = Color(0xFF8C5832);
const _espressoWhite = Color(0xFFFFF8F2);
const _espressoSoft = Color(0xFFE6D7C8);
const _espressoMuted = Color(0xFFB9A390);
const _sandHighlight = Color(0xFFE8C39E);
const _mintPrice = Color(0xFF7DD3A7);

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _dateController =
      TextEditingController(text: '2026');
  final TextEditingController _venueController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _assetController =
      TextEditingController(text: 'poster/images/f1_singapore.jpg');

  PasslyMainCategory _selectedMain = PasslyMainCategory.sport;
  PasslySubCategory _selectedSub = PasslySubCategory.formula1;

  late List<PasslyEvent> _events;
  int _activeTab = 0;
  String _bookingFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    _events = List<PasslyEvent>.from(kPasslyDefaultEvents2026);
    if (!PasslyApiService.instance.isCurrentUserAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: _mochaElevated,
            content: Text(
              'Akses ditolak: halaman Admin khusus akun admin.',
              style: TextStyle(color: _espressoWhite),
            ),
          ),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _venueController.dispose();
    _priceController.dispose();
    _assetController.dispose();
    super.dispose();
  }

  void _addEvent() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: _mochaElevated,
          content: Text(
            'Isi judul event terlebih dahulu.',
            style: TextStyle(color: _espressoWhite),
          ),
        ),
      );
      return;
    }

    final date = _dateController.text.trim().isEmpty
        ? '2026'
        : _dateController.text.trim();
    final venue = _venueController.text.trim().isEmpty
        ? 'Main Venue 2026'
        : _venueController.text.trim();
    final price =
        int.tryParse(_priceController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
            1500000;
    final asset = _assetController.text.trim().isEmpty
        ? 'poster/images/f1_singapore.jpg'
        : _assetController.text.trim();

    setState(() {
      _events.insert(
        0,
        PasslyEvent(
          id: 'evt-${DateTime.now().microsecondsSinceEpoch}',
          title: title,
          subtitle: '$venue • ${_selectedSub.label} 2026',
          dateLabel: date.contains('2026') ? date : '$date 2026',
          venue: venue,
          location: '2026 Event Pass',
          assetPath: asset,
          mainCategory: _selectedMain,
          subCategory: _selectedSub,
          basePriceIdr: price,
        ),
      );
      _titleController.clear();
      _venueController.clear();
      _priceController.clear();
    });
  }

  void _deleteEvent(String id) {
    setState(() {
      _events.removeWhere((e) => e.id == id);
    });
  }

  void _showBookingDetail(PasslyIssuedTicket ticket) {
    final api = PasslyApiService.instance;
    final status = api.bookingStatusOf(ticket.bookingCode);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _mochaCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: _espressoBorder),
        ),
        title: Text(
          ticket.bookingCode,
          style: const TextStyle(
            color: _espressoWhite,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Event: ${ticket.eventTitle}',
              style: const TextStyle(color: _espressoWhite, fontSize: 13),
            ),
            Text(
              'Paket/Kursi: ${ticket.packageName}',
              style: const TextStyle(color: _espressoSoft, fontSize: 12.5),
            ),
            Text(
              'Jadwal: ${ticket.scheduleLabel}',
              style: const TextStyle(color: _espressoSoft, fontSize: 12.5),
            ),
            Text(
              'Pemesan/Email: ${ticket.recipientEmail}',
              style: const TextStyle(color: _espressoSoft, fontSize: 12.5),
            ),
            Text(
              'Metode: ${ticket.paymentMethod}',
              style: const TextStyle(color: _espressoSoft, fontSize: 12.5),
            ),
            Text(
              'Jumlah: ${ticket.quantity} tiket',
              style: const TextStyle(color: _espressoSoft, fontSize: 12.5),
            ),
            Text(
              'Total: ${_formatIdr(ticket.totalPaidIdr)}',
              style: const TextStyle(
                color: _mintPrice,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Status: $status',
              style: const TextStyle(
                color: _sandHighlight,
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Tutup',
              style: TextStyle(color: _espressoSoft),
            ),
          ),
        ],
      ),
    );
  }

  String _formatIdr(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'IDR ${buf.toString()}';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Lunas':
        return const Color(0xFF2E6F4E);
      case 'Dibatalkan':
        return const Color(0xFF8A3324);
      default:
        return _caramelDeep;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!PasslyApiService.instance.isCurrentUserAdmin) {
      return const Scaffold(
        backgroundColor: _espressoBg,
        body: Center(
          child: CircularProgressIndicator(
            color: _caramelAccent,
          ),
        ),
      );
    }

    final api = PasslyApiService.instance;
    final adminUser = api.currentUser;
    final bookings = api.allBookings;
    final filteredBookings = bookings.where((b) {
      if (_bookingFilter == 'Semua') return true;
      return api.bookingStatusOf(b.bookingCode) == _bookingFilter;
    }).toList();

    return Scaffold(
      backgroundColor: _espressoBg,
      appBar: AppBar(
        backgroundColor: _espressoBar,
        foregroundColor: _espressoWhite,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PASSLY • ADMIN DASHBOARD',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            Text(
              adminUser != null
                  ? 'Admin: ${adminUser.username} (${adminUser.email})'
                  : 'Mode Kelola Event & Booking 2026',
              style: const TextStyle(color: _espressoMuted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              PasslyApiService.instance.logout();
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _mochaCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _espressoBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statItem('Total Event', '${_events.length}'),
                _statItem('Total Booking', '${bookings.length}'),
                _statItem(
                  'Sport / Ent',
                  '${_events.where((e) => e.mainCategory == PasslyMainCategory.sport).length}/${_events.where((e) => e.mainCategory == PasslyMainCategory.entertainment).length}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Kelola Event')),
                  selected: _activeTab == 0,
                  onSelected: (_) => setState(() => _activeTab = 0),
                  selectedColor: _caramelAccent,
                  backgroundColor: _mochaCard,
                  side: BorderSide(
                    color: _activeTab == 0 ? _sandHighlight : _espressoBorder,
                  ),
                  labelStyle: TextStyle(
                    color: _activeTab == 0 ? _espressoBg : _espressoWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: Center(
                    child: Text('Daftar Booking (${bookings.length})'),
                  ),
                  selected: _activeTab == 1,
                  onSelected: (_) => setState(() => _activeTab = 1),
                  selectedColor: _caramelDeep,
                  backgroundColor: _mochaCard,
                  side: BorderSide(
                    color: _activeTab == 1 ? _sandHighlight : _espressoBorder,
                  ),
                  labelStyle: const TextStyle(
                    color: _espressoWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_activeTab == 0) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _mochaCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _espressoBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TAMBAH EVENT BARU (2026)',
                    style: TextStyle(
                      color: _espressoWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _inputField(
                    _titleController,
                    'Judul Event (contoh: F1 Monza 2026)',
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _inputField(_dateController, 'Tanggal (2026)'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _inputField(_priceController, 'Harga Dasar (IDR)'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _inputField(_venueController, 'Venue / Lokasi'),
                  const SizedBox(height: 10),
                  _inputField(
                    _assetController,
                    'Asset Poster (poster/images/...)',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<PasslyMainCategory>(
                          initialValue: _selectedMain,
                          dropdownColor: _mochaElevated,
                          style: const TextStyle(
                            color: _espressoWhite,
                            fontSize: 13,
                          ),
                          decoration: _dropdownDecoration('Kategori Utama'),
                          items: PasslyMainCategory.values
                              .map((m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(m.label),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedMain = val);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<PasslySubCategory>(
                          initialValue: _selectedSub,
                          dropdownColor: _mochaElevated,
                          style: const TextStyle(
                            color: _espressoWhite,
                            fontSize: 13,
                          ),
                          decoration: _dropdownDecoration('Subkategori'),
                          items: PasslySubCategory.values
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s.label),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedSub = val);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _addEvent,
                      icon: const Icon(Icons.add),
                      label: const Text(
                        'Simpan Event',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _caramelAccent,
                        foregroundColor: _espressoBg,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'DAFTAR EVENT TERDAFTAR',
              style: TextStyle(
                color: _espressoSoft,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ..._events.map(
              (ev) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _mochaCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _espressoBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${ev.mainCategory.label} • ${ev.subCategory.label}',
                            style: const TextStyle(
                              color: _sandHighlight,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ev.title,
                            style: const TextStyle(
                              color: _espressoWhite,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${ev.dateLabel} • ${ev.venue} • ${_formatIdr(ev.basePriceIdr)}',
                            style: const TextStyle(
                              color: _espressoMuted,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _deleteEvent(ev.id),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFE5988B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Wrap(
              spacing: 8,
              children: ['Semua', 'Lunas', 'Menunggu', 'Dibatalkan']
                  .map((st) {
                final isSelected = _bookingFilter == st;
                return ChoiceChip(
                  label: Text(st),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _bookingFilter = st),
                  selectedColor: _caramelAccent,
                  backgroundColor: _mochaCard,
                  side: BorderSide(
                    color: isSelected ? _sandHighlight : _espressoBorder,
                  ),
                  labelStyle: TextStyle(
                    color: isSelected ? _espressoBg : _espressoWhite,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            if (filteredBookings.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _mochaCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _espressoBorder),
                ),
                child: const Text(
                  'Belum ada data booking untuk filter ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _espressoMuted, fontSize: 13),
                ),
              )
            else
              ...filteredBookings.map((bk) {
                final st = api.bookingStatusOf(bk.bookingCode);
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _mochaCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _espressoBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              bk.bookingCode,
                              style: const TextStyle(
                                color: _sandHighlight,
                                fontWeight: FontWeight.w900,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _statusColor(st),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              st,
                              style: const TextStyle(
                                color: _espressoWhite,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bk.eventTitle,
                        style: const TextStyle(
                          color: _espressoWhite,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                        ),
                      ),
                      Text(
                        '${bk.packageName} • ${bk.quantity} tiket',
                        style: const TextStyle(
                          color: _espressoSoft,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        'Pemesan: ${bk.recipientEmail} • ${_formatIdr(bk.totalPaidIdr)}',
                        style: const TextStyle(
                          color: _mintPrice,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          OutlinedButton(
                            onPressed: () => _showBookingDetail(bk),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _espressoWhite,
                              side: const BorderSide(color: _espressoBorder),
                              visualDensity: VisualDensity.compact,
                            ),
                            child: const Text(
                              'Detail',
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ),
                          if (st != 'Lunas')
                            ElevatedButton(
                              onPressed: () => setState(
                                () => api.setBookingStatus(
                                    bk.bookingCode, 'Lunas'),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E6F4E),
                                foregroundColor: _espressoWhite,
                                visualDensity: VisualDensity.compact,
                              ),
                              child: const Text(
                                'Tandai Lunas',
                                style: TextStyle(fontSize: 11.5),
                              ),
                            ),
                          if (st != 'Dibatalkan')
                            OutlinedButton(
                              onPressed: () => setState(
                                () => api.setBookingStatus(
                                    bk.bookingCode, 'Dibatalkan'),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFE5988B),
                                side: const BorderSide(
                                    color: Color(0xFFE5988B)),
                                visualDensity: VisualDensity.compact,
                              ),
                              child: const Text(
                                'Batalkan',
                                style: TextStyle(fontSize: 11.5),
                              ),
                            ),
                          IconButton(
                            onPressed: () => setState(
                              () => api.removeBooking(bk.bookingCode),
                            ),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Color(0xFFE5988B),
                              size: 20,
                            ),
                            tooltip: 'Hapus Booking',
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
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: _espressoWhite,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: _espressoMuted, fontSize: 11.5),
        ),
      ],
    );
  }

  Widget _inputField(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: _espressoWhite, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _espressoMuted, fontSize: 12),
        filled: true,
        fillColor: _espressoInput,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _espressoBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _caramelAccent, width: 1.4),
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _espressoMuted, fontSize: 11.5),
      filled: true,
      fillColor: _espressoInput,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _espressoBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _caramelAccent, width: 1.4),
      ),
    );
  }
}