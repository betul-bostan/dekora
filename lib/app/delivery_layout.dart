import 'package:flutter/material.dart';

import 'dekora_app.dart';

class DeliveryPage extends StatelessWidget {
  const DeliveryPage({
    required this.title,
    required this.children,
    this.subtitle,
    this.bottom,
    this.actions,
    this.footer,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? bottom;
  final Widget? footer;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'DEKORA',
          style: TextStyle(fontFamily: 'serif', letterSpacing: 3),
        ),
        actions: actions,
      ),
      bottomNavigationBar: bottom,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontWeight: FontWeight.bold,
                      fontSize: 29,
                      color: DekoraApp.burgundy,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 6, 0, 15),
                      child: Text(subtitle!),
                    )
                  else
                    const SizedBox(height: 14),
                  ...children,
                ],
              ),
            ),
            ?footer,
          ],
        ),
      ),
    );
  }
}

void showDeliveryMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
