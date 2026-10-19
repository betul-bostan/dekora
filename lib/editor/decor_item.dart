import 'package:flutter/material.dart';

enum DecorItem {
  curtain('Perde', Icons.curtains),
  led('LED', Icons.lightbulb_outline),
  throne('Taht', Icons.chair_alt_outlined);

  const DecorItem(this.label, this.icon);

  final String label;
  final IconData icon;
}
