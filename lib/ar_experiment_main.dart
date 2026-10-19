import 'package:flutter/material.dart';

import 'ar_experiment/ar_experiment_page.dart';

void main() => runApp(const ArExperimentApp());

class ArExperimentApp extends StatelessWidget {
  const ArExperimentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DEKORA AR Denemesi',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF741F35)),
      ),
      home: const ArExperimentPage(),
    );
  }
}
