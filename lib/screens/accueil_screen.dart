import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/langue_provider.dart';
import '../theme/chatt_theme.dart';
import '../widgets/chatt_nav.dart';
import 'assistant_screen.dart';
import 'favoris_screen.dart';
import 'liste_screen.dart';
import 'parametres_screen.dart';

/// Écran d'accueil : navigation entre les quatre onglets.
/// Barre flottante en bas sur mobile, rail latéral sur grand écran (Flutter Web).
class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  int _onglet = 0;

  void _aller(int index) => setState(() => _onglet = index);

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;
    final large = Chatt.estLarge(context);

    final items = [
      ChattNavItem(
        icone: Icons.beach_access_outlined,
        iconeActive: Icons.beach_access,
        label: t['onglet.plages'],
      ),
      ChattNavItem(
        icone: Icons.favorite_border_rounded,
        iconeActive: Icons.favorite_rounded,
        label: t['onglet.favoris'],
      ),
      ChattNavItem(
        icone: Icons.auto_awesome_outlined,
        iconeActive: Icons.auto_awesome,
        label: t['onglet.assistant'],
      ),
      ChattNavItem(
        icone: Icons.settings_outlined,
        iconeActive: Icons.settings,
        label: t['onglet.parametres'],
      ),
    ];

    final pages = IndexedStack(
      index: _onglet,
      children: [
        ListeScreen(onProfil: () => _aller(3)),
        FavorisScreen(onExplorer: () => _aller(0)),
        const AssistantScreen(),
        const ParametresScreen(),
      ],
    );

    if (large) {
      return Scaffold(
        body: Row(
          children: [
            ChattRail(items: items, index: _onglet, onChanged: _aller),
            Expanded(child: pages),
          ],
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: pages,
      bottomNavigationBar: ChattBarreFlottante(
        items: items,
        index: _onglet,
        onChanged: _aller,
      ),
    );
  }
}
