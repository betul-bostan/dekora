import 'package:flutter/material.dart';

import 'bottom_menu_icons.dart';

enum SuggestionDestination { home, events, room, profile }

class CustomerBottomMenu extends StatelessWidget {
  const CustomerBottomMenu({
    required this.selected,
    required this.onNavigate,
    required this.background,
    required this.foreground,
    required this.border,
    super.key,
  });

  static const destinations = [
    ('Keşfet', BottomMenuIcons.explore, SuggestionDestination.home),
    ('Tasarımlarım', BottomMenuIcons.designs, SuggestionDestination.events),
    ('Mekânını Ekle', BottomMenuIcons.room, SuggestionDestination.room),
    ('Profil', BottomMenuIcons.profile, SuggestionDestination.profile),
  ];

  final SuggestionDestination selected;
  final ValueChanged<SuggestionDestination>? onNavigate;
  final Color background;
  final Color foreground;
  final Color border;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      border: Border(top: BorderSide(color: border)),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, limits) {
            final width = limits.maxWidth.clamp(0.0, 560.0);
            final s = width / 909;
            return Center(
              heightFactor: 1,
              child: SizedBox(
                width: width,
                child: Row(
                  children: [
                    for (final (label, icon, destination) in destinations)
                      Expanded(child: _navItem(s, label, icon, destination)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _navItem(
    double s,
    String label,
    IconData icon,
    SuggestionDestination destination,
  ) {
    final selected = destination == this.selected;
    final color = selected ? foreground : const Color(0xff656265);
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: onNavigate == null ? null : () => onNavigate!(destination),
        child: Padding(
          padding: EdgeInsets.fromLTRB(8 * s, 11 * s, 8 * s, 8 * s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 44 * s),
              SizedBox(height: 5 * s),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 25 * s,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: 10 * s),
              Container(
                width: 128 * s,
                height: 6 * s,
                decoration: BoxDecoration(
                  color: selected ? foreground : Colors.transparent,
                  borderRadius: BorderRadius.circular(3 * s),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
