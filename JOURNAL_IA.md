# Journal d'utilisation de l'IA

Chaque membre de l'équipe complète ce journal pour chaque usage d'un outil d'IA
(génération de code, relecture, explication). Une entrée par usage.

| Date | Membre | Outil | Demande (résumé) | Ce que l'IA a produit | Ce que j'ai vérifié ou modifié |
|------|--------|-------|------------------|-----------------------|--------------------------------|
|      |        |       |                  |                       |                                |

## Règles de l'équipe

- Le code produit par l'IA est relu, compris et testé avant d'être commité.
- Chaque membre doit être capable d'expliquer et de modifier sans IA le code qu'il a
  fourni au contrôle de jalon 2 et à la soutenance.
- Noter ici toute partie du code dont l'origine est une IA.



# Journal AI :

# 2. Journal de Rimen Ben Sahra – Application Flutter

### Entrée 1 – Correction des chemins des ressources

**Contexte :** Certaines images ne s'affichaient pas correctement lors de l'exécution de l'application Flutter Web.



**Prompt utilisé (résumé) :**\
« Analyse les erreurs de chargement des images Flutter et aide-moi à identifier le problème dans les chemins des assets. »



**Réponse de l'IA retenue :**\
L'IA a expliqué comment Flutter déclare et charge les ressources à partir du fichier `pubspec.yaml`, et a proposé de vérifier la correspondance entre les chemins déclarés et ceux utilisés dans le code.



**Modifications effectuées :**\
Vérification des déclarations des ressources et adaptation des chemins concernés dans le projet.



**Pourquoi ?**\
Pour corriger les erreurs 404 et permettre l'affichage correct des ressources disponibles.

### Entrée 2 – Amélioration des interfaces Flutter

**Contexte :** Le projet nécessitait une amélioration de la présentation des écrans et une meilleure cohérence visuelle.



**Prompt utilisé (résumé) :**\
« Propose des améliorations pour rendre les interfaces de CHATT plus modernes, agréables et cohérentes, tout en conservant les fonctionnalités existantes. »



**Réponse de l'IA retenue :**\
Des suggestions concernant l'organisation des widgets, les couleurs, les espacements, les composants réutilisables et la navigation.



**Modifications effectuées :**\
Les propositions pertinentes ont été étudiées et adaptées dans les écrans et widgets Flutter, notamment les écrans de détail, de recherche et de paramètres.



**Pourquoi ?**\
Pour améliorer l'expérience utilisateur et assurer une présentation homogène de l'application.

### Entrée 3 – Correction des problèmes techniques

**Contexte :** Certaines fonctionnalités présentaient des erreurs lors de leur intégration.



**Prompt utilisé (résumé) :**\
« Analyse ce fichier Dart et explique l'origine de l'erreur. Propose une correction compatible avec la structure actuelle de mon projet. »



**Réponse de l'IA retenue :**\
Une explication des causes possibles et des corrections ciblées, accompagnées d'indications sur les fichiers concernés.



**Modifications effectuées :**\
Analyse des propositions, adaptation du code et vérification du comportement des fonctionnalités concernées.



**Pourquoi ?**\
Pour résoudre les problèmes sans modifier inutilement l'architecture existante.

---

# 3. Journal de Takoua – Backend Node.js et MongoDB

### Entrée 1 – Organisation de la connexion MongoDB

**Contexte :** Le Backend nécessitait une organisation claire de la connexion à MongoDB.



**Prompt utilisé (résumé) :**\
« Aide-moi à organiser la connexion entre mon serveur Node.js et MongoDB et à gérer les erreurs de connexion. »



**Réponse de l'IA retenue :**\
Des explications sur la configuration de la connexion, la séparation de la configuration de la base de données et la gestion des erreurs.



**Modifications effectuées :**\
Adaptation de la configuration de la connexion MongoDB dans le fichier `db.js`.



**Pourquoi ?**\
Pour séparer la configuration de la base de données de la logique principale du serveur et faciliter la maintenance.

### Entrée 2 – Structuration des modèles de données

**Contexte :** Le Backend devait organiser les informations relatives aux plages, aux signalements et au cache météorologique.



**Prompt utilisé (résumé) :**\
« Explique comment structurer les modèles MongoDB pour gérer les plages, les signalements et les données météorologiques. »



**Réponse de l'IA retenue :**\
Des propositions de structuration des modèles et de définition des champs nécessaires aux différentes entités.



**Modifications effectuées :**\
Adaptation des modèles `Beach.js`, `Report.js` et `WeatherCache.js` selon les données utilisées par l'application.



**Pourquoi ?**\
Pour mieux organiser les données et faciliter leur manipulation dans le Backend.

### Entrée 3 – Gestion des API et des services externes

**Contexte :** L'application devait communiquer avec le Backend et exploiter des informations externes liées aux plages et à la météo.



**Prompt utilisé (résumé) :**\
« Aide-moi à organiser les routes de mon serveur Express et à gérer les appels aux services externes avec les erreurs possibles. »



**Réponse de l'IA retenue :**\
Des explications et des suggestions concernant l'organisation des routes, les requêtes HTTP, le traitement des réponses et la gestion des erreurs.



**Modifications effectuées :**\
Adaptation des propositions dans le serveur `server.js` et le module `services-externes.js`.



**Pourquoi ?**\
Pour améliorer la communication entre les différentes parties de l'application et mieux gérer les réponses des services externes.

---

# 4. Bilan de l'utilisation de l'IA

L'utilisation de l'intelligence artificielle a principalement concerné l'assistance technique et la compréhension de certains problèmes rencontrés pendant le développement.



Les membres ont conservé la responsabilité de la conception, de l'organisation du code, de l'intégration des fonctionnalités et de la validation des résultats.



Les suggestions de l'IA ont été considérées comme des pistes de travail et non comme des solutions définitives.



Chaque membre doit être capable d'expliquer les parties du code auxquelles il a contribué et de les modifier de manière autonome.

---

# 5. Respect des consignes de l'atelier

Conformément au cahier des charges :

- Le journal est organisé par membre.
- Les prompts et les réponses retenues sont documentés.
- Les modifications réalisées et leurs justifications sont précisées.
- L'IA est utilisée comme outil d'assistance et non comme substitut au travail des développeurs.
- Le checkpoint 2 est réalisé sans IA.
- La modification du code pendant la soutenance est effectuée sans IA.