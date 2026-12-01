import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/plage.dart';
import '../providers/favoris_provider.dart';
import '../providers/langue_provider.dart';
import '../services/api_service.dart';
import '../theme/chatt_theme.dart';
import '../widgets/apparition.dart';
import '../widgets/chargement.dart';
import '../widgets/entete_ecran.dart';
import '../widgets/erreur_reseau.dart';
import '../widgets/etat_vide.dart';
import '../widgets/plage_card.dart';
import 'detail_screen.dart';

/// Plages mises en favori (EF5).
class FavorisScreen extends StatefulWidget {
  /// Ramène à l'onglet des plages depuis l'état vide, si fourni par l'accueil.
  final VoidCallback? onExplorer;

  const FavorisScreen({super.key, this.onExplorer});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen> {
  late Future<List<Plage>> _futur;

  @override
  void initState() {
    super.initState();
    _futur = ApiService.getPlages();
  }

  void _recharger() {
    setState(() => _futur = ApiService.getPlages());
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;
    final favoris = context.watch<FavorisProvider>().ids;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, contraintes) {
          final marge = Chatt.margeLaterale(contraintes.maxWidth);
          final bas = Chatt.basListe(context);

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: EnteteEcran(
                  titre: t['favoris.titre'],
                  sousTitre: t['favoris.sous_titre'],
                  icone: Icons.favorite_rounded,
                  marge: marge,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              FutureBuilder<List<Plage>>(
                future: _futur,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SliverPadding(
                      padding: EdgeInsets.fromLTRB(marge, 12, marge, bas),
                      sliver: const SliverToBoxAdapter(child: ChargementPlages()),
                    );
                  }
                  if (snapshot.hasError) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: ErreurReseau(
                        message: ApiService.messagePour(snapshot.error!, t, 'erreur.plages'),
                        onReessayer: _recharger,
                      ),
                    );
                  }
                  final mesPlages =
                      snapshot.data!.where((plage) => favoris.contains(plage.id)).toList();
                  if (mesPlages.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: EtatVide(
                        icone: Icons.favorite_border_rounded,
                        titre: t['favoris.vide_titre'],
                        message: t['favoris.vide'],
                        libelleAction: widget.onExplorer == null ? null : t['favoris.explorer'],
                        onAction: widget.onExplorer,
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(marge, 12, marge, bas),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 440,
                        mainAxisExtent: 280,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Apparition(
                          key: ValueKey<String>(mesPlages[index].id),
                          index: index,
                          child: PlageCard(
                            plage: mesPlages[index],
                            hauteur: 280,
                            onTap: () => Navigator.push(
                              context,
                              ChattRoute(builder: (_) => DetailScreen(plage: mesPlages[index])),
                            ),
                          ),
                        ),
                        childCount: mesPlages.length,
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
