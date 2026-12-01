import 'package:flutter/material.dart';

import '../data/options.dart';
import '../models/signalement.dart';
import '../services/textes.dart';
import '../theme/chatt_theme.dart';

/// Couleur d'un niveau de signalement : 1-2 turquoise, 3 ambre, 4-5 corail.
Color couleurNiveau(int niveau) {
  if (niveau <= 2) return Chatt.turquoise;
  if (niveau == 3) return Chatt.ambre;
  return Chatt.corail;
}

/// Carte d'un signalement récent : type, niveau en 5 barres, date et commentaire.
class SignalementCard extends StatelessWidget {
  final Signalement signalement;
  final Textes t;

  const SignalementCard({super.key, required this.signalement, required this.t});

  @override
  Widget build(BuildContext context) {
    final s = signalement;
    final couleur = couleurNiveau(s.niveau);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: Chatt.ombreDouce(),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: couleur.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              iconesSignalement[s.type] ?? Icons.report_outlined,
              color: couleur == Chatt.turquoise ? const Color(0xFF058D89) : couleur,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        t[s.type],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: Chatt.ocean,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${s.niveau}/5',
                      style: TextStyle(fontWeight: FontWeight.w700, color: couleur),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      Expanded(
                        child: Container(
                          height: 5,
                          margin: EdgeInsetsDirectional.only(end: i == 5 ? 0 : 4),
                          decoration: BoxDecoration(
                            color: i <= s.niveau ? couleur : const Color(0xFFE9ECEA),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded, size: 14, color: Chatt.texteDoux),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        s.dateAffichee,
                        style: const TextStyle(fontSize: 12, color: Chatt.texteDoux),
                      ),
                    ),
                  ],
                ),
                if (s.commentaire.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    s.commentaire,
                    style: const TextStyle(fontSize: 13.5, height: 1.45, color: Chatt.marine),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
