import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/plage.dart';
import '../models/signalement.dart';
import '../providers/langue_provider.dart';
import '../theme/chatt_theme.dart';
import '../widgets/apparition.dart';
import '../widgets/bouton_chatt.dart';

/// Confirmation après l'envoi d'un signalement (EF4).
/// Cet écran n'est ouvert par DetailScreen qu'une fois la réponse du serveur reçue.
class ConfirmationScreen extends StatefulWidget {
  final Plage plage;
  final Signalement signalement;

  const ConfirmationScreen({
    super.key,
    required this.plage,
    required this.signalement,
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;
    final theme = Theme.of(context);
    final signalement = widget.signalement;

    return Scaffold(
      appBar: AppBar(
        title: Text(t['confirmation.titre']),
        titleTextStyle: theme.textTheme.titleLarge,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: CentreLargeur(
            largeurMax: 560,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: SizedBox(
                    width: 200,
                    height: 200,
                    child: AnimatedBuilder(
                      animation: _animation,
                      builder: (context, _) => CustomPaint(
                        painter: _SuccesPainter(_animation.value),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Apparition(
                  index: 2,
                  child: Text(
                    t['confirmation.merci'],
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(fontSize: 26),
                  ),
                ),
                const SizedBox(height: 8),
                Apparition(
                  index: 3,
                  child: Text(
                    t.remplacer('confirmation.texte', {'plage': widget.plage.nom}),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Chatt.texteDoux, height: 1.5),
                  ),
                ),
                const SizedBox(height: 24),
                Apparition(
                  index: 4,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(Chatt.rayonCarte),
                      boxShadow: Chatt.ombreDouce(),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ligne(t['confirmation.reference'], signalement.id ?? '-'),
                        const Divider(height: 24),
                        _ligne(t['confirmation.type'], t[signalement.type]),
                        const Divider(height: 24),
                        _ligne(t['confirmation.date'], signalement.dateAffichee),
                        const Divider(height: 24),
                        _ligne(
                          t['signaler.commentaire'],
                          signalement.commentaire.isEmpty
                              ? t['commentaire.aucun']
                              : signalement.commentaire,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Apparition(
                  index: 5,
                  child: BoutonChatt(
                    label: t['confirmation.retour'],
                    icone: Icons.beach_access_rounded,
                    pleineLargeur: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(height: 12),
                Apparition(
                  index: 6,
                  child: TextButton.icon(
                    onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                    icon: const Icon(Icons.explore_outlined),
                    label: Text(t['confirmation.explorer']),
                    style: TextButton.styleFrom(
                      foregroundColor: Chatt.ocean,
                      minimumSize: const Size.fromHeight(48),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ligne(String libelle, String valeur) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          libelle,
          style: const TextStyle(fontSize: 12, color: Chatt.texteDoux, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 2),
        Text(
          valeur,
          style: const TextStyle(fontWeight: FontWeight.w700, color: Chatt.ocean, height: 1.4),
        ),
      ],
    );
  }
}

/// Pastille de réussite : onde qui s'étend, disque turquoise et coche qui se dessine.
class _SuccesPainter extends CustomPainter {
  final double progression;

  const _SuccesPainter(this.progression);

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final rayon = size.width * 0.31;

    // Ondes qui s'éloignent du disque.
    for (var i = 0; i < 2; i++) {
      final t = ((progression - 0.3 - i * 0.15) / 0.55).clamp(0.0, 1.0);
      if (t <= 0) continue;
      canvas.drawCircle(
        centre,
        rayon * (1 + 0.55 * Curves.easeOut.transform(t)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Chatt.turquoise.withValues(alpha: (1 - t) * 0.35),
      );
    }

    // Disque qui apparaît avec un léger rebond.
    final apparition = Curves.easeOutBack.transform((progression / 0.4).clamp(0.0, 1.0));
    final disque = Rect.fromCircle(center: centre, radius: math.max(0, rayon * apparition));
    canvas.drawCircle(
      centre,
      math.max(0, rayon * apparition),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Chatt.aqua, Chatt.turquoise],
        ).createShader(disque),
    );

    // Coche dessinée progressivement.
    final p = ((progression - 0.35) / 0.5).clamp(0.0, 1.0);
    if (p > 0) {
      final w = size.width;
      final h = size.height;
      final chemin = Path()
        ..moveTo(w * 0.38, h * 0.51)
        ..lineTo(w * 0.47, h * 0.60)
        ..lineTo(w * 0.63, h * 0.41);
      for (final mesure in chemin.computeMetrics()) {
        canvas.drawPath(
          mesure.extractPath(0, mesure.length * Curves.easeOut.transform(p)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.width * 0.045
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = Colors.white,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SuccesPainter ancien) => ancien.progression != progression;
}
