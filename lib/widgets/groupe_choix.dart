import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/langue_provider.dart';
import '../theme/chatt_theme.dart';

/// Groupe de pastilles de choix. Un seul choix ou plusieurs (multi).
/// Les libellés sont traduits par Textes ; la valeur renvoyée reste le libellé français.
/// Avec [defilement], les pastilles sont sur une seule ligne défilante.
class GroupeChoix extends StatelessWidget {
  final List<String> options;
  final Set<String> selection;
  final bool multi;
  final bool defilement;
  final ValueChanged<Set<String>> onChanged;

  const GroupeChoix({
    super.key,
    required this.options,
    required this.selection,
    required this.onChanged,
    this.multi = false,
    this.defilement = false,
  });

  void _basculer(String option) {
    if (!multi) {
      onChanged({option});
      return;
    }
    final nouvelle = {...selection};
    if (!nouvelle.add(option)) nouvelle.remove(option);
    onChanged(nouvelle);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;

    final pastilles = [
      for (final option in options)
        _Pastille(
          label: t[option],
          actif: selection.contains(option),
          multi: multi,
          onTap: () => _basculer(option),
        ),
    ];

    if (defilement) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < pastilles.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              pastilles[i],
            ],
          ],
        ),
      );
    }

    return Wrap(spacing: 8, runSpacing: 8, children: pastilles);
  }
}

class _Pastille extends StatelessWidget {
  final String label;
  final bool actif;
  final bool multi;
  final VoidCallback onTap;

  const _Pastille({
    required this.label,
    required this.actif,
    required this.multi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: actif,
      label: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: actif ? Chatt.ocean : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: actif ? Chatt.ocean : const Color(0xFFE2E6E4)),
          boxShadow: actif ? Chatt.ombreDouce(Chatt.ocean) : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (multi && actif) ...[
                    const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13.5,
                      color: actif ? Colors.white : Chatt.marine,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
