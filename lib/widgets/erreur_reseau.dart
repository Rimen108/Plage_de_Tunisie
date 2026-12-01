import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/langue_provider.dart';
import '../theme/chatt_theme.dart';
import 'bouton_chatt.dart';

/// Message d'erreur réseau avec un bouton pour recharger (EF6 et ENF3).
class ErreurReseau extends StatelessWidget {
  final String message;
  final VoidCallback onReessayer;

  const ErreurReseau({super.key, required this.message, required this.onReessayer});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Chatt.rayonCarte),
              boxShadow: Chatt.ombreDouce(),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Chatt.corail.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.cloud_off_rounded, size: 36, color: Chatt.corail),
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(height: 1.5, color: Chatt.marine),
                ),
                const SizedBox(height: 20),
                BoutonChatt(
                  label: t['reessayer'],
                  icone: Icons.refresh_rounded,
                  onPressed: onReessayer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
