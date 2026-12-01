import 'package:flutter/material.dart';

import '../theme/chatt_theme.dart';
import 'bouton_chatt.dart';

/// État vide élégant : icône, titre, message et action optionnelle.
class EtatVide extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String? message;
  final String? libelleAction;
  final VoidCallback? onAction;

  const EtatVide({
    super.key,
    required this.icone,
    required this.titre,
    this.message,
    this.libelleAction,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFD6F4F0), Chatt.sable],
                  ),
                  boxShadow: Chatt.ombreDouce(Chatt.turquoise),
                ),
                child: Icon(icone, size: 48, color: Chatt.ocean),
              ),
              const SizedBox(height: 24),
              Text(
                titre,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: Chatt.texteDoux),
                ),
              ],
              if (libelleAction != null && onAction != null) ...[
                const SizedBox(height: 24),
                BoutonChatt(
                  label: libelleAction!,
                  icone: Icons.explore_outlined,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
