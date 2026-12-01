import 'package:flutter/material.dart';

import '../theme/chatt_theme.dart';
import 'chatt_logo.dart';

/// Destination de navigation (icône, icône active, libellé déjà traduit).
class ChattNavItem {
  final IconData icone;
  final IconData iconeActive;
  final String label;

  const ChattNavItem({required this.icone, required this.iconeActive, required this.label});
}

/// Barre de navigation flottante en bas de l'écran (mobile).
class ChattBarreFlottante extends StatelessWidget {
  final List<ChattNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  const ChattBarreFlottante({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Chatt.ocean.withValues(alpha: 0.97),
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: Chatt.ocean.withValues(alpha: 0.38),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      flex: i == index ? 3 : 2,
                      child: _ItemBarre(
                        item: items[i],
                        actif: i == index,
                        onTap: () => onChanged(i),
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

class _ItemBarre extends StatelessWidget {
  final ChattNavItem item;
  final bool actif;
  final VoidCallback onTap;

  const _ItemBarre({required this.item, required this.actif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: actif,
      label: item.label,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: actif ? Chatt.aqua : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: actif ? 16 : 12, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      actif ? item.iconeActive : item.icone,
                      size: 24,
                      color: actif ? Chatt.ocean : Colors.white.withValues(alpha: 0.75),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      alignment: AlignmentDirectional.centerStart,
                      child: actif
                          ? Padding(
                              padding: const EdgeInsetsDirectional.only(start: 8),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 90),
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Chatt.ocean,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rail de navigation latéral (Flutter Web et grands écrans).
class ChattRail extends StatelessWidget {
  final List<ChattNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  const ChattRail({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: 96,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          gradient: Chatt.degradeOcean,
          borderRadius: BorderRadius.circular(36),
          boxShadow: [
            BoxShadow(
              color: Chatt.ocean.withValues(alpha: 0.30),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          children: [
            const ChattLogo(taille: 46, avecTexte: false),
            const SizedBox(height: 28),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < items.length; i++)
                        _ItemRail(
                          item: items[i],
                          actif: i == index,
                          onTap: () => onChanged(i),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemRail extends StatelessWidget {
  final ChattNavItem item;
  final bool actif;
  final VoidCallback onTap;

  const _ItemRail({required this.item, required this.actif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: actif,
      label: item.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: 76,
          decoration: BoxDecoration(
            color: actif ? Chatt.aqua : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      actif ? item.iconeActive : item.icone,
                      size: 26,
                      color: actif ? Chatt.ocean : Colors.white.withValues(alpha: 0.78),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: actif ? Chatt.ocean : Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
