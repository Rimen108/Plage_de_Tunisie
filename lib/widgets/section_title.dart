import 'package:flutter/material.dart';

import '../theme/chatt_theme.dart';

/// Titre de section : barre d'accent turquoise, titre éditorial et sous-titre optionnel.
class SectionTitle extends StatelessWidget {
  final String titre;
  final String? sousTitre;
  final Widget? action;
  final double espaceHaut;

  const SectionTitle({
    super.key,
    required this.titre,
    this.sousTitre,
    this.action,
    this.espaceHaut = 28,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(top: espaceHaut, bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 5,
            height: sousTitre == null ? 24 : 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Chatt.aqua, Chatt.turquoise],
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titre, style: theme.textTheme.titleLarge),
                if (sousTitre != null)
                  Text(
                    sousTitre!,
                    style: theme.textTheme.bodySmall?.copyWith(color: Chatt.texteDoux),
                  ),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
