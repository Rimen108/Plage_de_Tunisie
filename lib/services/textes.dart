import '../models/meteo_marine.dart';

/// Textes de l'interface en français, anglais et arabe.
///
/// Usage : `Textes('en')['reessayer']` renvoie « Retry ».
/// Pour les types de signalement, les profils, les transports et les
/// priorités, la clé est le libellé français : c'est aussi la valeur
/// envoyée au serveur, seul l'affichage change de langue.
class Textes {
  final String langue; // fr | en | ar

  const Textes(this.langue);

  static const Map<String, Map<String, String>> _table = {
    // Navigation
    'onglet.plages': {'fr': 'Plages', 'en': 'Beaches', 'ar': 'الشواطئ'},
    'onglet.favoris': {'fr': 'Favoris', 'en': 'Favourites', 'ar': 'المفضلة'},
    'onglet.assistant': {'fr': 'Assistant', 'en': 'Assistant', 'ar': 'المساعد'},
    'onglet.parametres': {'fr': 'Paramètres', 'en': 'Settings', 'ar': 'الإعدادات'},

    // Liste des plages
    'titre.app': {'fr': 'Plages de Tunisie', 'en': 'Beaches of Tunisia', 'ar': 'شواطئ تونس'},
    'rechercher': {'fr': 'Rechercher une plage', 'en': 'Search for a beach', 'ar': 'ابحث عن شاطئ'},
    'Toutes': {'fr': 'Toutes', 'en': 'All', 'ar': 'الكل'},
    'liste.vide': {
      'fr': 'Aucune plage ne correspond à votre recherche.',
      'en': 'No beach matches your search.',
      'ar': 'لا يوجد شاطئ يطابق بحثك.',
    },

    // Erreurs réseau (EF6, ENF3)
    'erreur.plages': {
      'fr': 'Impossible de charger les plages.',
      'en': 'Unable to load the beaches.',
      'ar': 'تعذّر تحميل الشواطئ.',
    },
    'erreur.signalements': {
      'fr': 'Impossible de charger les signalements.',
      'en': 'Unable to load the reports.',
      'ar': 'تعذّر تحميل البلاغات.',
    },
    'erreur.recommandations': {
      'fr': 'Impossible de calculer les recommandations.',
      'en': 'Unable to compute the recommendations.',
      'ar': 'تعذّر حساب التوصيات.',
    },
    'erreur.serveur': {
      'fr': 'Vérifiez que le serveur Chatt est lancé.',
      'en': 'Check that the Chatt server is running.',
      'ar': 'تحقّق من تشغيل خادم Chatt.',
    },
    'erreur.envoi': {
      'fr': 'Envoi impossible : le serveur est-il lancé ?',
      'en': 'Unable to send: is the server running?',
      'ar': 'تعذّر الإرسال: هل الخادم يعمل؟',
    },
    'reessayer': {'fr': 'Réessayer', 'en': 'Retry', 'ar': 'إعادة المحاولة'},

    // Détail d'une plage
    'signaler': {'fr': 'Signaler', 'en': 'Report', 'ar': 'إبلاغ'},
    'envoi.en_cours': {'fr': 'Envoi en cours…', 'en': 'Sending…', 'ar': 'جارٍ الإرسال…'},
    'distance': {'fr': 'Distance', 'en': 'Distance', 'ar': 'المسافة'},
    'favori': {'fr': 'Favori', 'en': 'Favourite', 'ar': 'مفضلة'},
    'favori.ajoute': {
      'fr': 'Ajouté aux favoris',
      'en': 'Added to favourites',
      'ar': 'تمت الإضافة إلى المفضلة',
    },
    'favori.retire': {
      'fr': 'Retiré des favoris',
      'en': 'Removed from favourites',
      'ar': 'تمت الإزالة من المفضلة',
    },
    'mer.aujourdhui': {'fr': "La mer aujourd'hui", 'en': 'The sea today', 'ar': 'البحر اليوم'},
    'vagues': {'fr': 'Vagues', 'en': 'Waves', 'ar': 'الأمواج'},
    'eau': {'fr': 'Eau', 'en': 'Water', 'ar': 'الماء'},
    'vent': {'fr': 'Vent', 'en': 'Wind', 'ar': 'الرياح'},
    'UV': {'fr': 'UV', 'en': 'UV', 'ar': 'UV'},
    'acces.titre': {
      'fr': 'Accès et équipements',
      'en': 'Access and facilities',
      'ar': 'الوصول والتجهيزات',
    },
    'escaliers': {'fr': 'Escaliers', 'en': 'Steps', 'ar': 'الدرجات'},
    'escaliers.aucun': {'fr': 'aucun', 'en': 'none', 'ar': 'لا يوجد'},
    'escaliers.peu': {'fr': 'quelques marches', 'en': 'a few steps', 'ar': 'بضع درجات'},
    'escaliers.nombreux': {'fr': 'nombreux', 'en': 'many', 'ar': 'كثيرة'},
    'confort.seniors': {
      'fr': 'Confort seniors',
      'en': 'Comfort for seniors',
      'ar': 'الراحة لكبار السن',
    },
    'parking': {'fr': 'Parking', 'en': 'Parking', 'ar': 'موقف سيارات'},
    'ombre': {'fr': 'Ombre', 'en': 'Shade', 'ar': 'ظل'},
    'toilettes': {'fr': 'Toilettes', 'en': 'Toilets', 'ar': 'مراحيض'},
    'commerces.aucun': {
      'fr': 'Aucun commerce référencé à proximité.',
      'en': 'No nearby place listed.',
      'ar': 'لا توجد أماكن مسجلة بالقرب منه.',
    },
    'café': {'fr': 'Café', 'en': 'Café', 'ar': 'مقهى'},
    'restaurant': {'fr': 'Restaurant', 'en': 'Restaurant', 'ar': 'مطعم'},
    'signalements.titre': {
      'fr': 'Signalements récents',
      'en': 'Recent reports',
      'ar': 'البلاغات الحديثة',
    },
    'signalements.aucun': {
      'fr': 'Aucun signalement récent. Soyez le premier à en publier un.',
      'en': 'No recent reports. Be the first to post one.',
      'ar': 'لا توجد بلاغات حديثة. كن أول من ينشر بلاغًا.',
    },
    'min': {'fr': 'min', 'en': 'min', 'ar': 'د'},
    'h': {'fr': 'h', 'en': 'h', 'ar': 'س'},

    // État de la mer (selon la hauteur des vagues)
    'Mer calme': {'fr': 'Mer calme', 'en': 'Calm sea', 'ar': 'بحر هادئ'},
    'Mer peu agitée': {'fr': 'Mer peu agitée', 'en': 'Slightly rough sea', 'ar': 'بحر قليل الاضطراب'},
    'Mer agitée': {'fr': 'Mer agitée', 'en': 'Rough sea', 'ar': 'بحر مضطرب'},
    'Mer dangereuse': {'fr': 'Mer dangereuse', 'en': 'Dangerous sea', 'ar': 'بحر خطير'},

    // Accès à la plage
    'Route goudronnée': {'fr': 'Route goudronnée', 'en': 'Paved road', 'ar': 'طريق معبّدة'},
    'Piste praticable en voiture': {
      'fr': 'Piste praticable en voiture',
      'en': 'Dirt track, car accessible',
      'ar': 'مسلك ترابي متاح بالسيارة',
    },
    'Piste : 4x4 recommandé': {
      'fr': 'Piste : 4x4 recommandé',
      'en': 'Dirt track: 4x4 recommended',
      'ar': 'مسلك ترابي: يُفضّل سيارة 4x4',
    },

    // Formulaire de signalement (EF3)
    'signaler.type': {'fr': 'Type de signalement', 'en': 'Type of report', 'ar': 'نوع البلاغ'},
    'signaler.niveau': {'fr': 'Niveau', 'en': 'Level', 'ar': 'المستوى'},
    'faible': {'fr': 'Faible', 'en': 'Low', 'ar': 'ضعيف'},
    'tres_fort': {'fr': 'Très fort', 'en': 'Very high', 'ar': 'شديد جدًا'},
    'signaler.date': {'fr': 'Date et heure', 'en': 'Date and time', 'ar': 'التاريخ والوقت'},
    'signaler.date_aide': {'fr': 'Date du constat', 'en': 'Date of observation', 'ar': 'تاريخ الملاحظة'},
    'signaler.date_future': {
      'fr': 'La date ne peut pas être dans le futur.',
      'en': 'The date cannot be in the future.',
      'ar': 'لا يمكن أن يكون التاريخ في المستقبل.',
    },
    'signaler.date_ancienne': {
      'fr': 'Un signalement reste visible 6 h. Choisissez une date plus récente.',
      'en': 'A report stays visible for 6 hours. Choose a more recent date.',
      'ar': 'يبقى البلاغ ظاهرًا لمدة 6 ساعات. اختر تاريخًا أحدث.',
    },
    'signaler.commentaire': {'fr': 'Commentaire', 'en': 'Comment', 'ar': 'تعليق'},
    'signaler.commentaire_aide': {
      'fr': 'Décrivez ce que vous avez constaté',
      'en': 'Describe what you observed',
      'ar': 'صف ما لاحظته',
    },
    'signaler.commentaire_erreur': {
      'fr': 'Au moins 10 caractères',
      'en': 'At least 10 characters',
      'ar': 'عشرة أحرف على الأقل',
    },
    'envoyer': {'fr': 'Envoyer', 'en': 'Send', 'ar': 'إرسال'},

    // Types de signalement (clé = libellé envoyé au serveur)
    'Méduses': {'fr': 'Méduses', 'en': 'Jellyfish', 'ar': 'قناديل البحر'},
    'Propreté': {'fr': 'Propreté', 'en': 'Cleanliness', 'ar': 'النظافة'},
    'Affluence': {'fr': 'Affluence', 'en': 'Crowd', 'ar': 'الازدحام'},
    'Drapeau rouge': {'fr': 'Drapeau rouge', 'en': 'Red flag', 'ar': 'راية حمراء'},

    // Confirmation (EF4)
    'confirmation.titre': {
      'fr': 'Signalement envoyé',
      'en': 'Report sent',
      'ar': 'تم إرسال البلاغ',
    },
    'confirmation.merci': {'fr': 'Merci !', 'en': 'Thank you!', 'ar': 'شكرًا!'},
    'confirmation.texte': {
      'fr': 'Votre signalement pour {plage} a bien été pris en compte.',
      'en': 'Your report for {plage} has been received.',
      'ar': 'تم استلام بلاغك عن {plage}.',
    },
    'confirmation.reference': {'fr': 'Référence', 'en': 'Reference', 'ar': 'المرجع'},
    'confirmation.type': {'fr': 'Type', 'en': 'Type', 'ar': 'النوع'},
    'confirmation.date': {'fr': 'Date', 'en': 'Date', 'ar': 'التاريخ'},
    'commentaire.aucun': {'fr': 'Aucun commentaire', 'en': 'No comment', 'ar': 'بدون تعليق'},
    'confirmation.retour': {
      'fr': 'Retour à la plage',
      'en': 'Back to the beach',
      'ar': 'العودة إلى الشاطئ',
    },

    // Favoris
    'favoris.titre': {'fr': 'Mes favoris', 'en': 'My favourites', 'ar': 'مفضلتي'},
    'favoris.vide': {
      'fr': 'Aucune plage en favori pour le moment.',
      'en': 'No favourite beach yet.',
      'ar': 'لا توجد شواطئ مفضلة حتى الآن.',
    },

    // Assistant de recommandation
    'assistant.titre': {
      'fr': "Où aller à la plage aujourd'hui ?",
      'en': 'Where should you go to the beach today?',
      'ar': 'إلى أين تذهب إلى الشاطئ اليوم؟',
    },
    'assistant.intro': {
      'fr': 'Répondez à trois questions, je vous propose les meilleures plages.',
      'en': 'Answer three questions and I will suggest the best beaches.',
      'ar': 'أجب عن ثلاثة أسئلة وسأقترح عليك أفضل الشواطئ.',
    },
    'votre.profil': {'fr': 'Votre profil', 'en': 'Your profile', 'ar': 'ملفك الشخصي'},
    'votre.transport': {'fr': 'Votre transport', 'en': 'Your transport', 'ar': 'وسيلة نقلك'},
    'vos.priorites': {'fr': 'Vos priorités', 'en': 'Your priorities', 'ar': 'أولوياتك'},
    'assistant.bouton': {
      'fr': 'Me recommander une plage',
      'en': 'Recommend me a beach',
      'ar': 'اقترح عليّ شاطئًا',
    },
    'assistant.resultats': {
      'fr': 'Plages recommandées',
      'en': 'Recommended beaches',
      'ar': 'الشواطئ الموصى بها',
    },
    'assistant.vide': {
      'fr': 'Aucune plage ne correspond à ces critères.',
      'en': 'No beach matches these criteria.',
      'ar': 'لا يوجد شاطئ يناسب هذه المعايير.',
    },
    'score': {'fr': 'Score', 'en': 'Score', 'ar': 'النتيجة'},
    'raison.mer_calme': {'fr': 'Mer calme', 'en': 'Calm sea', 'ar': 'بحر هادئ'},
    'raison.route_accessible': {
      'fr': 'Route accessible',
      'en': 'Easy road access',
      'ar': 'وصول سهل بالطريق',
    },
    'raison.confort_seniors': {
      'fr': 'Confortable pour les seniors',
      'en': 'Comfortable for seniors',
      'ar': 'مريحة لكبار السن',
    },
    'raison.restaurants_proches': {
      'fr': 'Cafés et restaurants à proximité',
      'en': 'Cafés and restaurants nearby',
      'ar': 'مقاهٍ ومطاعم قريبة',
    },
    'raison.peu_de_signalements': {
      'fr': 'Aucun signalement actif',
      'en': 'No active reports',
      'ar': 'لا توجد بلاغات نشطة',
    },
    'raison.proche': {
      'fr': 'Proche (moins de 30 km)',
      'en': 'Close by (under 30 km)',
      'ar': 'قريب (أقل من 30 كم)',
    },

    // Paramètres
    'langue': {'fr': 'Langue', 'en': 'Language', 'ar': 'اللغة'},
    'mon.profil': {'fr': 'Mon profil', 'en': 'My profile', 'ar': 'ملفي الشخصي'},
    'mon.transport': {'fr': 'Mon transport', 'en': 'My transport', 'ar': 'وسيلة نقلي'},
    'app.nom': {
      'fr': 'Chatt — Plages de Tunisie',
      'en': 'Chatt — Beaches of Tunisia',
      'ar': 'Chatt — شواطئ تونس',
    },
    'app.version': {'fr': 'Version 1.0.0', 'en': 'Version 1.0.0', 'ar': 'الإصدار 1.0.0'},

    // Profils, transports et priorités (clé = libellé envoyé au serveur)
    'Jeune': {'fr': 'Jeune', 'en': 'Young', 'ar': 'شاب'},
    'Famille': {'fr': 'Famille', 'en': 'Family', 'ar': 'عائلة'},
    'Senior': {'fr': 'Senior', 'en': 'Senior', 'ar': 'كبير السن'},
    'Touriste': {'fr': 'Touriste', 'en': 'Tourist', 'ar': 'سائح'},
    'Voiture normale': {'fr': 'Voiture normale', 'en': 'Regular car', 'ar': 'سيارة عادية'},
    '4x4': {'fr': '4x4', 'en': '4x4', 'ar': '4x4'},
    'Sans voiture': {'fr': 'Sans voiture', 'en': 'No car', 'ar': 'بدون سيارة'},
    'Proche': {'fr': 'Proche', 'en': 'Nearby', 'ar': 'قريب'},
    'Restaurants et cafés': {
      'fr': 'Restaurants et cafés',
      'en': 'Restaurants and cafés',
      'ar': 'مطاعم ومقاهٍ',
    },
    'Tranquillité': {'fr': 'Tranquillité', 'en': 'Quiet', 'ar': 'الهدوء'},

    // Refonte visuelle : accueil, découverte, favoris, signalement
    'salut.matin': {'fr': 'Bonjour', 'en': 'Good morning', 'ar': 'صباح الخير'},
    'salut.apresmidi': {'fr': 'Bon après-midi', 'en': 'Good afternoon', 'ar': 'نهارك سعيد'},
    'salut.soir': {'fr': 'Bonsoir', 'en': 'Good evening', 'ar': 'مساء الخير'},
    'profil.actuel': {'fr': 'Profil : {profil}', 'en': 'Profile: {profil}', 'ar': 'الملف: {profil}'},
    'hero.titre': {
      'fr': 'Trouvez votre escapade parfaite.',
      'en': 'Find your perfect escape.',
      'ar': 'اعثر على ملاذك المثالي.',
    },
    'hero.sous_titre': {
      'fr': 'État de la mer, accès et lieux proches pour chaque plage de Tunisie.',
      'en': 'Sea conditions, access and nearby spots for every beach in Tunisia.',
      'ar': 'حالة البحر والوصول والأماكن القريبة لكل شاطئ في تونس.',
    },
    'hero.decouvrir': {'fr': 'Découvrir', 'en': 'Discover', 'ar': 'اكتشف'},
    'section.parfait': {
      'fr': "Parfait pour aujourd'hui",
      'en': 'Perfect for today',
      'ar': 'مثالي لليوم',
    },
    'section.parfait.sous': {
      'fr': 'Les mers les plus calmes en ce moment',
      'en': 'The calmest seas right now',
      'ar': 'أهدأ البحار الآن',
    },
    'section.proches': {'fr': 'Les plus proches', 'en': 'Closest beaches', 'ar': 'الأقرب'},
    'section.proches.sous': {
      'fr': 'Par distance et durée de trajet',
      'en': 'By distance and travel time',
      'ar': 'حسب المسافة ومدة الرحلة',
    },
    'section.toutes': {'fr': 'Toutes les plages', 'en': 'All beaches', 'ar': 'كل الشواطئ'},
    'liste.compte': {'fr': '{n} plages', 'en': '{n} beaches', 'ar': '{n} شاطئ'},
    'liste.effacer': {'fr': 'Effacer', 'en': 'Clear', 'ar': 'مسح'},
    'favoris.vide_titre': {
      'fr': "Aucun favori pour l'instant",
      'en': 'No favourites yet',
      'ar': 'لا توجد مفضلة بعد',
    },
    'favoris.explorer': {'fr': 'Explorer les plages', 'en': 'Explore beaches', 'ar': 'استكشف الشواطئ'},
    'favoris.sous_titre': {
      'fr': 'Vos plages préférées, toujours à portée de main',
      'en': 'Your favourite beaches, always at hand',
      'ar': 'شواطئك المفضلة دائمًا في متناول يدك',
    },
    'detail.apropos': {'fr': 'À propos', 'en': 'About', 'ar': 'نبذة'},
    'signaler.titre_ecran': {
      'fr': 'Signaler un problème',
      'en': 'Report an issue',
      'ar': 'الإبلاغ عن مشكلة',
    },
    'signaler.intro': {
      'fr': 'Un constat sur la plage ? Aidez les autres baigneurs en quelques secondes.',
      'en': 'Seen something at the beach? Help other swimmers in a few seconds.',
      'ar': 'لاحظت شيئًا على الشاطئ؟ ساعد المصطافين الآخرين في ثوانٍ.',
    },
    'confirmation.explorer': {
      'fr': "Explorer d'autres plages",
      'en': 'Explore more beaches',
      'ar': 'استكشف شواطئ أخرى',
    },
    'assistant.recommande': {'fr': 'Recommandé pour vous', 'en': 'Recommended for you', 'ar': 'موصى به لك'},
    'assistant.profil_titre': {'fr': 'Votre profil de baignade', 'en': 'Your beach profile', 'ar': 'ملفك الشاطئي'},
    'param.sous_titre': {
      'fr': "Personnalisez l'application",
      'en': 'Personalise the app',
      'ar': 'خصّص التطبيق',
    },
  };

  /// Texte de la clé dans la langue choisie (français si absent).
  /// Si la clé n'existe pas, elle est renvoyée telle quelle.
  String operator [](String cle) {
    final traductions = _table[cle];
    if (traductions == null) return cle;
    return traductions[langue] ?? traductions['fr'] ?? cle;
  }

  /// Remplace les marqueurs {nom} d'un texte par les valeurs fournies.
  String remplacer(String cle, Map<String, String> valeurs) {
    var texte = this[cle];
    valeurs.forEach((nom, valeur) {
      texte = texte.replaceAll('{$nom}', valeur);
    });
    return texte;
  }

  /// Nombre décimal : virgule en français, point ailleurs (0,4 ou 0.4).
  String nombre(double valeur, {int decimales = 1}) {
    final texte = valeur.toStringAsFixed(decimales);
    return langue == 'fr' ? texte.replaceAll('.', ',') : texte;
  }

  String vagues(MeteoMarine meteo) => '${nombre(meteo.hauteurVagues)} m';

  String eau(MeteoMarine meteo) => '${meteo.temperatureEau.round()} °C';

  String vent(MeteoMarine meteo) => '${meteo.vent} km/h';

  /// État de la mer résumé selon la hauteur des vagues.
  String etatMer(MeteoMarine meteo) {
    final hauteur = meteo.hauteurVagues;
    if (hauteur < 0.5) return this['Mer calme'];
    if (hauteur < 1.0) return this['Mer peu agitée'];
    if (hauteur < 1.5) return this['Mer agitée'];
    return this['Mer dangereuse'];
  }

  /// Durée lisible : « 55 min », « 1 h », « 2 h 05 ».
  String duree(int minutes) {
    if (minutes < 60) return '$minutes ${this['min']}';
    final heures = minutes ~/ 60;
    final reste = minutes % 60;
    if (reste == 0) return '$heures ${this['h']}';
    return '$heures ${this['h']} ${reste.toString().padLeft(2, '0')}';
  }

  /// Distance et durée en voiture : « 66 km · 55 min ».
  String distanceEtDuree(double km, int minutes) {
    return '${km.round()} km · ${duree(minutes)}';
  }

  String acces(String code) {
    if (code == 'goudronnee') return this['Route goudronnée'];
    if (code == 'piste_praticable') return this['Piste praticable en voiture'];
    return this['Piste : 4x4 recommandé'];
  }

  /// Ligne « Escaliers : quelques marches ».
  String escaliers(String code) {
    final niveau = code == 'aucun'
        ? this['escaliers.aucun']
        : code == 'peu'
            ? this['escaliers.peu']
            : this['escaliers.nombreux'];
    return '${this['escaliers']} : $niveau';
  }

  /// Raison d'une recommandation, à partir de son code (ex. « mer_calme »).
  String raison(String code) => this['raison.$code'];
}
