import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/options.dart';
import '../models/recommandation.dart';
import '../providers/langue_provider.dart';
import '../providers/profil_provider.dart';
import '../services/api_service.dart';
import '../services/textes.dart';
import '../theme/chatt_theme.dart';
import '../widgets/apparition.dart';
import '../widgets/bouton_chatt.dart';
import '../widgets/chargement.dart';
import '../widgets/entete_ecran.dart';
import '../widgets/erreur_reseau.dart';
import '../widgets/etat_vide.dart';
import '../widgets/groupe_choix.dart';
import '../widgets/plage_card.dart';
import '../widgets/section_title.dart';
import 'detail_screen.dart';

/// Assistant de recommandation (EF7) : profil, transport et priorités,
/// puis les trois meilleures plages calculées par le serveur.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  Future<List<Recommandation>>? _resultats;

  void _recommander() {
    final profil = context.read<ProfilProvider>();
    setState(() {
      _resultats = ApiService.getRecommandations(
        profil: profil.profil,
        transport: profil.transport,
        priorites: profil.prioritesChoisies.toList(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;
    final profil = context.watch<ProfilProvider>();

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, contraintes) {
          final marge = Chatt.margeLaterale(contraintes.maxWidth, contenu: 760);

          return ListView(
            padding: EdgeInsets.only(bottom: Chatt.basListe(context)),
            children: [
              EnteteEcran(
                titre: t['assistant.titre'],
                sousTitre: t['assistant.profil_titre'],
                icone: Icons.auto_awesome_rounded,
                marge: marge,
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: marge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Apparition(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Chatt.sable,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.tips_and_updates_rounded, color: Chatt.ocean),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                t['assistant.intro'],
                                style: const TextStyle(height: 1.5, color: Chatt.marine),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Apparition(
                      index: 1,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Chatt.rayonCarte),
                          boxShadow: Chatt.ombreDouce(),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionTitle(titre: t['votre.profil'], espaceHaut: 22),
                            GroupeChoix(
                              options: profils,
                              selection: {profil.profil},
                              onChanged: (choix) => profil.setProfil(choix.first),
                            ),
                            SectionTitle(titre: t['votre.transport']),
                            GroupeChoix(
                              options: transports,
                              selection: {profil.transport},
                              onChanged: (choix) => profil.setTransport(choix.first),
                            ),
                            SectionTitle(titre: t['vos.priorites']),
                            GroupeChoix(
                              options: priorites,
                              selection: profil.prioritesChoisies,
                              multi: true,
                              onChanged: (choix) => profil.setPriorites(choix),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Apparition(
                      index: 2,
                      child: BoutonChatt(
                        label: t['assistant.bouton'],
                        icone: Icons.auto_awesome_rounded,
                        pleineLargeur: true,
                        onPressed: _recommander,
                      ),
                    ),
                    if (_resultats != null) ...[
                      SectionTitle(
                        titre: t['assistant.recommande'],
                        sousTitre: t['assistant.resultats'],
                        espaceHaut: 32,
                      ),
                      _construireResultats(t),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _construireResultats(Textes t) {
    return FutureBuilder<List<Recommandation>>(
      future: _resultats,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ChargementPlages(nombre: 2);
        }
        if (snapshot.hasError) {
          return ErreurReseau(
            message: ApiService.messagePour(snapshot.error!, t, 'erreur.recommandations'),
            onReessayer: _recommander,
          );
        }
        final liste = snapshot.data!;
        if (liste.isEmpty) {
          return EtatVide(icone: Icons.search_off_rounded, titre: t['assistant.vide']);
        }
        return Column(
          children: [
            for (var i = 0; i < liste.length; i++)
              Apparition(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PlageCard(
                        plage: liste[i].plage,
                        score: liste[i].score,
                        onTap: () => Navigator.push(
                          context,
                          ChattRoute(builder: (_) => DetailScreen(plage: liste[i].plage)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final code in liste[i].raisons) _PuceRaison(label: t.raison(code)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Raison d'une recommandation, sous forme de puce discrète.
class _PuceRaison extends StatelessWidget {
  final String label;

  const _PuceRaison({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFDDF6F3),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, size: 16, color: Color(0xFF058D89)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Chatt.ocean,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
