import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animation d'entrée discrète : fondu et léger glissement vers le haut.
/// [index] décale légèrement l'apparition des éléments d'une liste.
class Apparition extends StatelessWidget {
  final Widget child;
  final int index;

  const Apparition({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) {
    final delai = math.min(index, 8) * 70;
    final total = 480 + delai;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delai / total, 1, curve: Curves.easeOutCubic),
      builder: (context, valeur, enfant) {
        return Opacity(
          opacity: valeur.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - valeur)),
            child: enfant,
          ),
        );
      },
      child: child,
    );
  }
}
