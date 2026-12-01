
const mongoose = require('mongoose');

async function connectMongo() {
  const mongoUri = process.env.MONGODB_URI;

  if (!mongoUri) {
    throw new Error('MONGODB_URI est absente du fichier .env');
  }

  try {
    await mongoose.connect(mongoUri, {
      serverSelectionTimeoutMS: 5000
    });

    console.log('------------------------------------');
    console.log('MongoDB connecté avec succès !');
    console.log('Base de données :', mongoose.connection.name);
    console.log('------------------------------------');
  } catch (error) {
    console.error('Erreur de connexion MongoDB :', error.message);
    throw error;
  }
}

module.exports = connectMongo;
