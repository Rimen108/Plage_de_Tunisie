import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/langue_provider.dart';
import '../theme/chatt_theme.dart';

/// Champ de recherche : appelle onChanged à chaque lettre saisie.
/// Forme pilule avec ombre douce et bouton d'effacement.
class SearchBox extends StatefulWidget {
  final String hint;
  final ValueChanged<String> onChanged;

  const SearchBox({super.key, required this.hint, required this.onChanged});

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  final TextEditingController _controle = TextEditingController();

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: Chatt.ombreDouce(),
      ),
      child: TextField(
        controller: _controle,
        onChanged: (valeur) {
          widget.onChanged(valeur);
          setState(() {});
        },
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontWeight: FontWeight.w500, color: Chatt.marine),
        decoration: InputDecoration(
          hintText: widget.hint,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
          prefixIcon: const Icon(Icons.search_rounded, color: Chatt.turquoise, size: 26),
          suffixIcon: _controle.text.isEmpty
              ? null
              : IconButton(
                  tooltip: t['liste.effacer'],
                  icon: const Icon(Icons.close_rounded, color: Chatt.texteDoux),
                  onPressed: () {
                    _controle.clear();
                    widget.onChanged('');
                    setState(() {});
                  },
                ),
        ),
      ),
    );
  }
}
