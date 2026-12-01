import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/options.dart';
import '../models/plage.dart';
import '../providers/langue_provider.dart';
import '../providers/profil_provider.dart';
import '../services/api_service.dart';
import '../services/textes.dart';
import '../theme/chatt_theme.dart';
import '../widgets/apparition.dart';
import '../widgets/bouton_chatt.dart';
import '../widgets/chargement.dart';
import '../widgets/chatt_logo.dart';
import '../widgets/erreur_reseau.dart';
import '../widgets/etat_vide.dart';
import '../widgets/groupe_choix.dart';
import '../widgets/plage_card.dart';
import '../widgets/plage_visuel.dart';
import '../widgets/search_box.dart';
import '../widgets/section_title.dart';
import 'detail_screen.dart';

/// Accueil / découverte : en-tête immersif, recherche, sélections intelligentes
/// et liste filtrable des plages (EF1 et EF2).
class ListeScreen extends StatefulWidget {
  /// Ouvre l'onglet des paramètres (profil), si fourni par l'écran d'accueil.
  final VoidCallback? onProfil;

  const ListeScreen({super.key, this.onProfil});

  @override
  State<ListeScreen> createState() => _ListeScreenState();
}

class _ListeScreenState extends State<ListeScreen> {
  late Future<List<Plage>> _futur;
  String _region = 'Toutes';
  String _recherche = '';
  final GlobalKey _cleListe = GlobalKey();
  final ScrollController _defilement = ScrollController();

  @override
  void initState() {
    super.initState();
    _futur = ApiService.getPlages();
  }

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  void _recharger() {
    setState(() => _futur = ApiService.getPlages());
  }

  Future<void> _actualiser() async {
    setState(() => _futur = ApiService.getPlages());
    try {
      await _futur;
    } catch (_) {
      // L'erreur est affichée par le FutureBuilder.
    }
  }

  List<Plage> _filtrer(List<Plage> plages) {
    final recherche = _recherche.trim().toLowerCase();
    return plages.where((plage) {
      final region = _region == 'Toutes' || plage.gouvernorat == _region;
      final nom = recherche.isEmpty || plage.nom.toLowerCase().contains(recherche);
      return region && nom;
    }).toList();
  }

  void _ouvrir(Plage plage) {
    Navigator.push(context, ChattRoute(builder: (_) => DetailScreen(plage: plage)));
  }

  /// Fait défiler la page jusqu'à la liste des plages (action « Découvrir »).
  void _decouvrir() {
    final contexte = _cleListe.currentContext;
    if (contexte != null) {
      Scrollable.ensureVisible(
        contexte,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } else if (_defilement.hasClients) {
      _defilement.animateTo(
        420,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;
    final profil = context.watch<ProfilProvider>().profil;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, contraintes) {
          final marge = Chatt.margeLaterale(contraintes.maxWidth);
          final bas = Chatt.basListe(context);

          return RefreshIndicator(
            onRefresh: _actualiser,
            child: CustomScrollView(
              controller: _defilement,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _Hero(
                    t: t,
                    profil: profil,
                    marge: marge,
                    large: contraintes.maxWidth >= 720,
                    onProfil: widget.onProfil,
                    onRecherche: (valeur) => setState(() => _recherche = valeur),
                    onDecouvrir: _decouvrir,
                  ),
                ),
                FutureBuilder<List<Plage>>(
                  future: _futur,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return SliverPadding(
                        padding: EdgeInsets.fromLTRB(marge, 28, marge, bas),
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
                    return _contenu(context, t, snapshot.data!, marge, bas);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _contenu(BuildContext context, Textes t, List<Plage> toutes, double marge, double bas) {
    final plages = _filtrer(toutes);
    final decouverte = _recherche.trim().isEmpty && _region == 'Toutes' && toutes.length >= 3;

    final calmes = [...toutes]
      ..sort((a, b) => a.meteo.hauteurVagues.compareTo(b.meteo.hauteurVagues));
    final proches = [...toutes]..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(marge, 0, marge, bas),
      sliver: SliverMainAxisGroup(
        slivers: [
          if (decouverte)
            SliverToBoxAdapter(
              child: _carrousel(
                titre: t['section.parfait'],
                sousTitre: t['section.parfait.sous'],
                liste: calmes.take(5).toList(),
              ),
            ),
          if (decouverte)
            SliverToBoxAdapter(
              child: _carrousel(
                titre: t['section.proches'],
                sousTitre: t['section.proches.sous'],
                liste: proches.take(5).toList(),
              ),
            ),
          SliverToBoxAdapter(
            child: Container(
              key: _cleListe,
              child: SectionTitle(
                titre: t['section.toutes'],
                sousTitre: t.remplacer('liste.compte', {'n': '${plages.length}'}),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: GroupeChoix(
              options: regions,
              selection: {_region},
              defilement: true,
              onChanged: (choix) => setState(() => _region = choix.first),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 18)),
          if (plages.isEmpty)
            SliverToBoxAdapter(
              child: EtatVide(
                icone: Icons.search_off_rounded,
                titre: t['liste.vide'],
              ),
            )
          else
            SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 440,
                mainAxisExtent: 280,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => Apparition(
                  index: index,
                  child: PlageCard(
                    plage: plages[index],
                    hauteur: 280,
                    onTap: () => _ouvrir(plages[index]),
                  ),
                ),
                childCount: plages.length,
              ),
            ),
        ],
      ),
    );
  }

  Widget _carrousel({
    required String titre,
    required String sousTitre,
    required List<Plage> liste,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(titre: titre, sousTitre: sousTitre),
        SizedBox(
          height: 300,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
            itemCount: liste.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) => Apparition(
              index: index,
              child: PlageCard(
                plage: liste[index],
                largeur: 290,
                hauteur: 272,
                onTap: () => _ouvrir(liste[index]),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// En-tête immersif : identité, salutation, titre éditorial, recherche et action.
class _Hero extends StatelessWidget {
  final Textes t;
  final String profil;
  final double marge;
  final bool large;
  final VoidCallback? onProfil;
  final ValueChanged<String> onRecherche;
  final VoidCallback onDecouvrir;

  const _Hero({
    required this.t,
    required this.profil,
    required this.marge,
    required this.large,
    required this.onProfil,
    required this.onRecherche,
    required this.onDecouvrir,
  });

  String get _salutation {
    final heure = DateTime.now().hour;
    if (heure < 12) return t['salut.matin'];
    if (heure < 18) return t['salut.apresmidi'];
    return t['salut.soir'];
  }

  @override
  Widget build(BuildContext context) {
    final recherche = SearchBox(hint: t['rechercher'], onChanged: onRecherche);
    final bouton = BoutonChatt.corail(
      label: t['hero.decouvrir'],
      icone: Icons.explore_rounded,
      onPressed: onDecouvrir,
      pleineLargeur: !large,
    );

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          const Positioned.fill(
            child: PlageVisuel(
              plageId: '2',
              cheminPhoto: 'assets/images/hero.jpg',
              rayon: 0,
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xD1073B4C), Color(0x73073B4C), Color(0xC2073B4C)],
                  stops: [0, 0.5, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(marge, 16, marge, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const ChattLogo(),
                      const Spacer(),
                      if (onProfil != null)
                        Tooltip(
                          message: t['onglet.parametres'],
                          child: Material(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: onProfil,
                              child: const SizedBox(
                                width: 46,
                                height: 46,
                                child: Icon(Icons.person_rounded, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: large ? 72 : 52),
                  Apparition(
                    child: Row(
                      children: [
                        Text(
                          _salutation,
                          style: const TextStyle(
                            color: Chatt.aqua,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              t.remplacer('profil.actuel', {'profil': t[profil]}),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Apparition(
                    index: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Text(
                        t['hero.titre'],
                        style: Chatt.titreEditorial.copyWith(fontSize: large ? 52 : 34),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Apparition(
                    index: 2,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Text(
                        t['hero.sous_titre'],
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.86),
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Apparition(
                    index: 3,
                    child: large
                        ? ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: Row(
                              children: [
                                Expanded(child: recherche),
                                const SizedBox(width: 14),
                                bouton,
                              ],
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [recherche, const SizedBox(height: 14), bouton],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
