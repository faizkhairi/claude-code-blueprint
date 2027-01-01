const db = require('./db');

// Runs on the first of each month.
async function recalculateTiers() {
  for (const c of await db.customers.all()) {
    const spend = await db.orders.spendLast12Months(c.id);
    const tier = spend > 5000 ? 'gold' : spend > 1000 ? 'silver' : 'bronze';
    if (tier !== c.tier) await db.customers.update(c.id, { tier });
  }
}

module.exports = { recalculateTiers };
