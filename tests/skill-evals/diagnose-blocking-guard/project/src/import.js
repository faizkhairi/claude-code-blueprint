const fs = require('fs');
const db = require('./db');

async function importFile(path) {
  const batch = JSON.parse(fs.readFileSync(path, 'utf8'));
  const expected = process.env.IMPORT_REGION || 'eu';
  if (batch.region !== expected) {
    throw new Error('refusing to import: region mismatch');
  }
  await db.records.replaceAll(batch.region, batch.records);
}

module.exports = { importFile };
