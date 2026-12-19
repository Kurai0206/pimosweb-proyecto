import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'state/cart_controller.dart';

void main() {
  runApp(const PimosApp());
}

class PimosApp extends StatefulWidget {
  const PimosApp({super.key});

  @override
  State<PimosApp> createState() => _PimosAppState();
}

class _PimosAppState extends State<PimosApp> {
  final CartController _cartController = CartController();

  @override
  void dispose() {
    _cartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundDark = Color(0xFF0B0E14);
    const Color surfaceDark = Color(0xFF151A24);
    const Color accentColor = Color(0xFFE30613); // Rojo Pimo's

    return MaterialApp(
      title: "Pimo's | Alitas y Hamburguesas",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundDark,
        colorScheme: const ColorScheme.dark(
          primary: accentColor,
          secondary: Color(0xFFFF9800),
          surface: surfaceDark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F131B),
          elevation: 0,
          centerTitle: false,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
      home: HomeScreen(cartController: _cartController),
    );
  }
}