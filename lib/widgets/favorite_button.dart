import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favoris_provider.dart';
import '../providers/langue_provider.dart';
import '../theme/chatt_theme.dart';

/// Bouton cœur : ajoute ou retire la plage des favoris (EF5).
/// Le cœur rebondit à chaque changement. [surImage] adopte un fond translucide
/// pour rester lisible par-dessus une photo.
class FavoriteButton extends StatelessWidget {
  final String plageId;
  final bool surImage;

  const FavoriteButton({super.key, required this.plageId, this.surImage = false});

  @override
  Widget build(BuildContext context) {
    final favoris = context.watch<FavorisProvider>();
    final t = context.watch<LangueProvider>().textes;
    final estFavori = favoris.estFavori(plageId);

    final fond = surImage
        ? Colors.white.withValues(alpha: 0.92)
        : (estFavori ? Chatt.corail.withValues(alpha: 0.14) : Colors.white);

    return Tooltip(
      message: t['favori'],
      child: Semantics(
        button: true,
        label: t['favori'],
        selected: estFavori,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: fond,
            shape: BoxShape.circle,
            boxShadow: surImage
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () async {
                await favoris.basculer(plageId);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(t[estFavori ? 'favori.retire' : 'favori.ajoute']),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutBack,
                transitionBuilder: (enfant, animation) =>
                    ScaleTransition(scale: animation, child: enfant),
                child: Icon(
                  estFavori ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  key: ValueKey<bool>(estFavori),
                  size: 24,
                  color: estFavori ? Chatt.corail : Chatt.ocean,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
