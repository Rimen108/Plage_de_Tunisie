const TIMEOUT = 9000;

async function getJson(url, headers = {}) {
  const response = await fetch(url, {
    headers: {
      'User-Agent': 'CHATT-Tunisia-Beach-App/1.0 (educational project)',
      ...headers,
    },
    signal: AbortSignal.timeout(TIMEOUT),
  });

  if (!response.ok) {
    throw new Error(`Service externe HTTP ${response.status}`);
  }

  return response.json();
}

function distanceMetres(lat1, lon1, lat2, lon2) {
  const rad = (v) => (v * Math.PI) / 180;
  const R = 6371000;
  const dLat = rad(lat2 - lat1);
  const dLon = rad(lon2 - lon1);

  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(rad(lat1)) *
      Math.cos(rad(lat2)) *
      Math.sin(dLon / 2) ** 2;

  return Math.round(R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a)));
}

async function rechercherLieu(nom) {
  if (!nom || typeof nom !== 'string' || nom.trim().length < 2) {
    throw new Error('Nom de plage invalide');
  }

  const url = new URL('https://nominatim.openstreetmap.org/search');
  url.searchParams.set('q', `${nom.trim()}, Tunisia`);
  url.searchParams.set('format', 'jsonv2');
  url.searchParams.set('limit', '1');

  const resultats = await getJson(url.toString());

  if (!resultats.length) return null;

  const lieu = resultats[0];

  return {
    nom: lieu.name || nom.trim(),
    latitude: Number(lieu.lat),
    longitude: Number(lieu.lon),
    adresse: lieu.display_name || '',
    source: 'OpenStreetMap',
  };
}

async function lieuxProches(latitude, longitude) {
  const lat = Number(latitude);
  const lon = Number(longitude);

  if (!Number.isFinite(lat) || !Number.isFinite(lon)) return [];

  const requete = `
    [out:json][timeout:8];
    (
      node(around:2500,${lat},${lon})["amenity"~"cafe|restaurant"];
      way(around:2500,${lat},${lon})["amenity"~"cafe|restaurant"];
    );
    out center tags 30;
  `;

  const url = 'https://overpass-api.de/api/interpreter';

  const response = await fetch(url, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
      'User-Agent': 'CHATT-Tunisia-Beach-App/1.0',
    },
    body: new URLSearchParams({ data: requete }),
    signal: AbortSignal.timeout(TIMEOUT),
  });

  if (!response.ok) throw new Error('Overpass indisponible');

  const data = await response.json();

  return (data.elements || [])
    .map((item) => {
      const tags = item.tags || {};
      const latLieu = item.lat ?? item.center?.lat;
      const lonLieu = item.lon ?? item.center?.lon;

      if (!latLieu || !lonLieu) return null;

      const categorie =
        tags.amenity === 'cafe' ? 'café' : 'restaurant';

      return {
        nom: tags.name || (categorie === 'café' ? 'Café' : 'Restaurant'),
        categorie,
        distance_m: distanceMetres(lat, lon, latLieu, lonLieu),
        latitude: latLieu,
        longitude: lonLieu,
      };
    })
    .filter(Boolean)
    .sort((a, b) => a.distance_m - b.distance_m)
    .slice(0, 15);
}

async function calculerItineraire(lat1, lon1, lat2, lon2) {
  const url =
    `https://router.project-osrm.org/route/v1/driving/` +
    `${lon1},${lat1};${lon2},${lat2}?overview=false`;

  const data = await getJson(url);

  if (!data.routes || !data.routes.length) {
    return null;
  }

  const route = data.routes[0];

  return {
    distance_km: Math.round((route.distance / 1000) * 10) / 10,
    duree_min: Math.round(route.duration / 60),
    source: 'OSRM',
  };
}

async function photosPlage(nom) {
  const url = new URL('https://commons.wikimedia.org/w/api.php');

  url.searchParams.set('action', 'query');
  url.searchParams.set('generator', 'search');
  url.searchParams.set('gsrsearch', `${nom} beach Tunisia`);
  url.searchParams.set('gsrnamespace', '6');
  url.searchParams.set('gsrlimit', '8');
  url.searchParams.set('prop', 'imageinfo');
  url.searchParams.set('iiprop', 'url|extmetadata');
  url.searchParams.set('iiurlwidth', '1000');
  url.searchParams.set('format', 'json');

  const data = await getJson(url.toString());

  return Object.values(data.query?.pages || {}).map((page) => {
    const info = page.imageinfo?.[0] || {};
    const meta = info.extmetadata || {};

    return {
      titre: page.title,
      url: info.thumburl || info.url || '',
      auteur: meta.Artist?.value || 'Auteur non indiqué',
      licence: meta.LicenseShortName?.value || 'Licence non indiquée',
      source: 'Wikimedia Commons',
    };
  }).filter((photo) => photo.url);
}

function reponseLocale(question) {
  const q = question.toLowerCase();

  if (/bonjour|salut|hello|salam/.test(q)) {
    return 'Ahlan ! Je suis CHATT, ton assistant pour découvrir les plages de Tunisie. Tu peux me demander des conseils sur la météo, la sécurité, les plages adaptées à ta famille ou les endroits à visiter.';
  }

  if (/meduse|méduse/.test(q)) {
    return 'Avant de te baigner, vérifie les signalements récents concernant les méduses. Évite tout contact avec une méduse, même échouée sur le sable. En cas de piqûre, demande conseil aux secours ou aux services de santé.';
  }

  if (/vague|mer|baignade|sécur/.test(q)) {
    return 'Pour choisir une plage, consulte la hauteur des vagues, le vent et les signalements récents. Évite la baignade en présence d’un drapeau rouge ou d’un avis de danger. Les conditions peuvent changer rapidement.';
  }

  if (/famille|enfant/.test(q)) {
    return 'Pour une sortie en famille, privilégie une plage avec accès facile, toilettes, parking et eau peu profonde. Vérifie toujours les conditions de mer avant le départ.';
  }

  if (/senior|âgé|age|accessible|mobilité/.test(q)) {
    return 'Pour plus de confort, privilégie les plages avec peu ou pas d’escaliers, un accès routier facile et des équipements proches.';
  }

  if (/restaurant|café|manger/.test(q)) {
    return 'Je peux rechercher les cafés et restaurants proches d’une plage. Ouvre la fiche de la plage pour consulter les lieux à proximité.';
  }

  if (/uv|soleil|chaleur/.test(q)) {
    return 'Pense à consulter l’indice UV, à utiliser une protection solaire, à porter un chapeau et à éviter l’exposition prolongée aux heures les plus chaudes.';
  }

  return 'Je suis ton assistant CHATT pour les plages tunisiennes. Je peux t’aider à choisir une plage, comprendre les conditions de baignade, préparer une sortie en famille ou trouver des cafés et restaurants. Pour des informations en temps réel, consulte les données météo et les signalements de l’application.';
}

async function assistant(question, contexte = {}) {
  const texte = String(question || '').trim();

  if (!texte || texte.length > 1500) {
    throw new Error('La question doit contenir entre 1 et 1500 caractères.');
  }

  const apiKey = process.env.AI_API_KEY;
  const model = process.env.AI_MODEL;
  const endpoint = process.env.AI_API_URL;

  if (!apiKey || !model || !endpoint) {
    return {
      reponse: reponseLocale(texte),
      mode: 'assistant_local',
    };
  }

  try {
    const response = await fetch(endpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${apiKey}`,
      },
      body: JSON.stringify({
        model,
        messages: [
          {
            role: 'system',
            content:
              'Tu es CHATT, un assistant francophone spécialisé dans les plages tunisiennes, la sécurité en mer et le tourisme. Réponds clairement, sans inventer de météo ni de signalements. Utilise le contexte fourni. Si une donnée manque, dis-le.',
          },
          {
            role: 'user',
            content: JSON.stringify({
              question: texte,
              contexte,
            }),
          },
        ],
        temperature: 0.5,
      }),
      signal: AbortSignal.timeout(15000),
    });

    if (!response.ok) throw new Error('IA indisponible');

    const data = await response.json();
    const reponse = data.choices?.[0]?.message?.content;

    if (!reponse) throw new Error('Réponse IA vide');

    return {
      reponse,
      mode: 'assistant_ia',
    };
  } catch (error) {
    return {
      reponse: reponseLocale(texte),
      mode: 'assistant_local',
    };
  }
}

module.exports = {
  rechercherLieu,
  lieuxProches,
  calculerItineraire,
  photosPlage,
  assistant,
};
