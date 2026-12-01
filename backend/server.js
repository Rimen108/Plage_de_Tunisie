require('dotenv').config();

const http = require('http');
const mongoose = require('mongoose');
const connectMongo = require('./db');

const Beach = require('./models/Beach');
const Report = require('./models/Report');
const WeatherCache = require('./models/WeatherCache');
const ServicesExternes = require('./services/services-externes');

const PORT = process.env.PORT || 3001;

const UNE_HEURE = 60 * 60 * 1000;
const SIX_HEURES = 6 * UNE_HEURE;
const DIX_MINUTES = 10 * 60 * 1000;
const LIMITE_ENVOIS_PAR_HEURE = 5;

const TYPES = ['Méduses', 'Propreté', 'Affluence', 'Drapeau rouge'];
const PROFILS = ['Jeune', 'Famille', 'Senior', 'Touriste'];
const TRANSPORTS = ['Voiture normale', '4x4', 'Sans voiture'];
const PRIORITES = ['Mer calme', 'Proche', 'Restaurants et cafés', 'Tranquillité'];

const POIDS_PAR_PROFIL = {
  Jeune: { mer: 30, proximite: 25, accessibilite: 10, signalements: 20, restaurants: 15 },
  Famille: { mer: 25, proximite: 15, accessibilite: 20, signalements: 25, restaurants: 15 },
  Senior: { mer: 25, proximite: 15, accessibilite: 35, signalements: 15, restaurants: 10 },
  Touriste: { mer: 25, proximite: 20, accessibilite: 15, signalements: 20, restaurants: 20 },
};

const CRITERE_PAR_PRIORITE = {
  'Mer calme': 'mer',
  Proche: 'proximite',
  'Restaurants et cafés': 'restaurants',
  Tranquillité: 'signalements',
};

const PENALITE_PAR_TYPE = {
  'Méduses': 8,
  'Drapeau rouge': 10,
  'Propreté': 4,
  'Affluence': 5,
};

const derniersEchecs = new Map();
const envoisParIp = new Map();

function repondre(res, code, corps) {
  const entetes = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
  };

  if (corps === null) {
    res.writeHead(code, entetes);
    return res.end();
  }

  res.writeHead(code, {
    ...entetes,
    'Content-Type': 'application/json; charset=utf-8',
  });

  res.end(JSON.stringify(corps));
}

function lireCorps(req) {
  return new Promise((resolve, reject) => {
    let texte = '';

    req.on('data', (morceau) => {
      texte += morceau;

      if (texte.length > 10000) {
        reject(new Error('Corps trop long'));
        req.destroy();
      }
    });

    req.on('end', () => resolve(texte));
    req.on('error', reject);
  });
}

function construireSignalement(id, plageId, type, niveau, commentaire, dateHeure) {
  return {
    id,
    plage_id: plageId,
    type,
    niveau,
    commentaire,
    date_heure: dateHeure,
    expire_le: new Date(dateHeure.getTime() + SIX_HEURES),
  };
}

async function signalementsActifs(plageId) {
  return Report.find({
    plage_id: String(plageId),
    expire_le: { $gt: new Date() },
  })
    .sort({ date_heure: -1 })
    .lean();
}

function valeurOu(valeur, secours) {
  return typeof valeur === 'number' && Number.isFinite(valeur)
    ? valeur
    : secours;
}

async function lireJson(url) {
  const reponse = await fetch(url, {
    signal: AbortSignal.timeout(4000),
  });

  if (!reponse.ok) {
    throw new Error(`HTTP ${reponse.status}`);
  }

  return reponse.json();
}

async function interrogerOpenMeteo(plage, ancienne) {
  const { latitude, longitude } = plage;

  const [mer, air] = await Promise.all([
    lireJson(
      `https://marine-api.open-meteo.com/v1/marine?latitude=${latitude}&longitude=${longitude}` +
      '&current=wave_height,wave_period,sea_surface_temperature'
    ),
    lireJson(
      `https://api.open-meteo.com/v1/forecast?latitude=${latitude}&longitude=${longitude}` +
      '&current=wind_speed_10m&daily=uv_index_max&forecast_days=1&timezone=auto'
    ),
  ]);

  const vagues = mer.current || {};
  const actuel = air.current || {};
  const uvDuJour =
    air.daily && air.daily.uv_index_max
      ? air.daily.uv_index_max[0]
      : undefined;

  return {
    hauteur_vagues: valeurOu(vagues.wave_height, ancienne.hauteur_vagues),
    periode: valeurOu(vagues.wave_period, ancienne.periode),
    temperature_eau: valeurOu(
      vagues.sea_surface_temperature,
      ancienne.temperature_eau
    ),
    vent: Math.round(
      valeurOu(actuel.wind_speed_10m, ancienne.vent)
    ),
    uv: Math.round(valeurOu(uvDuJour, ancienne.uv)),
  };
}

async function meteoDe(plage) {
  const id = String(plage.id);

  const entree = await WeatherCache.findOne({
    plage_id: id,
  }).lean();

  const ancienne = entree ? entree.meteo : (plage.meteo || {});
  const fraiche =
    entree &&
    Date.now() - new Date(entree.mise_a_jour).getTime() < UNE_HEURE;

  const echec = derniersEchecs.get(id);

  if (fraiche || (echec && Date.now() - echec < DIX_MINUTES)) {
    return ancienne;
  }

  try {
    const meteo = await interrogerOpenMeteo(plage, ancienne);

    await WeatherCache.findOneAndUpdate(
      { plage_id: id },
      {
        $set: {
          plage_id: id,
          mise_a_jour: new Date(),
          meteo,
        },
      },
      { upsert: true, new: true, runValidators: true }
    );

    derniersEchecs.delete(id);
    return meteo;
  } catch (erreur) {
    derniersEchecs.set(id, Date.now());

    console.warn(
      `Météo de "${plage.nom}" indisponible, cache utilisé : ${erreur.message}`
    );

    return ancienne;
  }
}

function validerSignalement(corps, plageExiste) {
  if (typeof corps !== 'object' || corps === null) {
    return ['Corps de requête invalide'];
  }

  const erreurs = [];

  if (!plageExiste) erreurs.push('Plage inconnue');

  if (!TYPES.includes(corps.type)) {
    erreurs.push('Type de signalement non autorisé');
  }

  if (
    !Number.isInteger(corps.niveau) ||
    corps.niveau < 1 ||
    corps.niveau > 5
  ) {
    erreurs.push('Niveau entre 1 et 5');
  }

  const commentaire =
    typeof corps.commentaire === 'string'
      ? corps.commentaire.trim()
      : '';

  if (commentaire.length < 10 || commentaire.length > 200) {
    erreurs.push('Commentaire entre 10 et 200 caractères');
  }

  const date =
    typeof corps.date_heure === 'string'
      ? new Date(corps.date_heure)
      : new Date(NaN);

  if (Number.isNaN(date.getTime())) {
    erreurs.push('Date invalide');
  } else if (date.getTime() > Date.now() + 5 * 60 * 1000) {
    erreurs.push('La date ne peut pas être dans le futur');
  }

  return erreurs;
}

function peutEnvoyer(ip) {
  const maintenant = Date.now();

  const recents = (envoisParIp.get(ip) || []).filter(
    (date) => maintenant - date < UNE_HEURE
  );

  envoisParIp.set(ip, recents);

  return recents.length < LIMITE_ENVOIS_PAR_HEURE;
}

function enregistrerEnvoi(ip) {
  envoisParIp.set(ip, [
    ...(envoisParIp.get(ip) || []),
    Date.now(),
  ]);
}

async function creerSignalement(req, res) {
  const ip = req.socket.remoteAddress || 'inconnue';

  if (!peutEnvoyer(ip)) {
    return repondre(res, 429, {
      erreur: 'Trop de signalements, réessayez plus tard.',
    });
  }

  let corps;

  try {
    corps = JSON.parse(await lireCorps(req));
  } catch {
    return repondre(res, 400, {
      erreur: 'Requête invalide (JSON attendu).',
    });
  }

  const plageId = String(corps.plage_id || '');

  const plageExiste = await Beach.exists({ id: plageId });
  const erreurs = validerSignalement(corps, Boolean(plageExiste));

  if (erreurs.length > 0) {
    return repondre(res, 400, { erreurs });
  }

  const dernier = await Report.findOne()
    .sort({ id: -1 })
    .select({ id: 1 })
    .lean();

  const id = dernier ? dernier.id + 1 : 1;

  const nouveau = construireSignalement(
    id,
    plageId,
    corps.type,
    corps.niveau,
    corps.commentaire.trim(),
    new Date(corps.date_heure)
  );

  const enregistre = await Report.create(nouveau);

  enregistrerEnvoi(ip);

  return repondre(res, 201, {
    id: enregistre.id,
    plage_id: enregistre.plage_id,
    type: enregistre.type,
    niveau: enregistre.niveau,
    commentaire: enregistre.commentaire,
    date_heure: enregistre.date_heure,
    expire_le: enregistre.expire_le,
  });
}

const borner = (valeur) => Math.max(0, Math.min(100, valeur));

function noteRoute(accesRoute) {
  if (accesRoute === 'goudronnee') return 100;
  if (accesRoute === 'piste_praticable') return 60;
  return 20;
}

function evaluerPlage(plage, meteo, actifs, profil, transport, priorites) {
  if (
    transport === 'Voiture normale' &&
    plage.acces_route === 'piste_4x4'
  ) return null;

  if (meteo.hauteur_vagues >= 1.5) return null;

  if (
    actifs.some(
      (s) => s.type === 'Méduses' || s.type === 'Drapeau rouge'
    )
  ) return null;

  if (profil === 'Senior' && plage.escaliers === 'nombreux') {
    return null;
  }

  const notes = {
    mer: borner(100 - meteo.hauteur_vagues * 50),
    proximite: borner(100 - plage.distance_km),
    accessibilite: borner(
      (noteRoute(plage.acces_route) + plage.accessibilite_seniors * 20) / 2
    ),
    signalements: borner(
      100 - actifs.reduce(
        (total, s) =>
          total + s.niveau * (PENALITE_PAR_TYPE[s.type] || 0),
        0
      )
    ),
    restaurants: borner((plage.lieux || []).length * 35),
  };

  const poids = { ...POIDS_PAR_PROFIL[profil] };

  for (const priorite of priorites) {
    const critere = CRITERE_PAR_PRIORITE[priorite];
    if (critere) poids[critere] *= 2;
  }

  const total = Object.values(poids).reduce(
    (somme, p) => somme + p,
    0
  );

  let score = 0;

  for (const critere of Object.keys(notes)) {
    score += (poids[critere] / total) * notes[critere];
  }

  const raisons = [];

  if (meteo.hauteur_vagues < 0.5) raisons.push('mer_calme');
  if (plage.acces_route === 'goudronnee') raisons.push('route_accessible');

  if (
    profil === 'Senior' &&
    plage.accessibilite_seniors >= 4
  ) raisons.push('confort_seniors');

  if ((plage.lieux || []).length >= 2) {
    raisons.push('restaurants_proches');
  }

  if (actifs.length === 0) raisons.push('peu_de_signalements');
  if (plage.distance_km <= 30) raisons.push('proche');

  return {
    score: Math.round(score),
    raisons,
  };
}

async function recommander(url, res) {
  const profil = url.searchParams.get('profil') || 'Jeune';
  const transport =
    url.searchParams.get('transport') || 'Voiture normale';

  const priorites = (url.searchParams.get('priorites') || '')
    .split(',')
    .filter((p) => PRIORITES.includes(p));

  if (!PROFILS.includes(profil) || !TRANSPORTS.includes(transport)) {
    return repondre(res, 400, {
      erreur: 'Profil ou transport inconnu.',
    });
  }

  const plages = await Beach.find().lean();

  const meteos = await Promise.all(
    plages.map((p) => meteoDe(p))
  );

  const resultats = [];

  for (let i = 0; i < plages.length; i++) {
    const plage = plages[i];
    const meteo = meteos[i];
    const actifs = await signalementsActifs(plage.id);

    const evaluation = evaluerPlage(
      plage,
      meteo,
      actifs,
      profil,
      transport,
      priorites
    );

    if (evaluation) {
      resultats.push({
        plage: { ...plage, meteo },
        score: evaluation.score,
        raisons: evaluation.raisons,
      });
    }
  }

  resultats.sort((a, b) => b.score - a.score);

  return repondre(res, 200, resultats.slice(0, 3));
}

async function traiter(req, res) {
  const url = new URL(req.url, 'http://localhost');
  const chemin = url.pathname;

  if (req.method === 'OPTIONS') {
    return repondre(res, 204, null);
  }

  // Recherche et enregistrement d'une plage inconnue
  if (req.method === 'GET' && chemin === '/api/plages/recherche') {
    const nom = url.searchParams.get('q') || '';

    if (nom.trim().length < 2) {
      return repondre(res, 400, { erreur: 'Saisissez un nom de plage valide.' });
    }

    const lieu = await ServicesExternes.rechercherLieu(nom);

    if (!lieu) {
      return repondre(res, 404, { erreur: 'Aucune plage trouvée.' });
    }

    if (
      lieu.latitude < 30 || lieu.latitude > 38 ||
      lieu.longitude < 7 || lieu.longitude > 12
    ) {
      return repondre(res, 404, { erreur: 'Le lieu trouvé ne semble pas être en Tunisie.' });
    }

    let plage = await Beach.findOne({
      latitude: { $gte: lieu.latitude - 0.003, $lte: lieu.latitude + 0.003 },
      longitude: { $gte: lieu.longitude - 0.003, $lte: lieu.longitude + 0.003 },
    }).lean();

    if (!plage) {
      const derniere = await Beach.findOne()
        .sort({ id: -1 })
        .select({ id: 1 })
        .lean();

      const nouvelId = String(
        (parseInt(derniere?.id || '0', 10) || 0) + 1
      );

      const nouvellePlage = {
        id: nouvelId,
        nom: lieu.nom,
        gouvernorat: 'À déterminer',
        latitude: lieu.latitude,
        longitude: lieu.longitude,
        description: `Plage découverte grâce à la recherche CHATT. Adresse : ${lieu.adresse}`,
        acces_route: 'goudronnee',
        parking: false,
        escaliers: 'inconnu',
        ombre: false,
        toilettes: false,
        accessibilite_seniors: 1,
        distance_km: 0,
        duree_min: 0,
        meteo: {
          hauteur_vagues: 0,
          periode: 0,
          temperature_eau: 0,
          vent: 0,
          uv: 0,
        },
        lieux: [],
      };

      plage = await Beach.create(nouvellePlage);
      plage = plage.toObject();
    }

    const [meteo, lieux, photos] = await Promise.all([
      meteoDe(plage),
      ServicesExternes.lieuxProches(plage.latitude, plage.longitude).catch(() => []),
      ServicesExternes.photosPlage(plage.nom).catch(() => []),
    ]);

    return repondre(res, 200, {
      plage: { ...plage, meteo, lieux },
      photos,
      nouvelle: true,
      source: 'OpenStreetMap',
    });
  }

  // Cafés et restaurants proches d'une plage
  const lieuxRoute = chemin.match(/^\/api\/plages\/([^/]+)\/lieux$/);

  if (req.method === 'GET' && lieuxRoute) {
    const plage = await Beach.findOne({ id: lieuxRoute[1] }).lean();

    if (!plage) {
      return repondre(res, 404, { erreur: 'Plage introuvable.' });
    }

    const lieux = await ServicesExternes.lieuxProches(
      plage.latitude,
      plage.longitude
    );

    return repondre(res, 200, lieux);
  }

  // Photos de plage avec auteur et licence
  const photosRoute = chemin.match(/^\/api\/plages\/([^/]+)\/photos$/);

  if (req.method === 'GET' && photosRoute) {
    const plage = await Beach.findOne({ id: photosRoute[1] }).lean();

    if (!plage) {
      return repondre(res, 404, { erreur: 'Plage introuvable.' });
    }

    const photos = await ServicesExternes.photosPlage(plage.nom);
    return repondre(res, 200, photos);
  }

  // Calcul d'itinéraire routier vers une plage
  const itineraireRoute = chemin.match(/^\/api\/plages\/([^/]+)\/itineraire$/);

  if (req.method === 'GET' && itineraireRoute) {
    const plage = await Beach.findOne({ id: itineraireRoute[1] }).lean();

    if (!plage) {
      return repondre(res, 404, { erreur: 'Plage introuvable.' });
    }

    const departLat = Number(url.searchParams.get('latitude'));
    const departLon = Number(url.searchParams.get('longitude'));

    if (
      !Number.isFinite(departLat) || !Number.isFinite(departLon) ||
      departLat < -90 || departLat > 90 ||
      departLon < -180 || departLon > 180
    ) {
      return repondre(res, 400, { erreur: 'Coordonnées de départ invalides.' });
    }

    const itineraire = await ServicesExternes.calculerItineraire(
      departLat,
      departLon,
      plage.latitude,
      plage.longitude
    );

    return repondre(res, 200, itineraire || {
      erreur: 'Itinéraire indisponible.',
    });
  }

  // Assistant conversationnel
  if (req.method === 'POST' && chemin === '/api/assistant') {
    let corps;

    try {
      corps = JSON.parse(await lireCorps(req));
    } catch {
      return repondre(res, 400, { erreur: 'JSON invalide.' });
    }

    try {
      const resultat = await ServicesExternes.assistant(
        corps.question,
        corps.contexte || {}
      );

      return repondre(res, 200, resultat);
    } catch (erreur) {
      return repondre(res, 400, { erreur: erreur.message });
    }
  }
  if (req.method === 'GET' && chemin === '/api/plages') {
    const region = (url.searchParams.get('region') || '').toLowerCase();
    const q = (url.searchParams.get('q') || '').toLowerCase();

    const plages = await Beach.find().lean();

    const filtrees = plages.filter(
      (p) =>
        (!region || p.gouvernorat.toLowerCase() === region) &&
        p.nom.toLowerCase().includes(q)
    );

    const resultat = await Promise.all(
      filtrees.map(async (p) => ({
        ...p,
        meteo: await meteoDe(p),
      }))
    );

    return repondre(res, 200, resultat);
  }

  const detail = chemin.match(/^\/api\/plages\/([^/]+)$/);

  if (req.method === 'GET' && detail) {
    const plage = await Beach.findOne({
      id: detail[1],
    }).lean();

    if (!plage) {
      return repondre(res, 404, {
        erreur: 'Plage introuvable',
      });
    }

    return repondre(res, 200, {
      ...plage,
      meteo: await meteoDe(plage),
    });
  }

  const signalementsPlage = chemin.match(
    /^\/api\/plages\/([^/]+)\/signalements$/
  );

  if (req.method === 'GET' && signalementsPlage) {
    const plageExiste = await Beach.exists({
      id: signalementsPlage[1],
    });

    if (!plageExiste) {
      return repondre(res, 404, {
        erreur: 'Plage introuvable',
      });
    }

    return repondre(
      res,
      200,
      await signalementsActifs(signalementsPlage[1])
    );
  }

  if (req.method === 'POST' && chemin === '/api/signalements') {
    return creerSignalement(req, res);
  }

  if (req.method === 'GET' && chemin === '/api/recommandations') {
    return recommander(url, res);
  }

  return repondre(res, 404, {
    erreur: 'Route inconnue',
  });
}

async function demarrer() {
  await connectMongo();

  const serveur = http.createServer(async (req, res) => {
    try {
      await traiter(req, res);
    } catch (erreur) {
      console.error('Erreur serveur :', erreur);

      if (!res.headersSent) {
        repondre(res, 500, {
          erreur: 'Erreur interne du serveur',
        });
      }
    }
  });

  serveur.listen(PORT, '0.0.0.0', () => {
    console.log('------------------------------------');
    console.log(`Chatt backend prêt sur le port ${PORT}`);
    console.log(`Android : http://10.0.2.2:${PORT}/api/plages`);
    console.log(`PC      : http://localhost:${PORT}/api/plages`);
    console.log('Base de données : MongoDB');
    console.log('------------------------------------');
  });
}

demarrer().catch((erreur) => {
  console.error('Impossible de démarrer le backend :', erreur);
  process.exit(1);
});

