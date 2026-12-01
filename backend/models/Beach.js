const mongoose = require('mongoose');

const lieuSchema = new mongoose.Schema(
  {
    nom: { type: String, required: true },
    categorie: { type: String, required: true },
    distance_m: { type: Number, default: 0 },
  },
  { _id: false }
);

const meteoSchema = new mongoose.Schema(
  {
    hauteur_vagues: { type: Number, default: 0 },
    periode: { type: Number, default: 0 },
    temperature_eau: { type: Number, default: 0 },
    vent: { type: Number, default: 0 },
    uv: { type: Number, default: 0 },
  },
  { _id: false }
);

const beachSchema = new mongoose.Schema(
  {
    id: { type: String, required: true, unique: true, index: true },
    nom: { type: String, required: true },
    gouvernorat: { type: String, required: true },
    latitude: { type: Number, required: true },
    longitude: { type: Number, required: true },
    description: { type: String, default: '' },
    acces_route: { type: String, default: 'goudronnee' },
    parking: { type: Boolean, default: false },
    escaliers: { type: String, default: 'aucun' },
    ombre: { type: Boolean, default: false },
    toilettes: { type: Boolean, default: false },
    accessibilite_seniors: { type: Number, default: 1 },
    distance_km: { type: Number, default: 0 },
    duree_min: { type: Number, default: 0 },
    meteo: { type: meteoSchema, default: () => ({}) },
    lieux: { type: [lieuSchema], default: [] },
  },
  {
    timestamps: true,
    collection: 'beaches',
  }
);

module.exports = mongoose.model('Beach', beachSchema);
