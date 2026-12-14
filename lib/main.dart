import 'package:flutter/material.dart';
import 'pages/loginpage.dart' show LoginPage;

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
    return MaterialApp(
      title: 'Passly Ticketing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD946EF),
          brightness: Brightness.dark,
        ),
      ),
      home: LoginPage(),
    );
  }
}