import '../widgets/itineraire_plage_section.dart';
import '../widgets/decouverte_plage_section.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lieu_proche.dart';
import '../models/plage.dart';
import '../models/signalement.dart';
import '../providers/langue_provider.dart';
import '../services/api_service.dart';
import '../services/textes.dart';
import '../theme/chatt_theme.dart';
import '../widgets/acces_chip.dart';
import '../widgets/apparition.dart';
import '../widgets/bouton_chatt.dart';
import '../widgets/erreur_reseau.dart';
import '../widgets/favorite_button.dart';
import '../widgets/meteo_title.dart';
import '../widgets/plage_card.dart';
import '../widgets/plage_visuel.dart';
import '../widgets/section_title.dart';
import '../widgets/signalement_card.dart';
import 'confirmation_screen.dart';
import 'signaler_screen.dart';

/// DÃ©tail d'une plage : mÃ©tÃ©o, accÃ¨s, lieux proches et signalements (EF4 et EF6).
class DetailScreen extends StatefulWidget {
  final Plage plage;

  const DetailScreen({super.key, required this.plage});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  static const double _hauteurEntete = 360;

  late Future<List<Signalement>> _signalements;
  bool _envoiEnCours = false;

  @override
  void initState() {
    super.initState();
    _signalements = ApiService.getSignalements(widget.plage.id);
  }

  void _recharger() {
    setState(() => _signalements = ApiService.getSignalements(widget.plage.id));
  }

  /// Parcours d'envoi : formulaire, puis POST, puis confirmation, puis retour ici.
  Future<void> _signaler() async {
    final t = context.read<LangueProvider>().textes;
    final brouillon = await Navigator.push<Signalement>(
      context,
      ChattRoute<Signalement>(builder: (_) => SignalerScreen(plage: widget.plage)),
    );
    if (brouillon == null || !mounted) return;

    setState(() => _envoiEnCours = true);
    try {
      final cree = await ApiService.creerSignalement(brouillon);
      if (!mounted) return;
      _recharger();
      await Navigator.push(
        context,
        ChattRoute<void>(
          builder: (_) => ConfirmationScreen(plage: widget.plage, signalement: cree),
        ),
      );
    } catch (erreur) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ApiService.messagePour(erreur, t, 'erreur.envoi'))),
      );
    } finally {
      if (mounted) setState(() => _envoiEnCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;
    final plage = widget.plage;

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: BoutonChatt.corail(
        label: _envoiEnCours ? t['envoi.en_cours'] : t['signaler.titre_ecran'],
        icone: Icons.flag_rounded,
        enCours: _envoiEnCours,
        onPressed: _envoiEnCours ? null : _signaler,
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: _hauteurEntete,
            backgroundColor: Chatt.ocean,
            automaticallyImplyLeading: false,
            leadingWidth: 64,
            leading: Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: _BoutonVerre(
                  icone: Icons.arrow_back_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onTap: () => Navigator.maybePop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: FavoriteButton(plageId: plage.id, surImage: true),
              ),
            ],
            flexibleSpace: _Entete(plage: plage, t: t, hauteurPleine: _hauteurEntete),
          ),
          SliverToBoxAdapter(
            child: CentreLargeur(
              largeurMax: 900,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                child: _contenu(context, t, plage),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contenu(BuildContext context, Textes t, Plage plage) {
    final largeCarte = BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: Chatt.ombreDouce(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Ã€ propos et distance ---
        Apparition(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(titre: t['detail.apropos'], espaceHaut: 8),
              Text(
                plage.description,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: largeCarte,
                child: Row(
                  children: [
                    _BulleIcone(icone: Icons.directions_car_filled_rounded, couleur: Chatt.ocean),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t['distance'],
                            style: const TextStyle(fontSize: 12, color: Chatt.texteDoux),
                          ),
                          Text(
                            t.distanceEtDuree(plage.distanceKm, plage.dureeMin),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: Chatt.ocean,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // --- La mer aujourd'hui ---
        SectionTitle(titre: t['mer.aujourdhui']),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: Chatt.degradeOcean,
            borderRadius: BorderRadius.circular(24),
            boxShadow: Chatt.ombreDouce(Chatt.ocean),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.waves_rounded,
                  color: couleurEtatMer(plage.meteo.hauteurVagues),
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  t.etatMer(plage.meteo),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisExtent: 84,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          children: [
            MeteoTile(
              icone: Icons.waves_rounded,
              label: t['vagues'],
              valeur: t.vagues(plage.meteo),
              couleur: Chatt.turquoise,
            ),
            MeteoTile(
              icone: Icons.thermostat_rounded,
              label: t['eau'],
              valeur: t.eau(plage.meteo),
              couleur: Chatt.corail,
            ),
            MeteoTile(
              icone: Icons.air_rounded,
              label: t['vent'],
              valeur: t.vent(plage.meteo),
              couleur: Chatt.ocean,
            ),
            MeteoTile(
              icone: Icons.wb_sunny_rounded,
              label: t['UV'],
              valeur: '${plage.meteo.uv}',
              couleur: Chatt.ambre,
            ),
          ],
        ),

        // --- AccÃ¨s et Ã©quipements ---
        SectionTitle(titre: t['acces.titre']),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AccesChip(
              label: t.acces(plage.accesRoute),
              disponible: plage.accesRoute != 'piste_4x4',
            ),
            AccesChip(label: t['parking'], disponible: plage.parking),
            AccesChip(label: t['ombre'], disponible: plage.ombre),
            AccesChip(label: t['toilettes'], disponible: plage.toilettes),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: largeCarte,
          child: Column(
            children: [
              Row(
                children: [
                  _BulleIcone(icone: Icons.stairs_rounded, couleur: Chatt.turquoise),
                  const SizedBox(width: 14),
                  Expanded(child: Text(t.escaliers(plage.escaliers))),
                ],
              ),
              const Divider(height: 28),
              Row(
                children: [
                  _BulleIcone(icone: Icons.elderly_rounded, couleur: Chatt.corail),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${t['confort.seniors']} : ${plage.accessibiliteSeniors}/5'),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            for (var i = 1; i <= 5; i++)
                              Icon(
                                Icons.star_rounded,
                                size: 20,
                                color: i <= plage.accessibiliteSeniors
                                    ? Chatt.ambre
                                    : const Color(0xFFE2E6E4),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // --- Restaurants et cafÃ©s ---
        SectionTitle(titre: t['Restaurants et cafÃ©s']),
        if (plage.lieux.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: largeCarte,
            child: Text(t['commerces.aucun'], style: const TextStyle(color: Chatt.texteDoux)),
          ),
        for (final lieu in plage.lieux) _tuileLieu(t, lieu),

        // --- Photos et lieux externes ---
        DecouvertePlageSection(plageId: plage.id),

        // --- Itineraire ---
        ItinerairePlageSection(plageId: plage.id),
        // --- Signalements ---
        SectionTitle(titre: t['signalements.titre']),
        FutureBuilder<List<Signalement>>(
          future: _signalements,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return ErreurReseau(
                message: ApiService.messagePour(snapshot.error!, t, 'erreur.signalements'),
                onReessayer: _recharger,
              );
            }
            final liste = snapshot.data!;
            if (liste.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: largeCarte,
                child: Row(
                  children: [
                    _BulleIcone(icone: Icons.verified_rounded, couleur: Chatt.turquoise),
                    const SizedBox(width: 14),
                    Expanded(child: Text(t['signalements.aucun'])),
                  ],
                ),
              );
            }
            return Column(
              children: [
                for (var i = 0; i < liste.length; i++)
                  Apparition(
                    index: i,
                    child: SignalementCard(signalement: liste[i], t: t),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _tuileLieu(Textes t, LieuProche lieu) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: Chatt.ombreDouce(),
      ),
      child: Row(
        children: [
          _BulleIcone(
            icone: lieu.estCafe ? Icons.local_cafe_rounded : Icons.restaurant_rounded,
            couleur: lieu.estCafe ? Chatt.corail : Chatt.ocean,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lieu.nom,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Chatt.ocean),
                ),
                Text(
                  '${t[lieu.categorie]} Â· ${lieu.distanceM} m',
                  style: const TextStyle(fontSize: 13, color: Chatt.texteDoux),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bulle colorÃ©e contenant une icÃ´ne.
class _BulleIcone extends StatelessWidget {
  final IconData icone;
  final Color couleur;

  const _BulleIcone({required this.icone, required this.couleur});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icone, color: couleur, size: 22),
    );
  }
}

/// Bouton rond translucide posÃ© sur la photo (retour).
class _BoutonVerre extends StatelessWidget {
  final IconData icone;
  final String tooltip;
  final VoidCallback onTap;

  const _BoutonVerre({required this.icone, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Icon(icone, color: Chatt.ocean),
          ),
        ),
      ),
    );
  }
}

/// Image d'en-tÃªte : le titre se rÃ©duit en dÃ©filant et la barre prend la couleur ocÃ©an.
class _Entete extends StatelessWidget {
  final Plage plage;
  final Textes t;
  final double hauteurPleine;

  const _Entete({required this.plage, required this.t, required this.hauteurPleine});

  @override
  Widget build(BuildContext context) {
    final haut = MediaQuery.paddingOf(context).top + kToolbarHeight;

    return LayoutBuilder(
      builder: (context, contraintes) {
        final etendue = ((contraintes.maxHeight - haut) / (hauteurPleine - haut)).clamp(0.0, 1.0);
        final titreReduit = ((0.35 - etendue) / 0.35).clamp(0.0, 1.0);

        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              PlageVisuel(plageId: plage.id, rayon: 0),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x8C073B4C), Color(0x00073B4C), Color(0x00073B4C), Color(0xE6073B4C)],
                    stops: [0, 0.28, 0.5, 1],
                  ),
                ),
              ),
              Positioned.fill(
                child: ColoredBox(color: Chatt.ocean.withValues(alpha: 1 - etendue)),
              ),
              // Titre compact visible quand la barre est rÃ©duite.
              PositionedDirectional(
                start: 72,
                end: 72,
                top: MediaQuery.paddingOf(context).top,
                height: kToolbarHeight,
                child: Opacity(
                  opacity: titreReduit,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      plage.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ),
              // Titre Ã©ditorial visible quand l'image est dÃ©ployÃ©e.
              PositionedDirectional(
                start: 22,
                end: 22,
                bottom: 44,
                child: Opacity(
                  opacity: etendue,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.place_rounded, size: 16, color: Chatt.aqua),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              plage.gouvernorat,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plage.nom,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bord arrondi qui donne l'effet de feuille posÃ©e sur l'image.
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: -1,
                height: 30,
                child: Opacity(
                  opacity: etendue,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Chatt.blancChaud,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

