import 'package:flutter/material.dart';
import '../models/passly_models.dart';
import 'adminpage.dart';
import 'homepage.dart';

class LoginPage extends StatefulWidget {
  final PasslyStore store;

  const LoginPage({super.key, required this.store});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controller khusus Login (cuma Username & Password)
  final _loginUsernameController = TextEditingController(text: 'nasya');
  final _loginPasswordController = TextEditingController(text: 'No3');

  // Controller khusus Daftar Akun User (Nama Lengkap, Email, Password)
  final _registerNameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();

  String _role = 'user';
  bool _isRegisterMode = false;

  @override
  void dispose() {
    _loginUsernameController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final username = _loginUsernameController.text.trim();
    final password = _loginPasswordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan username dan password terlebih dahulu.')),
      );
      return;
    }

    AccountUser? matched;
    for (final acc in widget.store.accounts) {
      if (acc.role == _role &&
          acc.usernameOrEmail.toLowerCase() == username.toLowerCase() &&
          acc.password == password) {
        matched = acc;
        break;
      }
    }

    if (matched != null) {
      widget.store.currentUserName = matched.name;
      widget.store.currentUserEmail = matched.usernameOrEmail;
      widget.store.currentUserRole = matched.role;
    } else if (_role == 'user') {
      widget.store.currentUserName = username;
      widget.store.currentUserEmail = username;
      widget.store.currentUserRole = 'user';
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username atau password admin tidak cocok.')),
      );
      return;
    }

    if (_role == 'admin') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AdminPage(store: widget.store)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomePage(store: widget.store)),
      );
    }
  }

  void _handleRegister() {
    final name = _registerNameController.text.trim();
    final email = _registerEmailController.text.trim();
    final password = _registerPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi nama lengkap, email, dan password.')),
      );
      return;
    }

    final newUserId = 'USR-${DateTime.now().millisecondsSinceEpoch}';
    final created = AccountUser(
      id: newUserId,
      name: name,
      usernameOrEmail: email,
      password: password,
      role: 'user',
    );

    widget.store.accounts.add(created);
    widget.store.currentUserName = created.name;
    widget.store.currentUserEmail = created.usernameOrEmail;
    widget.store.currentUserRole = 'user';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Akun user "$name" berhasil dibuat!')),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomePage(store: widget.store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120A22),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1238),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.confirmation_number, color: Colors.purpleAccent, size: 30),
                      SizedBox(width: 10),
                      Text(
                        'PASSLY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isRegisterMode
                        ? 'Daftar Akun User Baru Menggunakan Email'
                        : 'Entertainment & Sport Ticketing Platform',
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  const SizedBox(height: 18),

                  if (!_isRegisterMode) ...[
                    const Text(
                      'Masuk Sebagai',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('User')),
                            selected: _role == 'user',
                            selectedColor: Colors.purpleAccent,
                            backgroundColor: const Color(0xFF120A22),
                            labelStyle: TextStyle(
                              color: _role == 'user' ? Colors.black : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) => setState(() {
                              _role = 'user';
                              _loginUsernameController.text = 'nasya';
                              _loginPasswordController.text = 'No3';
                            }),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Admin')),
                            selected: _role == 'admin',
                            selectedColor: Colors.purpleAccent,
                            backgroundColor: const Color(0xFF120A22),
                            labelStyle: TextStyle(
                              color: _role == 'admin' ? Colors.black : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) => setState(() {
                              _role = 'admin';
                              _loginUsernameController.text = 'annisa';
                              _loginPasswordController.text = 'admin110';
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // --- FORM LOGIN: CUMA USERNAME & PASSWORD ---
                    TextField(
                      controller: _loginUsernameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _fieldDecoration('Username', Icons.person_outline),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _loginPasswordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: _fieldDecoration('Password', Icons.lock_outline),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purpleAccent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _handleLogin,
                        child: Text(
                          _role == 'admin' ? 'Masuk ke Admin Panel' : 'Masuk ke Passly',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ),
                  ] else ...[
                    // --- FORM DAFTAR USER: NAMA LENGKAP, EMAIL & PASSWORD ---
                    TextField(
                      controller: _registerNameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _fieldDecoration('Nama Lengkap', Icons.badge_outlined),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _registerEmailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: Colors.white),
                      decoration: _fieldDecoration('Email', Icons.email_outlined),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _registerPasswordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: _fieldDecoration('Password', Icons.lock_outline),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purpleAccent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _handleRegister,
                        child: const Text(
                          'Daftar Akun User',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _isRegisterMode = !_isRegisterMode;
                          if (_isRegisterMode) {
                            _registerNameController.clear();
                            _registerEmailController.clear();
                            _registerPasswordController.clear();
                          }
                        });
                      },
                      child: Text(
                        _isRegisterMode
                            ? 'Sudah punya akun? Login dengan Username & Password'
                            : 'Belum punya akun user? Daftar pakai Email',
                        style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.purpleAccent),
      labelStyle: const TextStyle(color: Colors.white60),
      filled: true,
      fillColor: const Color(0xFF120A22),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }
}