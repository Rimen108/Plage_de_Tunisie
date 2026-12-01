import 'package:flutter/material.dart';

import '../theme/chatt_theme.dart';

/// En-tête éditorial des écrans secondaires (favoris, assistant, paramètres).
class EnteteEcran extends StatelessWidget {
  final String titre;
  final String? sousTitre;
  final IconData icone;
  final double marge;

  const EnteteEcran({
    super.key,
    required this.titre,
    required this.icone,
    this.sousTitre,
    this.marge = 20,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(marge, 24, marge, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titre,
                    style: theme.textTheme.headlineMedium?.copyWith(fontSize: 30),
                  ),
                  if (sousTitre != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      sousTitre!,
                      style: theme.textTheme.bodyMedium?.copyWith(color: Chatt.texteDoux),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: Chatt.degradeTurquoise,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Chatt.turquoise.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(icone, color: Colors.white, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}
