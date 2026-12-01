import 'package:flutter/material.dart';

import '../services/api_avance_service.dart';

class RecherchePlageScreen extends StatefulWidget {
  const RecherchePlageScreen({super.key});

  @override
  State<RecherchePlageScreen> createState() => _RecherchePlageScreenState();
}

class _RecherchePlageScreenState extends State<RecherchePlageScreen> {
  final TextEditingController _recherche = TextEditingController();

  bool _chargement = false;
  String? _erreur;
  Map<String, dynamic>? _resultat;

  Future<void> _chercher() async {
    final nom = _recherche.text.trim();

    if (nom.length < 2 || _chargement) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _chargement = true;
      _erreur = null;
      _resultat = null;
    });

    try {
      final resultat = await ApiAvanceService.rechercherPlage(nom);

      if (!mounted) return;

      setState(() {
        _resultat = resultat;
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erreur = e.toString();
        _chargement = false;
      });
    }
  }

  Widget _photo(Map<String, dynamic> photo) {
    final url = photo['url']?.toString() ?? '';

    if (url.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      width: 245,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 125,
              width: double.infinity,
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.image_not_supported_outlined, size: 35),
                ),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    photo['titre']?.toString() ?? 'Photo de plage',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Auteur : ${photo['auteur'] ?? 'Non indiqué'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    'Licence : ${photo['licence'] ?? 'Non indiquée'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitre(String titre, IconData icone) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        children: [
          Icon(icone, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 9),
          Text(
            titre,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _afficherResultat() {
    final resultat = _resultat!;
    final plage = Map<String, dynamic>.from(resultat['plage'] ?? {});
    final meteo = Map<String, dynamic>.from(plage['meteo'] ?? {});
    final lieux = (plage['lieux'] as List? ?? [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final photos = (resultat['photos'] as List? ?? [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF073B4C), Color(0xFF06B6B0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.beach_access_rounded, color: Colors.white, size: 32),
              const SizedBox(height: 12),
              Text(
                plage['nom']?.toString() ?? 'Plage découverte',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                plage['gouvernorat']?.toString() ?? 'Localisation à confirmer',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              Text(
                plage['description']?.toString() ?? '',
                style: const TextStyle(color: Colors.white, height: 1.5),
              ),
              const SizedBox(height: 12),
              const Text(
                'Les équipements et conditions non vérifiés doivent être confirmés sur place.',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
        _sectionTitre('Conditions marines', Icons.waves_rounded),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _infoMeteo('Vagues', '${meteo['hauteur_vagues'] ?? '—'} m'),
            _infoMeteo('Vent', '${meteo['vent'] ?? '—'} km/h'),
            _infoMeteo('UV', '${meteo['uv'] ?? '—'}'),
            _infoMeteo('Eau', '${meteo['temperature_eau'] ?? '—'} °C'),
          ],
        ),
        _sectionTitre('Cafés et restaurants', Icons.restaurant_rounded),
        if (lieux.isEmpty)
          const Text('Aucun établissement proche trouvé.')
        else
          ...lieux.map((lieu) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  lieu['categorie'] == 'café'
                      ? Icons.local_cafe_rounded
                      : Icons.restaurant_rounded,
                ),
                title: Text(lieu['nom']?.toString() ?? 'Établissement'),
                subtitle: Text(lieu['categorie']?.toString() ?? ''),
                trailing: Text('${lieu['distance_m'] ?? '?'} m'),
              )),
        _sectionTitre('Photos de la plage', Icons.photo_library_rounded),
        if (photos.isEmpty)
          const Text('Aucune photo disponible pour le moment.')
        else
          SizedBox(
            height: 290,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, index) => _photo(photos[index]),
            ),
          ),
        const SizedBox(height: 12),
        Text(
          'Photos issues de Wikimedia Commons. Respecte les licences et attributions affichées.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _infoMeteo(String titre, String valeur) {
    return Chip(
      avatar: const Icon(Icons.info_outline_rounded, size: 17),
      label: Text('$titre : $valeur'),
    );
  }

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Découvrir une plage'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.explore_rounded, size: 34),
                SizedBox(height: 10),
                Text(
                  'Une plage à découvrir ?',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6),
                Text(
                  'Recherche un nom de plage en Tunisie pour découvrir sa météo, ses photos et les lieux proches.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _recherche,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _chercher(),
            decoration: InputDecoration(
              hintText: 'Ex. : Mahdia, Rafraf, Kelibia...',
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _chargement ? null : _chercher,
              icon: _chargement
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.travel_explore_rounded),
              label: Text(_chargement ? 'Recherche...' : 'Rechercher'),
            ),
          ),
          if (_erreur != null) ...[
            const SizedBox(height: 15),
            Text(
              _erreur!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_resultat != null) _afficherResultat(),
        ],
      ),
    );
  }
}

