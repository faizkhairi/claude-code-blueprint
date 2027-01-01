const db = require('./db');

async function exportOrders(req, res) {
  const rows = await db.orders.all();
  if (rows.length === 0) return res.status(204).end();
  res.type('text/csv').send(rows.map((r) => `${r.id},${r.total}`).join('\n'));
}

module.exports = { exportOrders };
