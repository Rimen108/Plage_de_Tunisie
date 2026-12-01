import 'package:flutter/material.dart';
import '../services/api_avance_service.dart';

class ItinerairePlageSection extends StatefulWidget {
  final String plageId;

  const ItinerairePlageSection({
    super.key,
    required this.plageId,
  });

  @override
  State<ItinerairePlageSection> createState() =>
      _ItinerairePlageSectionState();
}

class _ItinerairePlageSectionState extends State<ItinerairePlageSection> {
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();

  bool _chargement = false;
  String? _erreur;
  Map<String, dynamic>? _itineraire;

  double? _trouverNombre(dynamic value, List<String> keys) {
    if (value is! Map) return null;

    for (final key in keys) {
      final v = value[key];
      if (v is num) return v.toDouble();
      if (v is String) {
        final parsed = double.tryParse(v);
        if (parsed != null) return parsed;
      }
    }

    for (final value in value.values) {
      if (value is Map) {
        final resultat = _trouverNombre(value, keys);
        if (resultat != null) return resultat;
      }
    }
    return null;
  }

  Future<void> _calculer() async {
    final lat = double.tryParse(_latitude.text.trim());
    final lon = double.tryParse(_longitude.text.trim());

    if (lat == null || lon == null ||
        lat < -90 || lat > 90 || lon < -180 || lon > 180) {
      setState(() => _erreur = 'Entre des coordonnées GPS valides.');
      return;
    }

    setState(() {
      _chargement = true;
      _erreur = null;
      _itineraire = null;
    });

    try {
      final resultat = await ApiAvanceService.getItineraire(
        plageId: widget.plageId,
        latitude: lat,
        longitude: lon,
      );

      if (!mounted) return;

      setState(() {
        _itineraire = Map<String, dynamic>.from(resultat);
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Impossible de calculer le trajet. Vérifie les coordonnées et réessaie.';
        _chargement = false;
      });
    }
  }

  @override
  void dispose() {
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final distance = _itineraire == null
        ? null
        : _trouverNombre(_itineraire, ['distance_km', 'distanceKm', 'distance']);

    final duree = _itineraire == null
        ? null
        : _trouverNombre(_itineraire, ['duree_min', 'dureeMin', 'duration_min', 'duration']);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.route_rounded),
                SizedBox(width: 9),
                Text(
                  'Calculer mon itinéraire',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Entre ton point de départ pour calculer la distance et la durée du trajet.',
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _latitude,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Latitude de départ',
                hintText: 'Ex. : 36.8065',
                prefixIcon: Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _longitude,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Longitude de départ',
                hintText: 'Ex. : 10.1815',
                prefixIcon: Icon(Icons.explore_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _chargement ? null : _calculer,
                icon: _chargement
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.directions_rounded),
                label: Text(_chargement ? 'Calcul en cours...' : 'Calculer le trajet'),
              ),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: 10),
              Text(
                _erreur!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (_itineraire != null) ...[
              const Divider(height: 25),
              Row(
                children: [
                  Expanded(
                    child: _resultat(
                      Icons.straighten_rounded,
                      'Distance',
                      distance == null ? 'Non disponible' : '${distance.toStringAsFixed(1)} km',
                    ),
                  ),
                  Expanded(
                    child: _resultat(
                      Icons.schedule_rounded,
                      'Durée estimée',
                      duree == null ? 'Non disponible' : '${duree.round()} min',
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _resultat(IconData icon, String titre, String valeur) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 27),
        const SizedBox(height: 7),
        Text(titre, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          valeur,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

