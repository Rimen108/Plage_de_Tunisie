import 'package:flutter/material.dart';
import '../services/api_avance_service.dart';

class AssistantConversationScreen extends StatefulWidget {
  const AssistantConversationScreen({super.key});

  @override
  State<AssistantConversationScreen> createState() =>
      _AssistantConversationScreenState();
}

class _AssistantConversationScreenState
    extends State<AssistantConversationScreen> {
  final TextEditingController _messageController =
      TextEditingController();

  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> _messages = [];

  bool _chargement = false;

  static const Color ocean = Color(0xFF073B4C);
  static const Color turquoise = Color(0xFF06B6B0);
  static const Color sand = Color(0xFFF4EBDD);

  @override
  void initState() {
    super.initState();

    _messages.add({
      'role': 'assistant',
      'content':
          'Ahlan ! 🌊 Je suis CHATT, ton compagnon pour découvrir les plages de Tunisie.\n\n'
          'Tu peux me poser tes questions sur les plages, la météo marine, '
          'la sécurité, les sorties en famille, les cafés et les restaurants.\n\n'
          'Alors, quelle est ta prochaine destination ?',
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _defilerVersBas() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _envoyer() async {
    final question = _messageController.text.trim();

    if (question.isEmpty || _chargement) return;

    _messageController.clear();

    setState(() {
      _messages.add({
        'role': 'user',
        'content': question,
      });
      _chargement = true;
    });

    _defilerVersBas();

    try {
      final historique = _messages
          .where((message) => message['role'] != 'system')
          .map((message) => {
                'role': message['role'],
                'content': message['content'],
              })
          .toList();

      final resultat = await ApiAvanceService.demanderAssistant(
        question: question,
        contexte: {
          'historique': historique,
          'application': 'CHATT - Plages de Tunisie',
        },
      );

      if (!mounted) return;

      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': resultat['reponse']?.toString() ??
              'Je n’ai pas réussi à préparer une réponse.',
        });
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add({
          'role': 'assistant',
          'content':
              'Oups ! Une erreur est survenue. Vérifie ta connexion et réessaie. 🌊',
        });
        _chargement = false;
      });
    }

    _defilerVersBas();
  }

  Widget _bulle(Map<String, String> message) {
    final estUtilisateur = message['role'] == 'user';

    return Align(
      alignment: estUtilisateur
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 310),
        margin: const EdgeInsets.symmetric(vertical: 7),
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: estUtilisateur ? ocean : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(21),
            topRight: const Radius.circular(21),
            bottomLeft: Radius.circular(estUtilisateur ? 21 : 5),
            bottomRight: Radius.circular(estUtilisateur ? 5 : 21),
          ),
          boxShadow: [
            BoxShadow(
              color: ocean.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!estUtilisateur)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  children: [
                    const Icon(
                      Icons.waves_rounded,
                      color: turquoise,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'CHATT',
                      style: TextStyle(
                        color: ocean.withValues(alpha: 0.65),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            SelectableText(
              message['content'] ?? '',
              style: TextStyle(
                color: estUtilisateur ? Colors.white : ocean,
                height: 1.55,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _indicateur() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: turquoise,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'CHATT réfléchit...',
              style: TextStyle(
                color: ocean,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _suggestion(String texte) {
    return ActionChip(
      label: Text(
        texte,
        style: const TextStyle(
          color: ocean,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: Colors.white,
      side: BorderSide(color: turquoise.withValues(alpha: 0.25)),
      onPressed: _chargement
          ? null
          : () {
              _messageController.text = texte;
              _envoyer();
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: sand,
      appBar: AppBar(
        backgroundColor: ocean,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 4,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: turquoise.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.waves_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),
            const SizedBox(width: 11),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CHATT',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  'Ton compagnon des plages',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Nouvelle conversation',
            onPressed: _chargement
                ? null
                : () {
                    setState(() {
                      _messages.clear();
                      _messages.add({
                        'role': 'assistant',
                        'content':
                            'Nouvelle conversation ! 🌊 Comment puis-je t’aider ?',
                      });
                    });
                  },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 12,
            ),
            decoration: const BoxDecoration(
              color: ocean,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(23),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.circle,
                  color: Color(0xFF65E6B5),
                  size: 9,
                ),
                SizedBox(width: 8),
                Text(
                  'Assistant disponible',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
                Spacer(),
                Text(
                  'TUNISIA • BEACH GUIDE',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 9,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
              itemCount: _messages.length + (_chargement ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return _indicateur();
                }

                return _bulle(_messages[index]);
              },
            ),
          ),
          if (_messages.length <= 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 2,
                children: [
                  _suggestion('Quelle plage pour ma famille ?'),
                  _suggestion('Comment éviter les méduses ?'),
                  _suggestion('Conseils contre les UV'),
                ],
              ),
            ),
          Container(
            padding: EdgeInsets.fromLTRB(
              12,
              12,
              12,
              12 + MediaQuery.of(context).viewInsets.bottom * 0,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: ocean.withValues(alpha: 0.06),
                  blurRadius: 15,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _envoyer(),
                      decoration: InputDecoration(
                        hintText: 'Pose ta question à CHATT...',
                        hintStyle: TextStyle(
                          color: ocean.withValues(alpha: 0.4),
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: sand.withValues(alpha: 0.65),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Container(
                    width: 49,
                    height: 49,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [turquoise, ocean],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: _chargement ? null : _envoyer,
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
