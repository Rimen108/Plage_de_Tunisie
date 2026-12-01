import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/chatt_theme.dart';

/// Logo CHATT : pastille avec soleil et vagues, suivie du mot-symbole.
class ChattLogo extends StatelessWidget {
  final double taille;
  final bool avecTexte;
  final Color couleurTexte;

  const ChattLogo({
    super.key,
    this.taille = 38,
    this.avecTexte = true,
    this.couleurTexte = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: taille,
          height: taille,
          decoration: BoxDecoration(
            gradient: Chatt.degradeTurquoise,
            borderRadius: BorderRadius.circular(taille * 0.32),
            boxShadow: [
              BoxShadow(
                color: Chatt.turquoise.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: CustomPaint(painter: _LogoPainter()),
        ),
        if (avecTexte) ...[
          SizedBox(width: taille * 0.28),
          Text(
            'CHATT',
            style: TextStyle(
              fontFamily: Chatt.police,
              fontSize: taille * 0.48,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.4,
              color: couleurTexte,
            ),
          ),
        ],
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(Offset(w * 0.62, h * 0.34), w * 0.14, Paint()..color = Colors.white);
    for (var i = 0; i < 2; i++) {
      final y = h * (0.58 + i * 0.17);
      final chemin = Path()..moveTo(w * 0.18, y);
      for (double x = w * 0.18; x <= w * 0.82; x += 2) {
        chemin.lineTo(x, y + math.sin((x - w * 0.18) / (w * 0.64) * math.pi * 2) * h * 0.045);
      }
      canvas.drawPath(
        chemin,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.085
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: i == 0 ? 1 : 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter ancien) => false;
}
