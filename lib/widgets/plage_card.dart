import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/plage.dart';
import '../providers/langue_provider.dart';
import '../theme/chatt_theme.dart';
import 'favorite_button.dart';
import 'plage_visuel.dart';

/// Couleur associée à l'état de la mer (selon la hauteur des vagues, comme Textes.etatMer).
Color couleurEtatMer(double hauteurVagues) {
  if (hauteurVagues < 0.5) return Chatt.aqua;
  if (hauteurVagues < 1.0) return Chatt.ambre;
  return Chatt.corail;
}

/// Carte immersive d'une plage (listes, carrousels, favoris, recommandations).
class PlageCard extends StatelessWidget {
  final Plage plage;
  final VoidCallback onTap;
  final int? score; // affiché seulement dans les recommandations
  final double? largeur;
  final double hauteur;

  const PlageCard({
    super.key,
    required this.plage,
    required this.onTap,
    this.score,
    this.largeur,
    this.hauteur = 260,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;
    final etat = t.etatMer(plage.meteo);

    return Semantics(
      button: true,
      label: '${plage.nom}, ${plage.gouvernorat}, $etat',
      child: Container(
        width: largeur,
        height: hauteur,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Chatt.rayonCarte),
          boxShadow: Chatt.ombreDouce(Chatt.ocean),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Chatt.rayonCarte),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PlageVisuel(plageId: plage.id, rayon: 0),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00073B4C), Color(0x00073B4C), Color(0x8C073B4C), Color(0xEB073B4C)],
                    stops: [0, 0.34, 0.68, 1],
                  ),
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
              PositionedDirectional(
                top: 14,
                start: 14,
                end: 14,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (score != null) _BadgeScore(score: score!) else const SizedBox.shrink(),
                    FavoriteButton(plageId: plage.id, surImage: true),
                  ],
                ),
              ),
              PositionedDirectional(
                start: 18,
                end: 18,
                bottom: 16,
                child: IgnorePointer(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.place_rounded, size: 15, color: Chatt.aqua),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              plage.gouvernorat,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        plage.nom,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _Info(
                            icone: Icons.directions_car_filled_rounded,
                            texte: t.distanceEtDuree(plage.distanceKm, plage.dureeMin),
                          ),
                          _Info(
                            icone: Icons.waves_rounded,
                            texte: etat,
                            couleurIcone: couleurEtatMer(plage.meteo.hauteurVagues),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icone;
  final String texte;
  final Color couleurIcone;

  const _Info({required this.icone, required this.texte, this.couleurIcone = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 14, color: couleurIcone),
          const SizedBox(width: 5),
          Text(
            texte,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeScore extends StatelessWidget {
  final int score;

  const _BadgeScore({required this.score});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;

    return Semantics(
      label: '${t['score']} : $score / 100',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome_rounded, size: 16, color: Chatt.turquoise),
            const SizedBox(width: 6),
            Text(
              '$score/100',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: Chatt.ocean,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
