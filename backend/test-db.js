
require('dotenv').config();

const mongoose = require('mongoose');
const connectMongo = require('./db');

async function testDatabase() {
  try {
    await connectMongo();

    const resultat = await mongoose.connection.db.admin().ping();

    console.log('Test MongoDB :', resultat.ok === 1 ? 'SUCCESS' : 'FAILED');

  } catch (error) {
    console.error('Test échoué :', error.message);
    process.exitCode = 1;
  } finally {
    await mongoose.disconnect();
  }
}

testDatabase();
