import 'package:flutter/material.dart';
import 'pages/loginpage.dart' show LoginPage;

const _brownSeed = Color(0xFF7F5539);
const _brownBg = Color(0xFF1A110C);
const _brownSurface = Color(0xFF2B1C14);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PasslyApp());
}

class PasslyApp extends StatefulWidget {
  const PasslyApp({super.key});

  @override
  State<PasslyApp> createState() => _PasslyAppState();
}

class _PasslyAppState extends State<PasslyApp> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _brownSeed,
      brightness: Brightness.dark,
    ).copyWith(
      surface: _brownSurface,
    );

    return MaterialApp(
      title: 'Passly Ticketing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: _brownBg,
      ),
      home: LoginPage(),
    );
  }
}