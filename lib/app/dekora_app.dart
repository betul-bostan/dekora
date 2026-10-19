import 'package:flutter/material.dart';

import '../editor/dekora_editor_page.dart';

class DekoraApp extends StatelessWidget {
  const DekoraApp({super.key});

  static const cream = Color(0xFFF8F1E7);
  static const burgundy = Color(0xFF741F35);
  static const gold = Color(0xFFB68A3A);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dekora',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: burgundy,
          primary: burgundy,
          secondary: gold,
          surface: cream,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: burgundy,
          elevation: 0,
        ),
      ),
      home: const DekoraEditorPage(),
    );
  }
}
