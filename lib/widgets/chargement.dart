import 'package:flutter/material.dart';

import '../theme/chatt_theme.dart';

/// Carte « squelette » qui pulse pendant le chargement des plages.
class SqueletteCarte extends StatefulWidget {
  final double hauteur;

  const SqueletteCarte({super.key, this.hauteur = 260});

  @override
  State<SqueletteCarte> createState() => _SqueletteCarteState();
}

class _SqueletteCarteState extends State<SqueletteCarte> with SingleTickerProviderStateMixin {
  late final AnimationController _controleur = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controleur,
      builder: (context, _) {
        final couleur = Color.lerp(
          const Color(0xFFEFE6D6),
          const Color(0xFFF8F2E8),
          Curves.easeInOut.transform(_controleur.value),
        );
        return Container(
          height: widget.hauteur,
          decoration: BoxDecoration(
            color: couleur,
            borderRadius: BorderRadius.circular(Chatt.rayonCarte),
          ),
          alignment: AlignmentDirectional.bottomStart,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _barre(width: 160, height: 18),
              const SizedBox(height: 10),
              _barre(width: 100, height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _barre({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

/// Liste de cartes squelettes, adaptée à la largeur disponible.
class ChargementPlages extends StatelessWidget {
  final int nombre;
  final double hauteur;

  const ChargementPlages({super.key, this.nombre = 3, this.hauteur = 260});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, contraintes) {
        final colonnes = (contraintes.maxWidth / 380).floor().clamp(1, 3);
        const ecart = 16.0;
        final largeur = (contraintes.maxWidth - ecart * (colonnes - 1)) / colonnes;
        return Wrap(
          spacing: ecart,
          runSpacing: ecart,
          children: [
            for (var i = 0; i < nombre; i++)
              SizedBox(width: largeur, child: SqueletteCarte(hauteur: hauteur)),
          ],
        );
      },
    );
  }
}
