import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../theme/chatt_theme.dart';

class ParametresThemeSection extends StatelessWidget {
  const ParametresThemeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final sombre = theme.isDarkMode;
    final couleurs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: couleurs.surface,
        borderRadius: BorderRadius.circular(Chatt.rayonCarte),
        border: Border.all(
          color: couleurs.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Chatt.ocean, Chatt.turquoise],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              sombre ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mode ${sombre ? 'sombre' : 'clair'}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Personnalise l’apparence de CHATT',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: sombre,
            activeTrackColor: Chatt.turquoise,
            onChanged: (value) {
              context.read<ThemeProvider>().toggleTheme(value);
            },
          ),
        ],
      ),
    );
  }
}
