import 'package:flutter/material.dart';

import '../theme/chatt_theme.dart';

/// Puce d'accès ou d'équipement : turquoise si disponible, sable sinon.
class AccesChip extends StatelessWidget {
  final String label;
  final bool disponible;

  const AccesChip({super.key, required this.label, required this.disponible});

  @override
  Widget build(BuildContext context) {
    final couleur = disponible ? Chatt.turquoise : Chatt.texteDoux;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: disponible ? const Color(0xFFDDF6F3) : Chatt.sable,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            disponible ? Icons.check_circle_rounded : Icons.remove_circle_outline_rounded,
            size: 18,
            color: disponible ? const Color(0xFF058D89) : couleur,
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: disponible ? Chatt.ocean : Chatt.texteDoux,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
