import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/chatt_theme.dart';

/// Visuel d'une plage.
///
/// Si une photo `assets/images/plages/<id>.jpg` existe, elle est affichée.
/// Sinon, une illustration méditerranéenne (ciel, soleil, mer, sable) est
/// dessinée par le code : aucune image cassée, aucune dépendance réseau.
/// Le motif varie selon l'identifiant de la plage pour que chaque carte soit unique.
class PlageVisuel extends StatelessWidget {
  final double? largeur;
  final double? hauteur;
  final double rayon;
  final String? plageId;

  /// Chemin d'une photo à essayer en priorité (remplace le chemin par défaut).
  final String? cheminPhoto;
  final Widget? child;

  const PlageVisuel({
    super.key,
    this.largeur,
    this.hauteur,
    this.rayon = 14,
    this.plageId,
    this.cheminPhoto,
    this.child,
  });

  static int _graine(String? id) {
    if (id == null || id.isEmpty) return 0;
    final nombre = int.tryParse(id);
    if (nombre != null) return nombre.abs();
    return id.codeUnits.fold<int>(0, (a, b) => a + b);
  }

  @override
  Widget build(BuildContext context) {
    final scene = CustomPaint(
      painter: ScenePlagePainter(_graine(plageId)),
      child: const SizedBox.expand(),
    );
    final chemin = cheminPhoto ?? (plageId == null ? null : 'assets/images/plages/$plageId.jpg');

    return ClipRRect(
      borderRadius: BorderRadius.circular(rayon),
      child: SizedBox(
        width: largeur,
        height: hauteur,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (chemin == null)
              scene
            else
              Image.asset(
                chemin,
                fit: BoxFit.cover,
                errorBuilder: (context, erreur, pile) => scene,
              ),
            if (child != null) child!,
          ],
        ),
      ),
    );
  }
}

/// Illustration d'une plage méditerranéenne (ciel, soleil, mer, sable, voilier ou parasol).
class ScenePlagePainter extends CustomPainter {
  final int graine;

  const ScenePlagePainter(this.graine);

  // ciel haut, ciel bas, soleil, mer claire, mer profonde
  static const List<List<Color>> _palettes = [
    [Color(0xFF8FE3DA), Color(0xFFFFF3DD), Color(0xFFFFD27A), Color(0xFF45D6C5), Color(0xFF06A6A1)],
    [Color(0xFFFFB9A3), Color(0xFFFFEBCF), Color(0xFFFF7965), Color(0xFF38BDB6), Color(0xFF0A6C7C)],
    [Color(0xFF7FD6EA), Color(0xFFEAF8F4), Color(0xFFFFF1B8), Color(0xFF06B6B0), Color(0xFF0B7A8C)],
    [Color(0xFF3F86A3), Color(0xFFF6D9B8), Color(0xFFFFC38A), Color(0xFF1B8FA0), Color(0xFF073B4C)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;
    final p = _palettes[graine % _palettes.length];
    final horizon = h * 0.52;

    // Ciel
    final cielRect = Rect.fromLTWH(0, 0, w, horizon + 1);
    canvas.drawRect(
      cielRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p[0], p[1]],
        ).createShader(cielRect),
    );

    // Soleil et halo
    final centreSoleil = Offset(w * (0.22 + 0.56 * (((graine * 37) % 100) / 100)), horizon * 0.58);
    final rayonSoleil = math.min(w, h) * 0.12;
    canvas.drawCircle(
      centreSoleil,
      rayonSoleil * 3,
      Paint()
        ..shader = RadialGradient(
          colors: [p[2].withValues(alpha: 0.55), p[2].withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: centreSoleil, radius: rayonSoleil * 3)),
    );
    canvas.drawCircle(centreSoleil, rayonSoleil, Paint()..color = p[2]);

    // Mer
    final merRect = Rect.fromLTWH(0, horizon, w, h * 0.34);
    canvas.drawRect(
      merRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p[3], p[4]],
        ).createShader(merRect),
    );

    // Reflet du soleil sur l'eau
    for (var i = 0; i < 4; i++) {
      final largeur = rayonSoleil * (1.6 - i * 0.3);
      final y = horizon + h * (0.02 + i * 0.03);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(centreSoleil.dx, y), width: largeur, height: h * 0.008),
          const Radius.circular(4),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.35 - i * 0.07),
      );
    }

    // Vagues
    for (var i = 0; i < 3; i++) {
      final base = horizon + h * (0.10 + i * 0.07);
      final amplitude = h * (0.008 + i * 0.003);
      final chemin = Path()..moveTo(0, base);
      for (double x = 0; x <= w; x += 4) {
        chemin.lineTo(x, base + math.sin((x / w) * math.pi * (4 + i * 2) + graine + i) * amplitude);
      }
      canvas.drawPath(
        chemin,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, h * 0.006)
          ..color = Colors.white.withValues(alpha: 0.22 - i * 0.04),
      );
    }

    // Voilier (variantes paires)
    if (graine % 2 == 0) {
      final bx = w * (0.62 + 0.2 * ((graine % 3) / 3));
      final by = horizon + h * 0.035;
      final s = h * 0.09;
      canvas.drawPath(
        Path()
          ..moveTo(bx, by - s)
          ..lineTo(bx + s * 0.55, by - s * 0.1)
          ..lineTo(bx, by - s * 0.1)
          ..close(),
        Paint()..color = Colors.white.withValues(alpha: 0.95),
      );
      canvas.drawPath(
        Path()
          ..moveTo(bx - s * 0.5, by - s * 0.02)
          ..lineTo(bx + s * 0.6, by - s * 0.02)
          ..lineTo(bx + s * 0.4, by + s * 0.12)
          ..lineTo(bx - s * 0.3, by + s * 0.12)
          ..close(),
        Paint()..color = Chatt.marine.withValues(alpha: 0.85),
      );
    }

    // Sable
    final sable = Path()
      ..moveTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.35, h * 0.73, w * 0.68, h * 0.80)
      ..quadraticBezierTo(w * 0.88, h * 0.84, w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final sableRect = Rect.fromLTWH(0, h * 0.72, w, h * 0.28);
    canvas.drawPath(
      sable,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7EEDD), Color(0xFFE6D2B0)],
        ).createShader(sableRect),
    );

    // Écume
    final ecume = Path()
      ..moveTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.35, h * 0.73, w * 0.68, h * 0.80)
      ..quadraticBezierTo(w * 0.88, h * 0.84, w, h * 0.78);
    canvas.drawPath(
      ecume,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, h * 0.012)
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.85),
    );

    // Parasol (variantes impaires)
    if (graine % 2 == 1) {
      final px = w * (0.2 + 0.15 * ((graine % 4) / 4));
      final py = h * 0.88;
      final r = h * 0.11;
      final sommet = Offset(px + r * 0.15, py - r * 1.5);
      canvas.drawLine(
        Offset(px, py),
        sommet,
        Paint()
          ..color = Chatt.marine.withValues(alpha: 0.7)
          ..strokeWidth = math.max(1.5, h * 0.008)
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawArc(
        Rect.fromCenter(center: sommet, width: r * 2.4, height: r * 1.6),
        math.pi,
        math.pi,
        true,
        Paint()..color = Chatt.corail,
      );
      canvas.drawArc(
        Rect.fromCenter(center: sommet, width: r * 0.9, height: r * 1.6),
        math.pi,
        math.pi,
        true,
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ScenePlagePainter ancien) => ancien.graine != graine;
}
