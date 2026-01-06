import 'package:flutter/material.dart';
import 'views/home_view.dart';

void main() {
  runApp(const HikerApp());
}

class HikerApp extends StatelessWidget {
  const HikerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hiker Management',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3F51B5), // Indigo
          brightness: Brightness.light,
          secondary: const Color(0xFF00BCD4), // Cyan accent
        ),
        fontFamily: 'Segoe UI',
      ),
      home: const HomeView(),
    );
  }
}
