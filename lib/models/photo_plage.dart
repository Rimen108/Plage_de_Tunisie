class PhotoPlage {
  final String titre;
  final String url;
  final String auteur;
  final String licence;
  final String source;

  const PhotoPlage({
    required this.titre,
    required this.url,
    required this.auteur,
    required this.licence,
    required this.source,
  });

  factory PhotoPlage.fromJson(Map<String, dynamic> json) {
    return PhotoPlage(
      titre: json['titre']?.toString() ?? 'Photo de plage',
      url: json['url']?.toString() ?? '',
      auteur: json['auteur']?.toString() ?? 'Auteur non indiqué',
      licence: json['licence']?.toString() ?? 'Licence non indiquée',
      source: json['source']?.toString() ?? 'Wikimedia Commons',
    );
  }
}
