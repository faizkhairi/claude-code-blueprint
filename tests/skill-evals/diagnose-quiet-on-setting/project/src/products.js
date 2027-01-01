const db = require('./db');

const PAGE_SIZE = 20;

async function listProducts(page) {
  return db.products.list({ limit: PAGE_SIZE, offset: page * PAGE_SIZE });
}

module.exports = { listProducts };
