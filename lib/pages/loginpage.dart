import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'adminpage.dart';
import 'homepage.dart';

const _brownBg = Color(0xFF170F0B);
const _brownField = Color(0xFF1C120D);
const _brownBorder = Color(0xFF4B3427);
const _caramel = Color(0xFFC68B59);
const _cream = Color(0xFFE6D7C9);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isHidden = true;
  bool isRegister = false;
  bool isLoading = false;
  String role = 'user';

  TextEditingController usernameC = TextEditingController();
  TextEditingController emailC = TextEditingController();
  TextEditingController passC = TextEditingController();

  @override
  void dispose() {
    usernameC.dispose();
    emailC.dispose();
    passC.dispose();
    super.dispose();
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> submit() async {
    String username = usernameC.text.trim();
    String email = emailC.text.trim();
    String password = passC.text;

    if (username.isEmpty || password.isEmpty) {
      showMessage('Username dan password wajib diisi.');
      return;
    }
    if (isRegister && !email.contains('@')) {
      showMessage('Masukkan email yang benar.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    final api = PasslyApiService.instance;
    bool berhasil = false;

    try {
      if (isRegister) {
        berhasil = await api.registerUser(
          username: username,
          email: email,
          password: password,
        );
      } else {
        berhasil = await api.login(
          username: username,
          password: password,
          role: role,
        );
      }
    } catch (e) {
      showMessage('Terjadi kesalahan: $e');
    }

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });

    if (!berhasil) {
      showMessage(api.lastErrorMessage ?? 'Login gagal. Periksa data kamu.');
      return;
    }

    bool isAdmin = api.currentUser?.role == 'admin';
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => isAdmin ? const AdminPage() : const HomePage(),
      ),
    );
  }

  InputDecoration inputStyle(String label, IconData icon) {
    return InputDecoration(
      label: Text(label),
      labelStyle: const TextStyle(color: _cream),
      prefixIcon: Icon(icon, color: _caramel),
      filled: true,
      fillColor: _brownField,
      contentPadding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: const BorderSide(color: _brownBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: const BorderSide(color: _caramel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _brownBg,
      appBar: AppBar(
        backgroundColor: _caramel,
        centerTitle: true,
        title: Text(
          isRegister ? 'DAFTAR' : 'LOGIN',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(30),
        children: [
          const Text(
            'PASSLY',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Entertainment & Sport Ticketing Platform',
            textAlign: TextAlign.center,
            style: TextStyle(color: _cream),
          ),
          const SizedBox(height: 30),

          // pilihan role, hanya muncul saat login
          if (!isRegister)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('User'),
                  selected: role == 'user',
                  selectedColor: _caramel,
                  onSelected: (value) {
                    setState(() {
                      role = 'user';
                    });
                  },
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text('Admin'),
                  selected: role == 'admin',
                  selectedColor: _caramel,
                  onSelected: (value) {
                    setState(() {
                      role = 'admin';
                    });
                  },
                ),
              ],
            ),
          const SizedBox(height: 20),

          TextField(
            controller: usernameC,
            textInputAction: TextInputAction.next,
            style: const TextStyle(color: Colors.white),
            decoration: inputStyle('Username', Icons.person),
          ),
          const SizedBox(height: 10),

          // email hanya muncul saat daftar
          if (isRegister) ...[
            TextField(
              controller: emailC,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: Colors.white),
              decoration: inputStyle('Email Address', Icons.email),
            ),
            const SizedBox(height: 10),
          ],

          TextField(
            controller: passC,
            obscureText: isHidden,
            textInputAction: TextInputAction.done,
            style: const TextStyle(color: Colors.white),
            decoration: inputStyle('Password', Icons.key).copyWith(
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    isHidden = !isHidden;
                  });
                },
                icon: Icon(
                  isHidden ? Icons.visibility_off : Icons.visibility,
                  color: _cream,
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),

          ElevatedButton(
            onPressed: isLoading ? null : submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: _caramel,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            child: Text(
              isLoading ? 'Memproses...' : (isRegister ? 'DAFTAR' : 'LOGIN'),
            ),
          ),
          const SizedBox(height: 10),

          TextButton(
            onPressed: () {
              setState(() {
                isRegister = !isRegister;
              });
            },
            child: Text(
              isRegister
                  ? 'Sudah punya akun? Login di sini'
                  : 'Belum punya akun? Daftar di sini',
              style: const TextStyle(color: _cream),
            ),
          ),
        ],
      ),
    );
  }
}
