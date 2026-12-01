import '../widgets/nouvelles_fonctionnalites.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/options.dart';
import '../providers/langue_provider.dart';
import '../providers/profil_provider.dart';
import '../theme/chatt_theme.dart';
import '../widgets/apparition.dart';
import '../widgets/chatt_logo.dart';
import '../widgets/entete_ecran.dart';
import '../widgets/groupe_choix.dart';
import '../widgets/parametres_theme_section.dart';

/// ParamÃ¨tres : langue de l'interface, profil et moyen de transport (EF8).
class ParametresScreen extends StatelessWidget {
  const ParametresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final langue = context.watch<LangueProvider>();
    final profil = context.watch<ProfilProvider>();
    final t = langue.textes;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, contraintes) {
          final marge = Chatt.margeLaterale(contraintes.maxWidth, contenu: 760);

          return ListView(
            padding: EdgeInsets.only(bottom: Chatt.basListe(context)),
            children: [
          const NouvellesFonctionnalites(),
          const ParametresThemeSection(),
              EnteteEcran(
                titre: t['onglet.parametres'],
                sousTitre: t['param.sous_titre'],
                icone: Icons.tune_rounded,
                marge: marge,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(marge, 16, marge, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Apparition(
                      child: _Panneau(
                        icone: Icons.language_rounded,
                        titre: t['langue'],
                        enfant: SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: [
                              for (final entree in langues.entries)
                                ButtonSegment<String>(
                                  value: entree.key,
                                  label: Text(entree.value),
                                ),
                            ],
                            selected: {langue.code},
                            onSelectionChanged: (choix) => langue.changer(choix.first),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Apparition(
                      index: 1,
                      child: _Panneau(
                        icone: Icons.person_rounded,
                        titre: t['mon.profil'],
                        enfant: GroupeChoix(
                          options: profils,
                          selection: {profil.profil},
                          onChanged: (choix) => profil.setProfil(choix.first),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Apparition(
                      index: 2,
                      child: _Panneau(
                        icone: Icons.directions_car_filled_rounded,
                        titre: t['mon.transport'],
                        enfant: GroupeChoix(
                          options: transports,
                          selection: {profil.transport},
                          onChanged: (choix) => profil.setTransport(choix.first),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    Apparition(
                      index: 3,
                      child: Column(
                        children: [
                          const ChattLogo(taille: 52, avecTexte: false),
                          const SizedBox(height: 12),
                          Text(
                            t['app.nom'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: Chatt.ocean,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t['app.version'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Chatt.texteDoux, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Panneau blanc avec icÃ´ne et titre, regroupant un rÃ©glage.
class _Panneau extends StatelessWidget {
  final IconData icone;
  final String titre;
  final Widget enfant;

  const _Panneau({required this.icone, required this.titre, required this.enfant});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Chatt.rayonCarte),
        boxShadow: Chatt.ombreDouce(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Chatt.turquoise.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icone, color: const Color(0xFF058D89), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  titre,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          enfant,
        ],
      ),
    );
  }
}


