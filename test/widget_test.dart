import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chatt/models/plage.dart';
import 'package:chatt/models/signalement.dart';
import 'package:chatt/providers/langue_provider.dart';
import 'package:chatt/services/textes.dart';
import 'package:chatt/widgets/groupe_choix.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Textes', () {
    test('écrit les décimales avec une virgule en français', () {
      final fr = Textes('fr');
      final en = Textes('en');
      expect(fr.nombre(0.4), '0,4');
      expect(en.nombre(0.4), '0.4');
    });

    test('formate les durées', () {
      final fr = Textes('fr');
      expect(fr.duree(55), '55 min');
      expect(fr.duree(120), '2 h');
      expect(fr.duree(125), '2 h 05');
    });

    test('traduit, et retombe sur la clé quand elle est inconnue', () {
      final en = Textes('en');
      final ar = Textes('ar');
      expect(en['reessayer'], 'Retry');
      expect(ar['Mer calme'], 'بحر هادئ');
      expect(en['cle.inconnue'], 'cle.inconnue');
    });

    test('remplace les marqueurs du texte', () {
      final fr = Textes('fr');
      expect(
        fr.remplacer('confirmation.texte', {'plage': 'Corniche'}),
        'Votre signalement pour Corniche a bien été pris en compte.',
      );
    });
  });

  group('Modèles', () {
    test('Plage.fromJson lit la réponse du serveur', () {
      final plage = Plage.fromJson({
        'id': '1',
        'nom': 'Corniche de Bizerte',
        'gouvernorat': 'Bizerte',
        'description': 'Test',
        'latitude': 37.2879,
        'longitude': 9.877,
        'acces_route': 'goudronnee',
        'parking': true,
        'escaliers': 'peu',
        'ombre': false,
        'toilettes': true,
        'accessibilite_seniors': 4,
        'distance_km': 66,
        'duree_min': 55,
        'meteo': {
          'hauteur_vagues': 0.4,
          'periode': 4.0,
          'temperature_eau': 21.0,
          'vent': 14,
          'uv': 3,
        },
        'lieux': [
          {'nom': 'Café de la Corniche', 'categorie': 'café', 'distance_m': 120},
        ],
      });

      expect(plage.nom, 'Corniche de Bizerte');
      expect(plage.distanceKm, 66.0);
      expect(plage.lieux.single.estCafe, isTrue);
      expect(Textes('fr').etatMer(plage.meteo), 'Mer calme');
    });

    test('Signalement.toJson envoie les clés attendues par le serveur', () {
      final signalement = Signalement(
        plageId: '3',
        type: 'Propreté',
        niveau: 4,
        dateHeure: DateTime(2026, 11, 12, 9, 30),
        commentaire: 'Plage propre ce matin.',
      );

      final json = signalement.toJson();
      expect(json.keys, containsAll(['plage_id', 'type', 'niveau', 'commentaire', 'date_heure']));
      expect(json['plage_id'], '3');
    });

    test('Signalement.formaterDateHeure produit « 12/11/2026 à 09:30 »', () {
      expect(
        Signalement.formaterDateHeure(DateTime(2026, 11, 12, 9, 30)),
        '12/11/2026 à 09:30',
      );
    });
  });

  testWidgets('GroupeChoix à choix unique renvoie le libellé choisi', (tester) async {
    Set<String>? choisi;

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LangueProvider(),
        child: MaterialApp(
          home: Scaffold(
            body: GroupeChoix(
              options: const ['Jeune', 'Senior'],
              selection: const {'Jeune'},
              onChanged: (valeur) => choisi = valeur,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Senior'));
    await tester.pump();

    expect(choisi, {'Senior'});
  });
}
