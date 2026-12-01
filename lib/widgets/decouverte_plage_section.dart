import 'package:flutter/material.dart';

import '../models/photo_plage.dart';
import '../models/lieu_externe.dart';
import '../services/api_avance_service.dart';

class DecouvertePlageSection extends StatefulWidget {
  final String plageId;
  final double? latitude;
  final double? longitude;

  const DecouvertePlageSection({
    super.key,
    required this.plageId,
    this.latitude,
    this.longitude,
  });

  @override
  State<DecouvertePlageSection> createState() =>
      _DecouvertePlageSectionState();
}

class _DecouvertePlageSectionState extends State<DecouvertePlageSection> {
  bool _chargement = true;
  String? _erreur;
  List<PhotoPlage> _photos = [];
  List<LieuExterne> _lieux = [];

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final resultats = await Future.wait([
        ApiAvanceService.getPhotos(widget.plageId),
        ApiAvanceService.getLieuxProches(widget.plageId),
      ]);

      if (!mounted) return;

      final photosJson = resultats[0] as List;
      final lieuxJson = resultats[1] as List;

      setState(() {
        _photos = photosJson
            .whereType<Map>()
            .map((e) => PhotoPlage.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        _lieux = lieuxJson
            .whereType<Map>()
            .map((e) => LieuExterne.fromJson(Map<String, dynamic>.from(e)))
            .toList();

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

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_erreur != null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.wifi_off_rounded),
          title: const Text('Découverte indisponible'),
          subtitle: Text(_erreur!, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: IconButton(
            onPressed: _charger,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22),
        const Text(
          'Photos de la plage',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (_photos.isEmpty)
          const Text('Aucune photo disponible.')
        else
          SizedBox(
            height: 230,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final photo = _photos[index];
                return SizedBox(
                  width: 230,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Image.network(
                            photo.url,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.broken_image_outlined),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(9),
                          child: Text(
                            '${photo.auteur} • ${photo.licence}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 22),
        const Text(
          'À proximité',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (_lieux.isEmpty)
          const Text('Aucun café ou restaurant trouvé à proximité.')
        else
          ..._lieux.map(
            (lieu) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                child: Icon(
                  lieu.estCafe
                      ? Icons.local_cafe_rounded
                      : Icons.restaurant_rounded,
                ),
              ),
              title: Text(lieu.nom),
              subtitle: Text(lieu.categorie),
              trailing: Text('${lieu.distanceM} m'),
            ),
          ),
      ],
    );
  }
}

