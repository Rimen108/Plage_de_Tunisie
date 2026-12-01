import 'package:flutter/material.dart';

import '../screens/recherche_plage_screen.dart';
import '../screens/assistant_conversation_screen.dart';

class NouvellesFonctionnalites extends StatelessWidget {
  const NouvellesFonctionnalites({super.key});

  void _ouvrir(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.explore_rounded),
            ),
            title: const Text(
              'Découvrir une plage',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text('Recherche, météo, photos et lieux proches'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _ouvrir(
              context,
              const RecherchePlageScreen(),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.smart_toy_rounded),
            ),
            title: const Text(
              'Assistant intelligent',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text('Pose tes questions sur les plages tunisiennes'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _ouvrir(
              context,
              const AssistantConversationScreen(),
            ),
          ),
        ],
      ),
    );
  }
}
