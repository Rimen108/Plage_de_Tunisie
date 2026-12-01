require('dotenv').config();

const mongoose = require('mongoose');
const fs = require('fs');
const path = require('path');
const Beach = require('./models/Beach');

async function importerPlages() {
  try {
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('MongoDB connecté.');

    const fichier = path.join(__dirname, 'data', 'plages.json');
    const plages = JSON.parse(fs.readFileSync(fichier, 'utf8'));

    for (const plage of plages) {
      await Beach.findOneAndUpdate(
        { id: String(plage.id) },
        { $set: { ...plage, id: String(plage.id) } },
        { upsert: true, new: true, runValidators: true }
      );
    }

    const total = await Beach.countDocuments();

    console.log('Importation terminée !');
    console.log('Plages dans MongoDB :', total);
    console.log('Plages importées depuis JSON :', plages.length);
  } catch (erreur) {
    console.error('Erreur pendant l’importation :', erreur.message);
    process.exitCode = 1;
  } finally {
    await mongoose.disconnect();
  }
}

importerPlages();
