import 'package:flutter/material.dart';

import '../theme/chatt_theme.dart';

/// Bouton principal de CHATT : forme pilule, dégradé, retour tactile discret
/// et état de chargement.
class BoutonChatt extends StatefulWidget {
  final String label;
  final IconData? icone;
  final VoidCallback? onPressed;
  final bool enCours;
  final Gradient degrade;
  final Color couleurTexte;
  final bool pleineLargeur;

  const BoutonChatt({
    super.key,
    required this.label,
    required this.onPressed,
    this.icone,
    this.enCours = false,
    this.degrade = Chatt.degradeOcean,
    this.couleurTexte = Colors.white,
    this.pleineLargeur = false,
  });

  /// Variante corail, réservée aux actions importantes (signalement).
  const BoutonChatt.corail({
    super.key,
    required this.label,
    required this.onPressed,
    this.icone,
    this.enCours = false,
    this.pleineLargeur = false,
  })  : degrade = Chatt.degradeCorail,
        couleurTexte = Chatt.marine; // texte sombre : meilleur contraste sur le corail

  @override
  State<BoutonChatt> createState() => _BoutonChattState();
}

class _BoutonChattState extends State<BoutonChatt> {
  bool _presse = false;

  @override
  Widget build(BuildContext context) {
    final desactive = widget.onPressed == null && !widget.enCours;
    final actif = widget.onPressed != null && !widget.enCours;
    final ombre = widget.degrade == Chatt.degradeCorail ? Chatt.corail : Chatt.ocean;

    return Semantics(
      button: true,
      enabled: actif,
      label: widget.label,
      child: AnimatedScale(
        scale: _presse ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedOpacity(
          opacity: desactive ? 0.5 : 1,
          duration: const Duration(milliseconds: 200),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: widget.degrade,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: ombre.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: actif ? widget.onPressed : null,
                onHighlightChanged: (valeur) => setState(() => _presse = valeur),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                  child: Row(
                    mainAxisSize: widget.pleineLargeur ? MainAxisSize.max : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.enCours)
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: widget.couleurTexte,
                          ),
                        )
                      else if (widget.icone != null)
                        Icon(widget.icone, size: 20, color: widget.couleurTexte),
                      if (widget.enCours || widget.icone != null) const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: widget.couleurTexte,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
