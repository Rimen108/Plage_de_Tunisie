import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/options.dart';
import '../models/plage.dart';
import '../models/signalement.dart';
import '../providers/langue_provider.dart';
import '../theme/chatt_theme.dart';
import '../widgets/apparition.dart';
import '../widgets/bouton_chatt.dart';
import '../widgets/section_title.dart';
import '../widgets/signalement_card.dart';

/// Formulaire de signalement (EF3) : type, niveau, date et commentaire.
/// L'écran renvoie un signalement non envoyé à DetailScreen, qui se charge du POST.
class SignalerScreen extends StatefulWidget {
  final Plage plage;

  const SignalerScreen({super.key, required this.plage});

  @override
  State<SignalerScreen> createState() => _SignalerScreenState();
}

class _SignalerScreenState extends State<SignalerScreen> {
  final _formulaire = GlobalKey<FormState>();
  final _commentaire = TextEditingController();
  String _type = iconesSignalement.keys.first;
  int _niveau = 3;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _commentaire.dispose();
    super.dispose();
  }

  /// Un constat ne peut pas être daté dans le futur, ni plus de 6 h en arrière :
  /// le serveur ne garde un signalement visible que 6 h après sa date.
  String? get _erreurDate {
    final maintenant = DateTime.now();
    if (_date.isAfter(maintenant)) return 'signaler.date_future';
    if (_date.isBefore(maintenant.subtract(const Duration(hours: 6)))) {
      return 'signaler.date_ancienne';
    }
    return null;
  }

  Future<void> _choisirDateHeure() async {
    final maintenant = DateTime.now();
    final jour = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(maintenant) ? maintenant : _date,
      firstDate: DateTime(2020),
      lastDate: maintenant,
    );
    if (jour == null || !mounted) return;

    final heure = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    if (heure == null || !mounted) return;

    setState(() {
      _date = DateTime(jour.year, jour.month, jour.day, heure.hour, heure.minute);
    });
  }

  void _envoyer() {
    if (!_formulaire.currentState!.validate() || _erreurDate != null) return;
    Navigator.pop(
      context,
      Signalement(
        plageId: widget.plage.id,
        type: _type,
        niveau: _niveau,
        dateHeure: _date,
        commentaire: _commentaire.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LangueProvider>().textes;
    final theme = Theme.of(context);
    final erreurDate = _erreurDate;
    final marge = Chatt.margeLaterale(MediaQuery.sizeOf(context).width, contenu: 760);

    return Scaffold(
      appBar: AppBar(
        title: Text(t['signaler.titre_ecran']),
        titleTextStyle: theme.textTheme.titleLarge,
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formulaire,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(marge, 4, marge, 40),
            children: [
              Apparition(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: Chatt.degradeOcean,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: Chatt.ombreDouce(Chatt.ocean),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.flag_rounded, color: Chatt.corail),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.plage.nom,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t['signaler.intro'],
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Type de signalement ---
              SectionTitle(titre: t['signaler.type']),
              LayoutBuilder(
                builder: (context, contraintes) {
                  final colonnes = contraintes.maxWidth >= 560 ? 4 : 2;
                  const ecart = 12.0;
                  final largeur = (contraintes.maxWidth - ecart * (colonnes - 1)) / colonnes;
                  return Wrap(
                    spacing: ecart,
                    runSpacing: ecart,
                    children: [
                      for (final entree in iconesSignalement.entries)
                        SizedBox(
                          width: largeur,
                          child: _TuileType(
                            icone: entree.value,
                            label: t[entree.key],
                            actif: _type == entree.key,
                            onTap: () => setState(() => _type = entree.key),
                          ),
                        ),
                    ],
                  );
                },
              ),

              // --- Niveau ---
              SectionTitle(titre: t['signaler.niveau']),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: Chatt.ombreDouce(),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (var i = 1; i <= 5; i++)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(end: i == 5 ? 0 : 8),
                              child: _CaseNiveau(
                                niveau: i,
                                actif: i <= _niveau,
                                selectionne: i == _niveau,
                                onTap: () => setState(() => _niveau = i),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          t['faible'],
                          style: const TextStyle(color: Chatt.texteDoux, fontSize: 12.5),
                        ),
                        Text(
                          t['tres_fort'],
                          style: const TextStyle(color: Chatt.texteDoux, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // --- Date et heure ---
              SectionTitle(titre: t['signaler.date']),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                elevation: 0,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: _choisirDateHeure,
                  child: Ink(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: erreurDate == null ? const Color(0xFFE2E6E4) : Chatt.corail,
                        width: erreurDate == null ? 1 : 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Chatt.turquoise.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.event_rounded, color: Chatt.turquoise),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                Signalement.formaterDateHeure(_date),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Chatt.ocean,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                erreurDate == null ? t['signaler.date_aide'] : t[erreurDate],
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: erreurDate == null
                                      ? Chatt.texteDoux
                                      : const Color(0xFFC0392B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.edit_calendar_rounded, color: Chatt.texteDoux),
                      ],
                    ),
                  ),
                ),
              ),

              // --- Commentaire ---
              SectionTitle(titre: t['signaler.commentaire']),
              TextFormField(
                controller: _commentaire,
                minLines: 4,
                maxLines: 6,
                maxLength: 200,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: t['signaler.commentaire_aide'],
                  alignLabelWithHint: true,
                ),
                validator: (valeur) =>
                    (valeur ?? '').trim().length < 10 ? t['signaler.commentaire_erreur'] : null,
              ),

              const SizedBox(height: 24),
              BoutonChatt.corail(
                label: t['envoyer'],
                icone: Icons.send_rounded,
                pleineLargeur: true,
                onPressed: _envoyer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tuile de choix du type de signalement (icône + libellé).
class _TuileType extends StatelessWidget {
  final IconData icone;
  final String label;
  final bool actif;
  final VoidCallback onTap;

  const _TuileType({
    required this.icone,
    required this.label,
    required this.actif,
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
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: actif ? Chatt.ocean : const Color(0xFFE2E6E4)),
          boxShadow: actif ? Chatt.ombreDouce(Chatt.ocean) : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icone, size: 28, color: actif ? Chatt.aqua : Chatt.ocean),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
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

/// Case de niveau de 1 à 5 : se colore selon la gravité (turquoise, ambre, corail).
class _CaseNiveau extends StatelessWidget {
  final int niveau;
  final bool actif;
  final bool selectionne;
  final VoidCallback onTap;

  const _CaseNiveau({
    required this.niveau,
    required this.actif,
    required this.selectionne,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final couleur = couleurNiveau(niveau);

    return Semantics(
      button: true,
      selected: selectionne,
      label: '$niveau / 5',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: selectionne ? 58 : 50,
        decoration: BoxDecoration(
          color: actif ? couleur : const Color(0xFFF0F2F1),
          borderRadius: BorderRadius.circular(16),
          boxShadow: selectionne
              ? [
                  BoxShadow(
                    color: couleur.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Center(
              child: Text(
                '$niveau',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: selectionne ? 20 : 17,
                  color: actif ? Colors.white : Chatt.texteDoux,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
