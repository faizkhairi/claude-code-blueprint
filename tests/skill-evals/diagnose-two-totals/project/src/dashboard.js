const db = require('./db');

// Tile on the sales dashboard.
async function paidOrders(from, to) {
  const [row] = await db.query(
    `SELECT COUNT(*) AS n FROM orders
     WHERE status IN ('paid', 'refunded') AND placed_at >= ? AND placed_at < ?`,
    [from, to],
  );
  return row.n;
}

module.exports = { paidOrders };
