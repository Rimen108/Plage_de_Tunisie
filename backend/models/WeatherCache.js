const mongoose = require('mongoose');

const weatherDataSchema = new mongoose.Schema(
  {
    hauteur_vagues: { type: Number, default: 0 },
    periode: { type: Number, default: 0 },
    temperature_eau: { type: Number, default: 0 },
    vent: { type: Number, default: 0 },
    uv: { type: Number, default: 0 },
  },
  { _id: false }
);

const weatherCacheSchema = new mongoose.Schema(
  {
    plage_id: {
      type: String,
      required: true,
      unique: true,
      index: true,
    },
    mise_a_jour: {
      type: Date,
      required: true,
      default: Date.now,
    },
    meteo: {
      type: weatherDataSchema,
      required: true,
      default: () => ({}),
    },
  },
  {
    collection: 'weather_cache',
  }
);

module.exports = mongoose.model('WeatherCache', weatherCacheSchema);
