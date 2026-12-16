import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'adminpage.dart';
import 'homepage.dart';

const _brownBg = Color(0xFF170F0B);
const _brownCard = Color(0xFF251811);
const _brownField = Color(0xFF1C120D);
const _brownBorder = Color(0xFF4B3427);
const _caramelMain = Color(0xFFC68B59);
const _sandLight = Color(0xFFEBD2B7);
const _pureWhite = Color(0xFFFFFFFF);
const _warmWhite = Color(0xFFFFFAF5);
const _creamSoft = Color(0xFFE6D7C9);
const _mochaMuted = Color(0xFFB39C88);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _emailRegisterController = TextEditingController();

  String _selectedRole = 'User';
  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _emailRegisterController.dispose();
    super.dispose();
  }

  Future<void> _submitAuth() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final emailInput = _emailRegisterController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      _showMsg('Username dan password wajib diisi.');
      return;
    }

    if (_isRegisterMode &&
        (emailInput.isEmpty ||
            !emailInput.contains('@') ||
            !emailInput.contains('.'))) {
      _showMsg('Masukkan alamat email aktif untuk verifikasi akun & QR tiket.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final api = PasslyApiService.instance;
      final bool loggedIn = _isRegisterMode
          ? await api.registerUser(
              username: username,
              email: emailInput,
              password: password,
            )
          : await api.login(
              username: username,
              password: password,
              role: _selectedRole.toLowerCase(),
            );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (!loggedIn) {
        _showMsg(
          api.lastErrorMessage ??
              'Login ditolak. Periksa username, password, role, atau data di database XAMPP.',
        );
        return;
      }

      final activeRole = (api.currentUser?.role ?? 'user').toLowerCase();
      if (!_isRegisterMode && _selectedRole == 'Admin' && activeRole != 'admin') {
        _showMsg('Akses ditolak: akun ini bukan admin.');
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              activeRole == 'admin' ? const AdminPage() : const HomePage(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showMsg('Terjadi kesalahan koneksi saat login: $e');
    }
  }

  void _showMsg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _brownCard,
        content: Text(
          text,
          style: const TextStyle(color: _pureWhite),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _selectedRole == 'Admin';

    return Scaffold(
      backgroundColor: _brownBg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _brownCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _brownBorder),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.confirmation_number,
                        color: _sandLight,
                        size: 26,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'PASSLY',
                        style: TextStyle(
                          color: _pureWhite,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Entertainment & Sport Ticketing Platform',
                    style: TextStyle(color: _creamSoft, fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  if (!_isRegisterMode) ...[
                    const Text(
                      'Masuk Sebagai',
                      style: TextStyle(
                        color: _pureWhite,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _roleButton(
                            label: 'User',
                            selected: !isAdmin,
                            onTap: () => setState(() => _selectedRole = 'User'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _roleButton(
                            label: 'Admin',
                            selected: isAdmin,
                            onTap: () => setState(() => _selectedRole = 'Admin'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  const Text(
                    'Username',
                    style: TextStyle(color: _creamSoft, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _usernameController,
                    style: const TextStyle(color: _warmWhite, fontSize: 14),
                    decoration: _fieldDecoration(
                      hint: 'Masukkan username',
                      icon: Icons.person_outline,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_isRegisterMode) ...[
                    const Text(
                      'Email',
                      style: TextStyle(color: _creamSoft, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailRegisterController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: _warmWhite, fontSize: 14),
                      decoration: _fieldDecoration(
                        hint: 'nama@email.com',
                        icon: Icons.mail_outline,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Text(
                    'Password',
                    style: TextStyle(color: _creamSoft, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: const TextStyle(color: _warmWhite, fontSize: 14),
                    decoration: _fieldDecoration(
                      hint: 'Masukkan password',
                      icon: Icons.lock_outline,
                    ).copyWith(
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: _creamSoft,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitAuth,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _caramelMain,
                      foregroundColor: _pureWhite,
                      disabledBackgroundColor: _brownField,
                      disabledForegroundColor: _mochaMuted,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: _pureWhite,
                            ),
                          )
                        : Text(
                            _isRegisterMode
                                ? 'Daftar & Masuk ke Passly'
                                : (isAdmin
                                    ? 'Masuk ke Admin Panel'
                                    : 'Masuk ke Passly'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: () =>
                        setState(() => _isRegisterMode = !_isRegisterMode),
                    child: Text(
                      _isRegisterMode
                          ? 'Sudah punya akun? Masuk di sini'
                          : 'Belum punya akun user? Daftar pakai Email',
                      style: const TextStyle(
                        color: _pureWhite,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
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

  Widget _roleButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? _caramelMain : _brownField,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? _pureWhite : _brownBorder,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              const Icon(Icons.check, color: _pureWhite, size: 16),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(
                color: _pureWhite,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _mochaMuted),
      prefixIcon: Icon(icon, color: _sandLight, size: 20),
      filled: true,
      fillColor: _brownField,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _brownBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _brownBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _pureWhite, width: 1.4),
      ),
    );
  }
}