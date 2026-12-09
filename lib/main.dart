import 'package:flutter/material.dart';
import 'models/passly_models.dart';
import 'pages/loginpage.dart';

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
  final PasslyStore _store = PasslyStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Passly Ticketing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF120A22),
        colorScheme: const ColorScheme.dark(
          primary: Colors.purpleAccent,
          secondary: Colors.deepPurpleAccent,
        ),
        useMaterial3: true,
      ),
      home: LoginPage(store: _store),
    );
  }
}