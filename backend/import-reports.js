require('dotenv').config();

const mongoose = require('mongoose');
const Report = require('./models/Report');

async function importerSignalements() {
  try {
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('MongoDB connecté.');

    const maintenant = Date.now();
    const uneHeure = 60 * 60 * 1000;

    const exemples = [
      ['1', 'Affluence', 3, 2, 'Beaucoup de monde vers midi, mais on trouve encore de la place.'],
      ['1', 'Propreté', 4, 5, 'Plage propre ce matin, les poubelles ont été vidées.'],
      ['2', 'Drapeau rouge', 5, 1, 'Drapeau rouge hissé, la baignade est déconseillée.'],
      ['5', 'Méduses', 2, 3, 'Quelques méduses près du rivage, à surveiller avec les enfants.'],
      ['7', 'Affluence', 4, 4, "Plage bondée en début d'après-midi."],
    ];

    for (let i = 0; i < exemples.length; i++) {
      const [plageId, type, niveau, heures, commentaire] = exemples[i];

      const dateHeure = new Date(maintenant - heures * uneHeure);

      await Report.findOneAndUpdate(
        { id: i + 1 },
        {
          $set: {
            id: i + 1,
            plage_id: plageId,
            type,
            niveau,
            commentaire,
            date_heure: dateHeure,
            expire_le: new Date(dateHeure.getTime() + 6 * uneHeure),
          },
        },
        { upsert: true, new: true, runValidators: true }
      );
    }

    const total = await Report.countDocuments();

    console.log('Importation des signalements terminée !');
    console.log('Signalements dans MongoDB :', total);

    const rapports = await Report.find().sort({ id: 1 }).lean();

    rapports.forEach((r) => {
      console.log(r.id, '| Plage:', r.plage_id, '|', r.type, '| Niveau:', r.niveau);
    });

  } catch (erreur) {
    console.error('Erreur :', erreur.message);
    process.exitCode = 1;
  } finally {
    await mongoose.disconnect();
  }
}

importerSignalements();
